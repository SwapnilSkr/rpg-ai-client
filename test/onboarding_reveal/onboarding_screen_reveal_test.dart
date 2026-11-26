import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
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
  'genre': 'Epic',
  'description': 'Description for world $n',
});

Widget _app({
  required StarterChoicesLoader loader,
  required CoverWarmer warmer,
  Future<String> Function(String id)? startStory,
}) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => OnboardingScreen(
          starterChoicesLoader: loader,
          starterCoverWarmer: warmer,
          startStoryOverride: startStory,
          guideManifest: _manifest(),
        ),
      ),
      GoRoute(
        path: '/discover',
        builder: (_, __) => const Scaffold(body: Text('at-discover')),
      ),
      GoRoute(
        path: '/play/:id',
        builder: (_, state) =>
            Scaffold(body: Text('at-play-${state.pathParameters['id']}')),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _run(WidgetTester tester, int ms) async {
  for (var spent = 0; spent < ms; spent += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Name, gender and the mature answer are stored for the step to start at
/// `mature` (no network needed to move on from it) or at `hello`.
void _store({required bool upToMature}) {
  FlutterSecureStorage.setMockInitialValues({
    if (upToMature) ...{
      'onboarding_gender_done': 'true',
      'onboarding_interests_done': 'true',
      'onboarding_interests_step_passed': 'true',
      'user_data': jsonEncode({
        'id': 'u1',
        'email': 'a@b.c',
        'username': 'u',
        'tier': 'free',
        'preferences': {'player_name': 'Kael', 'gender': 'male'},
      }),
    },
  });
}

class _Calls {
  final firstSet = <int>[]; // one entry per call with no exclusions
  int get firstSetCalls => firstSet.length;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:3000');
  });

  testWidgets('load runs once at bootstrap from the first step, not again on pick', (
    tester,
  ) async {
    _phone(tester);
    _store(upToMature: true);
    final calls = _Calls();
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async {
          if (exclude.isEmpty) calls.firstSet.add(1);
          return [for (var i = 1; i <= 4; i++) _template(i)];
        },
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
      ),
    );
    await _run(tester, 200);
    expect(find.text('Keep it gentle'), findsOneWidget, reason: 'on mature');
    expect(calls.firstSetCalls, 1, reason: 'fetched at bootstrap');

    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 200);
    expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);
    expect(calls.firstSetCalls, 1, reason: 'reaching pick starts no second load');
  });

  testWidgets('an early load that came back empty is retried once on pick', (
    tester,
  ) async {
    _phone(tester);
    _store(upToMature: true);
    final calls = _Calls();
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async {
          if (exclude.isEmpty) calls.firstSet.add(1);
          return calls.firstSetCalls == 1
              ? <WorldTemplate>[]
              : [for (var i = 1; i <= 4; i++) _template(i)];
        },
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
      ),
    );
    await _run(tester, 200);
    expect(calls.firstSetCalls, 1);
    expect(find.text('at-discover'), findsNothing, reason: 'not final yet');

    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 200);
    expect(calls.firstSetCalls, 2);
    expect(find.text('at-discover'), findsNothing);
    await _run(tester, 1800); // past deal and flip
    expect(find.text('World 1'), findsOneWidget);
  });

  testWidgets('empty on the retry too sends the player to Explore', (tester) async {
    _phone(tester);
    _store(upToMature: true);
    final calls = _Calls();
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async {
          if (exclude.isEmpty) calls.firstSet.add(1);
          return <WorldTemplate>[];
        },
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
      ),
    );
    await _run(tester, 200);
    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 400);
    expect(calls.firstSetCalls, 2);
    expect(find.text('at-discover'), findsOneWidget);
  });

  testWidgets("Noa's bubble follows the phases: finding, almost, pick", (
    tester,
  ) async {
    _phone(tester);
    _store(upToMature: true);
    final warm = Completer<void>();
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async =>
            exclude.isEmpty ? [for (var i = 1; i <= 4; i++) _template(i)] : [],
        warmer: (urls, {timeout = coverWarmTimeout}) => warm.future,
      ),
    );
    await _run(tester, 200);
    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);

    await _run(tester, 1500); // past the deal, still finding
    expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);

    await _run(tester, 1500); // past 3 s
    expect(find.bySemanticsLabel(guideLineAlmost), findsOneWidget);
    expect(find.bySemanticsLabel(guideLineFinding), findsNothing);

    warm.complete();
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLinePick), findsOneWidget);
    expect(find.bySemanticsLabel(guideLineAlmost), findsNothing);
  });

  testWidgets('covers already on the phone: the pick line at the end of the deal', (
    tester,
  ) async {
    _phone(tester);
    _store(upToMature: true);
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async =>
            exclude.isEmpty ? [for (var i = 1; i <= 4; i++) _template(i)] : [],
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
      ),
    );
    await _run(tester, 200);
    await tester.tap(find.text('Keep it gentle'));
    await _run(tester, 1000);
    expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);
    await _run(tester, 200);
    expect(find.bySemanticsLabel(guideLinePick), findsOneWidget);
  });

  testWidgets('a pick keeps its own line over every phase', (tester) async {
    _phone(tester);
    _store(upToMature: true);
    final warm = Completer<void>();
    final start = Completer<String>();
    await tester.pumpWidget(
      _app(
        loader: ({count = 4, exclude = const []}) async =>
            exclude.isEmpty ? [for (var i = 1; i <= 4; i++) _template(i)] : [],
        warmer: (urls, {timeout = coverWarmTimeout}) => warm.future,
        startStory: (_) => start.future,
      ),
    );
    await _run(tester, 200);
    await tester.tap(find.text('Keep it gentle'));
    warm.complete();
    await _run(tester, 1800); // 1100 deal + 680 flip
    await tester.tap(find.text('World 1'));
    await _run(tester, 100);
    expect(find.bySemanticsLabel(guideLinePicked), findsOneWidget);

    await _run(tester, 3000);
    await _run(tester, 7000);
    expect(find.bySemanticsLabel(guideLinePicked), findsOneWidget);
    expect(find.bySemanticsLabel(guideLineAlmost), findsNothing);
    expect(find.bySemanticsLabel(guideLinePick), findsNothing);
  });
}
