import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/core/notifications/notification_opener.dart';
import 'package:everlore/core/update/play_updates.dart';
import 'package:everlore/core/update/update_cubit.dart';
import 'package:everlore/core/update/update_store.dart';
import 'package:everlore/core/whats_new/release_note.dart';
import 'package:everlore/core/whats_new/whats_new_cubit.dart';
import 'package:everlore/core/whats_new/whats_new_launcher.dart';
import 'package:everlore/core/whats_new/whats_new_store.dart';
import 'package:everlore/features/notifications/models/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> notePayload({
  int build = 20,
  Object? intro = 'A plain sentence.',
  Object? items,
}) => {
  'build': build,
  'version': '1.0.20',
  'title': 'Groups you can make yourself',
  'intro': ?intro,
  'items':
      items ??
      [
        {
          'heading': 'One',
          'body': 'First body',
          'image_url': 'https://cdn.x/a.png',
        },
        {'heading': 'Two', 'body': 'Second body'},
      ],
  'published_at': '2026-11-18T10:00:00.000Z',
};

Map<String, Object?> releasePayload({int latest = 20, int min = 0}) => {
  'latest_build': latest,
  'latest_version': '1.0.20',
  'min_build': min,
  'notes': ['x'],
  'store_url': 'https://play.google.com/store/apps/details?id=com.everloreapp',
};

ApiException notFound() => ApiException(statusCode: 404, message: 'nope');

class Rig {
  Rig({this.build = 20, this.updateMin = 0, bool playHas = false})
    : play = FakePlayUpdates(available: playHas) {
    update = UpdateCubit(
      play: play,
      store: MemoryUpdateStore(),
      fetch: (_) async => releasePayload(latest: 20, min: updateMin),
      currentBuild: () async => build,
      openUrl: (_) async => true,
    );
    launcher = WhatsNewLauncher(
      store: store,
      fetch: (path) async {
        fetched.add(path);
        if (note == null) throw notFound();
        return note;
      },
      currentBuild: () async => build,
      updateState: () => update.state,
      settleUpdate: () => update.check(UpdateTrigger.screenChange),
    );
  }
  int build;
  final int updateMin;
  final FakePlayUpdates play;
  final store = MemoryWhatsNewStore();
  final fetched = <String>[];
  Object? note = notePayload();
  late final UpdateCubit update;
  late final WhatsNewLauncher launcher;
}

