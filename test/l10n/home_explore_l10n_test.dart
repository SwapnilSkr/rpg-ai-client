import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/l10n/relative_time.dart';
import 'package:everlore/features/home/domain/realm_group.dart';
import 'package:everlore/features/home/presentation/home_screen.dart';
import 'package:everlore/features/home/state/home_cubit.dart';
import 'package:everlore/features/templates/data/template_repository.dart';
import 'package:everlore/features/templates/presentation/explore_filter_sheet.dart';
import 'package:everlore/features/templates/presentation/template_detail_screen.dart';
import 'package:everlore/screens/discover_screen.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_instance.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubHomeCubit extends HomeCubit {
  _StubHomeCubit(HomeState initial) {
    emit(initial);
  }

  @override
  Future<void> loadInstances({
    bool silent = false,
    bool forceRefresh = false,
    String? search,
  }) async {}

  @override
  Future<void> loadMore() async {}
}

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpRequest(url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) async => _MockHttpRequest(url);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _MockHttpRequest(url);
}

class _MockHttpRequest extends Fake implements HttpClientRequest {
  final Uri url;
  _MockHttpRequest(this.url);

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
  Future<HttpClientResponse> close() async => _MockHttpResponse(url);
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
  final String _body;

  _MockHttpResponse(Uri url) : _body = _bodyFor(url);

