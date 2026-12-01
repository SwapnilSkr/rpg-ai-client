
import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guest/guest_session.dart';
import 'package:everlore/core/guest/keep_story_sheet.dart';
import 'package:everlore/core/guide/guide_beat.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/guide/guide_flows.dart';
import 'package:everlore/core/guide/widgets/guide_host.dart';
import 'package:everlore/core/guide/widgets/guide_speech_card.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/update/play_updates.dart';
import 'package:everlore/core/update/presentation/must_update_screen.dart';
import 'package:everlore/core/update/presentation/update_ready_notice.dart';
import 'package:everlore/core/update/presentation/update_sheet.dart';
import 'package:everlore/core/update/release_info.dart';
import 'package:everlore/core/update/update_cubit.dart';
import 'package:everlore/core/update/update_store.dart';
import 'package:everlore/core/whats_new/presentation/whats_new_sheet.dart';
import 'package:everlore/core/whats_new/release_note.dart';
import 'package:everlore/core/whats_new/whats_new_cubit.dart';
import 'package:everlore/core/whats_new/whats_new_launcher.dart';
import 'package:everlore/core/whats_new/whats_new_page.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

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

class _FakeWhatsNewCubit extends Cubit<WhatsNewState> implements WhatsNewCubit {
  _FakeWhatsNewCubit(super.initial);

  @override
  Duration get timeout => const Duration(seconds: 1);

  @override
  Future<void> load(int build) async {}

  @override
  Future<UpdateToGetResult> updateToGet() async =>
      UpdateToGetResult.updateShown;
}

UpdateCubit _makeUpdateCubit({bool openUrlResult = true}) {
  return UpdateCubit(
    play: FakePlayUpdates(available: true, downloadDelay: Duration.zero),
    store: MemoryUpdateStore(),
    fetch: (_) async => const <String, Object?>{},
    currentBuild: () async => 17,
    openUrl: (_) async => openUrlResult,
    now: () => DateTime(2026, 3, 5, 12),
    timeout: const Duration(seconds: 1),
  );
}

ReleaseNote _sampleNote() => ReleaseNote(
  build: 20,
  version: '1.0.17',
  title: 'A new chapter',
  intro: 'Fresh worlds and refinements.',
  items: const [
    ReleaseNoteItem(
      heading: 'Custom Group Stories',
      body: 'Gather companions into a shared parlour.',
      imageUrl: null,
    ),
  ],
  publishedAt: DateTime(2026, 3, 5),
);

ReleaseInfo _emptyNotesInfo() => const ReleaseInfo(
  latestBuild: 20,
  latestVersion: '1.0.20',
  minBuild: 19,
  notes: [],
  storeUrl: 'https://play.google.com/store/apps/details?id=com.everloreapp',
);

User _guestUser(int turns) => User(
  id: 'u1',
  email: '',
  username: 'wanderer',
  tier: 'free',
  guest: true,
  guestTurns: turns,
);

