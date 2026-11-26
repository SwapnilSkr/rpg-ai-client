import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/core/telemetry/telemetry.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GuideManifest _manifest() =>
    GuideManifest.parse(File('assets/guide/manifest.json').readAsStringSync());

WorldTemplate _template(int n) => WorldTemplate.fromJson({
  '_id': n.toRadixString(16).padLeft(24, '0'),
  'title': 'World $n',
});

class _SpyTelemetry extends Telemetry {
  _SpyTelemetry()
    : super(
        observeLifecycle: false,
        startTimers: false,
        installHandlers: false,
      );
  final events = <(String, Map<String, Object?>)>[];
  @override
  void track(String name, [Map<String, Object?> props = const {}]) =>
      events.add((name, Map.of(props)));
}

class _Rig {
  final firstSetCalls = <int>[];
  final saved = <List<String>>[];
  Completer<void>? saveGate;
  Object? saveError;

  Widget app() {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, __) => OnboardingScreen(
            guideManifest: _manifest(),
            starterChoicesLoader: ({count = 4, exclude = const []}) async {
              if (exclude.isEmpty) firstSetCalls.add(saved.length);
              return [for (var i = 1; i <= 4; i++) _template(i)];
            },
            starterCoverWarmer:
                (urls, {timeout = const Duration(seconds: 1)}) async {},
            startStoryOverride: (id) => Completer<String>().future,
            saveInterestsOverride: (keys) async {
              saved.add(keys);
              if (saveError != null) throw saveError!;
              await saveGate?.future;
            },
          ),
        ),
        GoRoute(
          path: '/discover',
          builder: (_, __) => const Scaffold(body: Text('at-discover')),
        ),
      ],
    );
    return MaterialApp.router(routerConfig: router);
  }
}

Map<String, String> _store({
  bool name = true,
  bool interestsDone = false,
  bool gender = false,
  bool mature = false,
}) => {
  if (interestsDone) 'onboarding_interests_done': 'true',
  if (interestsDone) 'onboarding_interests_step_passed': 'true',
  if (gender) 'onboarding_gender_done': 'true',
  if (mature) 'onboarding_mature_done': 'true',
  if (name)
    'user_data': jsonEncode({
      'id': 'u1',
      'email': 'a@b.c',
      'username': 'u',
      'tier': 'free',
      'preferences': {'player_name': 'Kael'},
    }),
};

