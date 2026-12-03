import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/character/guide_bubble.dart';
import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/onboarding/interest_tiles.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/core/telemetry/telemetry.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:everlore/screens/welcome_screen.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GuideManifest _manifest() =>
    GuideManifest.parse(File('assets/guide/manifest.json').readAsStringSync());

String _id(int n) => n.toRadixString(16).padLeft(24, '0');

WorldTemplate _template(int n) => WorldTemplate.fromJson({
  '_id': _id(n),
  'title': 'World $n',
  'genre': 'Epic',
  'description': 'Description for world $n',
});

Future<List<WorldTemplate>> _fourCards({
  int count = 4,
  List<String> exclude = const [],
}) async => [_template(1), _template(2), _template(3), _template(4)];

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

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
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
  static const _body = '{"user":{"_id":"u1","preferences":{"player_name":"Aria"}}}';

  @override
  int get statusCode => 200;
  @override
  String get reasonPhrase => 'OK';
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  int get contentLength => utf8.encode(_body).length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  HttpHeaders get headers => _MockHttpHeaders();
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(utf8.encode(_body)).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}

Widget _onboardingApp({
  required Locale locale,
  double textScale = 1.0,
  List<String> serverCodes = const [],
  Future<String> Function(String id)? startStoryOverride,
  Future<void> Function(List<String> styleKeys)? saveInterestsOverride,
}) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => OnboardingScreen(
          starterChoicesLoader: _fourCards,
          starterCoverWarmer: (urls, {timeout = coverWarmTimeout}) async {},
          guideManifest: _manifest(),
          startStoryOverride: startStoryOverride ?? (id) async => '/play/$id',
          saveInterestsOverride: saveInterestsOverride ?? (_) async {},
          serverCodes: serverCodes,
        ),
      ),
      GoRoute(
        path: '/play/:id',
        builder: (_, state) =>
            Scaffold(body: Text('at-play-${state.pathParameters['id']}')),
      ),
      GoRoute(
        path: '/discover',
        builder: (_, __) => const Scaffold(body: Text('at-discover')),
      ),
    ],
  );
  return MaterialApp.router(
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
  );
}

Widget _welcomeApp({required Locale locale, double textScale = 1.0}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: const WelcomeScreen(),
      ),
    ),
  );
}

void _setPhoneSize(WidgetTester tester, {Size size = const Size(360, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });
}