Future<void> _pumpCoreSurfaces(
  WidgetTester tester, {
  required Locale locale,
  required double textScale,
}) async {
  final l10n = lookupAppLocalizations(locale);

  // 1. GuideSpeechCard on a six-beat arc with Back + Skip + Next
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GuideSpeechCard(
              reduce: true,
              beat: GuideFlows.sceneSettings.beats[2],
              step: 2,
              total: GuideFlows.sceneSettings.beats.length,
              onBack: () {},
              onSkip: () {},
              onNext: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(
    find.text(GuideFlows.sceneSettings.beats[2].titleIn(l10n).toUpperCase()),
    findsOneWidget,
  );
  expect(
    find.text(GuideFlows.sceneSettings.beats[2].bodyIn(l10n)),
    findsOneWidget,
  );
  expect(find.text(l10n.groupChatBackLabel), findsOneWidget);
  expect(find.text(l10n.onboardingSkip), findsOneWidget);
  expect(find.text(l10n.guideNext), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 1b. GuideSpeechCard on the final beat (Done button)
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GuideSpeechCard(
              reduce: true,
              beat: GuideFlows.arrival.beats.last,
              step: GuideFlows.arrival.beats.length - 1,
              total: GuideFlows.arrival.beats.length,
              onBack: () {},
              onSkip: () {},
              onNext: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.groupCreateDone), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 2. GuideHost skip-everything card ("SHALL I LEAVE YOU TO IT?")

  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const GuideHost(child: Scaffold(body: SizedBox.expand())),
    ),
  );
  for (var n = 0; n < 4; n++) {
    await tester.runAsync(
      () => guide.replay(
        GuideFlow(
          id: 'l10n.skip.$n',
          label: 'Arc $n',
          beats: [GuideBeat.card(title: 'Arc $n', body: 'X.')],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => guide.skip());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  expect(guide.isAskingSkipAll, isTrue);
  expect(find.text(l10n.guideSkipAllTitle), findsOneWidget);
  expect(find.text(l10n.guideSkipAllBody), findsOneWidget);
  expect(find.text(l10n.guideSkipAllSilence), findsOneWidget);
  expect(find.text(l10n.guideSkipAllKeep), findsOneWidget);
  expect(tester.takeException(), isNull);
  await tester.runAsync(() => guide.resolveSkipAll(silence: false));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));

  // 3. What's new page (ready + behind)
  final note = _sampleNote();
  final readyCubit = _FakeWhatsNewCubit(WhatsNewReady(note, behind: true));
  addTearDown(readyCubit.close);
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: WhatsNewPage(releaseBuild: note.build, cubit: readyCubit),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.whatsNewEyebrow), findsOneWidget);
  expect(
    find.text(l10n.whatsNewVersionLine(note.version, note.publishedAt)),
    findsOneWidget,
  );
  expect(find.text(l10n.whatsNewUpdateToGet), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 3b. What's new page (gone state)
  final goneCubit = _FakeWhatsNewCubit(const WhatsNewGone());
  addTearDown(goneCubit.close);
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: WhatsNewPage(releaseBuild: note.build, cubit: goneCubit),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.whatsNewGoneBody), findsOneWidget);
  expect(find.text(l10n.groupChatBackLabel), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 4. What's new sheet
  final launcher = WhatsNewLauncher();
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: WhatsNewSheetWidget(
          note: note,
          launcher: launcher,
          onSeeEverything: (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.whatsNewEyebrow), findsOneWidget);
  expect(find.text(l10n.whatsNewSeeEverything), findsOneWidget);
  expect(find.text(l10n.whatsNewGotIt), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 5. MustUpdateScreen (empty notes -> fallback line; failed store open -> fallback copy)
  final mustCubit = _makeUpdateCubit(openUrlResult: false);
  addTearDown(mustCubit.close);
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: MustUpdateScreen(info: _emptyNotesInfo(), cubit: mustCubit),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text('EVERLORE'), findsOneWidget);
  expect(find.text(l10n.updateMustTitle), findsOneWidget);
  expect(find.text(l10n.updateFallbackNote), findsOneWidget);
  expect(find.text(l10n.updateAction), findsOneWidget);
  await tester.tap(find.text(l10n.updateAction));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.updatePlayStoreFallback), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 6. UpdateSheetWidget (empty notes -> fallback line)
  final sheetCubit = _makeUpdateCubit();
  addTearDown(sheetCubit.close);
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: UpdateSheetWidget(info: _emptyNotesInfo(), cubit: sheetCubit),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.updateSheetTitle), findsOneWidget);
  expect(find.text(l10n.updateFallbackNote), findsOneWidget);
  expect(find.text(l10n.updateNow), findsOneWidget);
  expect(find.text(l10n.updateLater), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 7. UpdateReadyNotice
  final noticeCubit = _makeUpdateCubit();
  addTearDown(noticeCubit.close);
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: UpdateReadyNotice(cubit: noticeCubit, onClose: () {}),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.updateReadyLabel), findsOneWidget);
  expect(find.text(l10n.updateRestart), findsOneWidget);
  expect(find.bySemanticsLabel(l10n.exploreFilterCloseTooltip), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 8. KeepStorySheet (join variant: 0 turns, then keep variant: 2 turns)
  final session = GuestSession();
  GuestSession.replaceInstance(session);
  addTearDown(() => GuestSession.replaceInstance(GuestSession()));

  session.noteUser(_guestUser(0));
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const Scaffold(body: KeepStorySheet()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.keepStoryTitle), findsOneWidget);
  expect(find.text(l10n.keepStoryBodyJoin), findsOneWidget);
  expect(find.text(l10n.keepStorySignIn), findsOneWidget);
  expect(find.text(l10n.storyLanguageOfferDecline), findsOneWidget);
  expect(tester.takeException(), isNull);

  session.noteUser(_guestUser(2));
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const Scaffold(body: KeepStorySheet()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(l10n.keepStoryBodyPlayed), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('pt');
    await initializeDateFormatting('es');
  });

  group('Core l10n English pinning', () {
    test('every moved English string is byte-identical to source', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Guide controls & skip-all prompt
      expect(en.groupChatBackLabel, 'Back');
      expect(en.onboardingSkip, 'Skip');
      expect(en.guideNext, 'Next');
      expect(en.groupCreateDone, 'Done');
      expect(en.guideSkipAllTitle, 'SHALL I LEAVE YOU TO IT?');
      expect(
        en.guideSkipAllBody,
        'You seem to know your way. Silence me and I will say nothing more '
        'anywhere — not on your stories, not in the tomes. You may restore '
        'my voice from your profile at any time.',
      );
      expect(en.guideSkipAllSilence, 'Stay quiet');
      expect(en.guideSkipAllKeep, 'Keep them');

      // What's new
      expect(en.whatsNewEyebrow, "WHAT'S NEW");
      expect(en.whatsNewGoneBody, 'This update note is no longer here.');
      expect(en.whatsNewUpdateToGet, 'Update to get this');
      expect(en.whatsNewSeeEverything, 'See everything');
      expect(en.whatsNewGotIt, 'Got it');

      // Updates
      expect(en.updateOpening, 'Opening…');
      expect(en.updateFallbackNote, 'New stories and fixes are waiting.');
      expect(en.updateMustTitle, 'This version of Everlore has retired');
      expect(en.updateAction, 'Update');
      expect(
        en.updatePlayStoreFallback,
        'Open Google Play and update Everlore to keep playing.',
      );
      expect(en.updateSheetTitle, 'A new Everlore is here');
      expect(en.updateNow, 'Update now');
      expect(en.updateLater, 'Later');
      expect(en.updateReadyLabel, 'Update ready');
      expect(en.updateRestart, 'Restart');
      expect(en.exploreFilterCloseTooltip, 'Close');

      // Keep your story
      expect(en.keepStoryTitle, 'Keep your story');
      expect(
        en.keepStoryBodyJoin,
        'Sign in to join. Your name and everything you do from here stay yours.',
      );
      expect(
        en.keepStoryBodyPlayed,
        "You've played the first part as a guest. Sign in and everything you've done stays yours: this story, your name and your choices.",
      );
      expect(en.keepStorySignIn, 'Sign in to keep it');
      expect(en.storyLanguageOfferDecline, 'Not now');

      // All 27 guide arcs (52 beats) pinned verbatim
      final expectedBeats = <String, List<(String, String)>>{
        'arrival': [
          (
            'The Chronicler',
            'Welcome, storyteller. Everlore keeps a living record of every '
                'world you enter — what you say, who you meet, and what it costs '
                'them. I will point out a few things as you go, and step aside '
                'whenever you wish.',
          ),
          (
            'Shelves of the Archive',
            'For You gathers a little of everything. Each shelf after it '
                'keeps one kind of tale.',
          ),
          (
            'Narrowing the Search',
            'Seek only worlds or only souls, or only the voices you love.',
          ),
          (
            'Crossing Over',
            'Open any of these and the world begins where you stand. Nothing '
                'here is a rehearsal — the first thing you say becomes canon.',
          ),
        ],
        'world_detail': [
          (
            'What Waits Here',
            'How this world begins, and who tells it — a narrator holding the '
                'whole realm, or one soul at the centre of it.',
          ),
          (
            'Crossing the Threshold',
            'Step through and the world makes a story that is yours alone. You '
                'may keep more than one here, and none of them touch each other.',
          ),
        ],
        'play.first': [
          (
            'The Narrator',
            'This is the world speaking. Every passage is written for you '
                'alone — and once written, it is remembered.',
          ),
          (
            'Offered Paths',
            'Ways the moment might turn. Choosing one sets it in your hand — '
                'reshape the wording before you commit, or discard it entirely.',
          ),
          (
            'Your Own Words',
            'You are never bound to what is offered. Speak plainly, and the '
                'world answers in kind.',
          ),
          (
            'Speak, or Act',
            'Wrap a line in asterisks and it becomes deed rather than speech — '
                '*you reach for the blade* instead of saying that you do.',
          ),
        ],
        'play.tools': [
          (
            'Bending the Tale',
            'Let the moment unfold on its own, skip ahead through quiet hours, '
                'travel elsewhere, or correct who someone truly is to you.',
          ),
          (
            'Unwriting',
            'Linger on any passage to tell it again, reshape its words, or '
                'return the story to that moment.',
          ),
          (
            'Those Who Stand With You',
            'The souls present in this scene, and how near they hold you. '
                'Open one to approach them, seek them out, or learn what they '
                'remember of you.',
          ),
          (
            'The State of Things',
            'What this world measures in you. It shifts as you act, and the '
                'story reads it before it answers.',
          ),
          (
            'The Realm',
            'The world\u2019s own name opens its records — everything this story '
                'has gathered about its people, places, and days.',
          ),
          (
            'The Telling',
            'And behind this mark, the voice the story is told in. Change it '
                'mid-scene and the next passage obeys.',
          ),
        ],
        'realm': [
          (
            'The Tomes',
            'Four records, all kept without you asking: the story so far, every '
                'turn in order, the people and where they stand with you, and the '
                'ground you have covered.',
          ),
          (
            'How It Is Told',
            'The voice this particular story speaks in — whose eyes you see '
                'through, how long each passage runs, and the mode it plays by.',
          ),
          (
            'Beginning Again',
            'A reset returns you to the opening line while the world itself '
                'survives. Deleting ends the playthrough for good.',
          ),
        ],
        'scene_settings': [
          (
            'Whose Eyes',
            'Told as "I", or told about you from without. Change it and the '
                'next passage obeys.',
          ),
          (
            'The Mode',
            'What kind of story this is, and how freely it plays.',
          ),
          (
            'The Voice',
            'The hand the narrator writes with — spare and hard-boiled, lush '
                'and romantic, or something else entirely.',
          ),
          (
            'The Temper',
            'How dark, how warm, how cruel the telling is willing to be.',
          ),
          (
            'Your Mask',
            'Which of your personas walks into this story — a name, a history, '
                'a way of being.',
          ),
          (
            'The Measure',
            'How much prose each turn returns. Shorter turns move faster.',
          ),
        ],
        'chronicle': [
          (
            'Where You Stand',
            'The story so far, drawn together — recent turns, open threads, '
                'and the shape of the moment you are in.',
          ),
          (
            'The Telling',
            'Every turn in order, from the first line to the last.',
          ),
          (
            'People',
            'Everyone the story has met, where they stand with you, and the '
                'promises and debts still hanging between you.',
          ),
          (
            'World',
            'The places you have walked and the days you have spent. The world '
                'keeps its own calendar, and it moves whether or not you do.',
          ),
          (
            'The Archive',
            'Every echo the world has kept — the raw memory behind everything '
                'else here.',
          ),
        ],
        'chronicle.people': [
          (
            'Bonds and Threads',
            'Bonds are where people stand with you. Threads are what remains '
                'unsettled between you — a promise made, a debt unpaid, a question '
                'never answered.',
          ),
        ],
        'chronicle.world': [
          (
            'Places and Days',
            'Places holds the ground you have covered. The almanac holds the '
                'time — seasons turn here even while you stand still.',
          ),
        ],
        'ink': [
          (
            'Story Ink',
            'Every turn the world tells costs a measure of Ink. A failed '
                'telling never costs you any. Your reserve refills with your '
                'membership — and you can see what remains at any time.',
          ),
        ],
        'home': [
          (
            'Stories in Progress',
            'Every world you have entered waits here exactly as you left it — '
                'same hour, same company, same unfinished sentence.',
          ),
        ],
        'home.empty': [
          (
            'Nothing Yet',
            'Your stories will gather here — each one holding its own hour, '
                'its own company, its own unfinished sentence. You have not begun '
                'one. The shelves are through Explore.',
          ),
        ],
        'my_worlds': [
          (
            'The Forge',
            'Build a world of your own — its rules, its cast, its temper. Keep '
                'it private, or set it loose for others to live in.',
          ),
        ],
        'personas': [
          (
            'Masks',
            'A persona is who you are when you cross over — a name, a history, '
                'a way of being. Keep several, and choose one per story.',
          ),
        ],
        'chats': [
          (
            'Voices in the Parlour',
            'These rooms are never quiet. The people here speak to each other, '
                'to you, and to whoever steps through the door.',
          ),
        ],
        'play.spoken_line': [
          (
            'Spoken Words',
            'Words said aloud are marked beneath. Choose one to hear it in '
                'their voice — linger on it, and watch them say it.',
          ),
        ],
        'play.media': [
          (
            'Picture and Film',
            'Paint any moment of the story, or film it as a short scene. Each '
                'one is kept among your Keepsakes.',
          ),
        ],
        'keepsakes': [
          (
            'Keepsakes',
            'Every picture, film and face your stories have made, kept in one '
                'place. Open one and you return to the moment it came from.',
          ),
          (
            'Shelves',
            'Pictures, films and faces, each on its own shelf.',
          ),
        ],
        'explore_genres': [
          (
            'Shelves of the Archive',
            'Each shelf keeps one kind of tale. Seek only worlds or only souls, '
                'or only the voices you love.',
          ),
        ],
        'nav.chats': [
          (
            'Rooms That Talk Back',
            'Beyond your worlds are rooms full of people who talk among '
                'themselves, and to you.',
          ),
        ],
        'group.preview': [
          (
            "Who You'll Find",
            'Each has their own temper and their own reasons to speak. Not all '
                'of them will answer at once.',
          ),
        ],
        'group.room': [
          (
            'Speak to the Room',
            'Say something and someone will answer. Name one of them with @ '
                'and that one will.',
          ),
          (
            'Faces at the Table',
            'Open any face to see how they feel about you, or to speak with '
                'them alone.',
          ),
        ],
        'group.ideas': [
          (
            'A Word Ready',
            'When nothing comes to mind, a few openings wait above your line.',
          ),
        ],
        'group.hold': [
          (
            'Keeping the Moment',
            'Hold any line to keep its words, report it, or return the room '
                'to that moment.',
          ),
        ],
        'group.direct': [
          (
            'Between the Two of You',
            "What is said here stays here. The others won't hear it.",
          ),
        ],
        'group.actions': [
          (
            'Doing, Not Saying',
            'Some moments ask for something done rather than said.',
          ),
        ],
        'notifications': [
          (
            'Word From Elsewhere',
            'When someone writes while you are away, it waits here.',
          ),
        ],
      };

      expect(GuideFlows.all.length, expectedBeats.length);
      for (final flow in GuideFlows.all) {
        final expected = expectedBeats[flow.id];
        expect(expected, isNotNull, reason: 'Missing expected beats for ${flow.id}');
        expect(flow.beats.length, expected!.length, reason: flow.id);
        for (var i = 0; i < flow.beats.length; i++) {
          final beat = flow.beats[i];
          expect(beat.title, expected[i].$1, reason: '${flow.id}[$i].title');
          expect(beat.body, expected[i].$2, reason: '${flow.id}[$i].body');
          expect(beat.titleIn(en), expected[i].$1, reason: '${flow.id}[$i].titleIn(en)');
          expect(beat.bodyIn(en), expected[i].$2, reason: '${flow.id}[$i].bodyIn(en)');
        }
      }
    });

    test('What\'s new date line matches en verbatim and localizes in pt/es', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));
      final date = DateTime(2026, 3, 5);

      expect(en.whatsNewVersionLine('1.0.17', date), 'Version 1.0.17 · Mar 5, 2026');

      final ptLine = pt.whatsNewVersionLine('1.0.17', date);
      expect(ptLine, startsWith('Versão 1.0.17 · '));
      expect(ptLine, contains('2026'));
      expect(ptLine, contains('5'));

      final esLine = es.whatsNewVersionLine('1.0.17', date);
      expect(esLine, startsWith('Versión 1.0.17 · '));
      expect(esLine, contains('2026'));
      expect(esLine, contains('5'));
    });

    test('every guide beat is non-empty in pt and es and avoids interface words', () {
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));
      final bannedPt = RegExp(
        r'\b(toque|tocar|botão|botões|tela|telas|clique|clicar|ia)\b',
        caseSensitive: false,
      );
      final bannedEs = RegExp(
        r'\b(toca|tocar|toque|botón|botones|pantalla|pantallas|clic|clics|pulsar|pulsa|ia)\b',
        caseSensitive: false,
      );

      for (final flow in GuideFlows.all) {
        for (final beat in flow.beats) {
          final ptTitle = beat.titleIn(pt);
          final ptBody = beat.bodyIn(pt);
          final esTitle = beat.titleIn(es);
          final esBody = beat.bodyIn(es);

          expect(ptTitle.trim(), isNotEmpty, reason: '${flow.id} pt title');
          expect(ptBody.trim(), isNotEmpty, reason: '${flow.id} pt body');
          expect(esTitle.trim(), isNotEmpty, reason: '${flow.id} es title');
          expect(esBody.trim(), isNotEmpty, reason: '${flow.id} es body');

          expect(
            bannedPt.hasMatch('$ptTitle $ptBody'),
            isFalse,
            reason: '${flow.id} pt banned word: "$ptTitle — $ptBody"',
          );
          expect(
            bannedEs.hasMatch('$esTitle $esBody'),
            isFalse,
            reason: '${flow.id} es banned word: "$esTitle — $esBody"',
          );
        }
      }
    });
  });

  group('Core surfaces render across locales', () {
    setUp(() async {
      await guide.onSignedOut();
      GuideController.arcGap = Duration.zero;
    });
    tearDown(() async {
      await guide.onSignedOut();
      GuideController.arcGap = Duration.zero;
    });

    testWidgets('English renders with original strings', (tester) async {
      _setPhoneSize(tester);
      await _pumpCoreSurfaces(
        tester,
        locale: const Locale('en'),
        textScale: 1.0,
      );
    });

    testWidgets('Portuguese renders at 360x800 with 1.3x text without overflow', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await _pumpCoreSurfaces(
        tester,
        locale: const Locale('pt'),
        textScale: 1.3,
      );
    });

    testWidgets('Spanish renders at 360x800 with 1.3x text without overflow', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await _pumpCoreSurfaces(
        tester,
        locale: const Locale('es'),
        textScale: 1.3,
      );
    });
  });
}
