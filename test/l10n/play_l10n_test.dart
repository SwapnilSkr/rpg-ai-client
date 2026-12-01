import 'dart:async';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/l10n/story_strings.dart';
import 'package:everlore/core/network/ws_manager.dart';
import 'package:everlore/features/play/presentation/play_screen.dart';
import 'package:everlore/features/play/presentation/realm_screen.dart';
import 'package:everlore/features/play/presentation/widgets/narrative_bubble.dart';
import 'package:everlore/features/play/presentation/widgets/story_timeline_sheet.dart';
import 'package:everlore/features/play/presentation/widgets/the_ink_rests_dialog.dart';
import 'package:everlore/features/play/presentation/widgets/world_actions_button.dart';
import 'package:everlore/features/play/state/play_cubit.dart';
import 'package:everlore/shared/models/character_profile.dart';
import 'package:everlore/shared/models/event.dart';
import 'package:everlore/shared/models/world_instance.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestWsManager extends Fake implements WsManager {
  final _ctrl = StreamController<Map<String, dynamic>>.broadcast();
  final _boolCtrl = StreamController<bool>.broadcast();

  @override
  Stream<Map<String, dynamic>> get onGenerationDelta => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStarted => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationComplete => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStreamEnd => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onAck => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onChoicesReady => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationRetrying => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationReset => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMemoriesCurated => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onError => _ctrl.stream;
  @override
  Stream<bool> get onConnectionState => _boolCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onInstanceLoaded => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onCharacterCodexUpdated => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onReplayDelta => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onReplayComplete => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onWorldProjectionUpdated => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMilestoneUnlocked => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onSpokenLines => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaReady => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaUnseen => _ctrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaFailed => _ctrl.stream;
  @override
  Stream<void> get onAccountDeleted => const Stream.empty();

  @override
  Future<void> connect(String token, {bool force = false}) async {}
  @override
  Future<void> disconnect({bool clearToken = false}) async {}
  @override
  void loadInstance(String instanceId) {}

  @override
  void dispose() {
    _ctrl.close();
    _boolCtrl.close();
  }
}

class _StubPlayCubit extends PlayCubit {
  final _TestWsManager _ws;
  _StubPlayCubit._(this._ws, PlayState initial)
      : super(instanceId: 'inst1', ws: _ws) {
    emit(initial);
  }

  factory _StubPlayCubit(PlayState initial) =>
      _StubPlayCubit._(_TestWsManager(), initial);

  @override
  Future<void> close() async {
    _ws.dispose();
    await super.close();
  }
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

WorldTemplate _sampleTemplate() => WorldTemplate(
  id: 'w1',
  title: 'Ashen Citadel',
  slug: 'ashen-citadel',
  description: 'A city built upon sleeping embers.',
  creatorId: 'c1',
  kind: 'world',
  genre: 'fantasy',
  narrativeStyle: 'epic_fantasy',
  createdAt: DateTime(2026, 1, 1),
);

WorldInstance _sampleInstance({String replyLanguage = 'en'}) =>
    WorldInstance.fromJson({
      '_id': 'inst1',
      'template_id': 'w1',
      'template': {
        '_id': 'w1',
        'title': 'Ashen Citadel',
        'description': 'A city built upon sleeping embers.',
        'is_sentient': false,
      },
      'current_scene': {'tag': 'gatehouse'},
      'world_state': {'resolve': 65},
      'narration_pov': 'third',
      'mode': 'free_play',
      'message_length': 'medium',
      'reply_language': replyLanguage,
      'meta': {'total_events': 3, 'total_memories': 2},
    });

GameEvent _sampleEvent({
  String id = 'ev1',
  int sequence = 1,
  String aiResponse = '*Lanterns sway over the courtyard.* "Welcome back."',
}) => GameEvent(
  id: id,
  instanceId: 'inst1',
  sequence: sequence,
  type: 'dialogue',
  playerInput: 'I step inside.',
  aiResponse: aiResponse,
  sceneTag: 'gatehouse',
  createdAt: DateTime(2026, 1, 1),
);

CharacterProfile _sampleCharacter(String name) => CharacterProfile.fromJson({
  '_id': 'char_${name.toLowerCase()}',
  'canonical_name': name,
  'role': 'companion',
  'is_protagonist': false,
  'relationship': {'trust': 68, 'affection': 55, 'fear': 0, 'rivalry': 0},
  'relationship_moments': [
    {'meter': 'trust', 'delta': 5, 'evidence': 'Kept your word at the gate'},
  ],
});

List<TextSpan> _linkedTextSpans(WidgetTester tester) {
  final out = <TextSpan>[];
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
        out.add(span);
      }
      return true;
    });
  }
  return out;
}