  static String _bodyFor(Uri url) {
    final path = url.path;
    if (path.endsWith('/genres')) {
      return jsonEncode({
        'genres': [
          {
            'key': 'fantasy',
            'label': 'Fantasy',
            'count': 2,
            'styles': {
              'epic_fantasy': {'worlds': 2, 'characters': 0},
              'noir': {'worlds': 1, 'characters': 1},
            },
          },
        ],
      });
    }
    if (path.contains('/templates/w1')) {
      return jsonEncode({
        '_id': 'w1',
        'title': 'Ashen Citadel',
        'slug': 'ashen-citadel',
        'description': 'A city built upon sleeping embers.',
        'opening_line': 'Ash drifts across the bridge as the gates part.',
        'global_lore': 'Three houses guard the furnace beneath the citadel.',
        'creator_id': 'c1',
        'kind': 'world',
        'is_sentient': false,
        'narrative_style': 'epic_fantasy',
        'scene_tags': ['court_intrigue', 'duel'],
        'base_stats_template': {
          'resolve': {
            'default': 60,
            'min': 0,
            'max': 100,
            'description': 'Your steadiness under pressure.',
          },
        },
        'created_at': '2026-01-01T00:00:00.000Z',
      });
    }
    if (path.contains('/group-chats')) {
      return jsonEncode({'chats': []});
    }
    return jsonEncode({'templates': [], 'total': 0});
  }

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

Widget _wrapApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: EverloreTheme.dark,
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: home,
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

RealmGroup _sampleRealmGroup() {
  final instance = WorldInstance.fromJson({
    '_id': 'inst1',
    'template_id': 'w1',
    'template': {
      '_id': 'w1',
      'title': 'Ashen Citadel',
      'description': 'A city built upon sleeping embers.',
      'is_sentient': false,
    },
    'current_scene': {'tag': ''},
    'meta': {
      'total_events': 4,
      'total_memories': 2,
      'last_active_at': DateTime.now()
          .subtract(const Duration(hours: 2))
          .toIso8601String(),
    },
  });
  return RealmGroup(
    templateId: 'w1',
    template: instance.template,
    stories: [instance],
    totalStoryCount: 2,
  );
}

WorldTemplate _sampleTemplate(String id, {String title = 'Ashen Citadel'}) =>
    WorldTemplate(
      id: id,
      title: title,
      slug: 'ashen-$id',
      description: 'A city built upon sleeping embers.',
      creatorId: 'c1',
      kind: 'world',
      genre: 'fantasy',
      narrativeStyle: 'epic_fantasy',
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpOverrides? savedOverrides;

  setUpAll(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=http://localhost:8081\n',
      isOptional: true,
    );
  });

  setUp(() async {
    savedOverrides = HttpOverrides.current;
    HttpOverrides.global = _MockHttpOverrides();
    FlutterSecureStorage.setMockInitialValues({});
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
    TemplateRepository.invalidate();
    TemplateRepository.listPublishedOverride = ({
      int page = 1,
      int limit = 20,
      String? search,
      String? genre,
      String? kind,
      Iterable<String>? styles,
      String? sort,
      bool forceRefresh = false,
    }) async {
      return {
        'templates': [
          _sampleTemplate('w1', title: 'Ashen Citadel'),
          _sampleTemplate('w2', title: 'Glass Harbor'),
        ],
        'total': 2,
      };
    };
  });

  tearDown(() {
    TemplateRepository.listPublishedOverride = null;
    TemplateRepository.invalidate();
    HttpOverrides.global = savedOverrides;
  });

  group('(a) English is byte-identical to original copy', () {
    test('every moved English ARB value matches verbatim', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Relative time
      expect(en.relativeTimeWeeksAgo(2), '2w ago');
      expect(en.relativeTimeDaysAgo(3), '3d ago');
      expect(en.relativeTimeHoursAgo(5), '5h ago');
      expect(en.relativeTimeMinutesAgo(7), '7m ago');
      expect(en.relativeTimeJustNow, 'just now');
      expect(en.relativeTimeNow, 'now');

      // Home
      expect(en.homeTitle, 'Your Realms');
      expect(en.homeNoMatchingRealms, 'No matching realms');
      expect(en.homeNoRealmsYet, 'No realms yet');
      expect(en.homeRealmCount(1), '1 realm');
      expect(en.homeRealmCount(3), '3 realms');
      expect(en.homeCloseSearchTooltip, 'Close search');
      expect(en.homeSearchRealmsTooltip, 'Search realms');
      expect(en.homeSearchHint, 'Search your realms');
      expect(en.homeUnauthTitle, 'Your realms await');
      expect(
        en.homeUnauthMessage,
        'Sign in to access your adventures and continue your story.',
      );
      expect(en.homeSignIn, 'Sign In');
      expect(en.homeBrowseWorldsFirst, 'Browse Worlds First');
      expect(en.homeEmptySearchEyebrow, 'NO MATCHES');
      expect(en.homeEmptyEyebrow, 'YOUR REALMS');
      expect(en.homeEmptySearchTitle, 'No realms found');
      expect(en.homeEmptyTitle, 'Your first realm awaits');
      expect(
        en.homeEmptySearchMessage,
        'Try another title or clear the search to see all your realms.',
      );
      expect(
        en.homeEmptyMessage,
        'Choose a world, step through its threshold, and let your story take its first breath.',
      );
      expect(en.homeClearSearch, 'Clear search');
      expect(en.homeExploreWorlds, 'Explore worlds');
      expect(en.homeErrorTitle, 'Could not summon realms');
      expect(en.homeTryAgain, 'Try Again');
      expect(en.homeUntitledStory, 'Untitled Story');
      expect(en.homeContinueYourStory, 'Continue your story');
      expect(en.homeContinue, 'Continue');
      expect(en.homeSignUpToUseApp, 'Sign up to use the app');

      // Realm cards, playthroughs, entry flow
      expect(en.realmUntitled, 'Untitled Realm');
      expect(en.realmKindSentient, 'Sentient World');
      expect(en.realmKindGameMaster, 'Game Master World');
      expect(en.realmEventCount(1), '1 event');
      expect(en.realmEventCount(4), '4 events');
      expect(en.realmEchoCount(1), '1 echo');
      expect(en.realmEchoCount(2), '2 echoes');
      expect(en.realmStoryCount(1), '1 story');
      expect(en.realmStoryCount(3), '3 stories');
      expect(en.realmContinueTheStory, 'Continue the story');
      expect(en.realmEventsTooltip, 'Events');
      expect(en.realmEchoesTooltip, 'Echoes');
      expect(en.realmSealOptionTitle, 'Seal Realm (Archive)');
      expect(
        en.realmSealOptionSubtitle,
        'Preserve your story but hide it from active realms',
      );
      expect(en.realmDestroyOptionTitle, 'Destroy Realm (Delete)');
      expect(
        en.realmDestroyOptionSubtitle,
        'Permanently erase this realm and all its echoes',
      );
      expect(en.realmDestroyDialogTitle, 'Destroy This Realm?');
      expect(
        en.realmDestroyDialogBody,
        'This will permanently delete your realm and all its history, memories, and echoes. This action cannot be undone.',
      );
      expect(en.realmDestroyDialogKeep, 'Keep Realm');
      expect(en.realmDestroyDialogConfirm, 'Destroy Forever');
      expect(
        en.realmPlaythroughsLoadError,
        'Could not load these playthroughs.',
      );
      expect(en.realmPlaythroughsDefaultTitle, 'Your stories');
      expect(en.realmBeginNewStory, 'Begin a new story');
      expect(en.realmPlaythroughsErrorTitle, 'Could not reach your stories');
      expect(en.realmPlaythroughsEmptyEyebrow, 'UNWRITTEN CHAPTER');
      expect(en.realmPlaythroughsEmptyTitle, 'No stories in this realm yet');
      expect(
        en.realmPlaythroughsEmptyMessage,
        'Begin a fresh playthrough and this realm will keep every chapter here.',
      );
      expect(en.realmBeginAStory, 'Begin a story');
      expect(en.realmPickUpWhereLeftOff, 'Pick up where you left off');
      expect(en.realmStoriesInProgress(1), '1 story in progress');
      expect(en.realmStoriesInProgress(2), '2 stories in progress');
      expect(en.realmArchiveError, 'Could not archive that playthrough.');
      expect(en.realmDeleteError, 'Could not delete that playthrough.');
      expect(en.realmStoryNumber(1), 'Story 1');
      expect(en.realmTurnCount(1), '1 turn');
      expect(en.realmTurnCount(5), '5 turns');
      expect(en.realmSealStoryTitle, 'Seal this story');
      expect(en.realmSealStorySubtitle, 'Hide it from your active realms');
      expect(en.realmDestroyStoryTitle, 'Destroy this story');
      expect(
        en.realmDestroyStorySubtitle,
        'Erase it and all its echoes forever',
      );
      expect(en.realmDestroyStoryDialogTitle, 'Destroy this story?');
      expect(
        en.realmDestroyStoryDialogBody,
        'This will permanently erase this story and everything that happened in it.',
      );
      expect(en.realmKeepIt, 'Keep it');
      expect(en.realmDestroyForever, 'Destroy forever');
      expect(en.realmEnterError, 'Could not enter that realm.');
      expect(en.realmPersonaSheetTitle, 'Who enters this story?');
      expect(
        en.realmPersonaSheetSubtitle,
        'A persona is who you are when you cross over — a name, a history, a way of being.',
      );
      expect(en.realmPersonaSheetHeading, 'YOUR PERSONAS');
      expect(en.realmContinueWithoutPersona, 'Continue without one');
      expect(en.realmCreatePersona, 'Create one');
      expect(en.realmContinueSheetTitle, "You've wandered here before");
      expect(
        en.realmContinueSheetMultiple('Ashen Citadel'),
        'Your stories in Ashen Citadel are waiting. Pick one up or begin anew.',
      );
      expect(
        en.realmContinueSheetSingle('Ashen Citadel'),
        'Your story in Ashen Citadel awaits. Continue where you left off, or begin a fresh journey.',
      );
      expect(en.realmBeginAnew, 'Begin anew');
      expect(en.realmLastVisited('2d ago'), 'Last visited 2d ago');
      expect(en.realmReadyToContinue, 'Ready to continue');

      // Explore, filter sheet, browse
      expect(en.exploreTitle, 'Explore');
      expect(en.exploreSubtitle, 'Find worlds and characters');
      expect(en.exploreSearchTooltip, 'Search Explore');
      expect(en.exploreSearchHint, 'Search worlds and characters');
      expect(en.exploreLoadError, 'Could not load worlds.');
      expect(en.exploreClear, 'Clear');
      expect(en.exploreTabForYou, 'For You');
      expect(en.exploreTabGroupChats, 'Group chats');
      expect(en.exploreFilterTooltip, 'Filter Explore');
      expect(en.exploreGroupEmptyEyebrow, 'GATHERING');
      expect(en.exploreNoMatchesTitle, 'No matches found');
      expect(en.exploreNoGroupsTitle, 'No group chats in view');
      expect(
        en.exploreNoGroupsSearchMessage,
        'Try adjusting your search terms to uncover more group chats.',
      );
      expect(
        en.exploreNoGroupsMessage,
        'New group chats are always being forged. Check back soon.',
      );
      expect(en.exploreErrorTitle, 'Could not reach the realm');
      expect(en.exploreEmptyEyebrow, 'ARCHIVE');
      expect(en.exploreNoWorldsTitle, 'No worlds in view');
      expect(
        en.exploreNoWorldsSearchMessage,
        'Try adjusting your filters or search terms to uncover more realms.',
      );
      expect(
        en.exploreNoWorldsMessage,
        'Try another shelf or return soon—new realms are always being forged.',
      );
      expect(en.exploreClearFilters, 'Clear filters');
      expect(en.exploreShowEverything, 'Show everything');
      expect(en.exploreKindCharacter, 'Character');
      expect(en.exploreKindSentient, 'Led by a soul');
      expect(en.exploreKindWorld, 'World');
      expect(en.exploreFiltersTitle, 'Filters');
      expect(en.exploreFilterCloseTooltip, 'Close');
      expect(en.exploreFilterShowHeading, 'SHOW');
      expect(en.exploreFilterAll, 'All');
      expect(en.exploreFilterWorlds, 'Worlds');
      expect(en.exploreFilterCharacters, 'Characters');
      expect(en.exploreFilterInterestsHeading, 'INTERESTS');
      expect(en.exploreFilterInterestsCount(1), '1 interest');
      expect(en.exploreFilterInterestsCount(2), '2 interests');
      expect(en.exploreFilterSortHeading, 'SORT');
      expect(en.exploreFilterNewest, 'Newest');
      expect(en.exploreFilterApply, 'Apply');
      expect(en.exploreBrowseTitle, 'Explore Worlds');
      expect(en.exploreBrowseSubtitle, 'Choose your next adventure');
      expect(en.exploreBrowseSearchHint, 'Search for a world...');
      expect(en.exploreBrowseErrorTitle, 'Could not reach Everlore');
      expect(en.exploreBrowseEmptyCharEyebrow, 'CHARACTER FORGE');
      expect(en.exploreBrowseEmptyEyebrow, 'EXPLORE');
      expect(en.exploreBrowseEmptyCharTitle, 'No characters here yet');
      expect(en.exploreBrowseEmptySearchTitle, 'Nothing answered that search');
      expect(
        en.exploreBrowseEmptyCharMessage,
        'Create a character to give this shelf its first voice.',
      );
      expect(
        en.exploreBrowseEmptySearchMessage,
        'Try a different phrase, or clear the search to see every realm.',
      );
      expect(en.exploreBrowseCreateCharacter, 'Create character');
      expect(en.exploreBrowseCharacterCount(1), '1 CHARACTER');
      expect(en.exploreBrowseCharacterCount(2), '2 CHARACTERS');
      expect(en.exploreBrowseWorldsFoundCount(1), '1 WORLD FOUND');
      expect(en.exploreBrowseWorldsFoundCount(2), '2 WORLDS FOUND');

      // World page
      expect(en.worldFallbackTitle, 'this world');
      expect(en.worldNotFoundAppBar, 'World Not Found');
      expect(en.worldNotFoundEyebrow, 'LOST REALM');
      expect(en.worldNotFoundTitle, 'This world is beyond the veil');
      expect(
        en.worldNotFoundMessage,
        'It may have been moved or withdrawn. Return to the shelves to find another story.',
      );
      expect(en.worldReportOrHideTooltip, 'Report or hide this world');
      expect(en.worldBadgeCharacterStory, 'Character Story');
      expect(en.worldBadgeLedByOneSoul, 'Led by one soul');
      expect(en.worldBadgeToldByNarrator, 'Told by a narrator');
      expect(en.worldWhatAwaits, 'WHAT AWAITS');
      expect(en.worldAtAGlance, 'WORLD AT A GLANCE');
      expect(en.worldFactCharacterFirst, 'Character-first story');
      expect(en.worldFactFullWorldLead, 'Full world · lead character');
      expect(en.worldFactFullWorldNarrator, 'Full world · neutral narrator');
      expect(en.worldFactOpenEnded, 'Open-ended story');
      expect(en.worldFactChoicesShapePath, 'Choices shape the path');
      expect(en.worldStoryThreadCount(1), '1 story thread');
      expect(en.worldStoryThreadCount(3), '3 story threads');
      expect(en.worldFromGuide, 'FROM THE WORLD GUIDE');
      expect(en.worldWhereYouBegin, 'WHERE YOU BEGIN');
      expect(en.worldKindsOfScenes, 'KINDS OF SCENES');
      expect(en.worldEnterCta, 'ENTER THIS WORLD');
      expect(
        en.worldDefaultInvitation,
        'Begin a realm and let your choices reveal what this world has in store.',
      );
      expect(
        en.worldScopeCharacter,
        'A focused character-first story. Their backstory can naturally bring supporting characters and scenes into play.',
      );
      expect(
        en.worldScopeSentient,
        'A whole world, guided by one character, with room for lore, company, and the scenes you walk.',
      );
      expect(
        en.worldScopeGameMaster,
        'A whole world, told by a narrator who is not one of its people.',
      );
    });

    testWidgets('HomeScreen renders original English strings verbatim', (
      tester,
    ) async {
      _setPhoneSize(tester, size: const Size(390, 844));
      final cubit = _StubHomeCubit(
        HomeState(realms: [_sampleRealmGroup()], total: 1, isLoading: false),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: HomeScreen(cubit: cubit),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Your Realms'), findsOneWidget);
      expect(find.text('1 realm'), findsOneWidget);
      expect(find.text('Game Master World'), findsOneWidget);
      expect(find.text('Continue the story'), findsOneWidget);
      expect(find.text('2 stories'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'DiscoverScreen and ExploreFilterSheet render original English strings verbatim',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: DiscoverScreen(
              coverWarmer: (urls, {timeout = coverWarmTimeout}) async {},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Explore'), findsOneWidget);
        expect(find.text('Find worlds and characters'), findsOneWidget);
        expect(find.text('For You'), findsOneWidget);
        expect(find.text('Group chats'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.tune_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('Filters'), findsOneWidget);
        expect(find.text('SHOW'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Worlds'), findsOneWidget);
        expect(find.text('Characters'), findsOneWidget);
        expect(find.text('SORT'), findsOneWidget);
        expect(find.text('Newest'), findsOneWidget);
        expect(find.text('Clear'), findsOneWidget);
        expect(find.text('Apply'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'TemplateDetailScreen (World page) renders original English strings verbatim',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: const TemplateDetailScreen(templateId: 'w1'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Ashen Citadel'), findsOneWidget);
        expect(find.text('Told by a narrator'), findsOneWidget);
        expect(find.text('WHAT AWAITS'), findsOneWidget);
        expect(find.text('WORLD AT A GLANCE'), findsOneWidget);
        expect(find.text('Full world · neutral narrator'), findsOneWidget);
        expect(find.text('2 story threads'), findsOneWidget);
        expect(
          find.text(
            'A whole world, told by a narrator who is not one of its people.',
          ),
          findsOneWidget,
        );
        expect(find.text('ENTER THIS WORLD'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('(b) pt and es render with no overflow at 360x800, textScale 1.3', () {
    for (final locale in [const Locale('pt'), const Locale('es')]) {
      final code = locale.languageCode;
      final l10n = lookupAppLocalizations(locale);

      testWidgets('$code: HomeScreen renders cleanly at 360x800 @ 1.3x', (
        tester,
      ) async {
        _setPhoneSize(tester, size: const Size(360, 800));
        final cubit = _StubHomeCubit(
          HomeState(realms: [_sampleRealmGroup()], total: 2, isLoading: false),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: 1.3,
            home: HomeScreen(cubit: cubit),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(l10n.homeTitle), findsOneWidget);
        expect(find.text(l10n.homeRealmCount(2)), findsOneWidget);
        expect(find.text(l10n.realmKindGameMaster), findsOneWidget);
        expect(find.text(l10n.realmStoryCount(2)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        '$code: DiscoverScreen with filter sheet open has no overflow at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: DiscoverScreen(
                coverWarmer: (urls, {timeout = coverWarmTimeout}) async {},
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));

          expect(find.text(l10n.exploreTitle), findsOneWidget);
          expect(find.text(l10n.exploreSubtitle), findsOneWidget);
          expect(find.text(l10n.exploreTabForYou), findsOneWidget);
          expect(find.text(l10n.exploreTabGroupChats), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.byIcon(Icons.tune_rounded));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));

          expect(find.text(l10n.exploreFiltersTitle), findsOneWidget);
          expect(find.text(l10n.exploreFilterShowHeading), findsOneWidget);
          expect(find.text(l10n.exploreFilterAll), findsOneWidget);
          expect(find.text(l10n.exploreFilterWorlds), findsOneWidget);
          expect(find.text(l10n.exploreFilterCharacters), findsOneWidget);
          expect(find.text(l10n.exploreFilterSortHeading), findsOneWidget);
          expect(find.text(l10n.exploreFilterNewest), findsOneWidget);
          expect(find.text(l10n.exploreClear), findsOneWidget);
          expect(find.text(l10n.exploreFilterApply), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        '$code: TemplateDetailScreen (World page) has no overflow at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: const TemplateDetailScreen(templateId: 'w1'),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));

          expect(find.text(l10n.worldBadgeToldByNarrator), findsOneWidget);
          expect(find.text(l10n.worldWhatAwaits), findsOneWidget);
          expect(find.text(l10n.worldAtAGlance), findsOneWidget);
          expect(find.text(l10n.worldEnterCta), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('(c) relative-time helper covers every branch per site', () {
    final now = DateTime.utc(2026, 12, 1, 12, 0, 0);
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));

    test(
      'standard sites (world_card, realm_playthroughs, realm_entry_flow) in en',
      () {
        expect(formatRelativeTime(en, null, now: now), '');
        expect(formatRelativeTime(en, now, now: now), 'just now');
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(seconds: 59)),
            now: now,
          ),
          'just now',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(minutes: 1)),
            now: now,
          ),
          '1m ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(minutes: 59)),
            now: now,
          ),
          '59m ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(hours: 1)),
            now: now,
          ),
          '1h ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(hours: 23)),
            now: now,
          ),
          '23h ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(days: 1)),
            now: now,
          ),
          '1d ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(days: 7)),
            now: now,
          ),
          '7d ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(days: 8)),
            now: now,
          ),
          '1w ago',
        );
        expect(
          formatRelativeTime(
            en,
            now.subtract(const Duration(days: 14)),
            now: now,
          ),
          '2w ago',
        );
      },
    );

    test('realm_group_card site (includeWeeks: false, shortNow: true) in en', () {
      expect(
        formatRelativeTime(
          en,
          now,
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        'now',
      );
      expect(
        formatRelativeTime(
          en,
          now.subtract(const Duration(seconds: 59)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        'now',
      );
      expect(
        formatRelativeTime(
          en,
          now.subtract(const Duration(minutes: 1)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        '1m ago',
      );
      expect(
        formatRelativeTime(
          en,
          now.subtract(const Duration(hours: 1)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        '1h ago',
      );
      expect(
        formatRelativeTime(
          en,
          now.subtract(const Duration(days: 1)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        '1d ago',
      );
      expect(
        formatRelativeTime(
          en,
          now.subtract(const Duration(days: 8)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        '8d ago',
      );
    });

    test('pt and es relative-time forms', () {
      expect(
        formatRelativeTime(
          pt,
          now.subtract(const Duration(days: 3)),
          now: now,
        ),
        'há 3 d',
      );
      expect(
        formatRelativeTime(
          pt,
          now.subtract(const Duration(days: 14)),
          now: now,
        ),
        'há 2 sem',
      );
      expect(
        formatRelativeTime(
          pt,
          now.subtract(const Duration(seconds: 10)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        'agora',
      );

      expect(
        formatRelativeTime(
          es,
          now.subtract(const Duration(days: 3)),
          now: now,
        ),
        'hace 3 d',
      );
      expect(
        formatRelativeTime(
          es,
          now.subtract(const Duration(days: 14)),
          now: now,
        ),
        'hace 2 sem',
      );
      expect(
        formatRelativeTime(
          es,
          now.subtract(const Duration(seconds: 10)),
          now: now,
          includeWeeks: false,
          shortNow: true,
        ),
        'ahora',
      );
    });
  });

  group('(d) plurals for 0, 1 and 2 in en, pt and es', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));

    test('en plurals', () {
      expect([0, 1, 2].map(en.homeRealmCount), [
        '0 realms',
        '1 realm',
        '2 realms',
      ]);
      expect([0, 1, 2].map(en.realmEventCount), [
        '0 events',
        '1 event',
        '2 events',
      ]);
      expect([0, 1, 2].map(en.realmEchoCount), [
        '0 echoes',
        '1 echo',
        '2 echoes',
      ]);
      expect([0, 1, 2].map(en.realmStoryCount), [
        '0 stories',
        '1 story',
        '2 stories',
      ]);
      expect([0, 1, 2].map(en.realmStoriesInProgress), [
        '0 stories in progress',
        '1 story in progress',
        '2 stories in progress',
      ]);
      expect([0, 1, 2].map(en.realmTurnCount), [
        '0 turns',
        '1 turn',
        '2 turns',
      ]);
      expect([0, 1, 2].map(en.exploreFilterInterestsCount), [
        '0 interests',
        '1 interest',
        '2 interests',
      ]);
      expect([0, 1, 2].map(en.exploreBrowseCharacterCount), [
        '0 CHARACTERS',
        '1 CHARACTER',
        '2 CHARACTERS',
      ]);
      expect([0, 1, 2].map(en.exploreBrowseWorldsFoundCount), [
        '0 WORLDS FOUND',
        '1 WORLD FOUND',
        '2 WORLDS FOUND',
      ]);
      expect([0, 1, 2].map(en.worldStoryThreadCount), [
        '0 story threads',
        '1 story thread',
        '2 story threads',
      ]);
    });

    test('pt plurals', () {
      expect([0, 1, 2].map(pt.homeRealmCount), [
        '0 reinos',
        '1 reino',
        '2 reinos',
      ]);
      expect([0, 1, 2].map(pt.realmEventCount), [
        '0 eventos',
        '1 evento',
        '2 eventos',
      ]);
      expect([0, 1, 2].map(pt.realmEchoCount), ['0 ecos', '1 eco', '2 ecos']);
      expect([0, 1, 2].map(pt.realmStoryCount), [
        '0 histórias',
        '1 história',
        '2 histórias',
      ]);
      expect([0, 1, 2].map(pt.realmStoriesInProgress), [
        '0 histórias em andamento',
        '1 história em andamento',
        '2 histórias em andamento',
      ]);
      expect([0, 1, 2].map(pt.realmTurnCount), [
        '0 turnos',
        '1 turno',
        '2 turnos',
      ]);
      expect([0, 1, 2].map(pt.exploreFilterInterestsCount), [
        '0 interesses',
        '1 interesse',
        '2 interesses',
      ]);
      expect([0, 1, 2].map(pt.exploreBrowseCharacterCount), [
        '0 PERSONAGENS',
        '1 PERSONAGEM',
        '2 PERSONAGENS',
      ]);
      expect([0, 1, 2].map(pt.exploreBrowseWorldsFoundCount), [
        '0 MUNDOS ENCONTRADOS',
        '1 MUNDO ENCONTRADO',
        '2 MUNDOS ENCONTRADOS',
      ]);
      expect([0, 1, 2].map(pt.worldStoryThreadCount), [
        '0 fios narrativos',
        '1 fio narrativo',
        '2 fios narrativos',
      ]);
    });

    test('es plurals', () {
      expect([0, 1, 2].map(es.homeRealmCount), [
        '0 reinos',
        '1 reino',
        '2 reinos',
      ]);
      expect([0, 1, 2].map(es.realmEventCount), [
        '0 eventos',
        '1 evento',
        '2 eventos',
      ]);
      expect([0, 1, 2].map(es.realmEchoCount), ['0 ecos', '1 eco', '2 ecos']);
      expect([0, 1, 2].map(es.realmStoryCount), [
        '0 historias',
        '1 historia',
        '2 historias',
      ]);
      expect([0, 1, 2].map(es.realmStoriesInProgress), [
        '0 historias en curso',
        '1 historia en curso',
        '2 historias en curso',
      ]);
      expect([0, 1, 2].map(es.realmTurnCount), [
        '0 turnos',
        '1 turno',
        '2 turnos',
      ]);
      expect([0, 1, 2].map(es.exploreFilterInterestsCount), [
        '0 intereses',
        '1 interés',
        '2 intereses',
      ]);
      expect([0, 1, 2].map(es.exploreBrowseCharacterCount), [
        '0 PERSONAJES',
        '1 PERSONAJE',
        '2 PERSONAJES',
      ]);
      expect([0, 1, 2].map(es.exploreBrowseWorldsFoundCount), [
        '0 MUNDOS ENCONTRADOS',
        '1 MUNDO ENCONTRADO',
        '2 MUNDOS ENCONTRADOS',
      ]);
      expect([0, 1, 2].map(es.worldStoryThreadCount), [
        '0 hilos narrativos',
        '1 hilo narrativo',
        '2 hilos narrativos',
      ]);
    });
  });

  group('(e) filter summary uses structural known-style check', () {
    test('unknown style key shows key; known style key shows label', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      const unknown = ExploreFilterState(
        kind: 'world',
        styles: {'mystery_future_key'},
      );
      expect(unknown.buildSummary(en), 'Worlds · mystery_future_key');
      expect(unknown.buildSummary(pt), 'Mundos · mystery_future_key');
      expect(unknown.buildSummary(es), 'Mundos · mystery_future_key');

      const known = ExploreFilterState(
        kind: 'world',
        styles: {'noir'},
        sort: 'new',
      );
      expect(known.buildSummary(en), 'Worlds · Noir · Newest');
      expect(known.buildSummary(pt), 'Mundos · Noir · Mais novos');
      expect(known.buildSummary(es), 'Mundos · Noir · Más nuevos');
    });
  });
}
