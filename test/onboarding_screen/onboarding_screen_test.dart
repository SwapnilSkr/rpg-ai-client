import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/neu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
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

Future<List<WorldTemplate>> _oneCard({int count = 4, List<String> exclude = const []}) async =>
    [_template(1)];

Widget _app({
  StarterChoicesLoader? loader,
  CoverWarmer? warmer,
  Future<String> Function(String id)? startStoryOverride,
  GuideManifest? manifest,
}) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => OnboardingScreen(
          // The starter list is fetched when onboarding opens, so a test that
          // names no loader must not reach the (static, once-created) HTTP client.
          starterChoicesLoader: loader ?? _oneCard,
          starterCoverWarmer:
              warmer ?? (urls, {timeout = coverWarmTimeout}) async {},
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

Future<void> _settle(WidgetTester tester, {int steps = 40}) async {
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

class _MockHttpClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> putUrl(Uri url) async => _MockHttpRequest();
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpRequest();
  @override
  Future<HttpClientRequest> postUrl(Uri url) async => _MockHttpRequest();
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _MockHttpRequest();
}

class _MockHttpRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();
  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  bool persistentConnection = true;
  @override
  int contentLength = 0;
  @override
  void add(List<int> data) {}
  @override
  Future<void> addStream(Stream<List<int>> stream) async =>
      stream.listen((_) {}).asFuture();
  @override
  Future<HttpClientResponse> close() async => _MockHttpResponse();
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  final Map<String, String> _map = {'content-type': 'application/json'};
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  String? value(String name) => _map[name.toLowerCase()];
  @override
  void forEach(void Function(String name, List<String> values) action) {
    _map.forEach((k, v) => action(k, [v]));
  }
}