void main() {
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

      // Advance time
      expect(en.playAdvanceTimeTooltip, 'Let time pass');
      expect(en.playAdvanceTimeTitle, 'LET TIME PASS');
      expect(
        en.playAdvanceTimeSubtitle,
        'The world lives on while you are silent.',
      );
      expect(en.playAdvanceTimeQuietMoment, 'A quiet moment passes');
      expect(en.playAdvanceTimeHours, 'Hours slip by');
      expect(en.playAdvanceTimeDay, 'A day passes');
      expect(en.playAdvanceTimeDays, 'Days drift past');
      expect(en.playAdvanceTimeSeason, 'A season turns');

      // Anchored menu & media menu
      expect(en.playMediaMenuPictureThis, 'Picture this');
      expect(en.playMediaMenuFilmThis, 'Film this');
      expect(en.playMenuDismissLabel, 'Dismiss');

      // Bond meters
      expect(en.playBondTrust, 'Trust');
      expect(en.playBondAffection, 'Affection');
      expect(en.playBondFear, 'Fear');
      expect(en.playBondRivalry, 'Rivalry');
      expect(
        en.playBondLatestSummary('Trust', 'trusting', '+5', 'Kept your word'),
        'Trust is trusting · +5 · “Kept your word”',
      );
      expect(en.playBondStageUnafraid, 'unafraid');
      expect(en.playBondStageUneasy, 'uneasy');
      expect(en.playBondStageWary, 'wary');
      expect(en.playBondStageAfraid, 'afraid');
      expect(en.playBondStageTerrified, 'terrified');
      expect(en.playBondStageUncompetitive, 'uncompetitive');
      expect(en.playBondStageWatchful, 'watchful');
      expect(en.playBondStageCompetitive, 'competitive');
      expect(en.playBondStageHostile, 'hostile');
      expect(en.playBondStageConsumedByRivalry, 'consumed by rivalry');
      expect(en.playBondStageClosedOff, 'closed off');
      expect(en.playBondStageGuarded, 'guarded');
      expect(en.playBondStageReserved, 'reserved');
      expect(en.playBondStageTentative, 'tentative');
      expect(en.playBondStageTrusting, 'trusting');
      expect(en.playBondStageWarm, 'warm');
      expect(en.playBondStageDeeplyLoyal, 'deeply loyal');
      expect(en.playBondStageDeeplyAttached, 'deeply attached');

      // Language offer & milestone toast
      expect(en.playLanguageOfferSemantics, 'Story language suggestion');
      expect(en.playMilestoneEyebrow, 'A PAGE TURNS');

      // Narrative bubble
      expect(en.playReweavingTurn, 'Re-weaving this turn');
      expect(en.playWorldIsWeaving, 'The world is weaving');
      expect(en.playTimePasses, 'TIME PASSES');
      expect(
        en.playTimePassesWithLabel('SEVERAL HOURS'),
        'TIME PASSES — SEVERAL HOURS',
      );
      expect(en.playFateStirs, '✦ fate stirs ✦');
      expect(en.playTraveledFallback, 'Traveled');
      expect(en.playContinueTurnTooltip, 'Let the story continue on its own');
      expect(en.playReplayButton, 'Replay');
      expect(en.playCopiedNotice, 'Copied');
      expect(en.playCopyButton, 'Copy');
      expect(en.playMediaTooltip, 'Picture or film this moment');
      expect(en.playMediaButton, 'Media');

      // Player input
      expect(
        en.playAiDisclaimer,
        'Everlore is A.I. — stories are imagined, not real.',
      );
      expect(en.playReconnecting, 'Reconnecting…');
      expect(en.playHintStoryUnfolds, 'The story unfolds…');
      expect(en.playHintSendingWhenSettled, 'Sending when this scene settles…');
      expect(
        en.playHintSceneSettling,
        'You can reply — the scene is still settling.',
      );
      expect(en.playHintWhatNow, 'What now?');
      expect(en.playHintWhatDoYouDo, 'What do you do?');
      expect(
        en.playNarrationMarkerTooltip,
        'Wrap selection in *action* markers',
      );

      // Reminder ask sheet & starter link
      expect(
        en.playReminderTitle,
        "Want a nudge when your story's waiting?",
      );
      expect(
        en.playReminderBody,
        "We'll let you know now and then, never at night.",
      );
      expect(en.playReminderAccept, 'Yes, remind me');
      expect(en.playReminderDecline, 'Not now');
      expect(en.playStarterPickDifferent, 'Pick a different story');

      // Timeline
      expect(en.timelineTitle, 'Story Timeline');
      expect(en.timelineSubtitle, 'The landmarks your story has crossed.');
      expect(
        en.timelineEmpty,
        'No landmarks yet — vows, first kisses, victories and betrayals will be sealed here as your story turns.',
      );
      expect(en.timelineOpenChronicle, 'Open full Chronicle');
      expect(en.timelineTurnLabel(4), 'Turn 4');

      // Ink dialogs
      expect(en.inkRestsTitle, 'The Ink Rests');
      expect(
        en.inkRestsBody,
        "Your story has run long today, and the quill needs a moment. Everything you've written is kept exactly where you left it.",
      );
      expect(en.inkRestsContinuesAt('6:00 PM'), 'Your tale continues at 6:00 PM');
      expect(en.inkRestsBackToWorlds, 'Back to my worlds');
      expect(en.inkReserveBarrierLabel, 'Story Ink reserve');
      expect(en.inkReserveEmpty, 'Your reserve is empty');
      expect(en.inkReserveTitle, 'The Ink Runs Low');
      expect(
        en.inkReserveBody,
        'Every realm pauses between chapters. Restore your Story Ink when you are ready, and this moment will be waiting.',
      );
      expect(en.inkReserveRestoreCta, 'RESTORE STORY INK');
      expect(en.inkReserveReturnCta, 'Return to the scene');

      // World state bar
      expect(en.playRealmStatus, 'REALM STATUS');
      expect(en.playStatRange(0, 100), 'Range: 0–100');

      // World actions
      expect(en.worldActionsTooltip, 'World actions');
      expect(en.worldActionsTitle, 'WORLD ACTIONS');
      expect(en.worldActionsSubtitle, 'Make the change. The story follows.');
      expect(en.worldActionsContinueTitle, 'Continue story');
      expect(en.worldActionsContinueSubtitle, 'Let the present moment unfold');
      expect(en.worldActionsLetTimePass, 'LET TIME PASS');
      expect(en.worldActionsTimeLaterToday, 'Later today');
      expect(en.worldActionsTimeTomorrow, 'Tomorrow');
      expect(en.worldActionsTimeFewDays, 'A few days');
      expect(en.worldActionsTimeNextSeason, 'Next season');
      expect(en.worldActionsReviewDetailsHeading, 'REVIEW STORY DETAILS');
      expect(en.worldActionsReviewDetailsTitle(1), 'Review story detail');
      expect(en.worldActionsReviewDetailsTitle(2), 'Review story details');
      expect(
        en.worldActionsDetailsAwait(2),
        '2 details await your decision',
      );
      expect(en.worldActionsMakeChangeHeading, 'MAKE A DELIBERATE CHANGE');
      expect(en.worldActionsTravelTitle, 'Travel to…');
      expect(
        en.worldActionsTravelSubtitle,
        'Choose a destination and who comes',
      );
      expect(en.worldActionsRelationshipTitle, 'Set a relationship');
      expect(
        en.worldActionsRelationshipSubtitle,
        'Confirm or correct story canon',
      );
      expect(
        en.worldActionsReviewSubtitle,
        'Nothing becomes canon until you confirm it.',
      );
      expect(
        en.worldActionsPossibleRelationshipTitle,
        'POSSIBLE RELATIONSHIP',
      );
      expect(
        en.worldActionsMayBeRelationSentence('Mira', 'Sister'),
        'Mira may be your Sister.',
      );
      expect(en.worldActionsStoryEvidence, 'STORY EVIDENCE');
      expect(en.worldActionsRelationToYou, 'RELATION TO YOU');
      expect(en.worldActionsChooseRelationshipHint, 'Choose relationship');
      expect(en.worldActionsConfirmRelationship, 'Confirm relationship');
      expect(en.worldActionsNotRelated, 'Not related');
      expect(en.worldActionsNotNow, 'Not now');
      expect(en.worldActionsThisIdentityFallback, 'this identity');
      expect(en.worldActionsPossibleSamePersonTitle, 'POSSIBLE SAME PERSON');
      expect(en.worldActionsPossibleNameRevealTitle, 'POSSIBLE NAME REVEAL');
      expect(
        en.worldActionsPossibleSamePersonSubtitle,
        'Nothing is merged until you confirm it.',
      );
      expect(
        en.worldActionsPossibleNameRevealSubtitle,
        'The old name stays as an alias if you confirm it.',
      );
      expect(
        en.worldActionsSamePersonSentence('A', 'B'),
        'A and B may be the same person.',
      );
      expect(
        en.worldActionsNameRevealSentence('A', 'B'),
        'A may actually be B.',
      );
      expect(en.worldActionsMergeIdentities, 'Merge identities');
      expect(en.worldActionsConfirmNameReveal, 'Confirm name reveal');
      expect(
        en.worldActionsIdentityMergedNotice('A', 'B'),
        'Identity merged — A is B.',
      );
      expect(
        en.worldActionsNameRevealedNotice('A', 'B'),
        'Name revealed — A is B.',
      );
      expect(en.worldActionsKeepSeparate, 'Keep separate');
      expect(en.worldActionsPossibleRetconTitle, 'POSSIBLE FAMILY RETCON');
      expect(
        en.worldActionsPossibleRetconSubtitle,
        'This changes structural canon only if you confirm it.',
      );
      expect(
        en.worldActionsRetconQuestion('Mira', 'sister'),
        'Mark Mira as not your sister?',
      );
      expect(en.worldActionsConfirmRetcon, 'Confirm retcon');
      expect(
        en.worldActionsRetconNotice('Mira', 'sister'),
        'Family canon updated — Mira is no longer your sister.',
      );
      expect(en.worldActionsKeepCanon, 'Keep canon');
      expect(en.worldActionsPlanJourneyTitle, 'PLAN A JOURNEY');
      expect(
        en.worldActionsPlanJourneySubtitle,
        'Your selection becomes the world state.',
      );
      expect(en.worldActionsWhereGoing, 'WHERE ARE YOU GOING?');
      expect(
        en.worldActionsDestinationHint,
        'Name a known or new destination',
      );
      expect(en.worldActionsKnownDestinations, 'KNOWN DESTINATIONS');
      expect(
        en.worldActionsKnownDestinationsHint,
        'Choose a place already in this world, or name somewhere new.',
      );
      expect(en.worldActionsWhoTravels, 'WHO TRAVELS WITH YOU?');
      expect(
        en.worldActionsTravelSolo,
        'Just you — everyone else remains behind.',
      );
      expect(
        en.worldActionsTravelCompanions('Mira'),
        'Mira will travel with you.',
      );
      expect(
        en.worldActionsNoOneInScene,
        'No one else is in this scene to travel with you.',
      );
      expect(en.worldActionsHowMuchTime, 'HOW MUCH TIME PASSES?');
      expect(en.worldActionsNoStatedSkip, 'No stated skip');
      expect(en.worldActionsChooseDestinationCta, 'Choose a destination');
      expect(en.worldActionsBeginJourneyCta, 'Begin journey');
      expect(en.worldActionsSetRelationshipHeading, 'SET A RELATIONSHIP');
      expect(
        en.worldActionsSetRelationshipSubtitle,
        'This writes confirmed story canon.',
      );
      expect(
        en.worldActionsNoCharactersForRelation,
        'Meet or establish a character before setting a relationship.',
      );
      expect(en.worldActionsCharacterLabel, 'CHARACTER');
      expect(en.worldActionsNameCharacterHint, 'Name this character');
      expect(
        en.worldActionsChooseCharacterTooltip,
        'Choose established character',
      );
      expect(
        en.worldActionsRenameCharacterHint,
        'Type to rename this character, or use the arrow to choose another.',
      );
      expect(
        en.worldActionsRenameCharacterNotice('Mira'),
        'Saving renames Mira and keeps their story ties intact.',
      );
      expect(
        en.worldActionsReplaceRelationTitle,
        'Replace an existing relationship',
      );
      expect(
        en.worldActionsReplaceRelationSubtitle,
        'Choose the earlier relation to remove before saving this one.',
      );
      expect(en.worldActionsReplaceLabel, 'REPLACE');
      expect(
        en.worldActionsChooseEarlierRelationHint,
        'Choose earlier relationship',
      );
      expect(en.worldActionsCorrectRelationship, 'Correct relationship');
      expect(en.worldActionsSomeoneElseFallback, 'someone else');
      expect(en.worldActionsAnotherCharacterFallback, 'another character');
      expect(
        en.worldActionsCandidateRenameTitle('A', 'B'),
        'A may actually be B',
      );
      expect(
        en.worldActionsCandidateMergeTitle('A', 'B'),
        'A and B may be the same person',
      );
      expect(
        en.worldActionsCandidateRetconTitle('A', 'sister'),
        'A may not be your sister',
      );
      expect(
        en.worldActionsCandidateRelationTitle('A', 'Sister'),
        'A may be your Sister',
      );
      expect(
        en.worldActionsRelationUpdatedNotice('Mira', 'sister'),
        'Relationship updated — Mira is your sister.',
      );
      expect(
        en.worldActionsRelationConfirmedNotice('Mira', 'sister'),
        'Relationship confirmed — Mira is your sister.',
      );
      expect(en.worldActionsBackTooltip, 'Back to world actions');

      // Realm screen
      expect(en.realmScreenEmptyEyebrow, 'REALM MAP');
      expect(en.realmScreenEmptyTitle, 'This realm is waiting');
      expect(
        en.realmScreenEmptyMessage,
        'Open a realm from its story to see its living details.',
      );
      expect(en.realmScreenYourRealmScene('GATEHOUSE'), 'YOUR REALM · GATEHOUSE');
      expect(en.realmScreenEnterTheTomes, 'ENTER THE TOMES');
      expect(en.realmScreenChronicleOverviewTitle, 'Chronicle overview');
      expect(
        en.realmScreenChronicleOverviewSubtitle,
        'Your story so far, current place, and what matters now.',
      );
      expect(en.realmScreenStoryTimelineTitle, 'Story timeline');
      expect(
        en.realmScreenStoryTimelineSubtitle,
        'Read, revisit, and manage the turns that led here.',
      );
      expect(en.realmScreenPeopleBondsTitle, 'People & bonds');
      expect(
        en.realmScreenPeopleBondsEmpty,
        'The cast will gather here as the story unfolds.',
      );
      expect(
        en.realmScreenPeopleBondsCount(1),
        '1 known character and their evolving bonds.',
      );
      expect(
        en.realmScreenPeopleBondsCount(2),
        '2 known characters and their evolving bonds.',
      );
      expect(en.realmScreenWorldAtlasTitle, 'World atlas');
      expect(
        en.realmScreenWorldAtlasSubtitle,
        'Places, time, and the shape of the world you have discovered.',
      );
      expect(en.realmScreenEchoArchiveTitle, 'Echo archive');
      expect(
        en.realmScreenEchoArchiveEmpty,
        'Kept moments will be gathered here.',
      );
      expect(
        en.realmScreenEchoArchiveSubtitle,
        'Search, revisit, and tend the moments worth keeping.',
      );
      expect(en.realmScreenThisPlaythrough, 'THIS PLAYTHROUGH');
      expect(en.realmScreenNarrationLabel, 'Narration');
      expect(en.realmScreenReplyLengthLabel, 'Reply length');
      expect(en.realmScreenModeLabel, 'Mode');
      expect(en.realmScreenManagePlaythrough, 'MANAGE THIS PLAYTHROUGH');
      expect(en.realmScreenResetTitle, 'Reset this playthrough');
      expect(
        en.realmScreenResetSubtitle,
        'Return to the opening line while keeping the world.',
      );
      expect(en.realmScreenDeleteTitle, 'Delete this playthrough');
      expect(en.realmScreenStatTurns(1), 'TURN');
      expect(en.realmScreenStatTurns(2), 'TURNS');
      expect(en.realmScreenStatPeople(1), 'PERSON');
      expect(en.realmScreenStatPeople(2), 'PEOPLE');
      expect(en.realmScreenStatEchoes(1), 'ECHO');
      expect(en.realmScreenStatEchoes(2), 'ECHOES');

      // Play screen
      expect(en.playTurnMenuReplay, 'Replay response');
      expect(en.playTurnMenuCopy, 'Copy response');
      expect(en.playTurnMenuEdit, 'Edit response');
      expect(en.playTurnMenuReport, 'Report');
      expect(en.playTurnMenuRewind, 'Rewind to here');
      expect(
        en.playMomentRewrittenNotice,
        "That moment was rewritten. Here's where the story stands.",
      );
      expect(en.playBondChoicePlaysOut, 'Your choice plays out in the story.');
      expect(en.playBondApproach('Mira'), 'Approach Mira');
      expect(en.playBondCheckIn('Mira'), 'Check in with Mira');
      expect(en.playBondSeekOut('Mira'), 'Seek out Mira');
      expect(en.playBondWhatRemembersOfYou('Mira'), 'What Mira remembers of you');
      expect(en.playBondWhatRemembersTitle('Mira'), 'What Mira remembers');
      expect(
        en.playBondMemoriesEmpty,
        'Nothing yet — your story together is still unwritten.',
      );
      expect(
        en.playEntityMemoriesEmpty('Citadel'),
        'The story has not marked Citadel yet.',
      );
      expect(en.playCloseSceneSettingsLabel, 'Close scene settings');
      expect(en.playPovFirstPerson, 'First person');
      expect(en.playPovThirdPerson, 'Third person');
      expect(
        en.playSettingsAppliedNotice('Third person'),
        'Third person — applies from your next message.',
      );
      expect(
        en.playFocusOnNotice('Mira'),
        'Now focusing on Mira — applies from your next message.',
      );
      expect(
        en.playFocusUpdatedNotice,
        'Focus updated — applies from your next message.',
      );
      expect(
        en.playFocusClearedNotice,
        'Focus cleared — applies from your next message.',
      );
      expect(en.playCancel, 'Cancel');
      expect(en.playResetDialogTitle, 'Reset this playthrough?');
      expect(
        en.playResetDialogBody,
        'The entire story, its memories, and everything that happened will be wiped, and it will start over from the opening line. The world and character themselves are kept. This cannot be undone.',
      );
      expect(en.playResetConfirm, 'Reset');
      expect(
        en.playResetSuccessNotice,
        'Chat reset — starting over from the beginning.',
      );
      expect(en.playDeleteDialogTitle, 'Delete this playthrough?');
      expect(
        en.playDeleteDialogBody,
        'This playthrough, its entire story, and all its memories will be permanently deleted. This cannot be undone.',
      );
      expect(en.playDeleteConfirm, 'Delete');
      expect(
        en.playDeleteErrorNotice,
        'Could not delete this playthrough. Try again.',
      );
      expect(en.playEditTurnTitle, 'Edit this turn');
      expect(en.playEditTurnHint, 'Rewrite this passage...');
      expect(en.playEditTurnSave, 'Save edit');
      expect(en.playRewindDialogTitle, 'Rewind the tale?');
      expect(
        en.playRewindDialogBody,
        'This turn and everything after it will be permanently removed, and the world will roll back to this point. This cannot be undone.',
      );
      expect(en.playRewindConfirm, 'Rewind');
      expect(en.playSceneSettingsTooltip, 'Scene settings');
      expect(en.playWeavingOptions, 'Weaving your options…');
      expect(en.playUnfurlingChapters, 'Unfurling earlier chapters…');
      expect(
        en.playLoadEarlierChaptersCount(1),
        'Load earlier chapters (1 turn)',
      );
      expect(
        en.playLoadEarlierChaptersCount(5),
        'Load earlier chapters (5 turns)',
      );
      expect(en.playLoadEarlierChapters, 'Load earlier chapters');
      expect(en.playRealmMenuTitle, 'Realm Menu');
      expect(
        en.playRealmMenuSubtitle,
        'Chronicle, cast, and how this story flows.',
      );
      expect(en.playRealmMenuChronicleTitle, 'Chronicle');
      expect(en.playRealmMenuChronicleSubtitle, 'Read every turn in this story.');
      expect(en.playRealmMenuCastTitle, 'Characters & You');
      expect(
        en.playRealmMenuCastSubtitle,
        'View the cast and edit your protagonist.',
      );
      expect(en.playSceneSettingsTitle, 'Scene Settings');
      expect(
        en.playRealmMenuSettingsSubtitle,
        'Voice, length, and narration style.',
      );
      expect(en.playConnected, 'Connected');
      expect(en.playOpeningTome, 'Opening the tome…');
      expect(en.playRewindingToTurn, 'Rewinding to this turn…');
      expect(en.playEmptyTitle, 'Your Tale Awaits');
      expect(en.playEmptySubtitle, 'The story begins with your first words.');
      expect(en.playSceneSettingsEyebrow, 'YOUR NARRATIVE');
      expect(en.playSettingsNarrationLabel, 'NARRATION');
      expect(en.playSettingsModeLabel, 'MODE');
      expect(
        en.playSettingsArdentBlurb,
        "Ardent turns up the passion. Mature scenes appear only in mature worlds, and only if you've allowed mature content in your settings.",
      );
      expect(en.playSettingsVoiceLabel, 'NARRATIVE VOICE');
      expect(
        en.playSettingsWorldDefaultVoice('Noir'),
        'World default — Noir',
      );
      expect(en.playSettingsNeutralVoice, 'Neutral / no voice preset');
      expect(
        en.playSettingsWorldDefaultBlurb,
        "Uses this world's authored voice. Your choice affects only this save.",
      );
      expect(en.playSettingsToneLabel, 'NARRATION TONE');
      expect(en.playSettingsPersonaLabel, 'YOUR PERSONA');
      expect(en.playSettingsManage, 'Manage');
      expect(en.playSettingsPersonaNone, 'None');
      expect(
        en.playSettingsPersonaBlurb,
        'This is who you are when you step in. Changing it later does not rewrite what has already been told.',
      );
      expect(en.playSettingsReplyLengthLabel, 'REPLY LENGTH');
      expect(en.playSettingsStoryLanguageLabel, 'STORY LANGUAGE');
      expect(
        en.playSettingsStoryLanguageBlurb,
        'Replies from your next message are in this language.',
      );
      expect(en.playSettingsSaving, 'Saving settings…');
      expect(en.playSettingsApplyChanges, 'Apply changes');
      expect(en.playSettingsNoChanges, 'No changes');
      expect(en.playManagePlaythroughTitle, 'Manage this playthrough');
      expect(
        en.playManagePlaythroughSubtitle,
        'Reset it or remove it entirely',
      );
      expect(en.playManageResetSubtitle, 'Start again from the opening line.');
      expect(
        en.playManageDeleteSubtitle,
        'Permanently remove this playthrough.',
      );
      expect(en.playThoughtsTitle, 'You & the Cast');
      expect(
        en.playThoughtsSentientSubtitle,
        'Private attitudes and inner thoughts inferred from the story. These are not spoken dialogue.',
      );
      expect(
        en.playThoughtsGmSubtitle,
        'Your protagonist is kept separate from the people you meet. Edit your own card with the pencil icon. Private thoughts are inferred from the story, not spoken dialogue.',
      );
      expect(en.playThoughtsClearFocus, 'Clear focus');
      expect(
        en.playThoughtsEmpty,
        'No side-character profiles yet. Keep playing and the codex will build itself.',
      );
      expect(en.playThoughtsMainCharacter, 'Main character');
      expect(en.playThoughtsYourProtagonist, 'Your protagonist');
      expect(en.playThoughtsPeople, 'People');
      expect(en.playPresenceHereNow, 'Here now');
      expect(en.playPresenceElsewhere, 'Elsewhere');
      expect(en.playThoughtsMainCharacterBadge, 'MAIN CHARACTER');
      expect(en.playThoughtsYouBadge, 'YOU');
      expect(en.playThoughtsTowardYou('warm'), 'Toward you: warm');
      expect(en.playThoughtsActTooltip, 'Act');
      expect(en.playThoughtsEditTooltip, 'Edit');
      expect(en.playThoughtsFocused, 'Focused');
      expect(en.playThoughtsFocus, 'Focus');
      expect(en.playRetry, 'Retry');
      expect(en.playProtagonistTitle, 'Who are you in this world?');
      expect(
        en.playProtagonistSubtitle,
        'Name your character — the world will remember you and the story will revolve around your journey.',
      );
      expect(en.playProtagonistReturnAs, 'RETURN AS');
      expect(
        en.playProtagonistReturnAsSubtitle,
        'Copies a protagonist from another playthrough of this world. Their stories stay separate.',
      );
      expect(en.playProtagonistBringingForward, 'Bringing them forward…');
      expect(en.playProtagonistOrCreateNew, 'OR CREATE SOMEONE NEW');
      expect(en.playProtagonistNameHint, 'Your name (e.g. Kael, Aria…)');
      expect(
        en.playProtagonistIdentityHint,
        'Optional: who are you? (a wandering knight…)',
      );
      expect(en.playProtagonistSkip, 'Skip');
      expect(en.playProtagonistBegin, 'Begin');
      expect(en.playEditProtagonistTitle, 'Edit Protagonist');
      expect(en.playEditCharacterTitle, 'Edit Character');
      expect(
        en.playEditCharacterSubtitle,
        'Your edits are canon — the story honors them next turn. Removing a fact also lets go of echoes that only existed because of it.',
      );
      expect(en.playEditFieldName, 'Name');
      expect(en.playEditFieldRole, 'Role');
      expect(en.playEditFieldAppearance, 'Appearance');
      expect(en.playEditFieldPersona, 'Persona');
      expect(en.playEditFieldFacts, 'Facts (one per line)');
      expect(en.playEditFieldCurrentState, 'Current state (one per line)');
      expect(en.playEditFieldTowardYou, 'How they stand toward you');
      expect(en.playEditFieldHiddenThought, 'What they do not say');
      expect(en.playSave, 'Save');
    });

    testWidgets('PlayScreen renders original English strings verbatim', (
      tester,
    ) async {
      _setPhoneSize(tester, size: const Size(390, 844));
      final cubit = _StubPlayCubit(
        PlayState(
          isLoading: false,
          isConnected: true,
          template: _sampleTemplate(),
          instance: _sampleInstance(),
          events: [_sampleEvent()],
          characters: [_sampleCharacter('Mira')],
          totalEvents: 1,
        ),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          home: PlayScreen(instanceId: 'inst1', cubit: cubit),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Ashen Citadel'), findsOneWidget);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('REALM STATUS'), findsOneWidget);
      expect(
        find.text('Everlore is A.I. — stories are imagined, not real.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'WorldActionsButton sheet renders original English strings verbatim',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: Scaffold(
              body: Center(
                child: WorldActionsButton(
                  enabled: true,
                  onContinue: () {},
                  onAdvance: (_) {},
                  onTravel: (_, __, ___) {},
                  onRelationship: (_, __, ___, ____) async => true,
                  characters: [_sampleCharacter('Mira')],
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byIcon(Icons.tune_rounded));
        await tester.pumpAndSettle();

        expect(find.text('WORLD ACTIONS'), findsOneWidget);
        expect(
          find.text('Make the change. The story follows.'),
          findsOneWidget,
        );
        expect(find.text('Continue story'), findsOneWidget);
        expect(find.text('LET TIME PASS'), findsOneWidget);
        expect(find.text('Later today'), findsOneWidget);
        expect(find.text('Travel to…'), findsOneWidget);
        expect(find.text('Set a relationship'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'StoryTimelineSheet renders original English strings verbatim',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: Scaffold(
              body: StoryTimelineSheet(
                milestones: const [
                  Milestone(label: 'Vow at the Gate', sequence: 3),
                ],
                onOpenChronicle: () {},
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Story Timeline'), findsOneWidget);
        expect(
          find.text('The landmarks your story has crossed.'),
          findsOneWidget,
        );
        expect(find.text('Vow at the Gate'), findsOneWidget);
        expect(find.text('Turn 3'), findsOneWidget);
        expect(find.text('Open full Chronicle'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'TheInkRestsDialog renders original English strings verbatim',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: TheInkRestsDialog(onBackToWorlds: () {}),
          ),
        );
        await tester.pump();

        expect(find.text('The Ink Rests'), findsOneWidget);
        expect(
          find.text(
            "Your story has run long today, and the quill needs a moment. Everything you've written is kept exactly where you left it.",
          ),
          findsOneWidget,
        );
        expect(find.text('Back to my worlds'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('(b) pt and es render with no overflow at 360x800, textScale 1.3', () {
    for (final locale in [const Locale('pt'), const Locale('es')]) {
      final code = locale.languageCode;
      final l10n = lookupAppLocalizations(locale);

      testWidgets('$code: PlayScreen renders cleanly at 360x800 @ 1.3x', (
        tester,
      ) async {
        _setPhoneSize(tester, size: const Size(360, 800));
        final cubit = _StubPlayCubit(
          PlayState(
            isLoading: false,
            isConnected: true,
            template: _sampleTemplate(),
            instance: _sampleInstance(),
            events: [_sampleEvent()],
            characters: [_sampleCharacter('Mira')],
            totalEvents: 1,
          ),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: 1.3,
            home: PlayScreen(instanceId: 'inst1', cubit: cubit),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(l10n.playConnected), findsOneWidget);
        expect(find.text(l10n.playRealmStatus), findsOneWidget);
        expect(find.text(l10n.playAiDisclaimer), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        '$code: WorldActionsButton sheet renders cleanly at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: Scaffold(
                body: Center(
                  child: WorldActionsButton(
                    enabled: true,
                    onContinue: () {},
                    onAdvance: (_) {},
                    onTravel: (_, __, ___) {},
                    onRelationship: (_, __, ___, ____) async => true,
                    characters: [_sampleCharacter('Mira')],
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.byIcon(Icons.tune_rounded));
          await tester.pumpAndSettle();

          expect(find.text(l10n.worldActionsTitle), findsOneWidget);
          expect(find.text(l10n.worldActionsContinueTitle), findsOneWidget);
          expect(find.text(l10n.worldActionsTravelTitle), findsOneWidget);
          expect(
            find.text(l10n.worldActionsRelationshipTitle),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        '$code: StoryTimelineSheet renders cleanly at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: Scaffold(
                body: StoryTimelineSheet(
                  milestones: const [
                    Milestone(label: 'Vow at the Gate', sequence: 3),
                  ],
                  onOpenChronicle: () {},
                ),
              ),
            ),
          );
          await tester.pump();

          expect(find.text(l10n.timelineTitle), findsOneWidget);
          expect(find.text(l10n.timelineTurnLabel(3)), findsOneWidget);
          expect(find.text(l10n.timelineOpenChronicle), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        '$code: TheInkRestsDialog renders cleanly at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: TheInkRestsDialog(onBackToWorlds: () {}),
            ),
          );
          await tester.pump();

          expect(find.text(l10n.inkRestsTitle), findsOneWidget);
          expect(find.text(l10n.inkRestsBackToWorlds), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        '$code: RealmScreen renders cleanly at 360x800 @ 1.3x',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: RealmScreen(
                instanceId: 'inst1',
                args: RealmScreenArgs(
                  instance: _sampleInstance(),
                  template: _sampleTemplate(),
                  characters: [_sampleCharacter('Mira')],
                  liveTotalEvents: 2,
                  liveTotalMemories: 1,
                ),
              ),
            ),
          );
          await tester.pump();

          expect(find.text(l10n.realmScreenEnterTheTomes), findsOneWidget);
          expect(find.text(l10n.realmScreenStatTurns(2)), findsOneWidget);
          expect(find.text(l10n.realmScreenStatPeople(1)), findsOneWidget);
          expect(find.text(l10n.realmScreenStatEchoes(1)), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('(c) Unicode name-link matching in NarrativeBubble', () {
    testWidgets(
      'links José, Álvaro, John and May; does not link Ana in Anabel or lowercase may',
      (tester) async {
        final tapped = <String>[];
        final event = _sampleEvent(
          aiResponse:
              '*José and Álvaro greeted John while Anabel spoke. May said we may leave soon.*',
        );

        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: Scaffold(
              body: NarrativeBubble(
                event: event,
                characterNames: const ['José', 'Álvaro', 'Ana', 'May', 'John'],
                onCharacterTap: tapped.add,
              ),
            ),
          ),
        );
        await tester.pump();

        final linkedSpans = _linkedTextSpans(tester);
        final linkedTexts = linkedSpans.map((s) => s.text).toList();

        expect(linkedTexts, containsAll(['José', 'Álvaro', 'John', 'May']));
        expect(linkedTexts, isNot(contains('Ana')));
        expect(linkedTexts, isNot(contains('may')));
        expect(linkedTexts.where((t) => t == 'May').length, 1);

        for (final span in linkedSpans) {
          (span.recognizer! as TapGestureRecognizer).onTap?.call();
        }
        expect(tapped, ['José', 'Álvaro', 'John', 'May']);
      },
    );
  });

  group('(d) plurals for 0, 1, and 2 in en, pt, and es', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));

    test('English plurals for 0, 1, 2', () {
      expect(en.realmScreenStatTurns(0), 'TURNS');
      expect(en.realmScreenStatTurns(1), 'TURN');
      expect(en.realmScreenStatTurns(2), 'TURNS');

      expect(en.realmScreenStatPeople(0), 'PEOPLE');
      expect(en.realmScreenStatPeople(1), 'PERSON');
      expect(en.realmScreenStatPeople(2), 'PEOPLE');

      expect(en.realmScreenStatEchoes(0), 'ECHOES');
      expect(en.realmScreenStatEchoes(1), 'ECHO');
      expect(en.realmScreenStatEchoes(2), 'ECHOES');

      expect(
        en.realmScreenPeopleBondsCount(0),
        '0 known characters and their evolving bonds.',
      );
      expect(
        en.realmScreenPeopleBondsCount(1),
        '1 known character and their evolving bonds.',
      );
      expect(
        en.realmScreenPeopleBondsCount(2),
        '2 known characters and their evolving bonds.',
      );

      expect(
        en.playLoadEarlierChaptersCount(0),
        'Load earlier chapters (0 turns)',
      );
      expect(
        en.playLoadEarlierChaptersCount(1),
        'Load earlier chapters (1 turn)',
      );
      expect(
        en.playLoadEarlierChaptersCount(2),
        'Load earlier chapters (2 turns)',
      );

      expect(en.worldActionsReviewDetailsTitle(0), 'Review story details');
      expect(en.worldActionsReviewDetailsTitle(1), 'Review story detail');
      expect(en.worldActionsReviewDetailsTitle(2), 'Review story details');

      expect(en.worldActionsDetailsAwait(0), '0 details await your decision');
      expect(en.worldActionsDetailsAwait(1), '1 detail awaits your decision');
      expect(en.worldActionsDetailsAwait(2), '2 details await your decision');
    });

    test('Portuguese plurals for 0, 1, 2', () {
      expect(pt.realmScreenStatTurns(0), 'TURNOS');
      expect(pt.realmScreenStatTurns(1), 'TURNO');
      expect(pt.realmScreenStatTurns(2), 'TURNOS');

      expect(pt.realmScreenStatPeople(0), 'PESSOAS');
      expect(pt.realmScreenStatPeople(1), 'PESSOA');
      expect(pt.realmScreenStatPeople(2), 'PESSOAS');

      expect(pt.realmScreenStatEchoes(0), 'ECOS');
      expect(pt.realmScreenStatEchoes(1), 'ECO');
      expect(pt.realmScreenStatEchoes(2), 'ECOS');

      expect(
        pt.realmScreenPeopleBondsCount(0),
        '0 personagens conhecidos e seus laços em evolução.',
      );
      expect(
        pt.realmScreenPeopleBondsCount(1),
        '1 personagem conhecido e seus laços em evolução.',
      );
      expect(
        pt.realmScreenPeopleBondsCount(2),
        '2 personagens conhecidos e seus laços em evolução.',
      );

      expect(
        pt.playLoadEarlierChaptersCount(0),
        'Carregar capítulos anteriores (0 turnos)',
      );
      expect(
        pt.playLoadEarlierChaptersCount(1),
        'Carregar capítulos anteriores (1 turno)',
      );
      expect(
        pt.playLoadEarlierChaptersCount(2),
        'Carregar capítulos anteriores (2 turnos)',
      );

      expect(pt.worldActionsReviewDetailsTitle(0), 'Revisar detalhes da história');
      expect(pt.worldActionsReviewDetailsTitle(1), 'Revisar detalhe da história');
      expect(pt.worldActionsReviewDetailsTitle(2), 'Revisar detalhes da história');

      expect(pt.worldActionsDetailsAwait(0), '0 detalhes aguardam sua decisão');
      expect(pt.worldActionsDetailsAwait(1), '1 detalhe aguarda sua decisão');
      expect(pt.worldActionsDetailsAwait(2), '2 detalhes aguardam sua decisão');
    });

    test('Spanish plurals for 0, 1, 2', () {
      expect(es.realmScreenStatTurns(0), 'TURNOS');
      expect(es.realmScreenStatTurns(1), 'TURNO');
      expect(es.realmScreenStatTurns(2), 'TURNOS');

      expect(es.realmScreenStatPeople(0), 'PERSONAS');
      expect(es.realmScreenStatPeople(1), 'PERSONA');
      expect(es.realmScreenStatPeople(2), 'PERSONAS');

      expect(es.realmScreenStatEchoes(0), 'ECOS');
      expect(es.realmScreenStatEchoes(1), 'ECO');
      expect(es.realmScreenStatEchoes(2), 'ECOS');

      expect(
        es.realmScreenPeopleBondsCount(0),
        '0 personajes conocidos y sus lazos en evolución.',
      );
      expect(
        es.realmScreenPeopleBondsCount(1),
        '1 personaje conocido y sus lazos en evolución.',
      );
      expect(
        es.realmScreenPeopleBondsCount(2),
        '2 personajes conocidos y sus lazos en evolución.',
      );

      expect(
        es.playLoadEarlierChaptersCount(0),
        'Cargar capítulos anteriores (0 turnos)',
      );
      expect(
        es.playLoadEarlierChaptersCount(1),
        'Cargar capítulos anteriores (1 turno)',
      );
      expect(
        es.playLoadEarlierChaptersCount(2),
        'Cargar capítulos anteriores (2 turnos)',
      );

      expect(es.worldActionsReviewDetailsTitle(0), 'Revisar detalles de la historia');
      expect(es.worldActionsReviewDetailsTitle(1), 'Revisar detalle de la historia');
      expect(es.worldActionsReviewDetailsTitle(2), 'Revisar detalles de la historia');

      expect(es.worldActionsDetailsAwait(0), '0 detalles esperan tu decisión');
      expect(es.worldActionsDetailsAwait(1), '1 detalle espera tu decisión');
      expect(es.worldActionsDetailsAwait(2), '2 detalles esperan tu decisión');
    });
  });

  group('(e) story-bound drafts follow story language, not App language', () {
    testWidgets(
      'pt app with en story drafts English bond action into composer',
      (tester) async {
        _setPhoneSize(tester, size: const Size(390, 844));
        final cubit = _StubPlayCubit(
          PlayState(
            isLoading: false,
            isConnected: true,
            template: _sampleTemplate(),
            instance: _sampleInstance(replyLanguage: 'en'),
            events: [_sampleEvent()],
            characters: [_sampleCharacter('Mira')],
            totalEvents: 1,
          ),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('pt'),
            home: PlayScreen(instanceId: 'inst1', cubit: cubit),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Tap Mira in the bond rail to open the bond sheet (UI in pt).
        await tester.tap(find.text('Mira'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final pt = lookupAppLocalizations(const Locale('pt'));
        expect(find.text(pt.playBondApproach('Mira')), findsOneWidget);

        // Tapping the pt button drafts English into the composer because the
        // story's reply_language is 'en'.
        await tester.tap(find.text(pt.playBondApproach('Mira')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller?.text, '*I approach Mira.* ');
        expect(
          bondDraft(BondDraft.approach, 'Mira', storyCode: 'en'),
          '*I approach Mira.* ',
        );
        expect(
          bondDraft(BondDraft.approach, 'Mira', storyCode: 'pt'),
          lookupAppLocalizations(const Locale('pt')).bondDraftApproach('Mira'),
        );
      },
    );
  });
}
