import 'dart:convert';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/chronicle/presentation/chronicle_screen.dart';
import 'package:everlore/features/chronicle/presentation/widgets/edit_dialog.dart';
import 'package:everlore/features/keepsakes/data/keepsakes_repository.dart';
import 'package:everlore/features/keepsakes/models/keepsake_item.dart';
import 'package:everlore/features/keepsakes/presentation/keepsakes_screen.dart';
import 'package:everlore/features/keepsakes/presentation/widgets/keepsake_faded_tile.dart';
import 'package:everlore/features/keepsakes/presentation/widgets/keepsake_format.dart';
import 'package:everlore/features/media/models/turn_media.dart';
import 'package:everlore/features/media/presentation/media_thumbnail.dart';
import 'package:everlore/features/media/presentation/spoken_line_menu.dart';
import 'package:everlore/features/personas/presentation/personas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeKeepsakesRepository implements KeepsakesRepository {
  final List<KeepsakeItem> items;
  final bool saves;

  _FakeKeepsakesRepository({this.items = const [], this.saves = true});

  @override
  Future<KeepsakesPage> getKeepsakes({
    KeepsakesFilter filter = KeepsakesFilter.all,
    String? before,
    int limit = 20,
  }) async {
    final filtered = items.where((i) {
      if (filter == KeepsakesFilter.all) {
        return i.kind == KeepsakeKind.picture || i.kind == KeepsakeKind.video;
      }
      return i.kind.apiValue == filter.apiKind;
    }).toList();
    return KeepsakesPage(items: filtered);
  }

  @override
  Future<void> hideKeepsake(String mediaId) async {}

  @override
  Future<bool> hasAnySaves() async => saves;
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

MockClient _chronicleAndPersonasClient() {
  return MockClient((request) async {
    final path = request.url.path;
    if (path.contains('/chronicle/recap/')) {
      return http.Response(
        jsonEncode({
          'where': 'Ashen Gate',
          'when': 'First Dawn',
          'spine': 'The lanterns burned low as you crossed the bridge.',
          'open_threads': [
            {'id': 't1', 'text': 'Find the missing key'},
          ],
          'bonds': [
            {
              'id': 'c1',
              'name': 'Mira',
              'disposition': 'Cautiously hopeful',
              'meters': {'trust': 72, 'affection': 60, 'fear': 0, 'rivalry': 0},
            },
          ],
        }),
        200,
      );
    }
    if (path.contains('/chronicle/events/')) {
      return http.Response(
        jsonEncode({
          'events': [
            {
              '_id': 'ev1',
              'instance_id': 'inst1',
              'sequence': 1,
              'type': 'dialogue',
              'player_input': 'I step onto the bridge.',
              'ai_response': '"You came," Mira says.',
              'scene_tag': 'bridge',
              'created_at': '2026-01-01T10:00:00.000Z',
            },
          ],
          'total': 1,
          'page': 1,
          'hasOlder': false,
        }),
        200,
      );
    }
    if (path.contains('/chronicle/relationships/')) {
      return http.Response(
        jsonEncode({
          'characters': [
            {
              'id': 'c1',
              'name': 'Mira',
              'role': 'Scout',
              'disposition': 'Watches your back',
              'meters': {'trust': 72, 'affection': 60, 'fear': 5, 'rivalry': 10},
              'moments': [
                {'label': 'Kept your word at the gate', 'sequence': 1},
              ],
            },
          ],
        }),
        200,
      );
    }
    if (path.contains('/chronicle/threads/')) {
      return http.Response(
        jsonEncode({
          'open': [
            {'id': 't1', 'text': 'Find the missing key', 'importance': 4},
          ],
          'resolved': [
            {'id': 't2', 'text': 'Cross the river', 'importance': 3},
          ],
        }),
        200,
      );
    }
    if (path.contains('/chronicle/locations/')) {
      return http.Response(
        jsonEncode({
          'current_location': {'entity_id': 'loc1', 'name': 'Ashen Gate'},
          'places': [
            {
              'entity_id': 'loc1',
              'name': 'Ashen Gate',
              'place_kind': 'settlement',
              'event_count': 2,
              'memory_count': 1,
            },
          ],
        }),
        200,
      );
    }
    if (path.contains('/chronicle/calendar/')) {
      return http.Response(
        jsonEncode({
          'calendars': [
            {'calendar_id': 'cal1', 'name': 'Imperial Reckoning'},
          ],
          'timelines': [
            {'timeline_id': 'tl1', 'name': 'Main Path', 'is_active': true},
            {'timeline_id': 'tl2', 'name': 'Shadow Path', 'is_active': false},
          ],
          'current_anchor': {
            'story_date': {'label': 'Day 3 of Frost'},
            'event_time_label': 'Dusk',
          },
          'events': [
            {
              'sequence': 1,
              'type': 'dialogue',
              'milestone': 'Reached the gate',
              'time_advanced': 'several hours',
              'anchor': {
                'story_date': {'label': 'Day 3 of Frost'},
                'event_time_label': 'Dusk',
              },
            },
          ],
        }),
        200,
      );
    }
    if (path.contains('/chronicle/memories/')) {
      return http.Response(
        jsonEncode({
          'memories': [
            {
              '_id': 'm1',
              'instance_id': 'inst1',
              'text': 'Mira handed you the iron key.',
              'type': 'promise',
              'importance': 4,
              'is_archived': true,
              'created_at': '2026-01-01T10:00:00.000Z',
            },
          ],
          'total': 1,
          'page': 1,
          'hasMore': false,
        }),
        200,
      );
    }
    if (path.contains('/personas')) {
      return http.Response(
        jsonEncode({
          'personas': [
            {
              'id': 'p1',
              'name': 'Kael',
              'gender': 'non_binary',
              'age': 24,
              'description': 'A quiet cartographer.',
              'other_info': '',
            },
          ],
          'page': 1,
          'total': 1,
        }),
        200,
      );
    }
    return http.Response('{}', 200);
  });
}