void main() {
  group('ReleaseNote.tryParse', () {
    test('parses the contract payload', () {
      final n = ReleaseNote.tryParse(notePayload())!;
      expect(n.build, 20);
      expect(n.items, hasLength(2));
      expect(n.items.first.imageUrl, 'https://cdn.x/a.png');
      expect(n.items.last.imageUrl, isNull);
      expect(n.intro, 'A plain sentence.');
    });

    test('is strict on required parts', () {
      expect(ReleaseNote.tryParse(null), isNull);
      expect(ReleaseNote.tryParse(notePayload(items: [])), isNull);
      expect(
        ReleaseNote.tryParse(
          notePayload(
            items: [
              {'heading': 'x'},
            ],
          ),
        ),
        isNull,
      );
      expect(ReleaseNote.tryParse({...notePayload(), 'title': ''}), isNull);
      expect(ReleaseNote.tryParse({...notePayload(), 'build': '20'}), isNull);
      expect(
        ReleaseNote.tryParse({...notePayload(), 'published_at': 'soon'}),
        isNull,
      );
    });

    test('forgives only the optional parts', () {
      final n = ReleaseNote.tryParse(
        notePayload(
          intro: 7,
          items: [
            {'heading': 'h', 'body': 'b', 'image_url': 'http://insecure/x.png'},
          ],
        ),
      )!;
      expect(n.intro, isNull);
      expect(n.items.single.imageUrl, isNull);
      expect(ReleaseNote.tryParse(notePayload(intro: null))!.intro, isNull);
    });
  });

  group('WhatsNewCubit', () {
    WhatsNewCubit cubit({
      required Future<dynamic> Function(String) fetch,
      int? own = 20,
      UpdateCubit? update,
      List<String>? opened,
    }) => WhatsNewCubit(
      fetch: fetch,
      currentBuild: () async => own,
      openUrl: (u) async {
        opened?.add(u);
        return true;
      },
      update: update,
    );

    test('404 is gone', () async {
      final c = cubit(fetch: (_) async => throw notFound());
      await c.load(20);
      expect(c.state, isA<WhatsNewGone>());
    });

    test('a bad payload is gone', () async {
      final c = cubit(fetch: (_) async => {'build': 20});
      await c.load(20);
      expect(c.state, isA<WhatsNewGone>());
    });

    test('behind is computed from the app build', () async {
      Future<bool?> behind(int own) async {
        final c = cubit(fetch: (_) async => notePayload(), own: own);
        await c.load(20);
        final s = c.state;
        return s is WhatsNewReady ? s.behind : null;
      }

      expect(await behind(19), isTrue);
      expect(await behind(20), isFalse);
      expect(await behind(21), isFalse);
    });

    test('updateToGet runs the update flow, else opens the store', () async {
      final opened = <String>[];
      // Play has an update: the sheet takes over, no store page.
      final r = Rig(build: 19, playHas: true);
      final c = cubit(
        fetch: (_) async => releasePayload(),
        update: r.update,
        opened: opened,
      );
      expect(await c.updateToGet(), UpdateToGetResult.updateShown);
      expect(r.update.state, isA<UpdateSheet>());
      expect(opened, isEmpty);

      // Play has nothing: the store page opens.
      final r2 = Rig(build: 19, playHas: false);
      final c2 = cubit(
        fetch: (_) async => releasePayload(),
        update: r2.update,
        opened: opened,
      );
      expect(await c2.updateToGet(), UpdateToGetResult.storeOpened);
      expect(opened.single, startsWith('https://play.google.com'));
    });

    test('updateToGet bypasses "Later"', () async {
      final r = Rig(build: 19, playHas: true);
      // Put "Later" in the update cubit's own store.
      await r.update.check(UpdateTrigger.start);
      await r.update.later();
      final c = cubit(fetch: (_) async => releasePayload(), update: r.update);
      expect(await c.updateToGet(), UpdateToGetResult.updateShown);
    });
  });

  group('the once-per-build sheet', () {
    test('a fresh install shows no sheet and records the build', () async {
      final r = Rig();
      await r.launcher.onStart();
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
      expect(r.store.lastRun, 20);
      expect(r.fetched, isEmpty);
    });

    test('the same build as last run shows no sheet', () async {
      final r = Rig()..store.lastRun = 20;
      await r.launcher.onStart();
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
    });

    test('after an update, a published note shows the sheet once', () async {
      final r = Rig()..store.lastRun = 19;
      await r.launcher.onStart();
      final s = r.launcher.state;
      expect(s, isA<WhatsNewSheet>());
      expect((s as WhatsNewSheet).note.build, 20);
      expect(r.fetched, ['/app/whats-new/20']);
      expect(r.store.seen, {20});
      expect(r.store.lastRun, 20);
      // The next start of the same build: nothing.
      final again = WhatsNewLauncher(
        store: r.store,
        fetch: (_) async => notePayload(),
        currentBuild: () async => 20,
        updateState: () => const UpdateIdle(),
        settleUpdate: () async {},
      );
      await again.onStart();
      expect(again.state, isA<WhatsNewHostIdle>());
    });

    test(
      'a build already seen shows nothing even with a lower last run',
      () async {
        final r = Rig()
          ..store.lastRun = 19
          ..store.seen.add(20);
        await r.launcher.onStart();
        expect(r.launcher.state, isA<WhatsNewHostIdle>());
        expect(r.fetched, isEmpty);
      },
    );

    test('no published note (404) shows nothing', () async {
      final r = Rig()
        ..store.lastRun = 19
        ..note = null;
      await r.launcher.onStart();
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
      expect(r.store.lastRun, 20);
    });

    test(
      'a failed fetch keeps the old last run so the next start retries',
      () async {
        final r = Rig()..store.lastRun = 19;
        final l = WhatsNewLauncher(
          store: r.store,
          fetch: (_) async => throw Exception('offline'),
          currentBuild: () async => 20,
          updateState: () => const UpdateIdle(),
          settleUpdate: () async {},
        );
        await l.onStart();
        expect(l.state, isA<WhatsNewHostIdle>());
        expect(r.store.lastRun, 19);
      },
    );

    test('is not shown while the update cubit is not idle', () async {
      // Below the minimum: the must-update screen is up.
      final r = Rig(build: 20, updateMin: 20)..store.lastRun = 19;
      r.build = 20;
      final blocked = Rig(build: 19, updateMin: 20);
      // Drive the update cubit to blocked, then ask the launcher.
      await blocked.update.check(UpdateTrigger.start);
      expect(blocked.update.state, isA<UpdateBlocked>());
      final l = WhatsNewLauncher(
        store: r.store,
        fetch: (_) async => notePayload(),
        currentBuild: () async => 20,
        updateState: () => blocked.update.state,
        settleUpdate: () async {},
      );
      await l.onStart();
      expect(l.state, isA<WhatsNewHostIdle>());
      // It waits for the next start: nothing marked seen or last-run.
      expect(r.store.seen, isEmpty);
      expect(r.store.lastRun, 19);
    });

    test('the update sheet wins when both are due', () async {
      final r = Rig(build: 20, playHas: true)..store.lastRun = 19;
      // The update cubit would offer a newer build.
      final up = UpdateCubit(
        play: FakePlayUpdates(),
        store: MemoryUpdateStore(),
        fetch: (_) async => releasePayload(latest: 21),
        currentBuild: () async => 20,
        openUrl: (_) async => true,
      );
      final l = WhatsNewLauncher(
        store: r.store,
        fetch: (_) async => notePayload(),
        currentBuild: () async => 20,
        updateState: () => up.state,
        settleUpdate: () => up.check(UpdateTrigger.screenChange),
      );
      await l.onStart();
      expect(up.state, isA<UpdateSheet>());
      expect(l.state, isA<WhatsNewHostIdle>());
    });

    test('waits for the story-screen gate', () async {
      final r = Rig()..store.lastRun = 19;
      r.launcher.canInterrupt = () => false;
      await r.launcher.onStart();
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
      expect(r.store.seen, isEmpty);
      r.launcher.interruptionEnded(); // still closed
      await Future<void>.delayed(Duration.zero);
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
      r.launcher.canInterrupt = () => true;
      r.launcher.interruptionEnded();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(r.launcher.state, isA<WhatsNewSheet>());
    });

    test('dismiss clears the sheet', () async {
      final r = Rig()..store.lastRun = 19;
      await r.launcher.onStart();
      r.launcher.dismiss();
      expect(r.launcher.state, isA<WhatsNewHostIdle>());
    });
  });

  group('the notification row', () {
    Map<String, Object?> row({
      String type = 'whats_new',
      Object? instance,
      Object? build = 20,
    }) => {
      'id': 'n1',
      'type': type,
      'instance_id': ?instance,
      'release_build': ?build,
      'title': 'Groups you can make yourself',
      'body': 'A plain sentence.',
      'created_at': '2026-11-18T10:00:00.000Z',
    };

    test('a whats_new row parses without instance_id', () {
      final n = AppNotification.parse(row())!;
      expect(n.kind, NotificationKind.whatsNew);
      expect(n.releaseBuild, 20);
      expect(n.instanceId, '');
    });

    test('a whats_new row needs a build', () {
      expect(AppNotification.parse(row(build: null)), isNull);
    });

    test('a story row without instance_id is rejected', () {
      for (final t in [
        'story_reply',
        'group_direct',
        'group_selfie',
        'film_ready',
      ]) {
        expect(
          AppNotification.parse(row(type: t, build: null)),
          isNull,
          reason: t,
        );
        expect(
          AppNotification.parse(row(type: t, build: null, instance: 'i')),
          isNotNull,
          reason: t,
        );
      }
    });

    test('a tap on the row opens /whats-new/N', () async {
      final pushed = <String>[];
      final opener = NotificationOpener(
        saveExists: (_) async => throw StateError('no save here'),
        push: pushed.add,
        notice: (_) {},
      );
      final tap = NotificationTap.fromItem(AppNotification.parse(row())!);
      expect(await opener.open(tap), OpenResult.opened);
      expect(pushed, ['/whats-new/20']);
    });

    test('a push tap opens the same route', () async {
      final pushed = <String>[];
      final opener = NotificationOpener(
        saveExists: (_) async => throw StateError('no save here'),
        push: pushed.add,
        notice: (_) {},
      );
      final tap = NotificationTap.fromPush({
        'type': 'whats_new',
        'build': '20',
      })!;
      expect(await opener.open(tap), OpenResult.opened);
      expect(pushed, ['/whats-new/20']);
      expect(NotificationTap.fromPush({'type': 'whats_new'}), isNull);
      expect(
        NotificationTap.fromPush({'type': 'whats_new', 'build': 'x'}),
        isNull,
      );
    });
  });
}