Future<void> _run(WidgetTester tester, [int ms = 400]) async {
  for (var spent = 0; spent < ms; spent += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _SpyTelemetry spy;

  setUp(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:3000');
    spy = _SpyTelemetry();
    Telemetry.replaceInstance(spy);
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<_Rig> open(WidgetTester tester, Map<String, String> values) async {
    phone(tester);
    FlutterSecureStorage.setMockInitialValues(values);
    final rig = _Rig();
    await tester.pumpWidget(rig.app());
    await _run(tester);
    return rig;
  }

  testWidgets('from the first steps nothing is fetched at bootstrap', (
    tester,
  ) async {
    final hello = await open(tester, {});
    expect(find.text("Let's begin"), findsOneWidget);
    expect(hello.firstSetCalls, isEmpty);

    final name = await open(tester, _store());
    expect(
      find.text('Surprise me'),
      findsOneWidget,
      reason: 'resumed at interests',
    );
    expect(name.firstSetCalls, isEmpty);
  });

  testWidgets('from gender or mature it is fetched at bootstrap, as before', (
    tester,
  ) async {
    final gender = await open(tester, _store(interestsDone: true));
    expect(find.text('Male'), findsOneWidget);
    expect(gender.firstSetCalls, hasLength(1));

    final mature = await open(
      tester,
      _store(interestsDone: true, gender: true),
    );
    expect(find.text('Keep it gentle'), findsOneWidget);
    expect(mature.firstSetCalls, hasLength(1));
  });

  testWidgets('Continue is off with no pick, on with one', (tester) async {
    final rig = await open(tester, _store());
    await tester.tap(find.text('Continue'));
    await _run(tester);
    expect(find.text('Surprise me'), findsOneWidget, reason: 'still here');
    expect(rig.saved, isEmpty);
    await tester.tap(find.text('Mystery & noir'));
    await _run(tester, 100);
    expect(find.text('1 of 5'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _run(tester);
    expect(rig.saved, isNotEmpty);
  });

  testWidgets(
    'Continue saves the union and starts the load only after the save',
    (tester) async {
      final rig = await open(tester, _store());
      rig.saveGate = Completer<void>();
      await tester.tap(find.text('Epic fantasy'));
      await tester.tap(find.text('Anime & battles'));
      await _run(tester, 100);
      await tester.tap(find.text('Continue'));
      await _run(tester, 200);

      expect(rig.saved, [
        ['epic_fantasy', 'shonen', 'litrpg', 'anime'],
      ]);
      expect(await InterestsStore.getInterests(), [
        'epic_fantasy',
        'shonen',
        'litrpg',
        'anime',
      ], reason: 'kept on the device too');
      expect(
        rig.firstSetCalls,
        isEmpty,
        reason: 'the account save is still running',
      );
      expect(find.text('Male'), findsNothing);

      rig.saveGate!.complete();
      await _run(tester);
      expect(rig.firstSetCalls, [1], reason: 'asked after the save finished');
      expect(find.text('Male'), findsOneWidget, reason: 'on to gender');
      expect(await InterestsStore.isInterestsStepDone(), isTrue);
    },
  );

  testWidgets('a failed account save still goes on and loads', (tester) async {
    final rig = await open(tester, _store());
    rig.saveError = Exception('offline');
    await tester.tap(find.text('Horror'));
    await _run(tester, 100);
    await tester.tap(find.text('Continue'));
    await _run(tester);
    expect(find.text('Male'), findsOneWidget);
    expect(rig.firstSetCalls, hasLength(1));
  });

  testWidgets('Surprise me saves nothing, loads, and goes on', (tester) async {
    final rig = await open(tester, _store());
    await tester.tap(find.text('Surprise me'));
    await _run(tester);
    expect(rig.saved, isEmpty);
    expect(await InterestsStore.getInterests(), isEmpty);
    expect(await InterestsStore.isInterestsStepDone(), isTrue);
    expect(rig.firstSetCalls, hasLength(1));
    expect(find.text('Male'), findsOneWidget);
  });

  testWidgets(
    'a player who passed gender under the old order resumes at the step they were at',
    (tester) async {
      final rig = await open(tester, _store(gender: true));
      expect(find.text('Surprise me'), findsOneWidget);
      expect(rig.firstSetCalls, isEmpty);
      await tester.tap(find.text('Surprise me'));
      await _run(tester);
      expect(
        find.text('Keep it gentle'),
        findsOneWidget,
        reason: 'mature, not gender',
      );
      expect(find.text('Male'), findsNothing);
    },
  );

  testWidgets("Noa's line follows each tap", (tester) async {
    await open(tester, _store());
    expect(find.bySemanticsLabel(guideLineInterests), findsOneWidget);

    await tester.tap(find.text('Epic fantasy'));
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLineInterestsPicked), findsOneWidget);

    for (final l in [
      'Anime & battles',
      'Slow-burn romance',
      'Flirty & teasing',
    ]) {
      await tester.tap(find.text(l));
    }
    await tester.tap(find.text('Dark romance'));
    await _run(tester, 100);
    expect(find.text('5 of 5'), findsOneWidget);
    expect(find.bySemanticsLabel(guideLineInterestsFive), findsOneWidget);

    await tester.tap(find.text('Mystery & noir'));
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLineInterestsLimit), findsOneWidget);
    expect(find.text('5 of 5'), findsOneWidget, reason: 'unchanged');

    await tester.tap(find.text('Dark romance')); // 5 -> 4
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLineInterestsPicked), findsOneWidget);

    for (final l in [
      'Epic fantasy',
      'Anime & battles',
      'Slow-burn romance',
      'Flirty & teasing',
    ]) {
      await tester.tap(find.text(l));
    }
    await _run(tester, 100);
    expect(find.text('0 of 5'), findsOneWidget);
    expect(find.bySemanticsLabel(guideLineInterests), findsOneWidget);
  });

  testWidgets('the selected state is exposed to screen readers', (
    tester,
  ) async {
    await open(tester, _store());
    final handle = tester.ensureSemantics();
    Finder tile(String l) => find.bySemanticsLabel(l);
    expect(
      tester
          .getSemantics(tile('Epic fantasy'))
          .flagsCollection
          .isSelected
          .toBoolOrNull(),
      isFalse,
    );
    await tester.tap(find.text('Epic fantasy'));
    await _run(tester, 100);
    expect(
      tester
          .getSemantics(tile('Epic fantasy'))
          .flagsCollection
          .isSelected
          .toBoolOrNull(),
      isTrue,
    );
    expect(
      tester.getSemantics(tile('Epic fantasy')).flagsCollection.isButton,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('onboarding_completed carries the number of tiles picked', (
    tester,
  ) async {
    await open(tester, _store());
    await tester.tap(find.text('Epic fantasy'));
    await tester.tap(find.text('Horror'));
    await tester.tap(find.text('Comedy'));
    await _run(tester, 100);
    await tester.tap(find.text('Continue'));
    await _run(tester);
    await tester.tap(find.text('Male'));
    await _run(tester, 100);
    await tester.tap(find.text('Continue'));
    await _run(tester);
    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 3500);
    await tester.tap(find.text('World 1'));
    await _run(tester, 800);
    final done = spy.events.where((e) => e.$1 == 'onboarding_completed');
    expect(done.single.$2, {'interests_count': 3});
  });

  testWidgets('skipping reports zero', (tester) async {
    await open(tester, _store());
    await tester.tap(find.text('Surprise me'));
    await _run(tester);
    await tester.tap(find.text('Male'));
    await _run(tester, 100);
    await tester.tap(find.text('Continue'));
    await _run(tester);
    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 3500);
    await tester.tap(find.text('World 1'));
    await _run(tester, 800);
    final done = spy.events.where((e) => e.$1 == 'onboarding_completed');
    expect(done.single.$2, {'interests_count': 0});
  });
}