void main() {
  group('Keepsakes asks for titles in the app language', () {
    Future<Map<String, String>> headersFor(String code) async {
      late Map<String, String> seen;
      final repository = HttpKeepsakesRepository(
        baseUrl: 'https://x.test',
        tokenProvider: () async => 't',
        languageCode: () => code,
        client: MockClient((request) async {
          seen = request.headers;
          return http.Response('{"items":[]}', 200);
        }),
      );
      await repository.getKeepsakes();
      return seen;
    }

    test('pt and es send the header, English sends nothing new', () async {
      expect((await headersFor('pt'))['X-App-Language'], 'pt');
      expect((await headersFor('es'))['X-App-Language'], 'es');
      expect((await headersFor('en')).containsKey('X-App-Language'), isFalse);
    });
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=http://localhost:8081\n',
      isOptional: true,
    );
  });

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
  });

  group('(a) English is byte-identical to original copy', () {
    test('every moved English ARB value matches verbatim', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Relative time additions
      expect(en.relativeTimeYesterday, 'yesterday');
      expect(en.relativeTimeMonthsAgo(1), '1mo ago');
      expect(en.relativeTimeMonthsAgo(3), '3mo ago');

      // Lore Tome shell, tabs, switches, empty states
      expect(en.tomeTitle, 'Lore Tome');
      expect(en.tomeTabOverview, 'Overview');
      expect(en.tomeTabStory, 'Story');
      expect(en.tomeTabArchive, 'Archive');
      expect(en.tomeSwitchBonds, 'Bonds');
      expect(en.tomeSwitchThreads, 'Threads');
      expect(en.tomeSwitchPlaces, 'Places');
      expect(en.tomeSwitchAlmanac, 'Almanac');
      expect(en.tomeEmptyEyebrow, 'CHRONICLE');
      expect(en.tomeTimelineEmptyTitle, 'No story yet');
      expect(
        en.tomeTimelineEmptySubtitle,
        'Your adventures will be recorded here.',
      );
      expect(en.tomeAlmanacEmptyTitle, 'No almanac yet');
      expect(
        en.tomeAlmanacEmptySubtitle,
        'The days of your story will be charted here.',
      );
      expect(en.tomePlacesEmptyTitle, 'No places yet');
      expect(
        en.tomePlacesEmptySubtitle,
        'The places your story visits will be remembered here.',
      );
      expect(en.tomeBondsEmptyTitle, 'No bonds yet');
      expect(
        en.tomeBondsEmptySubtitle,
        'Where others stand with you will be charted here.',
      );
      expect(en.tomeRecapEmptyTitle, 'No recap yet');
      expect(
        en.tomeRecapEmptySubtitle,
        'Your story so far will be gathered here.',
      );
      expect(en.tomeThreadsEmptyTitle, 'No threads yet');
      expect(
        en.tomeThreadsEmptySubtitle,
        'Promises, debts, and open questions will gather here.',
      );

      // Character memory screen
      expect(en.tomeCharacterMemorySubtitle, 'What they remember about you');
      expect(en.tomeCharacterMemoryEyebrow, 'REMEMBRANCE');
      expect(
        en.tomeCharacterMemoryEmptyTitle,
        'Their memories are still quiet',
      );
      expect(
        en.tomeCharacterMemoryError,
        'Their memories stay their own for now.',
      );
      expect(
        en.tomeCharacterMemoryEmpty('Mira'),
        'Mira carries nothing of you yet.',
      );
      expect(en.tomeMemoryUnresolvedChip, 'unresolved');

      // Location journal screen
      expect(en.tomeLocationJournalSubtitle, 'What happened here before');
      expect(en.tomeLocationJournalEyebrow, 'PLACE MEMORY');
      expect(en.tomeLocationJournalEmptyTitle, 'This place keeps its silence');
      expect(
        en.tomeLocationJournalError,
        'The place keeps its silence for now.',
      );
      expect(
        en.tomeLocationJournalEmpty,
        'Nothing has been recorded here yet.',
      );
      expect(en.tomeLocationFactsHeading, 'WHAT IS TRUE OF THIS PLACE');
      expect(en.tomeLocationCurrentStateHeading, 'HOW IT STANDS NOW');
      expect(en.tomeLocationMemoriesHeading, 'WHAT THIS PLACE HOLDS');
      expect(en.tomeLocationMomentsHeading, 'MOMENTS HERE');

      // Almanac view
      expect(en.tomeAlmanacEyebrow, 'ALMANAC');
      expect(en.tomeAlmanacNoDaysTitle, 'No days marked yet');
      expect(
        en.tomeAlmanacNoDaysMessage,
        'As your story unfolds, its days and turning points will be recorded here.',
      );
      expect(en.tomeAlmanacUnrecordedTime, 'Unrecorded time');
      expect(en.tomeAlmanacPresentMoment, 'PRESENT MOMENT');
      expect(en.tomeAlmanacRealities, 'REALITIES');
      expect(en.tomeAlmanacSwitchTitle, 'Step Into This Reality?');
      expect(
        en.tomeAlmanacSwitchBody('Shadow Path'),
        'Your story will continue along "Shadow Path". The path you are on now remains preserved, untouched.',
      );
      expect(en.tomeAlmanacSwitchStay, 'Stay');
      expect(en.tomeAlmanacSwitchConfirm, 'Cross Over');
      expect(
        en.tomeAlmanacTimePasses('several hours'),
        'time passes — several hours',
      );

      // Bonds view
      expect(en.tomeBondsEyebrow, 'RELATIONSHIPS');
      expect(en.tomeBondsFormingTitle, 'Bonds are still forming');
      expect(
        en.tomeBondsFormingMessage,
        'As you meet people and your choices matter to them, their feelings toward you will be charted here.',
      );
      expect(en.tomeBondsRepaint, 'Repaint');
      expect(en.tomeBondsPassedBetween, 'WHAT PASSED BETWEEN YOU');

      // Places view
      expect(en.tomePlacesEyebrow, 'LOCATION ATLAS');
      expect(en.tomePlacesEmptyAtlasTitle, 'No places recorded yet');
      expect(
        en.tomePlacesEmptyAtlasMessage,
        'When your journey carries you somewhere new, each place will remember what happened there.',
      );
      expect(en.tomePlacesYouAreHere, 'YOU ARE HERE');
      expect(en.tomePlacesNotVisited, 'Not yet visited');
      expect(en.tomePlacesMomentCount(1), '1 moment');
      expect(en.tomePlacesMomentCount(2), '2 moments');
      expect(en.tomePlaceKindRegion, 'Region');
      expect(en.tomePlaceKindSettlement, 'Settlement');
      expect(en.tomePlaceKindBuilding, 'Building');
      expect(en.tomePlaceKindArea, 'Area');
      expect(en.tomePlaceKindRoom, 'Room');

      // Recap view
      expect(en.tomeRecapEyebrow, 'STORY SO FAR');
      expect(en.tomeRecapBeginningTitle, 'The tale is just beginning');
      expect(
        en.tomeRecapBeginningMessage,
        'Once a few scenes have passed, a living recap will be waiting here whenever you return.',
      );
      expect(en.tomeRecapCardHeading, 'THE STORY SO FAR');
      expect(en.tomeRecapStillHanging, 'STILL HANGING');
      expect(en.tomeRecapWhereYouStand, 'WHERE YOU STAND');
      expect(en.tomeRecapTrustLabel, 'trust');
      expect(en.tomeRecapWarmthLabel, 'warmth');

      // Threads view
      expect(en.tomeThreadsEyebrow, 'OPEN THREADS');
      expect(en.tomeThreadsEmptyListTitle, 'Nothing is hanging yet');
      expect(
        en.tomeThreadsEmptyListMessage,
        'Promises made, debts owed, and unanswered questions will gather here when the story gives them weight.',
      );
      expect(en.tomeThreadsUnresolvedHeading, 'STILL UNRESOLVED');
      expect(en.tomeThreadsResolvedHeading, 'LAID TO REST');

      // Echoes
      expect(en.echoesEmptySearchTitle, 'No matching echoes');
      expect(en.echoesEmptyTitle, 'No echoes yet');
      expect(
        en.echoesEmptySearchSubtitle,
        'Try a different search or clear the filters.',
      );
      expect(
        en.echoesEmptySubtitle,
        'Memories from your journey will appear here.',
      );
      expect(en.echoesDeleteDialogTitle, 'Erase This Echo?');
      expect(
        en.echoesDeleteDialogBody,
        'This memory will be permanently forgotten and lost from the world.',
      );
      expect(en.echoesDeleteKeep, 'Keep');
      expect(en.echoesDeleteConfirm, 'Erase');
      expect(en.echoesSearchHint, 'Search echoes…');
      expect(en.echoesFilterUnresolved, 'Unresolved');
      expect(en.echoesFilterImportant, 'Important');
      expect(en.echoesFilterRelationship, 'Relationship');
      expect(en.echoesFilterPromise, 'Promise');
      expect(en.echoesFilterObservation, 'Observation');
      expect(en.echoesFilterEmotion, 'Emotion');
      expect(en.echoesTypeBond, 'Bond');
      expect(en.echoesTypeOath, 'Oath');
      expect(en.echoesTypeLore, 'Lore');
      expect(en.echoesTypeSight, 'Sight');
      expect(en.echoesTypeFeeling, 'Feeling');
      expect(en.echoesTypeSecret, 'Secret');
      expect(en.echoesEditTitle, 'Edit Echo');
      expect(en.echoesEditMemoryLabel, 'Memory');
      expect(en.echoesEditMemoryHint, 'What was remembered...');
      expect(en.echoesEditTypeLabel, 'Type');
      expect(en.echoesEditImportanceLabel, 'Importance');
      expect(en.echoesEditSave, 'Save Echo');
      expect(en.echoesCardFaded, 'Faded — no longer active');

      // Keepsakes
      expect(en.keepsakesTitle, 'Keepsakes');
      expect(en.keepsakesEndOfList, "That's everything you've kept.");
      expect(en.keepsakesPictureAnother, 'Picture another moment');
      expect(en.keepsakesPagingError, "Couldn't reach the rest.");
      expect(en.keepsakesTryAgain, 'Try again');
      expect(en.keepsakesEmptyPicturesTitle, 'No pictures yet');
      expect(
        en.keepsakesEmptyPicturesBody,
        'No pictures yet. Long-press a moment and choose Picture this.',
      );
      expect(en.keepsakesEmptyFilmsTitle, 'No films yet');
      expect(
        en.keepsakesEmptyFilmsBody,
        'No films yet. Long-press a moment and choose Film this, or long-press a spoken line.',
      );
      expect(en.keepsakesEmptyFacesTitle, 'No faces yet');
      expect(
        en.keepsakesEmptyFacesBody,
        'No faces yet. They appear when you picture or film the people in your stories.',
      );
      expect(en.keepsakesEmptyAllTitle, 'Nothing kept yet');
      expect(en.keepsakesShowAll, 'Show all');
      expect(
        en.keepsakesEmptyWithSavesBody,
        'Long-press any moment in a story to picture it or film it. What you make gathers here.',
      );
      expect(en.keepsakesOpenRealms, 'Open your realms');
      expect(
        en.keepsakesEmptyNoSavesBody,
        'Begin a story, then picture or film the moments worth keeping.',
      );
      expect(en.keepsakesFindWorld, 'Find a world');
      expect(en.keepsakesErrorTitle, 'Out of reach');
      expect(
        en.keepsakesErrorBody,
        'Your keepsakes are out of reach. Check your connection and try again.',
      );
      expect(en.keepsakesFadedTile, 'This keepsake has faded');
      expect(en.keepsakesRemoveTitle, 'Remove from Keepsakes');
      expect(
        en.keepsakesRemoveBody,
        'This hides this piece from your Keepsakes. It stays in your story.',
      );
      expect(en.keepsakesRemoveConfirm, 'Remove');
      expect(en.keepsakesCaptionMore, 'more');
      expect(en.keepsakesReturnToMoment, 'Return to this moment');
      expect(en.keepsakesOpenTheirCard, 'Open their card');
      expect(en.keepsakesStoryNoLongerHere, 'A story no longer here');
      expect(en.keepsakesStoryFallback, 'A story');
      expect(en.keepsakesFilterPictures, 'Pictures');
      expect(en.keepsakesFilterFilms, 'Films');
      expect(en.keepsakesFilterFaces, 'Faces');
      expect(en.keepsakesFeedViewTooltip, 'Feed view');
      expect(en.keepsakesGridViewTooltip, 'Grid view');

      // Personas
      expect(en.personasTitle, 'Personas');
      expect(en.personasSubtitleEmpty, 'Saved identities');
      expect(en.personasSavedIdentitiesCount(1), '1 saved identities');
      expect(en.personasSavedIdentitiesCount(2), '2 saved identities');
      expect(en.personasSearchLabel, 'Search personas');
      expect(en.personasNewButton, 'New persona');
      expect(en.personasLoadError, 'Could not load personas.');
      expect(en.personasEmptySearch, 'No personas match that search.');
      expect(en.personasEmpty, 'No personas yet.');
      expect(en.personasCreateButton, 'Create persona');
      expect(en.personasGiveFace, 'Give yourself a face');
      expect(en.personasEmptyEyebrow, 'PERSONA VAULT');
      expect(en.personasErrorEyebrow, 'CONNECTION LOST');
      expect(en.personasEmptyTitle, 'Who will you become?');
      expect(en.personasErrorTitle, 'Your personas are out of reach');
      expect(
        en.personasEmptyMessage,
        'Create a reusable identity for your journeys. Your name, voice, and story begin here.',
      );
      expect(en.personasEditorNewTitle, 'New Persona');
      expect(en.personasEditorEditTitle, 'Edit Persona');
      expect(
        en.personasEditorNewSubtitle,
        'A reusable identity for your journeys.',
      );
      expect(
        en.personasEditorEditSubtitle,
        'Refine the identity carried into your journeys.',
      );
      expect(en.personasFieldNameHint, 'The name you want to be known by');
      expect(en.personasFieldIdentityLabel, 'IDENTITY');
      expect(en.personasFieldAgeLabel, 'Age');
      expect(en.personasFieldAgeHint, 'Optional · 13–120');
      expect(en.personasFieldEssenceLabel, 'Persona essence');
      expect(
        en.personasFieldEssenceHint,
        'A few traits, a voice, or a past they carry.',
      );
      expect(
        en.personasFieldEssenceHelper,
        'This helps a world recognize who you are.',
      );
      expect(en.personasFieldNotesLabel, 'Private notes');
      expect(en.personasFieldNotesHint, 'Anything else you want remembered.');
      expect(
        en.personasFieldNotesHelper,
        'Optional details for future journeys.',
      );
      expect(en.personasEditorSaving, 'Saving persona…');
      expect(en.personasEditorSave, 'Save persona');
      expect(en.personasFieldRequired, 'REQUIRED');
      expect(en.personasFieldOptional, 'OPTIONAL');

      // Media widgets
      expect(en.mediaSpeaking, 'Speaking');
      expect(en.mediaTakingShape, 'Taking shape…');
      expect(en.mediaTapToTryAgain, 'Tap to try again');
      expect(en.mediaViewerBarrierLabel, 'Media viewer');
      expect(en.mediaSpokenHearIt, 'Hear it');
      expect(en.mediaSpokenSeeThemSayIt, 'See them say it');
    });

    testWidgets('ChronicleScreen renders all tabs in English with original copy', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await http.runWithClient(() async {
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: const ChronicleScreen(instanceId: 'inst1'),
          ),
        );
        await tester.pumpAndSettle();

        // Overview (Recap)
        expect(find.text('Lore Tome'), findsOneWidget);
        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('THE STORY SO FAR'), findsOneWidget);
        expect(find.text('STILL HANGING'), findsOneWidget);
        expect(find.text('WHERE YOU STAND'), findsOneWidget);

        // Story (Timeline)
        await tester.tap(find.text('Story'));
        await tester.pumpAndSettle();
        expect(find.text('I step onto the bridge.'), findsOneWidget);

        // People -> Bonds & Threads
        await tester.tap(find.text('People'));
        await tester.pumpAndSettle();
        expect(find.text('Bonds'), findsOneWidget);
        expect(find.text('Threads'), findsOneWidget);
        expect(find.text('Trust'), findsOneWidget);
        expect(find.text('WHAT PASSED BETWEEN YOU'), findsOneWidget);

        await tester.tap(find.text('Threads'));
        await tester.pumpAndSettle();
        expect(find.text('STILL UNRESOLVED'), findsOneWidget);
        expect(find.text('LAID TO REST'), findsOneWidget);

        // World -> Places & Almanac
        await tester.tap(find.text('World'));
        await tester.pumpAndSettle();
        expect(find.text('Places'), findsOneWidget);
        expect(find.text('Almanac'), findsOneWidget);
        expect(find.text('YOU ARE HERE'), findsOneWidget);
        expect(find.text('Settlement · 2 moments · 1 echo'), findsOneWidget);

        await tester.tap(find.text('Almanac'));
        await tester.pumpAndSettle();
        expect(find.text('PRESENT MOMENT'), findsOneWidget);
        expect(find.text('REALITIES'), findsOneWidget);
        expect(find.text('time passes — several hours'), findsOneWidget);

        // Archive (Echoes)
        await tester.ensureVisible(find.text('Archive'));
        await tester.tap(find.text('Archive'));
        await tester.pumpAndSettle();
        expect(find.text('Unresolved'), findsOneWidget);
        expect(find.text('Important'), findsOneWidget);
        expect(find.text('Faded — no longer active'), findsOneWidget);
      }, _chronicleAndPersonasClient);
    });

    testWidgets('Keepsakes, Personas, EditDialog and Media widgets render in English', (
      tester,
    ) async {
      _setPhoneSize(tester);

      // Keepsakes empty state (EmberOverlay repeats, so pump instead of pumpAndSettle)
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: KeepsakesScreen(
            repository: _FakeKeepsakesRepository(items: const [], saves: true),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Keepsakes'), findsOneWidget);
      expect(find.text('NOTHING KEPT YET'), findsOneWidget);
      expect(find.text('Open your realms'), findsOneWidget);

      // Faded tile
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: const Scaffold(body: Center(child: KeepsakeFadedTile())),
        ),
      );
      expect(find.text('This keepsake has faded'), findsOneWidget);

      // Personas screen (EmberOverlay repeats, so pump instead of pumpAndSettle)
      await http.runWithClient(() async {
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: const PersonasScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Personas'), findsOneWidget);
        expect(find.text('1 saved identities'), findsOneWidget);
        expect(find.text('YOUR PERSONAS'), findsOneWidget);
        expect(find.text('New persona'), findsOneWidget);
      }, _chronicleAndPersonasClient);

      // EditMemoryDialog
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: const Scaffold(
            body: EditMemoryDialog(
              initialText: 'A vow',
              initialType: 'promise',
              initialImportance: 3,
            ),
          ),
        ),
      );
      expect(find.text('Edit Echo'), findsOneWidget);
      expect(find.text('Save Echo'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Media thumbnail queued placeholder & spoken line menu
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: Scaffold(
            body: Column(
              children: [
                const MediaThumbnailRow(
                  media: [
                    TurnMedia(
                      mediaId: 'med1',
                      kind: MediaKind.picture,
                      status: MediaStatus.queued,
                    ),
                  ],
                ),
                Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () => showSpokenLineMenu(
                      context: ctx,
                      onHearIt: () {},
                      onSeeThemSayIt: () {},
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Taking shape…'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Hear it'), findsOneWidget);
      expect(find.text('See them say it'), findsOneWidget);
    });
  });

  group('(b) pt and es render at 360x800 textScale 1.3 with no overflow', () {
    for (final locale in const [Locale('pt'), Locale('es')]) {
      testWidgets(
        'ChronicleScreen (all tabs), KeepsakesScreen, PersonasScreen in ${locale.languageCode}',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          final l10n = lookupAppLocalizations(locale);

          await http.runWithClient(() async {
            // 1. ChronicleScreen across every tab
            await tester.pumpWidget(
              _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: const ChronicleScreen(instanceId: 'inst1'),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text(l10n.tomeTitle), findsOneWidget);
            expect(find.text(l10n.tomeRecapCardHeading), findsOneWidget);

            await tester.ensureVisible(find.text(l10n.tomeTabStory));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.tomeTabStory));
            await tester.pumpAndSettle();

            await tester.ensureVisible(find.text(l10n.playThoughtsPeople));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.playThoughtsPeople));
            await tester.pumpAndSettle();
            expect(find.text(l10n.tomeBondsPassedBetween), findsOneWidget);

            await tester.tap(find.text(l10n.tomeSwitchThreads));
            await tester.pumpAndSettle();
            expect(find.text(l10n.tomeThreadsUnresolvedHeading), findsOneWidget);

            await tester.ensureVisible(find.text(l10n.exploreKindWorld));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.exploreKindWorld));
            await tester.pumpAndSettle();
            expect(find.text(l10n.tomePlacesYouAreHere), findsOneWidget);

            await tester.tap(find.text(l10n.tomeSwitchAlmanac));
            await tester.pumpAndSettle();
            expect(find.text(l10n.tomeAlmanacPresentMoment), findsOneWidget);

            await tester.ensureVisible(find.text(l10n.tomeTabArchive));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.tomeTabArchive));
            await tester.pumpAndSettle();
            expect(find.text(l10n.echoesCardFaded), findsOneWidget);

            // 2. KeepsakesScreen (populated feed so filter row, feed post,
            //    and relative time render; empty-state NeuButton overflow in
            //    the Ahem test font is a known lib/shared/widgets/neu.dart
            //    issue tracked for al-1c-8).
            final sampleKeepsake = KeepsakeItem(
              mediaId: 'k1',
              kind: KeepsakeKind.picture,
              url: '',
              createdAt: DateTime.now().subtract(const Duration(days: 1)),
              instanceId: 'inst1',
              eventId: 'ev1',
              world: const KeepsakeWorld(title: 'Ashen Citadel'),
              saveLabel: 'Story 1',
              excerpt: 'The bridge lanterns swayed in the cold wind.',
            );
            await tester.pumpWidget(
              _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: KeepsakesScreen(
                  repository: _FakeKeepsakesRepository(
                    items: [sampleKeepsake],
                    saves: true,
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 200));
            expect(find.text(l10n.keepsakesTitle), findsOneWidget);
            expect(find.text(l10n.keepsakesFilterPictures), findsOneWidget);
            expect(find.text(l10n.keepsakesReturnToMoment), findsOneWidget);

            // 3. PersonasScreen
            await tester.pumpWidget(
              _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: const PersonasScreen(),
              ),
            );
            await tester.pump(const Duration(milliseconds: 200));
            expect(find.text(l10n.personasTitle), findsOneWidget);
            expect(find.text(l10n.personasNewButton), findsOneWidget);
          }, _chronicleAndPersonasClient);

          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('(c) Keepsakes formatRelativeTime & keepsakeWorldTitle', () {
    test('every branch in English (default l10n and explicit en)', () {
      final now = DateTime(2026, 12, 1, 12, 0, 0);

      // Default l10n (backwards-compatible single-arg call)
      expect(
        formatRelativeTime(now.subtract(const Duration(seconds: 30)), now: now),
        'just now',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 5)), now: now),
        '5m ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 3)), now: now),
        '3h ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 1)), now: now),
        'yesterday',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 4)), now: now),
        '4d ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 14)), now: now),
        '2w ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 65)), now: now),
        '2mo ago',
      );

      // Explicit English l10n
      final en = lookupAppLocalizations(const Locale('en'));
      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 1)),
          l10n: en,
          now: now,
        ),
        'yesterday',
      );
      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 35)),
          l10n: en,
          now: now,
        ),
        '1mo ago',
      );

      // keepsakeWorldTitle
      expect(keepsakeWorldTitle(null), 'A story no longer here');
      expect(keepsakeWorldTitle(const KeepsakeWorld(title: '')), 'A story');
      expect(
        keepsakeWorldTitle(const KeepsakeWorld(title: 'Ashen Citadel')),
        'Ashen Citadel',
      );
    });

    test('pt and es cases for Keepsakes time-ago and world title', () {
      final now = DateTime(2026, 12, 1, 12, 0, 0);
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 1)),
          l10n: pt,
          now: now,
        ),
        'ontem',
      );
      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 65)),
          l10n: pt,
          now: now,
        ),
        'há 2 meses',
      );
      expect(
        keepsakeWorldTitle(null, l10n: pt),
        'Uma história que não está mais aqui',
      );

      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 1)),
          l10n: es,
          now: now,
        ),
        'ayer',
      );
      expect(
        formatRelativeTime(
          now.subtract(const Duration(days: 65)),
          l10n: es,
          now: now,
        ),
        'hace 2 meses',
      );
      expect(
        keepsakeWorldTitle(null, l10n: es),
        'Una historia que ya no está aquí',
      );
    });
  });

  group('(d) Plurals for 0, 1 and 2 in en, pt and es', () {
    test('tomePlacesMomentCount, realmEchoCount, personasSavedIdentitiesCount, relativeTimeMonthsAgo', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      // tomePlacesMomentCount
      expect(en.tomePlacesMomentCount(0), '0 moments');
      expect(en.tomePlacesMomentCount(1), '1 moment');
      expect(en.tomePlacesMomentCount(2), '2 moments');

      expect(pt.tomePlacesMomentCount(0), '0 momentos');
      expect(pt.tomePlacesMomentCount(1), '1 momento');
      expect(pt.tomePlacesMomentCount(2), '2 momentos');

      expect(es.tomePlacesMomentCount(0), '0 momentos');
      expect(es.tomePlacesMomentCount(1), '1 momento');
      expect(es.tomePlacesMomentCount(2), '2 momentos');

      // realmEchoCount (reused)
      expect(en.realmEchoCount(0), '0 echoes');
      expect(en.realmEchoCount(1), '1 echo');
      expect(en.realmEchoCount(2), '2 echoes');

      expect(pt.realmEchoCount(0), '0 ecos');
      expect(pt.realmEchoCount(1), '1 eco');
      expect(pt.realmEchoCount(2), '2 ecos');

      expect(es.realmEchoCount(0), '0 ecos');
      expect(es.realmEchoCount(1), '1 eco');
      expect(es.realmEchoCount(2), '2 ecos');

      // personasSavedIdentitiesCount
      expect(en.personasSavedIdentitiesCount(0), '0 saved identities');
      expect(en.personasSavedIdentitiesCount(1), '1 saved identities');
      expect(en.personasSavedIdentitiesCount(2), '2 saved identities');

      expect(pt.personasSavedIdentitiesCount(0), '0 identidades salvas');
      expect(pt.personasSavedIdentitiesCount(1), '1 identidade salva');
      expect(pt.personasSavedIdentitiesCount(2), '2 identidades salvas');

      expect(es.personasSavedIdentitiesCount(0), '0 identidades guardadas');
      expect(es.personasSavedIdentitiesCount(1), '1 identidad guardada');
      expect(es.personasSavedIdentitiesCount(2), '2 identidades guardadas');

      // relativeTimeMonthsAgo
      expect(en.relativeTimeMonthsAgo(0), '0mo ago');
      expect(en.relativeTimeMonthsAgo(1), '1mo ago');
      expect(en.relativeTimeMonthsAgo(2), '2mo ago');

      expect(pt.relativeTimeMonthsAgo(0), 'há 0 meses');
      expect(pt.relativeTimeMonthsAgo(1), 'há 1 mês');
      expect(pt.relativeTimeMonthsAgo(2), 'há 2 meses');

      expect(es.relativeTimeMonthsAgo(0), 'hace 0 meses');
      expect(es.relativeTimeMonthsAgo(1), 'hace 1 mes');
      expect(es.relativeTimeMonthsAgo(2), 'hace 2 meses');
    });
  });
}
