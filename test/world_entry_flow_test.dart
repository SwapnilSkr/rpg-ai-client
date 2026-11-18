import 'dart:async';

import 'package:everlore/features/home/presentation/realm_entry_flow.dart';
import 'package:everlore/features/play/presentation/play_screen.dart';
import 'package:everlore/shared/models/realm_play_status.dart';
import 'package:everlore/shared/models/world_instance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Counts the dialogs pushed, and how many are open right now. The opening
/// screen is a dialog; the continue sheet is not one.
class _DialogWatcher extends NavigatorObserver {
  int pushed = 0;
  int open = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is RawDialogRoute) {
      pushed++;
      open++;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is RawDialogRoute) open--;
  }
}

WorldInstance _instance(String id) => WorldInstance.fromJson({
  '_id': id,
  'template_id': 'w1',
  'player_id': 'p1',
});

void main() {
  late _DialogWatcher watcher;
  late List<String> calls;
  late Object? playExtra;
  late String? playLocation;

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    watcher = _DialogWatcher();
    calls = [];
    playExtra = null;
    playLocation = null;
    final router = GoRouter(
      observers: [watcher],
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: Text('world page')),
        ),
        GoRoute(
          path: '/play/:id',
          builder: (context, state) {
            playExtra = state.extra;
            playLocation = state.uri.toString();
            return const Scaffold(body: Text('the story'));
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    return tester.element(find.text('world page'));
  }

  // The opening screen animates forever, so settle by stepping time.
  Future<void> step(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a first visit checks and creates inside one opening screen', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    final status = Completer<RealmPlayStatus>();
    final create = Completer<WorldInstance>();

    final done = enterRealmFromTemplate(
      context,
      templateId: 'w1',
      worldTitle: 'The Iron Verdict',
      coverUrl: null,
      isLoggedIn: () async => true,
      api: RealmEntryApi(
        getPlayStatus: (id) {
          calls.add('status');
          return status.future;
        },
        createInstance: (id, {personaId}) {
          calls.add('create');
          return create.future;
        },
      ),
    );
    await step(tester);
    expect(watcher.open, 1);
    expect(calls, ['status']);

    status.complete(const RealmPlayStatus(hasPlayed: false));
    await step(tester);
    // Still the same screen: status handed straight to create.
    expect(watcher.open, 1);
    expect(calls, ['status', 'create']);

    create.complete(_instance('inst1'));
    await done;
    await step(tester);

    expect(watcher.pushed, 1, reason: 'one opening screen, not two');
    expect(watcher.open, 0);
    expect(playLocation, '/play/inst1');
    expect(playExtra, {'title': 'The Iron Verdict', 'cut': '1'});
  });

  testWidgets('a played world closes the opening screen for the sheet', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    var openWhenSheetAsked = -1;

    final done = enterRealmFromTemplate(
      context,
      templateId: 'w1',
      worldTitle: 'The Iron Verdict',
      isLoggedIn: () async => true,
      api: RealmEntryApi(
        getPlayStatus: (id) async {
          calls.add('status');
          return const RealmPlayStatus(
            hasPlayed: true,
            count: 1,
            latestInstanceId: 'old1',
          );
        },
        createInstance: (id, {personaId}) async {
          calls.add('create');
          return _instance('new1');
        },
        continueSheet: (ctx, {required worldTitle, required status}) async {
          openWhenSheetAsked = watcher.open;
          return const RealmEntryResult(
            choice: RealmEntryChoice.continueStory,
          );
        },
      ),
    );
    await step(tester);
    await done;
    await step(tester);

    expect(calls, ['status'], reason: 'nothing is created for a played world');
    expect(openWhenSheetAsked, 0);
    expect(watcher.pushed, 1);
    expect(playLocation, '/play/old1');
  });

  group('connection label', () {
    Widget host(ValueNotifier<bool> connected) => MaterialApp(
      home: Scaffold(
        body: ValueListenableBuilder<bool>(
          valueListenable: connected,
          builder: (_, value, _) => PlayConnectionStatus(isConnected: value),
        ),
      ),
    );

    bool shown(WidgetTester tester) {
      final v = tester.widget<Visibility>(
        find.descendant(
          of: find.byType(PlayConnectionStatus),
          matching: find.byType(Visibility),
        ),
      );
      return v.visible;
    }

    testWidgets('stays quiet during the first 4 s of a first connection', (
      tester,
    ) async {
      final connected = ValueNotifier(false);
      await tester.pumpWidget(host(connected));
      expect(shown(tester), isFalse);
      await tester.pump(const Duration(milliseconds: 3900));
      expect(shown(tester), isFalse);

      await tester.pump(const Duration(milliseconds: 200));
      expect(shown(tester), isTrue);
      expect(find.text('Reconnecting…'), findsOneWidget);
    });

    testWidgets('says Reconnecting at once after a real drop', (tester) async {
      final connected = ValueNotifier(false);
      await tester.pumpWidget(host(connected));
      connected.value = true;
      await tester.pump(const Duration(milliseconds: 300));
      expect(shown(tester), isTrue);
      expect(find.text('Connected'), findsOneWidget);

      connected.value = false;
      await tester.pump();
      expect(shown(tester), isTrue);
      expect(find.text('Reconnecting…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
