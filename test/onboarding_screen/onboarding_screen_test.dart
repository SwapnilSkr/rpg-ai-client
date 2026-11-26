import 'dart:convert';
import 'dart:io';

import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GuideManifest _manifest() =>
    GuideManifest.parse(File('assets/guide/manifest.json').readAsStringSync());

String _id(int n) => n.toRadixString(16).padLeft(24, '0');

WorldTemplate _template(int n, {String? genre, String? title, String? desc}) =>
    WorldTemplate.fromJson({
      '_id': _id(n),
      'title': title ?? 'World $n',
      'genre': genre ?? 'Epic',
      'description': desc ?? 'Description for world $n',
    });

Widget _app({
  StarterChoicesLoader? loader,
  Future<String> Function(String id)? startStoryOverride,
  GuideManifest? manifest,
}) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => OnboardingScreen(
          starterChoicesLoader: loader,
          startStoryOverride: startStoryOverride,
          guideManifest: manifest ?? _manifest(),
        ),
      ),
      GoRoute(
        path: '/discover',
        builder: (_, __) => const Scaffold(body: Text('at-discover')),
      ),
      GoRoute(
        path: '/play/:id',
        builder: (context, state) => Scaffold(
          body: Text('at-play-${state.pathParameters['id']}'),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void _setPhoneSize(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });
}

