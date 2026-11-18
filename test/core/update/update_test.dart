import 'dart:async';

import 'package:everlore/core/notifications/notification_opener.dart';
import 'package:everlore/core/update/play_updates.dart';
import 'package:everlore/core/update/release_info.dart';
import 'package:everlore/core/update/update_cubit.dart';
import 'package:everlore/core/update/update_store.dart';
import 'package:everlore/features/notifications/models/app_notification.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> payload({
  int latest = 20,
  int min = 0,
  Object? notes = const ['Faster stories'],
}) => {
  'latest_build': latest,
  'latest_version': '1.0.20',
  'min_build': min,
  'notes': notes,
  'store_url': 'https://play.google.com/store/apps/details?id=com.everloreapp',
};

class Rig {
  Rig({
    this.build = 17,
    Object? response,
    bool available = true,
    this.timeout = const Duration(milliseconds: 50),
    Future<dynamic> Function(String)? fetch,
    Duration buildDelay = Duration.zero,
    int? playCode = 18,
  }) : play = FakePlayUpdates(available: available, versionCode: playCode) {
    this.response = response ?? payload();
    cubit = UpdateCubit(
      play: play,
      store: store,
      fetch: fetch ?? (_) async => this.response,
      currentBuild: () async {
        await Future<void>.delayed(buildDelay);
        return build;
      },
      openUrl: (u) async {
        opened.add(u);
        return true;
      },
      now: () => clock,
      timeout: timeout,
    );
  }
  int build;
  late Object? response;
  final FakePlayUpdates play;
  final store = MemoryUpdateStore();
  final opened = <String>[];
  Duration timeout;
  DateTime clock = DateTime(2026, 11, 18, 12);
  late final UpdateCubit cubit;
}