class _MockHttpResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => 200;
  @override
  String get reasonPhrase => 'OK';
  @override
  int get contentLength => utf8.encode(_body).length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  static final String _body = jsonEncode({
    'id': 'u1',
    'email': 'a@b.c',
    'username': 'u',
    'tier': 'free',
    'preferences': {
      'player_name': 'Kael',
      'gender': 'male',
      'nsfw_enabled': true,
      'age_confirmed': true,
    },
  });

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream.value(utf8.encode(_body)).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:3000');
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
        'onboarding_interests_done': 'true',
        'onboarding_interests_step_passed': 'true',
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
        'onboarding_interests_done': 'true',
        'onboarding_interests_step_passed': 'true',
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
        'onboarding_interests_done': 'true',
        'onboarding_interests_step_passed': 'true',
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
      '1. The figure is built with crop: 1.0, and no widget sits between her and the panel that paints a gradient over her',
      (tester) async {
        _setPhoneSize(tester);
        await tester.pumpWidget(_app());
        await _settle(tester);

        // Figure is built with crop: 1.0
        final figure = tester.widget<GuideFigure>(find.byType(GuideFigure));
        expect(figure.crop, 1.0);

        // Find Stack containing the figure and the panel
        final stackFinder = find.ancestor(
          of: find.byType(GuideFigure),
          matching: find.byType(Stack),
        ).first;
        final stack = tester.widget<Stack>(stackFinder);
        final children = stack.children;

        final figureIndex = children.indexWhere(
          (w) =>
              w is Positioned &&
              w.child is SizedBox &&
              (w.child as SizedBox).child is GuideFigure,
        );
        expect(figureIndex, isNot(-1));

        final panelIndex = children.indexWhere(
          (w) => w.key == const ValueKey('onboarding.panel'),
        );
        expect(panelIndex, isNot(-1));
        expect(figureIndex, lessThan(panelIndex));

        // Check widgets between figure and panel: none paints a gradient over her
        for (var i = figureIndex + 1; i < panelIndex; i++) {
          final child = children[i];
          if (child is Positioned) {
            final inner = child.child;
            if (inner is DecoratedBox) {
              final decoration = inner.decoration;
              if (decoration is BoxDecoration) {
                expect(decoration.gradient, isNull);
              }
            }
          }
        }
      },
    );

    testWidgets(
      '2. The mature step shows no ForgeMark and no "Mature themes" text, and both choices still save',
      (tester) async {
        _setPhoneSize(tester);
        FlutterSecureStorage.setMockInitialValues({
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
        });

        final origOverrides = HttpOverrides.current;
        HttpOverrides.global = _MockHttpOverrides();
        addTearDown(() => HttpOverrides.global = origOverrides);

        // Test choice 1: "Keep it gentle"
        await tester.pumpWidget(_app());
        await _settle(tester);

        expect(find.byType(ForgeMark), findsNothing);
        expect(find.text('Mature themes'), findsNothing);
        expect(find.text('Keep it gentle'), findsOneWidget);
        expect(find.text('Allow mature themes'), findsOneWidget);
        expect(
          find.text('You can change this any time in your profile.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Keep it gentle'));
        await _settle(tester, steps: 10);

        // Moves to pick step (Noa starts on the finding line)
        expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);
        expect(await InterestsStore.isMatureStepDone(), isTrue);

        // Test choice 2: "Allow mature themes"
        FlutterSecureStorage.setMockInitialValues({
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
        });

        await tester.pumpWidget(_app(loader: _oneCard));
        await _settle(tester, steps: 10);

        await tester.tap(find.text('Allow mature themes'));
        await _settle(tester, steps: 10);

        // Age confirm dialog pops up
        expect(find.text("I'm 18 or older"), findsOneWidget);
        await tester.tap(find.text("I'm 18 or older"));
        await _settle(tester, steps: 10);

        // Both choices still save and move forward
        expect(find.bySemanticsLabel(guideLineFinding), findsOneWidget);
      },
    );

    testWidgets(
      '3. Name step with a 300 px keyboard inset: the panel bottom edge sits at the keyboard top (+-1 px); with inset back to 0 it sits at the screen bottom',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(_app());
        await _settle(tester);

        // Advance to Name step
        await tester.tap(find.text("Let's begin"));
        await _settle(tester);

        expect(find.byType(TextField), findsOneWidget);

        // Apply keyboard inset of 300 px
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await _settle(tester);

        final panelFinder = find.byKey(const ValueKey('onboarding.panel'));
        final bottomWithKeyboard = tester.getBottomLeft(panelFinder).dy;
        // Keyboard top is at 844 - 300 = 544
        expect(bottomWithKeyboard, closeTo(844 - 300, 1.0));

        // Reset inset back to 0
        tester.view.viewInsets = FakeViewPadding.zero;
        await _settle(tester);

        final bottomWithoutKeyboard = tester.getBottomLeft(panelFinder).dy;
        // Screen bottom is at 844
        expect(bottomWithoutKeyboard, closeTo(844, 1.0));
      },
    );

    testWidgets(
      '4. No overflow at 360x640 and 412x915 on every step, including the name step with a 300 px keyboard inset and the pick step with four cards',
      (tester) async {
        final sizes = [const Size(360, 640), const Size(412, 915)];

        final fakeCards = [
          _template(1, title: 'Card 1', genre: 'Epic'),
          _template(2, title: 'Card 2', genre: 'Romance'),
          _template(3, title: 'Card 3', genre: 'Modern'),
          _template(4, title: 'Card 4', genre: 'Horror'),
        ];

        for (final size in sizes) {
          _setPhoneSize(tester, size: size);

          // Step 1: Hello
          FlutterSecureStorage.setMockInitialValues({});
          await tester.pumpWidget(_app());
          await _settle(tester);
          expect(find.text("Let's begin"), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Step 2: Name (without and with keyboard)
          await tester.tap(find.text("Let's begin"));
          await _settle(tester);
          expect(find.byType(TextField), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Name with 300 px keyboard inset
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          await _settle(tester);
          expect(tester.takeException(), isNull);
          tester.view.viewInsets = FakeViewPadding.zero;
          await _settle(tester);

          // Step 2b: Interests (name saved, nothing else)
          FlutterSecureStorage.setMockInitialValues({
            'user_data': jsonEncode({
              'id': 'u1',
              'email': 'a@b.c',
              'username': 'u',
              'tier': 'free',
              'preferences': {'player_name': 'Kael'},
            }),
          });
          await tester.pumpWidget(_app());
          await _settle(tester);
          expect(find.text('Surprise me'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Step 3: Gender
          FlutterSecureStorage.setMockInitialValues({
            'onboarding_interests_done': 'true',
            'onboarding_interests_step_passed': 'true',
            'user_data': jsonEncode({
              'id': 'u1',
              'email': 'a@b.c',
              'username': 'u',
              'tier': 'free',
              'preferences': {'player_name': 'Kael'},
            }),
          });
          await tester.pumpWidget(_app());
          await _settle(tester);
          expect(find.text('Male'), findsOneWidget);
          expect(find.text('Female'), findsOneWidget);
          expect(find.text('Non-binary'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Step 4: Mature
          FlutterSecureStorage.setMockInitialValues({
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
          });
          await tester.pumpWidget(_app());
          await _settle(tester);
          expect(find.text('Keep it gentle'), findsOneWidget);
          expect(find.text('Allow mature themes'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Step 5: Pick (with four cards)
          FlutterSecureStorage.setMockInitialValues({
            'onboarding_gender_done': 'true',
            'onboarding_interests_done': 'true',
            'onboarding_interests_step_passed': 'true',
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
              loader: ({count = 4, exclude = const []}) async => fakeCards,
            ),
          );
          await _settle(tester);
          expect(find.text('Card 1'), findsOneWidget);
          expect(find.text('Card 2'), findsOneWidget);
          expect(find.text('Card 3'), findsOneWidget);
          expect(find.text('Card 4'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