Future<void> _settle(WidgetTester tester, {int steps = 10}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration limit = const Duration(seconds: 4),
}) async {
  var spent = Duration.zero;
  while (finder.evaluate().isEmpty && spent < limit) {
    await tester.pump(const Duration(milliseconds: 50));
    spent += const Duration(milliseconds: 50);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('OnboardingScreen UI flow', () {
    testWidgets('the hello step shows her line and button, tap moves to name', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(_app());
      await _settle(tester);

      // 1. Her greeting line in semantics / bubble
      expect(find.bySemanticsLabel(guideLineHello), findsOneWidget);

      // 2. Guide figure is present
      expect(find.byType(GuideFigure), findsOneWidget);

      // 3. "Let's begin" gold primary button
      final beginBtn = find.text("Let's begin");
      expect(beginBtn, findsOneWidget);

      // 4. Tap "Let's begin" -> advances to name step
      await tester.tap(beginBtn);
      await _settle(tester);

      // Guide's question for name is now displayed
      expect(find.bySemanticsLabel(guideLineName), findsOneWidget);
      // Name text field is now present
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('a pick shows four cards from the fake loader', (tester) async {
      _setPhoneSize(tester);
      FlutterSecureStorage.setMockInitialValues({
        'onboarding_gender_done': 'true',
        'onboarding_mature_done': 'true',
        'user_data': jsonEncode({
          'id': 'u1',
          'email': 'a@b.c',
          'username': 'u',
          'tier': 'free',
          'preferences': {'player_name': 'Kael', 'gender': 'male'},
        }),
      });

      final fakeTemplates = [
        _template(1, title: 'The Don\'s Debt', genre: 'Romance'),
        _template(2, title: 'Ember Academy', genre: 'Epic'),
        _template(3, title: 'Theo\'s Books', genre: 'Modern'),
        _template(4, title: 'The Dark Loop', genre: 'Horror'),
      ];

      String? pickedStoryId;

      await tester.pumpWidget(
        _app(
          loader: ({count = 4, exclude = const []}) async => fakeTemplates,
          startStoryOverride: (id) async {
            pickedStoryId = id;
            return '/play/$id';
          },
        ),
      );
      await _settle(tester);

      // All four cards are visible
      expect(find.text('The Don\'s Debt'), findsOneWidget);
      expect(find.text('Ember Academy'), findsOneWidget);
      expect(find.text('Theo\'s Books'), findsOneWidget);
      expect(find.text('The Dark Loop'), findsOneWidget);

      // Genre shelves are visible
      expect(find.text('ROMANCE'), findsOneWidget);
      expect(find.text('EPIC'), findsOneWidget);
      expect(find.text('MODERN'), findsOneWidget);
      expect(find.text('HORROR'), findsOneWidget);

      // Tap card 2 ("Ember Academy")
      await tester.tap(find.text('Ember Academy'));
      await tester.pump();

      // Guide acknowledges choice
      expect(find.bySemanticsLabel(guideLinePicked), findsOneWidget);

      // Story start completes and navigates to story
      await _settle(tester);
      expect(pickedStoryId, _id(2));
      expect(find.text('at-play-${_id(2)}'), findsOneWidget);
      expect(await InterestsStore.isFlowDone(), isTrue);
    });

    testWidgets('"Show me others" disappears after exhaustion', (tester) async {
      _setPhoneSize(tester);
      FlutterSecureStorage.setMockInitialValues({
        'onboarding_gender_done': 'true',
        'onboarding_mature_done': 'true',
        'user_data': jsonEncode({
          'id': 'u1',
          'email': 'a@b.c',
          'username': 'u',
          'tier': 'free',
          'preferences': {'player_name': 'Kael', 'gender': 'male'},
        }),
      });

      var callCount = 0;
      await tester.pumpWidget(
        _app(
          loader: ({count = 4, exclude = const []}) async {
            callCount++;
            if (callCount == 1) {
              return [
                _template(1, title: 'Story 1'),
                _template(2, title: 'Story 2'),
                _template(3, title: 'Story 3'),
                _template(4, title: 'Story 4'),
              ];
            }
            // Second call returns empty -> exhausted
            return [];
          },
        ),
      );
      await _settle(tester);

      // First batch shown, "Show me others" is visible
      expect(find.text('Story 1'), findsOneWidget);
      final showOthersFinder = find.text('Show me others');
      expect(showOthersFinder, findsOneWidget);

      // Tap "Show me others"
      await tester.tap(showOthersFinder);
      await _settle(tester);

      // Now exhausted: cards stay, button disappears
      expect(find.text('Story 1'), findsOneWidget);
      expect(find.text('Show me others'), findsNothing);
    });

    testWidgets('a failed load navigates to /discover', (tester) async {
      _setPhoneSize(tester);
      FlutterSecureStorage.setMockInitialValues({
        'onboarding_gender_done': 'true',
        'onboarding_mature_done': 'true',
        'user_data': jsonEncode({
          'id': 'u1',
          'email': 'a@b.c',
          'username': 'u',
          'tier': 'free',
          'preferences': {'player_name': 'Kael', 'gender': 'male'},
        }),
      });

      await tester.pumpWidget(
        _app(
          loader: ({count = 4, exclude = const []}) async => [],
        ),
      );
      await _pumpUntil(tester, find.text('at-discover'));

      // Navigates directly to /discover
      expect(find.text('at-discover'), findsOneWidget);
      expect(await InterestsStore.isFlowDone(), isTrue);
    });

    testWidgets(
      'No overflow at 360x640 with keyboard inset of 300 px on the name step',
      (tester) async {
        _setPhoneSize(tester, size: const Size(360, 640));

        await tester.pumpWidget(_app());
        await _settle(tester);

        // Advance to Name step
        await tester.tap(find.text("Let's begin"));
        await _settle(tester);

        expect(find.byType(TextField), findsOneWidget);

        // Apply soft keyboard inset of 300 px
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await _settle(tester);

        // Zero overflow
        expect(tester.takeException(), isNull);

        // Guide header remains at top and is not covered by keyboard (y < 340)
        final figureFinder = find.byType(GuideFigure);
        expect(figureFinder, findsOneWidget);
        final figureBottom = tester.getBottomLeft(figureFinder).dy;
        expect(figureBottom, lessThan(340));
      },
    );

    testWidgets(
      'No overflow at 412x915 with keyboard inset of 300 px on the name step',
      (tester) async {
        _setPhoneSize(tester, size: const Size(412, 915));

        await tester.pumpWidget(_app());
        await _settle(tester);

        // Advance to Name step
        await tester.tap(find.text("Let's begin"));
        await _settle(tester);

        expect(find.byType(TextField), findsOneWidget);

        // Apply soft keyboard inset of 300 px
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await _settle(tester);

        // Zero overflow
        expect(tester.takeException(), isNull);

        // Guide figure remains visible above keyboard
        final figureFinder = find.byType(GuideFigure);
        expect(figureFinder, findsOneWidget);
        final figureBottom = tester.getBottomLeft(figureFinder).dy;
        expect(figureBottom, lessThan(615));
      },
    );
  });
}