void main() {
  test('below min blocks even if Play says none', () async {
    final r = Rig(
      build: 10,
      response: payload(latest: 20, min: 15),
      available: false,
    );
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateBlocked>());
  });

  test('up to date (Play says none) is idle', () async {
    final r = Rig(build: 20, available: false);
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  test('Play says none is idle, even when the server is ahead', () async {
    final r = Rig(available: false, response: payload(latest: 99));
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  test('behind and Play available shows the sheet', () async {
    final r = Rig();
    await r.cubit.check(UpdateTrigger.start);
    final s = r.cubit.state;
    expect(s, isA<UpdateSheet>());
    expect((s as UpdateSheet).info.notes, ['Faster stories']);
  });

  test(
    'Play available, server latest_build 0: sheet with empty notes',
    () async {
      final r = Rig(
        build: 17,
        response: {...payload(latest: 0), 'notes': <String>[]},
      );
      await r.cubit.check(UpdateTrigger.start);
      final s = r.cubit.state;
      expect(s, isA<UpdateSheet>());
      expect((s as UpdateSheet).info.notes, isEmpty);
    },
  );

  test('Play available and the fetch fails: sheet, store url valid', () async {
    final r = Rig(fetch: (_) async => throw StateError('offline'));
    await r.cubit.check(UpdateTrigger.start);
    final s = r.cubit.state;
    expect(s, isA<UpdateSheet>());
    expect((s as UpdateSheet).info.notes, isEmpty);
    expect(s.info.storeUrl, UpdateCubit.fallbackStoreUrl);
    expect(Uri.parse(s.info.storeUrl).scheme, 'https');
  });

  test('Play available and the fetch times out: sheet', () async {
    final r = Rig(fetch: (_) => Completer<dynamic>().future);
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('server latest_build >= Play code: its notes are used', () async {
    final r = Rig(response: payload(latest: 18), playCode: 18);
    await r.cubit.check(UpdateTrigger.start);
    expect((r.cubit.state as UpdateSheet).info.notes, ['Faster stories']);
  });

  test('server latest_build < Play code: empty notes', () async {
    final r = Rig(response: payload(latest: 17), playCode: 18);
    await r.cubit.check(UpdateTrigger.start);
    expect((r.cubit.state as UpdateSheet).info.notes, isEmpty);
  });

  test(
    'Later on code 18, then Play reports 19 within 3 days: asks again',
    () async {
      final r = Rig();
      await r.cubit.check(UpdateTrigger.start);
      await r.cubit.later();
      r.clock = r.clock.add(const Duration(hours: 1));
      r.play.versionCode = 19;
      final next = UpdateCubit(
        play: r.play,
        store: r.store,
        fetch: (_) async => r.response,
        currentBuild: () async => 17,
        now: () => r.clock,
      );
      await next.check(UpdateTrigger.start);
      expect(next.state, isA<UpdateSheet>());
    },
  );

  test('Later suppresses for 3 days, then asks again', () async {
    final r = Rig();
    await r.cubit.check(UpdateTrigger.start);
    await r.cubit.later();
    expect(r.cubit.state, isA<UpdateIdle>());
    expect(r.store.value?.build, 18);

    // A fresh app start (new cubit, same prefs) two days later: quiet.
    r.clock = r.clock.add(const Duration(days: 2));
    final soon = UpdateCubit(
      play: r.play,
      store: r.store,
      fetch: (_) async => r.response,
      currentBuild: () async => 17,
      now: () => r.clock,
    );
    await soon.check(UpdateTrigger.start);
    expect(soon.state, isA<UpdateIdle>());

    r.clock = r.clock.add(const Duration(days: 1, minutes: 1));
    final later = UpdateCubit(
      play: r.play,
      store: r.store,
      fetch: (_) async => r.response,
      currentBuild: () async => 17,
      now: () => r.clock,
    );
    await later.check(UpdateTrigger.start);
    expect(later.state, isA<UpdateSheet>());
  });

  test('a newer build than the dismissed one asks again at once', () async {
    final r = Rig();
    r.store.value = UpdateDismissal(17, r.clock);
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('the sheet shows once per app start', () async {
    final r = Rig();
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateSheet>());
    // Dismiss without writing "Later" so only the once-per-start rule is left.
    r.cubit.emit(const UpdateIdle());
    await r.cubit.check(UpdateTrigger.signIn);
    expect(r.cubit.state, isA<UpdateIdle>());
    await r.cubit.check(UpdateTrigger.resume);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  test('a push tap asks again after the sheet was shown', () async {
    final r = Rig();
    await r.cubit.check(UpdateTrigger.start);
    r.cubit.emit(const UpdateIdle());
    await r.cubit.check(UpdateTrigger.push);
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('timeout with Play saying none is idle', () async {
    final r = Rig(available: false, fetch: (_) => Completer<dynamic>().future);
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  // Regression (emulator, 2026-11-18): the answer arrived in time, then slow
  // local reads on a cold start ran past the limit and the sheet was dropped.
  test('slow local reads after a timely answer still show the sheet', () async {
    final r = Rig(buildDelay: const Duration(milliseconds: 120));
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('a fetch error with Play saying none is idle', () async {
    final r = Rig(
      available: false,
      fetch: (_) async => throw StateError('offline'),
    );
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  // The What's new sheet waits on a check; it must see the update sheet that
  // check decides, not an early return while the first one is still running.
  test('a second check waits for the one in flight', () async {
    final gate = Completer<void>();
    final r = Rig(fetch: (_) async {
      await gate.future;
      return payload();
    });
    final first = r.cubit.check(UpdateTrigger.start);
    var secondDone = false;
    final second = r.cubit
        .check(UpdateTrigger.screenChange)
        .then((_) => secondDone = true);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(secondDone, isFalse);
    gate.complete();
    await Future.wait([first, second]);
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('a Play error is idle', () async {
    final r = Rig();
    r.play.checkError = true;
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  test('a bad payload never blocks (Play none: idle)', () async {
    for (final bad in <Object?>[
      null,
      'nope',
      {...payload(), 'latest_build': '20'},
      {...payload(min: 25)}, // min above latest
      {...payload(), 'store_url': 'http://x'},
      payload(notes: ['a', 'b', 'c', 'd']),
      payload(notes: [1]),
    ]) {
      final r = Rig(build: 1, available: false, fetch: (_) async => bad);
      await r.cubit.check(UpdateTrigger.start);
      expect(r.cubit.state, isA<UpdateIdle>(), reason: '$bad');
    }
  });

  test('waits while it cannot interrupt, then shows', () async {
    final r = Rig();
    r.cubit.canInterrupt = () => false;
    await r.cubit.check(UpdateTrigger.start);
    expect(r.cubit.state, isA<UpdateIdle>());
    r.cubit.canInterrupt = () => true;
    r.cubit.interruptionEnded();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('resume checks only after 6 hours away', () async {
    final r = Rig();
    r.cubit.onLifecycle(AppLifecycleState.paused);
    r.clock = r.clock.add(const Duration(hours: 5));
    r.cubit.onLifecycle(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(r.play.checks, 0);

    r.cubit.onLifecycle(AppLifecycleState.paused);
    r.clock = r.clock.add(const Duration(hours: 6));
    r.cubit.onLifecycle(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(r.cubit.state, isA<UpdateSheet>());
  });

  test('updateNow downloads, then restart completes', () async {
    final r = Rig();
    r.play.downloadDelay = Duration.zero;
    await r.cubit.check(UpdateTrigger.start);
    await r.cubit.updateNow();
    expect(r.cubit.state, isA<UpdateDownloading>());
    r.play.finishDownload();
    await Future<void>.delayed(Duration.zero);
    expect(r.cubit.state, isA<UpdateReadyToRestart>());
    await r.cubit.restart();
    expect(r.play.completes, 1);
    expect(r.cubit.state, isA<UpdateIdle>());
  });

  test('updateNow falls back to the store when Play cannot start it', () async {
    final r = Rig();
    r.play.flexible = FlexibleStart.failed;
    await r.cubit.check(UpdateTrigger.start);
    await r.cubit.updateNow();
    expect(r.cubit.state, isA<UpdateIdle>());
    expect(r.opened, hasLength(1));
  });

  test('blocked Update: immediate when Play has one, else the store', () async {
    final r = Rig(build: 10, response: payload(min: 15));
    await r.cubit.check(UpdateTrigger.start);
    expect(await r.cubit.openStore(), isTrue);
    expect(r.play.immediates, 1);
    expect(r.opened, isEmpty);

    final n = Rig(build: 10, response: payload(min: 15), available: false);
    await n.cubit.check(UpdateTrigger.start);
    expect(await n.cubit.openStore(), isTrue);
    expect(n.play.immediates, 0);
    expect(n.opened, hasLength(1));
    expect(n.cubit.state, isA<UpdateBlocked>());
  });

  test('release mode ignores UPDATE_FAKE; debug honours it', () {
    expect(
      createPlayUpdates(release: true, fake: 'available'),
      isA<RealPlayUpdates>(),
    );
    expect(
      createPlayUpdates(release: true, fake: 'none'),
      isA<RealPlayUpdates>(),
    );
    expect(
      createPlayUpdates(release: false, fake: 'available'),
      isA<FakePlayUpdates>(),
    );
    expect(createPlayUpdates(release: false, fake: ''), isA<RealPlayUpdates>());
  });

  group('app_update push', () {
    test('parses without an instance id', () {
      expect(
        NotificationKind.fromWire('app_update'),
        NotificationKind.appUpdate,
      );
      final tap = NotificationTap.fromPush({
        'type': 'app_update',
        'build': '21',
      });
      expect(tap, isNotNull);
      expect(tap!.opensUpdate, isTrue);
      expect(tap.place, isNull);
    });

    test('routes to the update check, not a story', () async {
      var checks = 0;
      var pushed = 0;
      final opener = NotificationOpener(
        saveExists: (_) async => true,
        push: (_) => pushed++,
        notice: (_) {},
        onUpdateTap: () => checks++,
      );
      final tap = NotificationTap.fromPush({'type': 'app_update'})!;
      expect(await opener.open(tap), OpenResult.opened);
      expect(checks, 1);
      expect(pushed, 0);
    });

    test('other kinds still need an instance id', () {
      expect(NotificationTap.fromPush({'type': 'story_reply'}), isNull);
    });
  });

  test('ReleaseInfo parses the contract payload', () {
    final info = ReleaseInfo.tryParse(payload())!;
    expect(info.latestBuild, 20);
    expect(info.notes, ['Faster stories']);
  });
}