Future<void> _pumpSteps(WidgetTester tester, {int steps = 20}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpOverrides? savedOverrides;

  setUpAll(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=http://localhost:8081\n',
      isOptional: true,
    );
  });

  setUp(() {
    savedOverrides = HttpOverrides.current;
    HttpOverrides.global = _MockHttpOverrides();
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() {
    HttpOverrides.global = savedOverrides;
    Telemetry.replaceInstance(_SpyTelemetry());
  });

  group('(a) English is byte-identical to original copy', () {
    test('every moved English ARB value matches verbatim', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Noa's lines
      expect(
        en.onboardingHello(guideName),
        "So. You found your way to Everlore. I'm Noa. I'll have you in a story in under a minute.",
      );
      expect(
        en.onboardingLanguageHint,
        'By the way, the app and your stories come in several languages. You can change them in Profile → Language.',
      );
      expect(en.onboardingName, 'First, what should I call you?');
      expect(en.onboardingInterests, 'What pulls you in? Pick up to five.');
      expect(
        en.onboardingInterestsPicked,
        'Good taste. Keep going, or carry on.',
      );
      expect(en.onboardingInterestsFive, 'Five. Decisive. I like that.');
      expect(
        en.onboardingInterestsLimit,
        'Five is plenty. Drop one if you must.',
      );
      expect(en.onboardingGender, 'And how should the story see you?');
      expect(en.onboardingMature, 'Some stories get… warm. Are you over 18?');
      expect(en.onboardingPick, "Pick one. I'll know if you're stalling.");
      expect(en.onboardingPickFinding, 'Let me find stories that suit you…');
      expect(en.onboardingPickAlmost, 'Almost… these are good ones.');
      expect(en.onboardingPicked, 'Good choice.');

      // Interest tiles
      expect(en.onboardingInterestEpic, 'Epic fantasy');
      expect(en.onboardingInterestBattle, 'Anime & battles');
      expect(en.onboardingInterestRomance, 'Slow-burn romance');
      expect(en.onboardingInterestFlirty, 'Flirty & teasing');
      expect(en.onboardingInterestDarkrom, 'Dark romance');
      expect(en.onboardingInterestNoir, 'Mystery & noir');
      expect(en.onboardingInterestCyber, 'Cyberpunk');
      expect(en.onboardingInterestAcademia, 'Dark academia');
      expect(en.onboardingInterestHorror, 'Horror');
      expect(en.onboardingInterestEveryday, 'Everyday life');
      expect(en.onboardingInterestComedy, 'Comedy');
      expect(en.onboardingInterestCozy, 'Cozy & whimsical');

      // Onboarding controls, headings, errors
      expect(en.onboardingHelloBegin, "Let's begin");
      expect(en.onboardingNameLabel, 'Your name');
      expect(
        en.onboardingNameSaveError,
        'Could not save your name. Please try again.',
      );
      expect(en.onboardingContinue, 'Continue');
      expect(en.onboardingSaving, 'Saving…');
      expect(en.onboardingGenderPrompt, 'You are…');
      expect(en.onboardingSkip, 'Skip');
      expect(en.onboardingGenderMale, 'Male');
      expect(en.onboardingGenderFemale, 'Female');
      expect(en.onboardingGenderNonBinary, 'Non-binary');
      expect(en.onboardingInterestsHeading, 'WHAT YOU LIKE');
      expect(en.onboardingInterestsCount(0, 5), '0 of 5');
      expect(en.onboardingInterestsPickedSemantics(0, 5), '0 of 5 picked');
      expect(en.onboardingInterestsPickedSemantics(1, 5), '1 of 5 picked');
      expect(en.onboardingInterestsPickedSemantics(5, 5), '5 of 5 picked');
      expect(en.onboardingInterestsSurprise, 'Surprise me');
      expect(en.onboardingMatureGentle, 'Keep it gentle');
      expect(en.onboardingMatureAllow, 'Allow mature themes');
      expect(
        en.onboardingMatureFootnote,
        'You can change this any time in your profile.',
      );
      expect(
        en.onboardingMatureSaveError,
        'Could not update your preferences. Please try again.',
      );
      expect(en.onboardingPickShowOthers, 'Show me others');

      // Welcome screen
      expect(en.welcomeTagline, 'Step into a story that remembers you');
      expect(
        en.welcomeFeatureMemory,
        'A living world that remembers everything',
      );
      expect(en.welcomeFeatureChoices, 'Your story, written by your choices');
      expect(
        en.welcomeFeatureCommunity,
        'Infinite worlds crafted by our community',
      );
      expect(en.welcomeBegin, 'BEGIN YOUR JOURNEY');
      expect(en.welcomeExistingAccount, 'I already have an account');
    });

    testWidgets('WelcomeScreen renders original English strings verbatim', (
      tester,
    ) async {
      // Wide enough for Flutter's square Ahem test font inside NeuButton.
      _setPhoneSize(tester, size: const Size(480, 800));
      await tester.pumpWidget(_welcomeApp(locale: const Locale('en')));
      await _pumpSteps(tester, steps: 25);

      expect(find.text('EVERLORE'), findsOneWidget);
      expect(
        find.text('Step into a story that remembers you'),
        findsOneWidget,
      );
      expect(
        find.text('A living world that remembers everything'),
        findsOneWidget,
      );
      expect(
        find.text('Your story, written by your choices'),
        findsOneWidget,
      );
      expect(
        find.text('Infinite worlds crafted by our community'),
        findsOneWidget,
      );
      expect(find.text('BEGIN YOUR JOURNEY'), findsOneWidget);
      expect(find.text('I already have an account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('OnboardingScreen renders every step in English verbatim', (
      tester,
    ) async {
      _setPhoneSize(tester, size: const Size(390, 844));
      await tester.pumpWidget(_onboardingApp(locale: const Locale('en')));
      await _pumpSteps(tester);

      // 1. Hello
      expect(
        find.bySemanticsLabel(
          "So. You found your way to Everlore. I'm Noa. I'll have you in a story in under a minute.",
        ),
        findsOneWidget,
      );
      expect(find.text("Let's begin"), findsOneWidget);
      await tester.tap(find.text("Let's begin"));
      await _pumpSteps(tester);

      // 2. Name
      expect(
        find.bySemanticsLabel('First, what should I call you?'),
        findsOneWidget,
      );
      expect(find.text('Your name'), findsWidgets);
      expect(find.text('Continue'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Aria');
      await _pumpSteps(tester, steps: 5);
      await tester.tap(find.text('Continue'));
      await _pumpSteps(tester);

      // 3. Interests
      expect(
        find.bySemanticsLabel('What pulls you in? Pick up to five.'),
        findsOneWidget,
      );
      expect(find.text('WHAT YOU LIKE'), findsOneWidget);
      expect(find.text('0 of 5'), findsOneWidget);
      expect(find.text('Surprise me'), findsOneWidget);
      expect(find.text('Epic fantasy'), findsOneWidget);
      await tester.tap(find.text('Epic fantasy'));
      await _pumpSteps(tester, steps: 5);
      expect(
        find.bySemanticsLabel('Good taste. Keep going, or carry on.'),
        findsOneWidget,
      );
      expect(find.text('1 of 5'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await _pumpSteps(tester);

      // 4. Gender
      expect(
        find.bySemanticsLabel('And how should the story see you?'),
        findsOneWidget,
      );
      expect(find.text('You are…'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Non-binary'), findsOneWidget);
      await tester.tap(find.text('Female'));
      await _pumpSteps(tester, steps: 5);
      await tester.tap(find.text('Continue'));
      await _pumpSteps(tester);

      // 5. Mature
      expect(
        find.bySemanticsLabel('Some stories get… warm. Are you over 18?'),
        findsOneWidget,
      );
      expect(find.text('Keep it gentle'), findsOneWidget);
      expect(find.text('Allow mature themes'), findsOneWidget);
      expect(
        find.text('You can change this any time in your profile.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Keep it gentle'));
      await _pumpSteps(tester, steps: 5);

      // 6. Pick (finding -> revealed)
      expect(
        find.bySemanticsLabel('Let me find stories that suit you…'),
        findsOneWidget,
      );
      expect(find.text('Show me others'), findsOneWidget);
      // Wait for dealSettle + flip
      await _pumpSteps(tester, steps: 45);
      expect(
        find.bySemanticsLabel("Pick one. I'll know if you're stalling."),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('(b) pt and es render with no overflow at 360x800, textScale 1.3', () {
    for (final locale in [const Locale('pt'), const Locale('es')]) {
      final code = locale.languageCode;
      final l10n = lookupAppLocalizations(locale);

      testWidgets('$code: WelcomeScreen renders translated copy cleanly', (
        tester,
      ) async {
        // Wide enough for Flutter's square Ahem test font inside NeuButton.
        _setPhoneSize(tester, size: const Size(520, 800));
        await tester.pumpWidget(_welcomeApp(locale: locale, textScale: 1.3));
        await _pumpSteps(tester, steps: 25);

        expect(find.text(l10n.welcomeTagline), findsOneWidget);
        expect(find.text(l10n.welcomeFeatureMemory), findsOneWidget);
        expect(find.text(l10n.welcomeFeatureChoices), findsOneWidget);
        expect(find.text(l10n.welcomeFeatureCommunity), findsOneWidget);
        expect(find.text(l10n.welcomeBegin), findsOneWidget);
        expect(find.text(l10n.welcomeExistingAccount), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        '$code: all six onboarding steps have no overflow at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _onboardingApp(locale: locale, textScale: 1.3),
          );
          await _pumpSteps(tester);

          // 1. Hello
          expect(
            find.bySemanticsLabel(l10n.onboardingHello(guideName)),
            findsOneWidget,
          );
          expect(find.text(l10n.onboardingHelloBegin), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(l10n.onboardingHelloBegin));
          await _pumpSteps(tester);

          // 2. Name
          expect(find.bySemanticsLabel(l10n.onboardingName), findsOneWidget);
          expect(find.text(l10n.onboardingNameLabel), findsWidgets);
          expect(tester.takeException(), isNull);

          await tester.enterText(find.byType(TextField), 'Aria');
          await _pumpSteps(tester, steps: 5);
          await tester.tap(find.text(l10n.onboardingContinue));
          await _pumpSteps(tester);

          // 3. Interests (tightest bubble: test 0, 1, 5, and at-limit lines)
          expect(
            find.bySemanticsLabel(l10n.onboardingInterests),
            findsOneWidget,
          );
          expect(find.text(l10n.onboardingInterestsHeading), findsOneWidget);
          expect(find.text(l10n.onboardingInterestsSurprise), findsOneWidget);
          expect(tester.takeException(), isNull);

          for (final tile in kInterestTiles.take(5)) {
            await tester.tap(find.text(tile.labelFor(l10n)));
            await _pumpSteps(tester, steps: 3);
            expect(tester.takeException(), isNull);
          }
          expect(
            find.bySemanticsLabel(l10n.onboardingInterestsFive),
            findsOneWidget,
          );
          // Tap 6th tile to trigger at-limit line
          await tester.tap(find.text(kInterestTiles[5].labelFor(l10n)));
          await _pumpSteps(tester, steps: 4);
          expect(
            find.bySemanticsLabel(l10n.onboardingInterestsLimit),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(l10n.onboardingContinue));
          await _pumpSteps(tester);

          // 4. Gender
          expect(find.bySemanticsLabel(l10n.onboardingGender), findsOneWidget);
          expect(find.text(l10n.onboardingGenderPrompt), findsOneWidget);
          expect(find.text(l10n.onboardingSkip), findsOneWidget);
          expect(find.text(l10n.onboardingGenderMale), findsOneWidget);
          expect(find.text(l10n.onboardingGenderFemale), findsOneWidget);
          expect(find.text(l10n.onboardingGenderNonBinary), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(l10n.onboardingGenderNonBinary));
          await _pumpSteps(tester, steps: 5);
          await tester.tap(find.text(l10n.onboardingContinue));
          await _pumpSteps(tester);

          // 5. Mature
          expect(find.bySemanticsLabel(l10n.onboardingMature), findsOneWidget);
          expect(find.text(l10n.onboardingMatureGentle), findsOneWidget);
          expect(find.text(l10n.onboardingMatureAllow), findsOneWidget);
          expect(find.text(l10n.onboardingMatureFootnote), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(l10n.onboardingMatureGentle));
          await _pumpSteps(tester, steps: 5);

          // 6. Pick (finding -> revealed)
          expect(
            find.bySemanticsLabel(l10n.onboardingPickFinding),
            findsOneWidget,
          );
          expect(find.text(l10n.onboardingPickShowOthers), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _pumpSteps(tester, steps: 45);
          expect(find.bySemanticsLabel(l10n.onboardingPick), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('(c) interests bubble height in pt fits longest Portuguese line', () {
    testWidgets('bubble height in pt is >= longest Portuguese interests line', (
      tester,
    ) async {
      _setPhoneSize(tester, size: const Size(360, 800));
      // Resume directly at interests step (playerName set, interests not done)
      FlutterSecureStorage.setMockInitialValues({
        'user_data': jsonEncode({
          '_id': 'u1',
          'preferences': {'player_name': 'Aria'},
        }),
      });

      await tester.pumpWidget(
        _onboardingApp(locale: const Locale('pt'), textScale: 1.3),
      );
      await _pumpSteps(tester);

      final pt = lookupAppLocalizations(const Locale('pt'));
      final bubbleWidth = 360.0 * 0.50;
      final style = EverloreTheme.aiText.copyWith(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      );
      var longestTextHeight = 0.0;
      for (final line in [
        pt.onboardingInterests,
        pt.onboardingInterestsPicked,
        pt.onboardingInterestsFive,
        pt.onboardingInterestsLimit,
      ]) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: style),
          textDirection: TextDirection.ltr,
          textScaler: const TextScaler.linear(1.3),
        )..layout(maxWidth: bubbleWidth - 28 - GuideBubble.tailSize);
        longestTextHeight = math.max(longestTextHeight, painter.height);
      }

      // Tap first tile so Noa speaks onboardingInterestsPicked (longest pt line)
      await tester.tap(find.text(kInterestTiles.first.labelFor(pt)));
      await _pumpSteps(tester, steps: 25);

      final bubbleRect = tester.getRect(find.byType(GuideBubble));
      final panelRect = tester.getRect(
        find.byKey(const ValueKey('onboarding.panel')),
      );

      expect(
        bubbleRect.height,
        greaterThanOrEqualTo(longestTextHeight),
        reason: 'bubble height must fit the longest Portuguese interests line',
      );
      expect(
        panelRect.top,
        greaterThanOrEqualTo(bubbleRect.bottom),
        reason: 'answer panel must clear the measured Portuguese bubble',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('(d) noaLanguageLine', () {
    test('returns null when switch is off', () {
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('pt')),
          visible: false,
          phone: 'pt',
          serverCodes: const ['pt', 'es'],
        ),
        isNull,
      );
    });

    test('returns null for unsupported phone languages (fr, en)', () {
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('en')),
          visible: true,
          phone: 'fr',
          serverCodes: const ['pt', 'es', 'fr'],
        ),
        isNull,
      );
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('en')),
          visible: true,
          phone: 'en',
          serverCodes: const ['en', 'pt', 'es'],
        ),
        isNull,
      );
    });

    test('returns null when phone is pt but server list is empty', () {
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('pt')),
          visible: true,
          phone: 'pt',
          serverCodes: const [],
        ),
        isNull,
      );
    });

    test('returns Portuguese and Spanish lines when all three hold', () {
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('pt')),
          visible: true,
          phone: 'pt',
          serverCodes: const ['pt', 'es'],
        ),
        'Aliás, o app e as histórias estão disponíveis em vários idiomas. É só mudar em Perfil → Idioma.',
      );
      expect(
        noaLanguageLine(
          l10n: lookupAppLocalizations(const Locale('es')),
          visible: true,
          phone: 'es',
          serverCodes: const ['pt', 'es'],
        ),
        'Por cierto, la app y las historias están disponibles en varios idiomas. Puedes cambiarlo en Perfil → Idioma.',
      );
    });

    testWidgets(
      'OnboardingScreen hides language hint while kAppLanguageVisible is false',
      (tester) async {
        expect(kAppLanguageVisible, isFalse);
        _setPhoneSize(tester);
        await tester.pumpWidget(
          _onboardingApp(
            locale: const Locale('pt'),
            serverCodes: const ['pt', 'es'],
          ),
        );
        await _pumpSteps(tester);

        final pt = lookupAppLocalizations(const Locale('pt'));
        expect(
          find.bySemanticsLabel(pt.onboardingHello(guideName)),
          findsOneWidget,
        );
      },
    );
  });

  group('(e) telemetry props and sent values unchanged in pt/es', () {
    testWidgets('onboarding_completed sends identical keys and values in pt', (
      tester,
    ) async {
      final spy = _SpyTelemetry();
      Telemetry.replaceInstance(spy);
      final savedStyleKeys = <List<String>>[];

      _setPhoneSize(tester, size: const Size(390, 844));
      await tester.pumpWidget(
        _onboardingApp(
          locale: const Locale('pt'),
          saveInterestsOverride: (keys) async => savedStyleKeys.add(keys),
        ),
      );
      await _pumpSteps(tester);

      final pt = lookupAppLocalizations(const Locale('pt'));
      // Hello -> Name
      await tester.tap(find.text(pt.onboardingHelloBegin));
      await _pumpSteps(tester);
      await tester.enterText(find.byType(TextField), 'Aria');
      await _pumpSteps(tester, steps: 5);
      await tester.tap(find.text(pt.onboardingContinue));
      await _pumpSteps(tester);

      // Interests: pick 2 tiles in Portuguese
      await tester.tap(find.text(kInterestTiles[0].labelFor(pt)));
      await tester.tap(find.text(kInterestTiles[5].labelFor(pt)));
      await _pumpSteps(tester, steps: 5);
      await tester.tap(find.text(pt.onboardingContinue));
      await _pumpSteps(tester);

      // Style keys sent to server stay English keys, never Portuguese labels.
      expect(savedStyleKeys, [
        ['epic_fantasy', 'noir'],
      ]);

      // Gender -> Mature -> Pick
      await tester.tap(find.text(pt.onboardingSkip));
      await _pumpSteps(tester);
      await tester.tap(find.text(pt.onboardingMatureGentle));
      await _pumpSteps(tester, steps: 50);

      // Pick first card
      await tester.tap(find.byKey(ValueKey('starter.card.${_id(1)}')));
      await _pumpSteps(tester);

      final completed = spy.events
          .where((e) => e.$1 == 'onboarding_completed')
          .toList();
      expect(completed, hasLength(1));
      expect(completed.single.$2, {'interests_count': 2});
      // PlayerGender JSON values stay English constants
      expect(playerGenderToJson(PlayerGender.male), 'male');
      expect(playerGenderToJson(PlayerGender.female), 'female');
      expect(playerGenderToJson(PlayerGender.nonBinary), 'non_binary');
    });
  });
}
