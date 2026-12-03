// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get appLanguageLabel => 'App language';

  @override
  String get storyLanguageLabel => 'Story language';

  @override
  String get settingsMatureTitle => 'Allow mature themes';

  @override
  String get settingsMatureSubtitle =>
      'Needed before a world with mature themes will open.';

  @override
  String bondDraftApproach(String name) {
    return '*I approach $name.* ';
  }

  @override
  String bondDraftCheckIn(String name) {
    return '*I turn to $name.* \"How are you feeling?\" ';
  }

  @override
  String bondDraftSeekOut(String name) {
    return '*I set out to find $name.* ';
  }

  @override
  String get relationMother => 'Mother';

  @override
  String get relationFather => 'Father';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationDaughter => 'Daughter';

  @override
  String get relationSon => 'Son';

  @override
  String get relationAunt => 'Aunt';

  @override
  String get relationUncle => 'Uncle';

  @override
  String get relationGrandmother => 'Grandmother';

  @override
  String get relationGrandfather => 'Grandfather';

  @override
  String get relationNiece => 'Niece';

  @override
  String get relationNephew => 'Nephew';

  @override
  String get relationCousin => 'Cousin';

  @override
  String get relationWife => 'Wife';

  @override
  String get relationHusband => 'Husband';

  @override
  String get relationFiance => 'Fiancé';

  @override
  String get relationFiancee => 'Fiancée';

  @override
  String get relationPartner => 'Partner';

  @override
  String onboardingHello(String name) {
    return 'So. You found your way to Everlore. I\'m $name. I\'ll have you in a story in under a minute.';
  }

  @override
  String get onboardingLanguageHint =>
      'By the way, the app and your stories come in several languages. You can change them in Profile → Language.';

  @override
  String get onboardingName => 'First, what should I call you?';

  @override
  String get onboardingInterests => 'What pulls you in? Pick up to five.';

  @override
  String get onboardingInterestsPicked =>
      'Good taste. Keep going, or carry on.';

  @override
  String get onboardingInterestsFive => 'Five. Decisive. I like that.';

  @override
  String get onboardingInterestsLimit =>
      'Five is plenty. Drop one if you must.';

  @override
  String get onboardingGender => 'And how should the story see you?';

  @override
  String get onboardingMature => 'Some stories get… warm. Are you over 18?';

  @override
  String get onboardingPick => 'Pick one. I\'ll know if you\'re stalling.';

  @override
  String get onboardingPickFinding => 'Let me find stories that suit you…';

  @override
  String get onboardingPickAlmost => 'Almost… these are good ones.';

  @override
  String get onboardingPicked => 'Good choice.';

  @override
  String get onboardingInterestEpic => 'Epic fantasy';

  @override
  String get onboardingInterestBattle => 'Anime & battles';

  @override
  String get onboardingInterestRomance => 'Slow-burn romance';

  @override
  String get onboardingInterestFlirty => 'Flirty & teasing';

  @override
  String get onboardingInterestDarkrom => 'Dark romance';

  @override
  String get onboardingInterestNoir => 'Mystery & noir';

  @override
  String get onboardingInterestCyber => 'Cyberpunk';

  @override
  String get onboardingInterestAcademia => 'Dark academia';

  @override
  String get onboardingInterestHorror => 'Horror';

  @override
  String get onboardingInterestEveryday => 'Everyday life';

  @override
  String get onboardingInterestComedy => 'Comedy';

  @override
  String get onboardingInterestCozy => 'Cozy & whimsical';

  @override
  String get onboardingHelloBegin => 'Let\'s begin';

  @override
  String get onboardingNameLabel => 'Your name';

  @override
  String get onboardingNameSaveError =>
      'Could not save your name. Please try again.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSaving => 'Saving…';

  @override
  String get onboardingGenderPrompt => 'You are…';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingGenderMale => 'Male';

  @override
  String get onboardingGenderFemale => 'Female';

  @override
  String get onboardingGenderNonBinary => 'Non-binary';

  @override
  String get onboardingInterestsHeading => 'WHAT YOU LIKE';

  @override
  String onboardingInterestsCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String onboardingInterestsPickedSemantics(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of $max picked',
    );
    return '$_temp0';
  }

  @override
  String get onboardingInterestsSurprise => 'Surprise me';

  @override
  String get onboardingMatureGentle => 'Keep it gentle';

  @override
  String get onboardingMatureAllow => 'Allow mature themes';

  @override
  String get onboardingMatureFootnote =>
      'You can change this any time in your profile.';

  @override
  String get onboardingMatureSaveError =>
      'Could not update your preferences. Please try again.';

  @override
  String get onboardingPickShowOthers => 'Show me others';

  @override
  String get welcomeTagline => 'Step into a story that remembers you';

  @override
  String get welcomeFeatureMemory => 'A living world that remembers everything';

  @override
  String get welcomeFeatureChoices => 'Your story, written by your choices';

  @override
  String get welcomeFeatureCommunity =>
      'Infinite worlds crafted by our community';

  @override
  String get welcomeBegin => 'BEGIN YOUR JOURNEY';

  @override
  String get welcomeExistingAccount => 'I already have an account';

  @override
  String relativeTimeWeeksAgo(int count) {
    return '${count}w ago';
  }

  @override
  String relativeTimeDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String relativeTimeHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String relativeTimeMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String get relativeTimeJustNow => 'just now';

  @override
  String get relativeTimeNow => 'now';

  @override
  String get homeTitle => 'Your Realms';

  @override
  String get homeNoMatchingRealms => 'No matching realms';

  @override
  String get homeNoRealmsYet => 'No realms yet';

  @override
  String homeRealmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count realms',
      one: '$count realm',
    );
    return '$_temp0';
  }

  @override
  String get homeCloseSearchTooltip => 'Close search';

  @override
  String get homeSearchRealmsTooltip => 'Search realms';

  @override
  String get homeSearchHint => 'Search your realms';

  @override
  String get homeUnauthTitle => 'Your realms await';

  @override
  String get homeUnauthMessage =>
      'Sign in to access your adventures and continue your story.';

  @override
  String get homeSignIn => 'Sign In';

  @override
  String get homeBrowseWorldsFirst => 'Browse Worlds First';

  @override
  String get homeEmptySearchEyebrow => 'NO MATCHES';

  @override
  String get homeEmptyEyebrow => 'YOUR REALMS';

  @override
  String get homeEmptySearchTitle => 'No realms found';

  @override
  String get homeEmptyTitle => 'Your first realm awaits';

  @override
  String get homeEmptySearchMessage =>
      'Try another title or clear the search to see all your realms.';

  @override
  String get homeEmptyMessage =>
      'Choose a world, step through its threshold, and let your story take its first breath.';

  @override
  String get homeClearSearch => 'Clear search';

  @override
  String get homeExploreWorlds => 'Explore worlds';

  @override
  String get homeErrorTitle => 'Could not summon realms';

  @override
  String get homeTryAgain => 'Try Again';

  @override
  String get homeUntitledStory => 'Untitled Story';

  @override
  String get homeContinueYourStory => 'Continue your story';

  @override
  String get homeContinue => 'Continue';

  @override
  String get homeSignUpToUseApp => 'Sign up to use the app';

  @override
  String get realmUntitled => 'Untitled Realm';

  @override
  String get realmKindSentient => 'Sentient World';

  @override
  String get realmKindGameMaster => 'Game Master World';

  @override
  String realmEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
    );
    return '$_temp0';
  }

  @override
  String realmEchoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count echoes',
      one: '$count echo',
    );
    return '$_temp0';
  }

  @override
  String realmStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '$count story',
    );
    return '$_temp0';
  }

  @override
  String get realmContinueTheStory => 'Continue the story';

  @override
  String get realmEventsTooltip => 'Events';

  @override
  String get realmEchoesTooltip => 'Echoes';

  @override
  String get realmSealOptionTitle => 'Seal Realm (Archive)';

  @override
  String get realmSealOptionSubtitle =>
      'Preserve your story but hide it from active realms';

  @override
  String get realmDestroyOptionTitle => 'Destroy Realm (Delete)';

  @override
  String get realmDestroyOptionSubtitle =>
      'Permanently erase this realm and all its echoes';

  @override
  String get realmDestroyDialogTitle => 'Destroy This Realm?';

  @override
  String get realmDestroyDialogBody =>
      'This will permanently delete your realm and all its history, memories, and echoes. This action cannot be undone.';

  @override
  String get realmDestroyDialogKeep => 'Keep Realm';

  @override
  String get realmDestroyDialogConfirm => 'Destroy Forever';

  @override
  String get realmPlaythroughsLoadError => 'Could not load these playthroughs.';

  @override
  String get realmPlaythroughsDefaultTitle => 'Your stories';

  @override
  String get realmBeginNewStory => 'Begin a new story';

  @override
  String get realmPlaythroughsErrorTitle => 'Could not reach your stories';

  @override
  String get realmPlaythroughsEmptyEyebrow => 'UNWRITTEN CHAPTER';

  @override
  String get realmPlaythroughsEmptyTitle => 'No stories in this realm yet';

  @override
  String get realmPlaythroughsEmptyMessage =>
      'Begin a fresh playthrough and this realm will keep every chapter here.';

  @override
  String get realmBeginAStory => 'Begin a story';

  @override
  String get realmPickUpWhereLeftOff => 'Pick up where you left off';

  @override
  String realmStoriesInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories in progress',
      one: '$count story in progress',
    );
    return '$_temp0';
  }

  @override
  String get realmArchiveError => 'Could not archive that playthrough.';

  @override
  String get realmDeleteError => 'Could not delete that playthrough.';

  @override
  String realmStoryNumber(int index) {
    return 'Story $index';
  }

  @override
  String realmTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '$count turn',
    );
    return '$_temp0';
  }

  @override
  String get realmSealStoryTitle => 'Seal this story';

  @override
  String get realmSealStorySubtitle => 'Hide it from your active realms';

  @override
  String get realmDestroyStoryTitle => 'Destroy this story';

  @override
  String get realmDestroyStorySubtitle => 'Erase it and all its echoes forever';

  @override
  String get realmDestroyStoryDialogTitle => 'Destroy this story?';

  @override
  String get realmDestroyStoryDialogBody =>
      'This will permanently erase this story and everything that happened in it.';

  @override
  String get realmKeepIt => 'Keep it';

  @override
  String get realmDestroyForever => 'Destroy forever';

  @override
  String get realmEnterError => 'Could not enter that realm.';

  @override
  String get realmPersonaSheetTitle => 'Who enters this story?';

  @override
  String get realmPersonaSheetSubtitle =>
      'A persona is who you are when you cross over — a name, a history, a way of being.';

  @override
  String get realmPersonaSheetHeading => 'YOUR PERSONAS';

  @override
  String get realmContinueWithoutPersona => 'Continue without one';

  @override
  String get realmCreatePersona => 'Create one';

  @override
  String get realmContinueSheetTitle => 'You\'ve wandered here before';

  @override
  String realmContinueSheetMultiple(String worldTitle) {
    return 'Your stories in $worldTitle are waiting. Pick one up or begin anew.';
  }

  @override
  String realmContinueSheetSingle(String worldTitle) {
    return 'Your story in $worldTitle awaits. Continue where you left off, or begin a fresh journey.';
  }

  @override
  String get realmBeginAnew => 'Begin anew';

  @override
  String realmLastVisited(String time) {
    return 'Last visited $time';
  }

  @override
  String get realmReadyToContinue => 'Ready to continue';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSubtitle => 'Find worlds and characters';

  @override
  String get exploreSearchTooltip => 'Search Explore';

  @override
  String get exploreSearchHint => 'Search worlds and characters';

  @override
  String get exploreLoadError => 'Could not load worlds.';

  @override
  String get exploreClear => 'Clear';

  @override
  String get exploreTabForYou => 'For You';

  @override
  String get exploreTabGroupChats => 'Group chats';

  @override
  String get exploreFilterTooltip => 'Filter Explore';

  @override
  String get exploreGroupEmptyEyebrow => 'GATHERING';

  @override
  String get exploreNoMatchesTitle => 'No matches found';

  @override
  String get exploreNoGroupsTitle => 'No group chats in view';

  @override
  String get exploreNoGroupsSearchMessage =>
      'Try adjusting your search terms to uncover more group chats.';

  @override
  String get exploreNoGroupsMessage =>
      'New group chats are always being forged. Check back soon.';

  @override
  String get exploreErrorTitle => 'Could not reach the realm';

  @override
  String get exploreEmptyEyebrow => 'ARCHIVE';

  @override
  String get exploreNoWorldsTitle => 'No worlds in view';

  @override
  String get exploreNoWorldsSearchMessage =>
      'Try adjusting your filters or search terms to uncover more realms.';

  @override
  String get exploreNoWorldsMessage =>
      'Try another shelf or return soon—new realms are always being forged.';

  @override
  String get exploreClearFilters => 'Clear filters';

  @override
  String get exploreShowEverything => 'Show everything';

  @override
  String get exploreKindCharacter => 'Character';

  @override
  String get exploreKindSentient => 'Led by a soul';

  @override
  String get exploreKindWorld => 'World';

  @override
  String get exploreFiltersTitle => 'Filters';

  @override
  String get exploreFilterCloseTooltip => 'Close';

  @override
  String get exploreFilterShowHeading => 'SHOW';

  @override
  String get exploreFilterAll => 'All';

  @override
  String get exploreFilterWorlds => 'Worlds';

  @override
  String get exploreFilterCharacters => 'Characters';

  @override
  String get exploreFilterInterestsHeading => 'INTERESTS';

  @override
  String exploreFilterInterestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interests',
      one: '$count interest',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilterSortHeading => 'SORT';

  @override
  String get exploreFilterNewest => 'Newest';

  @override
  String get exploreFilterApply => 'Apply';

  @override
  String get exploreBrowseTitle => 'Explore Worlds';

  @override
  String get exploreBrowseSubtitle => 'Choose your next adventure';

  @override
  String get exploreBrowseSearchHint => 'Search for a world...';

  @override
  String get exploreBrowseErrorTitle => 'Could not reach Everlore';

  @override
  String get exploreBrowseEmptyCharEyebrow => 'CHARACTER FORGE';

  @override
  String get exploreBrowseEmptyEyebrow => 'EXPLORE';

  @override
  String get exploreBrowseEmptyCharTitle => 'No characters here yet';

  @override
  String get exploreBrowseEmptySearchTitle => 'Nothing answered that search';

  @override
  String get exploreBrowseEmptyCharMessage =>
      'Create a character to give this shelf its first voice.';

  @override
  String get exploreBrowseEmptySearchMessage =>
      'Try a different phrase, or clear the search to see every realm.';

  @override
  String get exploreBrowseCreateCharacter => 'Create character';

  @override
  String exploreBrowseCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count CHARACTERS',
      one: '$count CHARACTER',
    );
    return '$_temp0';
  }

  @override
  String exploreBrowseWorldsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count WORLDS FOUND',
      one: '$count WORLD FOUND',
    );
    return '$_temp0';
  }

  @override
  String get worldFallbackTitle => 'this world';

  @override
  String get worldNotFoundAppBar => 'World Not Found';

  @override
  String get worldNotFoundEyebrow => 'LOST REALM';

  @override
  String get worldNotFoundTitle => 'This world is beyond the veil';

  @override
  String get worldNotFoundMessage =>
      'It may have been moved or withdrawn. Return to the shelves to find another story.';

  @override
  String get worldReportOrHideTooltip => 'Report or hide this world';

  @override
  String get worldBadgeCharacterStory => 'Character Story';

  @override
  String get worldBadgeLedByOneSoul => 'Led by one soul';

  @override
  String get worldBadgeToldByNarrator => 'Told by a narrator';

  @override
  String get worldWhatAwaits => 'WHAT AWAITS';

  @override
  String get worldAtAGlance => 'WORLD AT A GLANCE';

  @override
  String get worldFactCharacterFirst => 'Character-first story';

  @override
  String get worldFactFullWorldLead => 'Full world · lead character';

  @override
  String get worldFactFullWorldNarrator => 'Full world · neutral narrator';

  @override
  String get worldFactOpenEnded => 'Open-ended story';

  @override
  String get worldFactChoicesShapePath => 'Choices shape the path';

  @override
  String worldStoryThreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count story threads',
      one: '$count story thread',
    );
    return '$_temp0';
  }

  @override
  String get worldFromGuide => 'FROM THE WORLD GUIDE';

  @override
  String get worldWhereYouBegin => 'WHERE YOU BEGIN';

  @override
  String get worldKindsOfScenes => 'KINDS OF SCENES';

  @override
  String get worldEnterCta => 'ENTER THIS WORLD';

  @override
  String get worldDefaultInvitation =>
      'Begin a realm and let your choices reveal what this world has in store.';

  @override
  String get worldScopeCharacter =>
      'A focused character-first story. Their backstory can naturally bring supporting characters and scenes into play.';

  @override
  String get worldScopeSentient =>
      'A whole world, guided by one character, with room for lore, company, and the scenes you walk.';

  @override
  String get worldScopeGameMaster =>
      'A whole world, told by a narrator who is not one of its people.';

  @override
  String get appLanguageOfferTitle => 'Everlore speaks more languages';

  @override
  String get appLanguageOfferBody =>
      'The app is available in these languages. Pick the one you like; you can change it any time in Profile → Language. Your stories stay as they are.';

  @override
  String get storyLanguageOfferQuestion => 'Prefer to play in English?';

  @override
  String get storyLanguageOfferAccept => 'Yes';

  @override
  String get storyLanguageOfferDecline => 'Not now';

  @override
  String get groupLanguageOfferQuestion => 'Prefer to chat in English?';

  @override
  String get playAdvanceTimeTooltip => 'Let time pass';

  @override
  String get playAdvanceTimeTitle => 'LET TIME PASS';

  @override
  String get playAdvanceTimeSubtitle =>
      'The world lives on while you are silent.';

  @override
  String get playAdvanceTimeQuietMoment => 'A quiet moment passes';

  @override
  String get playAdvanceTimeHours => 'Hours slip by';

  @override
  String get playAdvanceTimeDay => 'A day passes';

  @override
  String get playAdvanceTimeDays => 'Days drift past';

  @override
  String get playAdvanceTimeSeason => 'A season turns';

  @override
  String get playMediaMenuPictureThis => 'Picture this';

  @override
  String get playMediaMenuFilmThis => 'Film this';

  @override
  String get playMenuDismissLabel => 'Dismiss';

  @override
  String get playBondTrust => 'Trust';

  @override
  String get playBondAffection => 'Affection';

  @override
  String get playBondFear => 'Fear';

  @override
  String get playBondRivalry => 'Rivalry';

  @override
  String playBondLatestSummary(
    String meter,
    String stage,
    String delta,
    String evidence,
  ) {
    return '$meter is $stage · $delta · “$evidence”';
  }

  @override
  String get playBondStageUnafraid => 'unafraid';

  @override
  String get playBondStageUneasy => 'uneasy';

  @override
  String get playBondStageWary => 'wary';

  @override
  String get playBondStageAfraid => 'afraid';

  @override
  String get playBondStageTerrified => 'terrified';

  @override
  String get playBondStageUncompetitive => 'uncompetitive';

  @override
  String get playBondStageWatchful => 'watchful';

  @override
  String get playBondStageCompetitive => 'competitive';

  @override
  String get playBondStageHostile => 'hostile';

  @override
  String get playBondStageConsumedByRivalry => 'consumed by rivalry';

  @override
  String get playBondStageClosedOff => 'closed off';

  @override
  String get playBondStageGuarded => 'guarded';

  @override
  String get playBondStageReserved => 'reserved';

  @override
  String get playBondStageTentative => 'tentative';

  @override
  String get playBondStageTrusting => 'trusting';

  @override
  String get playBondStageWarm => 'warm';

  @override
  String get playBondStageDeeplyLoyal => 'deeply loyal';

  @override
  String get playBondStageDeeplyAttached => 'deeply attached';

  @override
  String get playLanguageOfferSemantics => 'Story language suggestion';

  @override
  String get playMilestoneEyebrow => 'A PAGE TURNS';

  @override
  String get playReweavingTurn => 'Re-weaving this turn';

  @override
  String get playWorldIsWeaving => 'The world is weaving';

  @override
  String get playTimePasses => 'TIME PASSES';

  @override
  String playTimePassesWithLabel(String label) {
    return 'TIME PASSES — $label';
  }

  @override
  String get playFateStirs => '✦ fate stirs ✦';

  @override
  String get playTraveledFallback => 'Traveled';

  @override
  String get playContinueTurnTooltip => 'Let the story continue on its own';

  @override
  String get playReplayButton => 'Replay';

  @override
  String get playCopiedNotice => 'Copied';

  @override
  String get playCopyButton => 'Copy';

  @override
  String get playMediaTooltip => 'Picture or film this moment';

  @override
  String get playMediaButton => 'Media';

  @override
  String get playAiDisclaimer =>
      'Everlore is A.I. — stories are imagined, not real.';

  @override
  String get playReconnecting => 'Reconnecting…';

  @override
  String get playHintStoryUnfolds => 'The story unfolds…';

  @override
  String get playHintSendingWhenSettled => 'Sending when this scene settles…';

  @override
  String get playHintSceneSettling =>
      'You can reply — the scene is still settling.';

  @override
  String get playHintWhatNow => 'What now?';

  @override
  String get playHintWhatDoYouDo => 'What do you do?';

  @override
  String get playNarrationMarkerTooltip => 'Wrap selection in *action* markers';

  @override
  String get playReminderTitle => 'Want a nudge when your story\'s waiting?';

  @override
  String get playReminderBody =>
      'We\'ll let you know now and then, never at night.';

  @override
  String get playReminderAccept => 'Yes, remind me';

  @override
  String get playReminderDecline => 'Not now';

  @override
  String get playStarterPickDifferent => 'Pick a different story';

  @override
  String get timelineTitle => 'Story Timeline';

  @override
  String get timelineSubtitle => 'The landmarks your story has crossed.';

  @override
  String get timelineEmpty =>
      'No landmarks yet — vows, first kisses, victories and betrayals will be sealed here as your story turns.';

  @override
  String get timelineOpenChronicle => 'Open full Chronicle';

  @override
  String timelineTurnLabel(int sequence) {
    return 'Turn $sequence';
  }

  @override
  String get inkRestsTitle => 'The Ink Rests';

  @override
  String get inkRestsBody =>
      'Your story has run long today, and the quill needs a moment. Everything you\'ve written is kept exactly where you left it.';

  @override
  String inkRestsContinuesAt(String time) {
    return 'Your tale continues at $time';
  }

  @override
  String get inkRestsBackToWorlds => 'Back to my worlds';

  @override
  String get inkReserveBarrierLabel => 'Story Ink reserve';

  @override
  String get inkReserveEmpty => 'Your reserve is empty';

  @override
  String get inkReserveTitle => 'The Ink Runs Low';

  @override
  String get inkReserveBody =>
      'Every realm pauses between chapters. Restore your Story Ink when you are ready, and this moment will be waiting.';

  @override
  String get inkReserveRestoreCta => 'RESTORE STORY INK';

  @override
  String get inkReserveReturnCta => 'Return to the scene';

  @override
  String get playRealmStatus => 'REALM STATUS';

  @override
  String playStatRange(int min, int max) {
    return 'Range: $min–$max';
  }

  @override
  String get worldActionsTooltip => 'World actions';

  @override
  String get worldActionsTitle => 'WORLD ACTIONS';

  @override
  String get worldActionsSubtitle => 'Make the change. The story follows.';

  @override
  String get worldActionsContinueTitle => 'Continue story';

  @override
  String get worldActionsContinueSubtitle => 'Let the present moment unfold';

  @override
  String get worldActionsLetTimePass => 'LET TIME PASS';

  @override
  String get worldActionsTimeLaterToday => 'Later today';

  @override
  String get worldActionsTimeTomorrow => 'Tomorrow';

  @override
  String get worldActionsTimeFewDays => 'A few days';

  @override
  String get worldActionsTimeNextSeason => 'Next season';

  @override
  String get worldActionsReviewDetailsHeading => 'REVIEW STORY DETAILS';

  @override
  String worldActionsReviewDetailsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review story details',
      one: 'Review story detail',
    );
    return '$_temp0';
  }

  @override
  String worldActionsDetailsAwait(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count details await your decision',
      one: '$count detail awaits your decision',
    );
    return '$_temp0';
  }

  @override
  String get worldActionsMakeChangeHeading => 'MAKE A DELIBERATE CHANGE';

  @override
  String get worldActionsTravelTitle => 'Travel to…';

  @override
  String get worldActionsTravelSubtitle => 'Choose a destination and who comes';

  @override
  String get worldActionsRelationshipTitle => 'Set a relationship';

  @override
  String get worldActionsRelationshipSubtitle =>
      'Confirm or correct story canon';

  @override
  String get worldActionsReviewSubtitle =>
      'Nothing becomes canon until you confirm it.';

  @override
  String get worldActionsPossibleRelationshipTitle => 'POSSIBLE RELATIONSHIP';

  @override
  String worldActionsMayBeRelationSentence(String name, String relation) {
    return '$name may be your $relation.';
  }

  @override
  String get worldActionsStoryEvidence => 'STORY EVIDENCE';

  @override
  String get worldActionsRelationToYou => 'RELATION TO YOU';

  @override
  String get worldActionsChooseRelationshipHint => 'Choose relationship';

  @override
  String get worldActionsConfirmRelationship => 'Confirm relationship';

  @override
  String get worldActionsNotRelated => 'Not related';

  @override
  String get worldActionsNotNow => 'Not now';

  @override
  String get worldActionsThisIdentityFallback => 'this identity';

  @override
  String get worldActionsPossibleSamePersonTitle => 'POSSIBLE SAME PERSON';

  @override
  String get worldActionsPossibleNameRevealTitle => 'POSSIBLE NAME REVEAL';

  @override
  String get worldActionsPossibleSamePersonSubtitle =>
      'Nothing is merged until you confirm it.';

  @override
  String get worldActionsPossibleNameRevealSubtitle =>
      'The old name stays as an alias if you confirm it.';

  @override
  String worldActionsSamePersonSentence(String character, String other) {
    return '$character and $other may be the same person.';
  }

  @override
  String worldActionsNameRevealSentence(String character, String revealed) {
    return '$character may actually be $revealed.';
  }

  @override
  String get worldActionsMergeIdentities => 'Merge identities';

  @override
  String get worldActionsConfirmNameReveal => 'Confirm name reveal';

  @override
  String worldActionsIdentityMergedNotice(String character, String revealed) {
    return 'Identity merged — $character is $revealed.';
  }

  @override
  String worldActionsNameRevealedNotice(String character, String revealed) {
    return 'Name revealed — $character is $revealed.';
  }

  @override
  String get worldActionsKeepSeparate => 'Keep separate';

  @override
  String get worldActionsPossibleRetconTitle => 'POSSIBLE FAMILY RETCON';

  @override
  String get worldActionsPossibleRetconSubtitle =>
      'This changes structural canon only if you confirm it.';

  @override
  String worldActionsRetconQuestion(String character, String relation) {
    return 'Mark $character as not your $relation?';
  }

  @override
  String get worldActionsConfirmRetcon => 'Confirm retcon';

  @override
  String worldActionsRetconNotice(String character, String relation) {
    return 'Family canon updated — $character is no longer your $relation.';
  }

  @override
  String get worldActionsKeepCanon => 'Keep canon';

  @override
  String get worldActionsPlanJourneyTitle => 'PLAN A JOURNEY';

  @override
  String get worldActionsPlanJourneySubtitle =>
      'Your selection becomes the world state.';

  @override
  String get worldActionsWhereGoing => 'WHERE ARE YOU GOING?';

  @override
  String get worldActionsDestinationHint => 'Name a known or new destination';

  @override
  String get worldActionsKnownDestinations => 'KNOWN DESTINATIONS';

  @override
  String get worldActionsKnownDestinationsHint =>
      'Choose a place already in this world, or name somewhere new.';

  @override
  String get worldActionsWhoTravels => 'WHO TRAVELS WITH YOU?';

  @override
  String get worldActionsTravelSolo =>
      'Just you — everyone else remains behind.';

  @override
  String worldActionsTravelCompanions(String names) {
    return '$names will travel with you.';
  }

  @override
  String get worldActionsNoOneInScene =>
      'No one else is in this scene to travel with you.';

  @override
  String get worldActionsHowMuchTime => 'HOW MUCH TIME PASSES?';

  @override
  String get worldActionsNoStatedSkip => 'No stated skip';

  @override
  String get worldActionsChooseDestinationCta => 'Choose a destination';

  @override
  String get worldActionsBeginJourneyCta => 'Begin journey';

  @override
  String get worldActionsSetRelationshipHeading => 'SET A RELATIONSHIP';

  @override
  String get worldActionsSetRelationshipSubtitle =>
      'This writes confirmed story canon.';

  @override
  String get worldActionsNoCharactersForRelation =>
      'Meet or establish a character before setting a relationship.';

  @override
  String get worldActionsCharacterLabel => 'CHARACTER';

  @override
  String get worldActionsNameCharacterHint => 'Name this character';

  @override
  String get worldActionsChooseCharacterTooltip =>
      'Choose established character';

  @override
  String get worldActionsRenameCharacterHint =>
      'Type to rename this character, or use the arrow to choose another.';

  @override
  String worldActionsRenameCharacterNotice(String name) {
    return 'Saving renames $name and keeps their story ties intact.';
  }

  @override
  String get worldActionsReplaceRelationTitle =>
      'Replace an existing relationship';

  @override
  String get worldActionsReplaceRelationSubtitle =>
      'Choose the earlier relation to remove before saving this one.';

  @override
  String get worldActionsReplaceLabel => 'REPLACE';

  @override
  String get worldActionsChooseEarlierRelationHint =>
      'Choose earlier relationship';

  @override
  String get worldActionsCorrectRelationship => 'Correct relationship';

  @override
  String get worldActionsSomeoneElseFallback => 'someone else';

  @override
  String get worldActionsAnotherCharacterFallback => 'another character';

  @override
  String worldActionsCandidateRenameTitle(String character, String proposed) {
    return '$character may actually be $proposed';
  }

  @override
  String worldActionsCandidateMergeTitle(String character, String other) {
    return '$character and $other may be the same person';
  }

  @override
  String worldActionsCandidateRetconTitle(String character, String relation) {
    return '$character may not be your $relation';
  }

  @override
  String worldActionsCandidateRelationTitle(String character, String relation) {
    return '$character may be your $relation';
  }

  @override
  String worldActionsRelationUpdatedNotice(String character, String relation) {
    return 'Relationship updated — $character is your $relation.';
  }

  @override
  String worldActionsRelationConfirmedNotice(
    String character,
    String relation,
  ) {
    return 'Relationship confirmed — $character is your $relation.';
  }

  @override
  String get worldActionsBackTooltip => 'Back to world actions';

  @override
  String get realmScreenEmptyEyebrow => 'REALM MAP';

  @override
  String get realmScreenEmptyTitle => 'This realm is waiting';

  @override
  String get realmScreenEmptyMessage =>
      'Open a realm from its story to see its living details.';

  @override
  String realmScreenYourRealmScene(String scene) {
    return 'YOUR REALM · $scene';
  }

  @override
  String get realmScreenEnterTheTomes => 'ENTER THE TOMES';

  @override
  String get realmScreenChronicleOverviewTitle => 'Chronicle overview';

  @override
  String get realmScreenChronicleOverviewSubtitle =>
      'Your story so far, current place, and what matters now.';

  @override
  String get realmScreenStoryTimelineTitle => 'Story timeline';

  @override
  String get realmScreenStoryTimelineSubtitle =>
      'Read, revisit, and manage the turns that led here.';

  @override
  String get realmScreenPeopleBondsTitle => 'People & bonds';

  @override
  String get realmScreenPeopleBondsEmpty =>
      'The cast will gather here as the story unfolds.';

  @override
  String realmScreenPeopleBondsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count known characters and their evolving bonds.',
      one: '$count known character and their evolving bonds.',
    );
    return '$_temp0';
  }

  @override
  String get realmScreenWorldAtlasTitle => 'World atlas';

  @override
  String get realmScreenWorldAtlasSubtitle =>
      'Places, time, and the shape of the world you have discovered.';

  @override
  String get realmScreenEchoArchiveTitle => 'Echo archive';

  @override
  String get realmScreenEchoArchiveEmpty =>
      'Kept moments will be gathered here.';

  @override
  String get realmScreenEchoArchiveSubtitle =>
      'Search, revisit, and tend the moments worth keeping.';

  @override
  String get realmScreenThisPlaythrough => 'THIS PLAYTHROUGH';

  @override
  String get realmScreenNarrationLabel => 'Narration';

  @override
  String get realmScreenReplyLengthLabel => 'Reply length';

  @override
  String get realmScreenModeLabel => 'Mode';

  @override
  String get realmScreenManagePlaythrough => 'MANAGE THIS PLAYTHROUGH';

  @override
  String get realmScreenResetTitle => 'Reset this playthrough';

  @override
  String get realmScreenResetSubtitle =>
      'Return to the opening line while keeping the world.';

  @override
  String get realmScreenDeleteTitle => 'Delete this playthrough';

  @override
  String realmScreenStatTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TURNS',
      one: 'TURN',
    );
    return '$_temp0';
  }

  @override
  String realmScreenStatPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PEOPLE',
      one: 'PERSON',
    );
    return '$_temp0';
  }

  @override
  String realmScreenStatEchoes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ECHOES',
      one: 'ECHO',
    );
    return '$_temp0';
  }

  @override
  String get playTurnMenuReplay => 'Replay response';

  @override
  String get playTurnMenuCopy => 'Copy response';

  @override
  String get playTurnMenuEdit => 'Edit response';

  @override
  String get playTurnMenuReport => 'Report';

  @override
  String get playTurnMenuRewind => 'Rewind to here';

  @override
  String get playMomentRewrittenNotice =>
      'That moment was rewritten. Here\'s where the story stands.';

  @override
  String get playBondChoicePlaysOut => 'Your choice plays out in the story.';

  @override
  String playBondApproach(String name) {
    return 'Approach $name';
  }

  @override
  String playBondCheckIn(String name) {
    return 'Check in with $name';
  }

  @override
  String playBondSeekOut(String name) {
    return 'Seek out $name';
  }

  @override
  String playBondWhatRemembersOfYou(String name) {
    return 'What $name remembers of you';
  }

  @override
  String playBondWhatRemembersTitle(String name) {
    return 'What $name remembers';
  }

  @override
  String get playBondMemoriesEmpty =>
      'Nothing yet — your story together is still unwritten.';

  @override
  String playEntityMemoriesEmpty(String name) {
    return 'The story has not marked $name yet.';
  }

  @override
  String get playCloseSceneSettingsLabel => 'Close scene settings';

  @override
  String get playPovFirstPerson => 'First person';

  @override
  String get playPovThirdPerson => 'Third person';

  @override
  String playSettingsAppliedNotice(String summary) {
    return '$summary — applies from your next message.';
  }

  @override
  String playFocusOnNotice(String name) {
    return 'Now focusing on $name — applies from your next message.';
  }

  @override
  String get playFocusUpdatedNotice =>
      'Focus updated — applies from your next message.';

  @override
  String get playFocusClearedNotice =>
      'Focus cleared — applies from your next message.';

  @override
  String get playCancel => 'Cancel';

  @override
  String get playResetDialogTitle => 'Reset this playthrough?';

  @override
  String get playResetDialogBody =>
      'The entire story, its memories, and everything that happened will be wiped, and it will start over from the opening line. The world and character themselves are kept. This cannot be undone.';

  @override
  String get playResetConfirm => 'Reset';

  @override
  String get playResetSuccessNotice =>
      'Chat reset — starting over from the beginning.';

  @override
  String get playDeleteDialogTitle => 'Delete this playthrough?';

  @override
  String get playDeleteDialogBody =>
      'This playthrough, its entire story, and all its memories will be permanently deleted. This cannot be undone.';

  @override
  String get playDeleteConfirm => 'Delete';

  @override
  String get playDeleteErrorNotice =>
      'Could not delete this playthrough. Try again.';

  @override
  String get playEditTurnTitle => 'Edit this turn';

  @override
  String get playEditTurnHint => 'Rewrite this passage...';

  @override
  String get playEditTurnSave => 'Save edit';

  @override
  String get playRewindDialogTitle => 'Rewind the tale?';

  @override
  String get playRewindDialogBody =>
      'This turn and everything after it will be permanently removed, and the world will roll back to this point. This cannot be undone.';

  @override
  String get playRewindConfirm => 'Rewind';

  @override
  String get playSceneSettingsTooltip => 'Scene settings';

  @override
  String get playWeavingOptions => 'Weaving your options…';

  @override
  String get playUnfurlingChapters => 'Unfurling earlier chapters…';

  @override
  String playLoadEarlierChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Load earlier chapters ($count turns)',
      one: 'Load earlier chapters ($count turn)',
    );
    return '$_temp0';
  }

  @override
  String get playLoadEarlierChapters => 'Load earlier chapters';

  @override
  String get playRealmMenuTitle => 'Realm Menu';

  @override
  String get playRealmMenuSubtitle =>
      'Chronicle, cast, and how this story flows.';

  @override
  String get playRealmMenuChronicleTitle => 'Chronicle';

  @override
  String get playRealmMenuChronicleSubtitle => 'Read every turn in this story.';

  @override
  String get playRealmMenuCastTitle => 'Characters & You';

  @override
  String get playRealmMenuCastSubtitle =>
      'View the cast and edit your protagonist.';

  @override
  String get playSceneSettingsTitle => 'Scene Settings';

  @override
  String get playRealmMenuSettingsSubtitle =>
      'Voice, length, and narration style.';

  @override
  String get playConnected => 'Connected';

  @override
  String get playOpeningTome => 'Opening the tome…';

  @override
  String get playRewindingToTurn => 'Rewinding to this turn…';

  @override
  String get playEmptyTitle => 'Your Tale Awaits';

  @override
  String get playEmptySubtitle => 'The story begins with your first words.';

  @override
  String get playSceneSettingsEyebrow => 'YOUR NARRATIVE';

  @override
  String get playSettingsNarrationLabel => 'NARRATION';

  @override
  String get playSettingsModeLabel => 'MODE';

  @override
  String get playSettingsArdentBlurb =>
      'Ardent turns up the passion. Mature scenes appear only in mature worlds, and only if you\'ve allowed mature content in your settings.';

  @override
  String get playSettingsVoiceLabel => 'NARRATIVE VOICE';

  @override
  String playSettingsWorldDefaultVoice(String voice) {
    return 'World default — $voice';
  }

  @override
  String get playSettingsNeutralVoice => 'Neutral / no voice preset';

  @override
  String get playSettingsWorldDefaultBlurb =>
      'Uses this world\'s authored voice. Your choice affects only this save.';

  @override
  String get playSettingsToneLabel => 'NARRATION TONE';

  @override
  String get playSettingsPersonaLabel => 'YOUR PERSONA';

  @override
  String get playSettingsManage => 'Manage';

  @override
  String get playSettingsPersonaNone => 'None';

  @override
  String get playSettingsPersonaBlurb =>
      'This is who you are when you step in. Changing it later does not rewrite what has already been told.';

  @override
  String get playSettingsReplyLengthLabel => 'REPLY LENGTH';

  @override
  String get playSettingsStoryLanguageLabel => 'STORY LANGUAGE';

  @override
  String get playSettingsStoryLanguageBlurb =>
      'Replies from your next message are in this language.';

  @override
  String get playSettingsSaving => 'Saving settings…';

  @override
  String get playSettingsApplyChanges => 'Apply changes';

  @override
  String get playSettingsNoChanges => 'No changes';

  @override
  String get playManagePlaythroughTitle => 'Manage this playthrough';

  @override
  String get playManagePlaythroughSubtitle => 'Reset it or remove it entirely';

  @override
  String get playManageResetSubtitle => 'Start again from the opening line.';

  @override
  String get playManageDeleteSubtitle => 'Permanently remove this playthrough.';

  @override
  String get playThoughtsTitle => 'You & the Cast';

  @override
  String get playThoughtsSentientSubtitle =>
      'Private attitudes and inner thoughts inferred from the story. These are not spoken dialogue.';

  @override
  String get playThoughtsGmSubtitle =>
      'Your protagonist is kept separate from the people you meet. Edit your own card with the pencil icon. Private thoughts are inferred from the story, not spoken dialogue.';

  @override
  String get playThoughtsClearFocus => 'Clear focus';

  @override
  String get playThoughtsEmpty =>
      'No side-character profiles yet. Keep playing and the codex will build itself.';

  @override
  String get playThoughtsMainCharacter => 'Main character';

  @override
  String get playThoughtsYourProtagonist => 'Your protagonist';

  @override
  String get playThoughtsPeople => 'People';

  @override
  String get playPresenceHereNow => 'Here now';

  @override
  String get playPresenceElsewhere => 'Elsewhere';

  @override
  String get playThoughtsMainCharacterBadge => 'MAIN CHARACTER';

  @override
  String get playThoughtsYouBadge => 'YOU';

  @override
  String playThoughtsTowardYou(String disposition) {
    return 'Toward you: $disposition';
  }

  @override
  String get playThoughtsActTooltip => 'Act';

  @override
  String get playThoughtsEditTooltip => 'Edit';

  @override
  String get playThoughtsFocused => 'Focused';

  @override
  String get playThoughtsFocus => 'Focus';

  @override
  String get playRetry => 'Retry';

  @override
  String get playProtagonistTitle => 'Who are you in this world?';

  @override
  String get playProtagonistSubtitle =>
      'Name your character — the world will remember you and the story will revolve around your journey.';

  @override
  String get playProtagonistReturnAs => 'RETURN AS';

  @override
  String get playProtagonistReturnAsSubtitle =>
      'Copies a protagonist from another playthrough of this world. Their stories stay separate.';

  @override
  String get playProtagonistBringingForward => 'Bringing them forward…';

  @override
  String get playProtagonistOrCreateNew => 'OR CREATE SOMEONE NEW';

  @override
  String get playProtagonistNameHint => 'Your name (e.g. Kael, Aria…)';

  @override
  String get playProtagonistIdentityHint =>
      'Optional: who are you? (a wandering knight…)';

  @override
  String get playProtagonistSkip => 'Skip';

  @override
  String get playProtagonistBegin => 'Begin';

  @override
  String get playEditProtagonistTitle => 'Edit Protagonist';

  @override
  String get playEditCharacterTitle => 'Edit Character';

  @override
  String get playEditCharacterSubtitle =>
      'Your edits are canon — the story honors them next turn. Removing a fact also lets go of echoes that only existed because of it.';

  @override
  String get playEditFieldName => 'Name';

  @override
  String get playEditFieldRole => 'Role';

  @override
  String get playEditFieldAppearance => 'Appearance';

  @override
  String get playEditFieldPersona => 'Persona';

  @override
  String get playEditFieldFacts => 'Facts (one per line)';

  @override
  String get playEditFieldCurrentState => 'Current state (one per line)';

  @override
  String get playEditFieldTowardYou => 'How they stand toward you';

  @override
  String get playEditFieldHiddenThought => 'What they do not say';

  @override
  String get playSave => 'Save';

  @override
  String get relativeTimeYesterday => 'yesterday';

  @override
  String relativeTimeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}mo ago',
    );
    return '$_temp0';
  }

  @override
  String get tomeTitle => 'Lore Tome';

  @override
  String get tomeTabOverview => 'Overview';

  @override
  String get tomeTabStory => 'Story';

  @override
  String get tomeTabArchive => 'Archive';

  @override
  String get tomeSwitchBonds => 'Bonds';

  @override
  String get tomeSwitchThreads => 'Threads';

  @override
  String get tomeSwitchPlaces => 'Places';

  @override
  String get tomeSwitchAlmanac => 'Almanac';

  @override
  String get tomeEmptyEyebrow => 'CHRONICLE';

  @override
  String get tomeTimelineEmptyTitle => 'No story yet';

  @override
  String get tomeTimelineEmptySubtitle =>
      'Your adventures will be recorded here.';

  @override
  String get tomeAlmanacEmptyTitle => 'No almanac yet';

  @override
  String get tomeAlmanacEmptySubtitle =>
      'The days of your story will be charted here.';

  @override
  String get tomePlacesEmptyTitle => 'No places yet';

  @override
  String get tomePlacesEmptySubtitle =>
      'The places your story visits will be remembered here.';

  @override
  String get tomeBondsEmptyTitle => 'No bonds yet';

  @override
  String get tomeBondsEmptySubtitle =>
      'Where others stand with you will be charted here.';

  @override
  String get tomeRecapEmptyTitle => 'No recap yet';

  @override
  String get tomeRecapEmptySubtitle =>
      'Your story so far will be gathered here.';

  @override
  String get tomeThreadsEmptyTitle => 'No threads yet';

  @override
  String get tomeThreadsEmptySubtitle =>
      'Promises, debts, and open questions will gather here.';

  @override
  String get tomeCharacterMemorySubtitle => 'What they remember about you';

  @override
  String get tomeCharacterMemoryEyebrow => 'REMEMBRANCE';

  @override
  String get tomeCharacterMemoryEmptyTitle => 'Their memories are still quiet';

  @override
  String get tomeCharacterMemoryError =>
      'Their memories stay their own for now.';

  @override
  String tomeCharacterMemoryEmpty(String name) {
    return '$name carries nothing of you yet.';
  }

  @override
  String get tomeMemoryUnresolvedChip => 'unresolved';

  @override
  String get tomeLocationJournalSubtitle => 'What happened here before';

  @override
  String get tomeLocationJournalEyebrow => 'PLACE MEMORY';

  @override
  String get tomeLocationJournalEmptyTitle => 'This place keeps its silence';

  @override
  String get tomeLocationJournalError => 'The place keeps its silence for now.';

  @override
  String get tomeLocationJournalEmpty => 'Nothing has been recorded here yet.';

  @override
  String get tomeLocationFactsHeading => 'WHAT IS TRUE OF THIS PLACE';

  @override
  String get tomeLocationCurrentStateHeading => 'HOW IT STANDS NOW';

  @override
  String get tomeLocationMemoriesHeading => 'WHAT THIS PLACE HOLDS';

  @override
  String get tomeLocationMomentsHeading => 'MOMENTS HERE';

  @override
  String get tomeAlmanacEyebrow => 'ALMANAC';

  @override
  String get tomeAlmanacNoDaysTitle => 'No days marked yet';

  @override
  String get tomeAlmanacNoDaysMessage =>
      'As your story unfolds, its days and turning points will be recorded here.';

  @override
  String get tomeAlmanacUnrecordedTime => 'Unrecorded time';

  @override
  String get tomeAlmanacPresentMoment => 'PRESENT MOMENT';

  @override
  String get tomeAlmanacRealities => 'REALITIES';

  @override
  String get tomeAlmanacSwitchTitle => 'Step Into This Reality?';

  @override
  String tomeAlmanacSwitchBody(String branchName) {
    return 'Your story will continue along \"$branchName\". The path you are on now remains preserved, untouched.';
  }

  @override
  String get tomeAlmanacSwitchStay => 'Stay';

  @override
  String get tomeAlmanacSwitchConfirm => 'Cross Over';

  @override
  String tomeAlmanacTimePasses(String label) {
    return 'time passes — $label';
  }

  @override
  String get tomeBondsEyebrow => 'RELATIONSHIPS';

  @override
  String get tomeBondsFormingTitle => 'Bonds are still forming';

  @override
  String get tomeBondsFormingMessage =>
      'As you meet people and your choices matter to them, their feelings toward you will be charted here.';

  @override
  String get tomeBondsRepaint => 'Repaint';

  @override
  String get tomeBondsPassedBetween => 'WHAT PASSED BETWEEN YOU';

  @override
  String get tomePlacesEyebrow => 'LOCATION ATLAS';

  @override
  String get tomePlacesEmptyAtlasTitle => 'No places recorded yet';

  @override
  String get tomePlacesEmptyAtlasMessage =>
      'When your journey carries you somewhere new, each place will remember what happened there.';

  @override
  String get tomePlacesYouAreHere => 'YOU ARE HERE';

  @override
  String get tomePlacesNotVisited => 'Not yet visited';

  @override
  String tomePlacesMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moments',
      one: '$count moment',
    );
    return '$_temp0';
  }

  @override
  String get tomePlaceKindRegion => 'Region';

  @override
  String get tomePlaceKindSettlement => 'Settlement';

  @override
  String get tomePlaceKindBuilding => 'Building';

  @override
  String get tomePlaceKindArea => 'Area';

  @override
  String get tomePlaceKindRoom => 'Room';

  @override
  String get tomeRecapEyebrow => 'STORY SO FAR';

  @override
  String get tomeRecapBeginningTitle => 'The tale is just beginning';

  @override
  String get tomeRecapBeginningMessage =>
      'Once a few scenes have passed, a living recap will be waiting here whenever you return.';

  @override
  String get tomeRecapCardHeading => 'THE STORY SO FAR';

  @override
  String get tomeRecapStillHanging => 'STILL HANGING';

  @override
  String get tomeRecapWhereYouStand => 'WHERE YOU STAND';

  @override
  String get tomeRecapTrustLabel => 'trust';

  @override
  String get tomeRecapWarmthLabel => 'warmth';

  @override
  String get tomeThreadsEyebrow => 'OPEN THREADS';

  @override
  String get tomeThreadsEmptyListTitle => 'Nothing is hanging yet';

  @override
  String get tomeThreadsEmptyListMessage =>
      'Promises made, debts owed, and unanswered questions will gather here when the story gives them weight.';

  @override
  String get tomeThreadsUnresolvedHeading => 'STILL UNRESOLVED';

  @override
  String get tomeThreadsResolvedHeading => 'LAID TO REST';

  @override
  String get echoesEmptySearchTitle => 'No matching echoes';

  @override
  String get echoesEmptyTitle => 'No echoes yet';

  @override
  String get echoesEmptySearchSubtitle =>
      'Try a different search or clear the filters.';

  @override
  String get echoesEmptySubtitle =>
      'Memories from your journey will appear here.';

  @override
  String get echoesDeleteDialogTitle => 'Erase This Echo?';

  @override
  String get echoesDeleteDialogBody =>
      'This memory will be permanently forgotten and lost from the world.';

  @override
  String get echoesDeleteKeep => 'Keep';

  @override
  String get echoesDeleteConfirm => 'Erase';

  @override
  String get echoesSearchHint => 'Search echoes…';

  @override
  String get echoesFilterUnresolved => 'Unresolved';

  @override
  String get echoesFilterImportant => 'Important';

  @override
  String get echoesFilterRelationship => 'Relationship';

  @override
  String get echoesFilterPromise => 'Promise';

  @override
  String get echoesFilterObservation => 'Observation';

  @override
  String get echoesFilterEmotion => 'Emotion';

  @override
  String get echoesTypeBond => 'Bond';

  @override
  String get echoesTypeOath => 'Oath';

  @override
  String get echoesTypeLore => 'Lore';

  @override
  String get echoesTypeSight => 'Sight';

  @override
  String get echoesTypeFeeling => 'Feeling';

  @override
  String get echoesTypeSecret => 'Secret';

  @override
  String get echoesEditTitle => 'Edit Echo';

  @override
  String get echoesEditMemoryLabel => 'Memory';

  @override
  String get echoesEditMemoryHint => 'What was remembered...';

  @override
  String get echoesEditTypeLabel => 'Type';

  @override
  String get echoesEditImportanceLabel => 'Importance';

  @override
  String get echoesEditSave => 'Save Echo';

  @override
  String get echoesCardFaded => 'Faded — no longer active';

  @override
  String get keepsakesTitle => 'Keepsakes';

  @override
  String get keepsakesEndOfList => 'That\'s everything you\'ve kept.';

  @override
  String get keepsakesPictureAnother => 'Picture another moment';

  @override
  String get keepsakesPagingError => 'Couldn\'t reach the rest.';

  @override
  String get keepsakesTryAgain => 'Try again';

  @override
  String get keepsakesEmptyPicturesTitle => 'No pictures yet';

  @override
  String get keepsakesEmptyPicturesBody =>
      'No pictures yet. Long-press a moment and choose Picture this.';

  @override
  String get keepsakesEmptyFilmsTitle => 'No films yet';

  @override
  String get keepsakesEmptyFilmsBody =>
      'No films yet. Long-press a moment and choose Film this, or long-press a spoken line.';

  @override
  String get keepsakesEmptyFacesTitle => 'No faces yet';

  @override
  String get keepsakesEmptyFacesBody =>
      'No faces yet. They appear when you picture or film the people in your stories.';

  @override
  String get keepsakesEmptyAllTitle => 'Nothing kept yet';

  @override
  String get keepsakesShowAll => 'Show all';

  @override
  String get keepsakesEmptyWithSavesBody =>
      'Long-press any moment in a story to picture it or film it. What you make gathers here.';

  @override
  String get keepsakesOpenRealms => 'Open your realms';

  @override
  String get keepsakesEmptyNoSavesBody =>
      'Begin a story, then picture or film the moments worth keeping.';

  @override
  String get keepsakesFindWorld => 'Find a world';

  @override
  String get keepsakesErrorTitle => 'Out of reach';

  @override
  String get keepsakesErrorBody =>
      'Your keepsakes are out of reach. Check your connection and try again.';

  @override
  String get keepsakesFadedTile => 'This keepsake has faded';

  @override
  String get keepsakesRemoveTitle => 'Remove from Keepsakes';

  @override
  String get keepsakesRemoveBody =>
      'This hides this piece from your Keepsakes. It stays in your story.';

  @override
  String get keepsakesRemoveConfirm => 'Remove';

  @override
  String get keepsakesCaptionMore => 'more';

  @override
  String get keepsakesReturnToMoment => 'Return to this moment';

  @override
  String get keepsakesOpenTheirCard => 'Open their card';

  @override
  String get keepsakesStoryNoLongerHere => 'A story no longer here';

  @override
  String get keepsakesStoryFallback => 'A story';

  @override
  String get keepsakesFilterPictures => 'Pictures';

  @override
  String get keepsakesFilterFilms => 'Films';

  @override
  String get keepsakesFilterFaces => 'Faces';

  @override
  String get keepsakesFeedViewTooltip => 'Feed view';

  @override
  String get keepsakesGridViewTooltip => 'Grid view';

  @override
  String get personasTitle => 'Personas';

  @override
  String get personasSubtitleEmpty => 'Saved identities';

  @override
  String personasSavedIdentitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved identities',
    );
    return '$_temp0';
  }

  @override
  String get personasSearchLabel => 'Search personas';

  @override
  String get personasNewButton => 'New persona';

  @override
  String get personasLoadError => 'Could not load personas.';

  @override
  String get personasEmptySearch => 'No personas match that search.';

  @override
  String get personasEmpty => 'No personas yet.';

  @override
  String get personasCreateButton => 'Create persona';

  @override
  String get personasGiveFace => 'Give yourself a face';

  @override
  String get personasEmptyEyebrow => 'PERSONA VAULT';

  @override
  String get personasErrorEyebrow => 'CONNECTION LOST';

  @override
  String get personasEmptyTitle => 'Who will you become?';

  @override
  String get personasErrorTitle => 'Your personas are out of reach';

  @override
  String get personasEmptyMessage =>
      'Create a reusable identity for your journeys. Your name, voice, and story begin here.';

  @override
  String get personasEditorNewTitle => 'New Persona';

  @override
  String get personasEditorEditTitle => 'Edit Persona';

  @override
  String get personasEditorNewSubtitle =>
      'A reusable identity for your journeys.';

  @override
  String get personasEditorEditSubtitle =>
      'Refine the identity carried into your journeys.';

  @override
  String get personasFieldNameHint => 'The name you want to be known by';

  @override
  String get personasFieldIdentityLabel => 'IDENTITY';

  @override
  String get personasFieldAgeLabel => 'Age';

  @override
  String get personasFieldAgeHint => 'Optional · 13–120';

  @override
  String get personasFieldEssenceLabel => 'Persona essence';

  @override
  String get personasFieldEssenceHint =>
      'A few traits, a voice, or a past they carry.';

  @override
  String get personasFieldEssenceHelper =>
      'This helps a world recognize who you are.';

  @override
  String get personasFieldNotesLabel => 'Private notes';

  @override
  String get personasFieldNotesHint => 'Anything else you want remembered.';

  @override
  String get personasFieldNotesHelper =>
      'Optional details for future journeys.';

  @override
  String get personasEditorSaving => 'Saving persona…';

  @override
  String get personasEditorSave => 'Save persona';

  @override
  String get personasFieldRequired => 'REQUIRED';

  @override
  String get personasFieldOptional => 'OPTIONAL';

  @override
  String get mediaSpeaking => 'Speaking';

  @override
  String get mediaTakingShape => 'Taking shape…';

  @override
  String get mediaTapToTryAgain => 'Tap to try again';

  @override
  String get mediaViewerBarrierLabel => 'Media viewer';

  @override
  String get mediaSpokenHearIt => 'Hear it';

  @override
  String get mediaSpokenSeeThemSayIt => 'See them say it';

  @override
  String get groupChatJoinGroupTitle => 'Join a group';

  @override
  String get groupChatNoGroupsToJoin => 'No groups to join right now.';

  @override
  String get groupChatTitle => 'Chats';

  @override
  String get groupChatMakeYourOwn => 'Make your own group';

  @override
  String get groupChatYourPeople => 'Your people, your words.';

  @override
  String get groupChatYourGroups => 'Your groups';

  @override
  String get groupChatEmptyPrompt =>
      'Group chats are always going. Walk in and say something.';

  @override
  String get groupChatJoinGroupHeading => 'JOIN A GROUP';

  @override
  String get groupChatSeeAll => 'See all';

  @override
  String groupChatPreviewYou(String text) {
    return 'You: $text';
  }

  @override
  String groupChatTimeMinutes(int count) {
    return '${count}m';
  }

  @override
  String groupChatTimeHours(int count) {
    return '${count}h';
  }

  @override
  String groupChatTimeDays(int count) {
    return '${count}d';
  }

  @override
  String groupChatTimeDate(int month, int day) {
    return '$month/$day';
  }

  @override
  String get groupChatCreateGroup => 'Create a group';

  @override
  String get groupChatNoCreatedGroupsTitle => 'You haven\'t made a group yet.';

  @override
  String get groupChatNoCreatedGroupsMessage =>
      'Write a few people and they start talking.';

  @override
  String get groupChatEnteringGroup => 'Entering group';

  @override
  String get groupChatJoinError => 'Could not join that group.';

  @override
  String get groupChatFallbackTitle => 'Group Chat';

  @override
  String get groupChatShowLess => 'Less';

  @override
  String get groupChatShowMore => 'More';

  @override
  String get groupChatWhosInIt => 'WHO\'S IN IT';

  @override
  String get groupChatBackLabel => 'Back';

  @override
  String get groupChatOpenButton => 'Open';

  @override
  String get groupChatJoinButton => 'Join';

  @override
  String get groupRoomErrorInsufficientInk =>
      'The story ink runs low. Restore your reserve to continue.';

  @override
  String get groupRoomErrorOffline => 'You are offline. Reconnecting…';

  @override
  String get groupRoomErrorBusy => 'Someone is already replying. One moment…';

  @override
  String get groupRoomErrorRateLimited =>
      'Slow down a moment before sending again.';

  @override
  String get groupRoomErrorSignInRequired => 'Sign in to send messages.';

  @override
  String get groupRoomErrorResting =>
      'The ink is resting. It will return soon.';

  @override
  String get groupRoomErrorNotFound => 'That conversation could not be found.';

  @override
  String get groupRoomErrorRejected => 'That message could not be sent.';

  @override
  String get groupRoomErrorFailed => 'Could not complete that request.';

  @override
  String get groupRoomInkDryBody =>
      'Your ink reserve has run dry. Restore your Story Ink to keep the words flowing.';

  @override
  String get groupRoomEnteringChat => 'Entering chat';

  @override
  String get groupRoomOpenErrorTitle => 'Could not open chat';

  @override
  String get groupRoomOpenErrorBody =>
      'The connection could not be established. Check your network and try again.';

  @override
  String get groupRoomAboutTooltip => 'About this group';

  @override
  String get groupRoomTabChat => 'Chat';

  @override
  String get groupRoomTabActions => 'Actions';

  @override
  String get groupRoomNoActionsTitle => 'No actions yet';

  @override
  String get groupRoomNoActionsBody =>
      'Say what you do in the chat, and they\'ll react.';

  @override
  String get groupRoomActionBadge => 'ACTION';

  @override
  String get groupRoomBondHeading => 'BOND';

  @override
  String get groupRoomSetBondYourself => 'Set it yourself';

  @override
  String get groupRoomRecentMomentsHeading => 'RECENT MOMENTS';

  @override
  String get groupRoomMessageButton => 'Message';

  @override
  String get groupRoomComposerActionHint => 'Say what you do. They\'ll react.';

  @override
  String get groupRoomComposerMessageHint => 'Type a message…';

  @override
  String get groupRoomActionModeOnTooltip => 'Action mode on';

  @override
  String get groupRoomWriteActionTooltip => 'Write an action';

  @override
  String groupRoomTypingIndicator(String name) {
    return '$name is typing…';
  }

  @override
  String get groupRoomIntroJoinCta => 'Join the chat';

  @override
  String get groupRoomIntroBackCta => 'Back to the chat';

  @override
  String get groupRoomIntroWhosHere => 'Who\'s here';

  @override
  String get groupRoomChatLanguage => 'Chat language';

  @override
  String get groupRoomChatLanguageHeading => 'CHAT LANGUAGE';

  @override
  String get groupRoomRewindDialogTitle => 'Rewind the chat?';

  @override
  String get groupRoomRewindDialogBody =>
      'This turn and everything after it will be removed, including later messages in the group and in direct chats. This can\'t be undone.';

  @override
  String get groupRoomSomeoneFallback => 'Someone';

  @override
  String get groupRoomAskForSelfie => 'Ask for a selfie';

  @override
  String get groupRoomStatusQueued => 'Queued';

  @override
  String get groupRoomStatusSending => 'Sending…';

  @override
  String get groupRoomEmptyList => 'The conversation begins with you.';

  @override
  String get groupRoomRewinding => 'Rewinding the chat';

  @override
  String get groupRoomRewindErrorBusy =>
      'Wait for the reply to finish, then try again.';

  @override
  String get groupRoomRewindErrorOffline =>
      'You are offline. Try again once you are back.';

  @override
  String get groupRoomRewindErrorSignIn => 'Sign in to rewind this chat.';

  @override
  String get groupRoomRewindErrorFailed =>
      'Could not rewind the chat. Please try again.';

  @override
  String get groupRoomSelfieFailed => 'This picture didn\'t come through.';

  @override
  String groupRoomSelfieRestingTomorrow(String time) {
    return 'More pictures tomorrow at $time';
  }

  @override
  String groupRoomSelfieRestingToday(String time) {
    return 'More pictures at $time';
  }

  @override
  String get groupRoomSelfieTapForPicture => 'Tap for the picture';

  @override
  String get groupRoomNoDirectMessagesYet => 'No direct messages yet';

  @override
  String get groupRoomMembersHeading => 'MEMBERS';

  @override
  String get groupRoomNoMembersFound => 'No members found';

  @override
  String get groupRoomMemberWaiting => 'Waiting';

  @override
  String get groupRoomPushAskTitle => 'Hear when they write back?';

  @override
  String get groupRoomPushAskBody =>
      'We\'ll let you know when someone in your chats writes to you. Never at night.';

  @override
  String get groupRoomPushAskConfirm => 'Yes, let me know';

  @override
  String get groupCreateTitleNew => 'New group';

  @override
  String get groupCreateTitleLoading => 'Group';

  @override
  String get groupCreateTitleEditing => 'Your group';

  @override
  String get groupCreateSaved => 'Saved';

  @override
  String get groupCreateStartOver => 'Start over';

  @override
  String get groupCreateDeleteGroup => 'Delete group';

  @override
  String get groupCreateClosenessJustMet => 'Just met';

  @override
  String get groupCreateClosenessFriend => 'Friend';

  @override
  String get groupCreateClosenessCrush => 'Has a crush on you';

  @override
  String get groupCreateClosenessRival => 'Rival';

  @override
  String get groupCreateDeleteTitle => 'Delete this group?';

  @override
  String get groupCreateDeleteBody =>
      'Chats already started with it keep going.';

  @override
  String get groupCreateLeaveTitle => 'Leave without saving?';

  @override
  String get groupCreateLeaveBody => 'Your unsaved changes will be lost.';

  @override
  String get groupCreateLeaveConfirm => 'Leave';

  @override
  String get groupCreateLeaveCancel => 'Keep editing';

  @override
  String get groupCreateStartOverTitle => 'Start over?';

  @override
  String get groupCreateStartOverBody =>
      'This goes back to what you typed. The writing here will be lost.';

  @override
  String get groupCreateStartOverCancel => 'Keep this';

  @override
  String get groupCreateStopDraftingTitle => 'Stop writing this group?';

  @override
  String get groupCreateStopDraftingBody =>
      'You can always write it again from the form.';

  @override
  String get groupCreateStopDraftingConfirm => 'Stop';

  @override
  String get groupCreateStopDraftingCancel => 'Keep waiting';

  @override
  String get groupCreateDraftingGenericWants => 'Finding out what they want';

  @override
  String get groupCreateDraftingGenericTalks => 'Working out how they talk';

  @override
  String get groupCreateDraftingGenericLooks =>
      'Deciding who they look at first';

  @override
  String get groupCreateDraftingArgue => 'Giving them something to argue about';

  @override
  String groupCreateDraftingPersonWants(String name) {
    return 'Finding out what $name wants';
  }

  @override
  String groupCreateDraftingPersonTalks(String name) {
    return 'Working out how $name talks';
  }

  @override
  String groupCreateDraftingPersonLooks(String name) {
    return 'Deciding who $name looks at first';
  }

  @override
  String get groupCreateDraftingTitle => 'Writing your group';

  @override
  String get groupCreateDraftingEta => 'Usually under a minute.';

  @override
  String groupCreatePersonNumber(int index) {
    return 'Person $index';
  }

  @override
  String get groupCreatePersonNameHint => 'Their name…';

  @override
  String get groupCreateClosenessLabel => 'To you, they are';

  @override
  String get groupCreateLookLabel => 'How they look';

  @override
  String get groupCreateLookHint =>
      'Tall, lean, dark curls, wireframe glasses…';

  @override
  String get groupCreatePersonalityLabel => 'Their personality';

  @override
  String get groupCreatePersonalityHint =>
      'Dry humor, warm underneath, fiercely loyal…';

  @override
  String get groupCreateKnowsYouLabel => 'How they know you';

  @override
  String get groupCreateKnowsYouHint =>
      'Met through a climbing partner two summers ago…';

  @override
  String get groupCreateRemovePerson => 'Remove this person';

  @override
  String get groupCreateDone => 'Done';

  @override
  String get groupCreateFormTitleHint => 'Name your group';

  @override
  String get groupCreateFormSettingLabel =>
      'Where do they all know each other from?';

  @override
  String get groupCreateFormSettingHint =>
      'A bouldering gym in Lisbon, old friends…';

  @override
  String get groupCreateMatureTitle => 'Mature conversations';

  @override
  String get groupCreateMatureSubtitle => 'Everyone in the group is an adult.';

  @override
  String get groupCreateWriteMyGroup => 'Write my group';

  @override
  String get groupCreateNeedsNameAndLook => 'Still needs a name and a look';

  @override
  String get groupCreateNeedsName => 'Still needs a name';

  @override
  String get groupCreateNeedsLook => 'Still needs a look';

  @override
  String get groupCreateNeedsAge => 'Still needs an age';

  @override
  String get groupCreateNeedsMoreDetail => 'Still needs more detail';

  @override
  String get groupCreateEditorNeedsLook => 'Needs a look';

  @override
  String get groupCreateNewFaceAfterSave => 'New face after you save';

  @override
  String get groupCreateAddPerson => 'Add a person';

  @override
  String get groupCreateSomeoneNew => 'Someone new';

  @override
  String get groupCreateTapToDescribe => 'Tap to describe them';

  @override
  String get groupCreatePainting => 'Painting…';

  @override
  String get groupCreatePaintAgain => 'Paint again';

  @override
  String get groupCreatePaintFace => 'Paint a face';

  @override
  String get groupCreateRefusedLine => 'This line can\'t be saved. Change it.';

  @override
  String groupCreateMissingFaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people still need a face.',
      one: '1 person still needs a face.',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateWhoIsSpeaking => 'Who is speaking?';

  @override
  String get groupCreateEditorTitleHint => 'Group title…';

  @override
  String get groupCreateEditorDescriptionHint => 'About this group…';

  @override
  String get groupCreatePaintEveryone => 'Paint everyone';

  @override
  String get groupCreateTapAnyoneHint => 'Tap anyone to read or change them.';

  @override
  String get groupCreateTheStoryHeading => 'THE STORY';

  @override
  String get groupCreateFoldHowItBegins => 'How it begins';

  @override
  String get groupCreateSeedPromptHint =>
      'Direction for how the group behaves…';

  @override
  String get groupCreateFoldSetting => 'The setting';

  @override
  String get groupCreateGlobalLoreHint =>
      'Where this group is and background lore…';

  @override
  String get groupCreateFoldTopics => 'What they talk about';

  @override
  String groupCreateTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count topics',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldOpening => 'The first conversation';

  @override
  String groupCreateLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateTopicHint => 'A topic they talk about…';

  @override
  String get groupCreateAddTopic => 'Add a topic';

  @override
  String get groupCreateAddLine => 'Add a line';

  @override
  String get groupCreateSelectSpeaker => 'Select speaker';

  @override
  String get groupCreateOpeningLineHint => 'Opening line…';

  @override
  String get groupCreateShareButton => 'Share';

  @override
  String get groupCreateStartChatting => 'Start chatting';

  @override
  String get groupCreateRoleLabel => 'Who they are';

  @override
  String get groupCreateRoleHint => 'e.g. The regular, Barista, Rookie…';

  @override
  String get groupCreatePaintedFromLook => 'Painted from how they look.';

  @override
  String get groupCreateFaceWillReset =>
      'This face will be painted again after you save.';

  @override
  String get groupCreateFoldTalkAndWants => 'How they talk and what they want';

  @override
  String get groupCreateSpeechLabel => 'How they talk';

  @override
  String get groupCreateSpeechHint =>
      'Short, punchy sentences. Often drops pronouns.';

  @override
  String get groupCreateWantsLabel => 'What they want';

  @override
  String get groupCreateWantsHint =>
      'To push everyone to beat their best times.';

  @override
  String get groupCreateTalkativenessLabel => 'How much they talk';

  @override
  String get groupCreateTalkativenessQuiet => 'Mostly listens';

  @override
  String get groupCreateTalkativenessBalanced => 'Joins in';

  @override
  String get groupCreateTalkativenessChatty => 'Talks a lot';

  @override
  String get groupCreateIntimacyLabel => 'When it gets intimate';

  @override
  String get groupCreateIntimacyHint =>
      'Direct, attentive, forgets the competition.';

  @override
  String get groupCreateFoldVoice => 'Things they say';

  @override
  String get groupCreateFoldFirstTexts => 'First messages to you';

  @override
  String groupCreateMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldDay => 'Their day';

  @override
  String get groupCreateDaySummary => 'Morning to Night';

  @override
  String get groupCreateSampleLines => 'Sample lines';

  @override
  String get groupCreateAddButton => 'Add';

  @override
  String get groupCreateVoiceLineHint => 'Line they might say…';

  @override
  String groupCreateMessageNumber(int index) {
    return 'Message $index';
  }

  @override
  String get groupCreateFirstTextHint => 'First text they send…';

  @override
  String get groupCreateStatusMorning => 'Morning';

  @override
  String get groupCreateStatusAfternoon => 'Afternoon';

  @override
  String get groupCreateStatusEvening => 'Evening';

  @override
  String get groupCreateStatusNight => 'Night';

  @override
  String get groupCreateStatusMorningHint => 'What they are doing at morning…';

  @override
  String get groupCreateStatusAfternoonHint =>
      'What they are doing at afternoon…';

  @override
  String get groupCreateStatusEveningHint => 'What they are doing at evening…';

  @override
  String get groupCreateStatusNightHint => 'What they are doing at night…';

  @override
  String groupCreateCharsLeft(int count) {
    return '$count left';
  }

  @override
  String get forgeRouteSignInTitle => 'Sign in to forge';

  @override
  String get forgeRouteSignInBody =>
      'You need an account to use the arcane forge.';

  @override
  String get forgeRouteUpgradeTitle => 'Ascend to forge';

  @override
  String get forgeRouteUpgradeBody =>
      'World creation is granted to Premium and Creator wielders. You can upgrade from your profile.';

  @override
  String get forgeRouteLoadingWorld => 'Loading world…';

  @override
  String get forgeRouteLoadErrorTitle => 'Could not load world';

  @override
  String get forgeRouteLoadErrorFallback =>
      'Could not open this world for forging.';

  @override
  String get myWorldsSubtitle => 'Your creations';

  @override
  String get myWorldsNoMatching => 'No matching worlds';

  @override
  String get myWorldsNoWorldsYet => 'No worlds yet';

  @override
  String myWorldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count worlds',
      one: '1 world',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsSearchTooltip => 'Search worlds';

  @override
  String myWorldsDraftsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count DRAFTS',
    );
    return '$_temp0';
  }

  @override
  String myWorldsPublishedSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PUBLISHED',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsUnauthTitle => 'Sign in to forge worlds';

  @override
  String get myWorldsUnauthBody =>
      'Only authenticated creators may wield the arcane forge and breathe life into new realms.';

  @override
  String get myWorldsUpgradeTitle => 'ASCEND TO FORGE';

  @override
  String get myWorldsUpgradeBody =>
      'World creation is granted to Premium and Creator wielders. Upgrade your pact to unlock the arcane forge.';

  @override
  String get myWorldsUpgradeFeaturePublishTitle => 'Create & Publish Worlds';

  @override
  String get myWorldsUpgradeFeaturePublishSubtitle =>
      'Share your realms with all adventurers';

  @override
  String get myWorldsUpgradeFeatureVoicesTitle => 'Custom Voices';

  @override
  String get myWorldsUpgradeFeatureVoicesSubtitle =>
      'Define the Oracle\'s voice and soul';

  @override
  String get myWorldsUpgradeFeatureStatsTitle =>
      'Shape what the world measures';

  @override
  String get myWorldsUpgradeFeatureStatsSubtitle =>
      'Health, mana, honour — your rules';

  @override
  String get myWorldsUpgradeFeatureThreadsTitle => 'Forge Scene Threads';

  @override
  String get myWorldsUpgradeFeatureThreadsSubtitle =>
      'Shape combat, dialogue, exploration';

  @override
  String get myWorldsUpgradeFooter => 'Upgrade available through your profile';

  @override
  String get myWorldsEmptyEyebrow => 'THE FORGE';

  @override
  String get myWorldsEmptySearchTitle => 'No worlds found';

  @override
  String get myWorldsEmptyTitle => 'Your forge awaits';

  @override
  String get myWorldsEmptySearchMessage =>
      'Try another title or clear the search to see all your creations.';

  @override
  String get myWorldsEmptyMessage =>
      'Shape the lore, set the rules, and release a world for adventurers to discover.';

  @override
  String get myWorldsEmptyAction => 'Forge your first world';

  @override
  String get myWorldsSearchHint => 'Search your worlds';

  @override
  String get myWorldsStatusPublishing => 'Publishing…';

  @override
  String get myWorldsStatusDraft => 'Draft';

  @override
  String get myWorldsStatusPrivate => 'Just for you';

  @override
  String get myWorldsStatusPending => 'Awaiting the seal';

  @override
  String get myWorldsStatusApproved => 'Shared with all';

  @override
  String get myWorldsStatusChangesRequested => 'Needs changes';

  @override
  String myWorldsReviewNeedsChanges(String title) {
    return '$title needs changes';
  }

  @override
  String myWorldsReviewApproved(String title) {
    return '$title is now shared with every traveller';
  }

  @override
  String get myWorldsReviewEditWorld => 'Edit world';

  @override
  String get forgeWorldTypeSentient => 'Conscious Soul';

  @override
  String get forgeWorldTypeGameMaster => 'Game Master';

  @override
  String myWorldsStatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stats',
      one: '1 stat',
    );
    return '$_temp0';
  }

  @override
  String myWorldsForgedAgo(String timeAgo) {
    return 'Forged $timeAgo';
  }

  @override
  String myWorldsTimeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsActionReleasing => 'Releasing…';

  @override
  String get myWorldsActionPublish => 'Publish';

  @override
  String get myWorldsActionPreview => 'Preview';

  @override
  String get myWorldsOptionsTooltip => 'World options';

  @override
  String get myWorldsOptionMakePrivate => 'Make it just for you';

  @override
  String get myWorldsOptionShareWithAll => 'Share with every traveller';

  @override
  String get myWorldsDeleteDraftTitle => 'Unforge This World?';

  @override
  String get myWorldsDeletePublishedTitle => 'Destroy This World?';

  @override
  String get myWorldsDeleteDraftBody =>
      'This draft will be permanently deleted. This action cannot be undone.';

  @override
  String get myWorldsDeletePublishedBody =>
      'This will permanently delete your world and all adventurer realms created from it. This action cannot be undone.';

  @override
  String get myWorldsDeleteKeepButton => 'Keep World';

  @override
  String get myWorldsDeleteError =>
      'The deletion could not be completed. This world is still here — try again.';

  @override
  String get myWorldsDeleting => 'Destroying…';

  @override
  String get forgePublishError =>
      'Could not publish right now. Please try again.';

  @override
  String get forgePublishGroupTitle => 'Who can join this group?';

  @override
  String get forgePublishWorldTitle => 'Who can enter this world?';

  @override
  String get forgePublishGroupPrivateDesc =>
      'Ready to chat now. Only you will see it.';

  @override
  String get forgePublishWorldPrivateDesc =>
      'Ready to play now. Only you will see it.';

  @override
  String get forgePublishGroupPublicTitle => 'For everyone';

  @override
  String get forgePublishWorldPublicTitle => 'For every traveller';

  @override
  String get forgePublishGroupPublicDesc =>
      'We read every shared group first, usually within a day. You can chat in it while you wait.';

  @override
  String get forgePublishWorldPublicDesc =>
      'We read every shared world first, usually within a day. You can play it while you wait.';

  @override
  String get forgePublishActionShareEveryone => 'Share with everyone';

  @override
  String get forgePublishActionKeepPrivate => 'Keep it just for me';

  @override
  String get forgePublishChangeLater => 'You can change this later.';

  @override
  String get forgePublishNeedsFacesFallback =>
      'Every person needs a face first.';

  @override
  String get forgeAutofillDrafting => 'Drafting…';

  @override
  String get forgeAutofillSummon => 'Summon a draft';

  @override
  String forgeAutofillConjuring(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character': 'Conjuring your character — one moment.',
      'other': 'Conjuring your world — one moment.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillSubtitle =>
      'Describe your idea and set the tone — everything is drafted for you to edit.';

  @override
  String get forgeAutofillCharacterHint =>
      'e.g. a tsundere childhood friend who is secretly an idol';

  @override
  String get forgeAutofillWorldHint =>
      'e.g. a cozy magical coffee shop in a floating sky-city';

  @override
  String get forgeAutofillSheetEyebrow => 'CONJURE A DRAFT';

  @override
  String forgeAutofillSheetPrompt(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character':
          'What should this character be? Describe it however you like — a few words is plenty. The draft fills in every detail (including the image prompt), and you can edit all of it afterward.',
      'other':
          'What should this world be? Describe it however you like — a few words is plenty. The draft fills in every detail (including the image prompt), and you can edit all of it afterward.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillDraftButton => 'Draft it';

  @override
  String get forgeAutofillSteersHeading => 'STEERS THIS DRAFT';

  @override
  String get forgeAutofillWorldTypeLabel => 'World Type';

  @override
  String get forgeMatureLabel => 'Mature';

  @override
  String forgeAutofillMatureOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character': 'The draft may explore mature themes for this character.',
      'other': 'The draft may explore mature themes for this world.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillMatureOff =>
      'The draft stays within safe-for-all themes.';

  @override
  String get forgeVoicePickerDefaultLabel => 'VOICE & STYLE';

  @override
  String get forgeVoicePickerSubtitle =>
      'How it should read — diction, energy, and rhythm. This is locked to your world; players can\'t change it.';

  @override
  String get forgeVoicePickerNotesLabel => 'CUSTOM NOTES (OPTIONAL)';

  @override
  String get forgeVoicePickerNotesHint =>
      'Refine the voice — e.g. \"she swears when flustered; dry, deadpan humor\".';

  @override
  String get forgeImageHeading => 'AVATAR & BACKGROUND';

  @override
  String get forgeImageSubtitle =>
      'Summon a portrait or upload your own. One image appears on the card and as the scene background; uploads are preserved and optimized for fast loading. PNG, JPEG, WebP, and HEIC are supported.';

  @override
  String get forgeImageLoading => 'Loading…';

  @override
  String get forgeImageLoadFailed => 'Image failed to load';

  @override
  String get forgeImageSemanticLabel => 'World artwork';

  @override
  String get forgeImageConjuringNew => 'Conjuring a new take…';

  @override
  String get forgeImageConjuring => 'Conjuring your image…';

  @override
  String get forgeImageEmpty => 'No image yet';

  @override
  String get forgeImagePromptLabel => 'How it should look';

  @override
  String get forgeImagePromptHint =>
      'Describe the look, or use “Summon a draft” to fill it in.';

  @override
  String get forgeImageRegenerate => 'Regenerate';

  @override
  String get forgeImageGenerate => 'Generate image';

  @override
  String get forgeImageReplaceUpload => 'Replace with upload';

  @override
  String get forgeImageUploadOwn => 'Upload your own';

  @override
  String get forgeStepPortrait => 'PORTRAIT';

  @override
  String get forgeDiscardBody =>
      'Nothing you have written here has been saved yet. Leaving now discards it.';

  @override
  String get forgeDiscardKeepButton => 'Keep forging';

  @override
  String get forgeDiscardConfirmButton => 'Discard';

  @override
  String get createCharacterStepWho => 'WHO THEY ARE';

  @override
  String get createCharacterStepVoice => 'VOICE & STORY';

  @override
  String get createCharacterDiscardTitle => 'Leave this character unfinished?';

  @override
  String get createCharacterWhoIntro =>
      'Create someone to talk to. They\'ll remember your conversations and grow with them. Their backstory can bring a supporting cast into play — no world systems are required.';

  @override
  String get createCharacterNameHint => 'e.g. Mira, Captain Vale, Aria…';

  @override
  String get createCharacterTaglineLabel => 'Tagline';

  @override
  String get createCharacterTaglineHint =>
      'A short line — who are they at a glance?';

  @override
  String get createCharacterPersonalityLabel => 'Personality';

  @override
  String get createCharacterPersonalityHint =>
      'How do they think, talk, and treat you? Their mood, quirks, and relationship to you.';

  @override
  String get createCharacterVoiceIntro =>
      'How they sound, and what they always know. All optional — skip and they\'ll still come alive.';

  @override
  String get createCharacterGreetingLabel => 'Greeting';

  @override
  String get createCharacterGreetingHint =>
      'The first thing they say when the story opens.';

  @override
  String get createCharacterBackstoryLabel => 'Backstory & world';

  @override
  String get createCharacterBackstoryHint =>
      'Anything they should always know — their past, setting, relationships.';

  @override
  String get createCharacterPortraitIntro =>
      'An optional portrait — shown on their card and as the scene background. Drafted by “Summon a draft”, or write your own.';

  @override
  String get createCharacterHeaderTitle => 'NEW CHARACTER';

  @override
  String get createCharacterMatureTitle => 'Mature character';

  @override
  String get createCharacterMatureSubtitle =>
      'Allows mature themes if you enable them in preferences. Also steers “Summon a draft”.';

  @override
  String get createCharacterSubmitButton => 'Create & Chat';

  @override
  String get forgeResubmitTitle => 'Send it to be read again?';

  @override
  String get forgeResubmitBody =>
      'Changes to a shared world are read again before it returns to Discover. You can keep playing it meanwhile.';

  @override
  String get forgeResubmitConfirm => 'Save and resubmit';

  @override
  String get forgeDiscardWorldTitle => 'Leave this world unfinished?';

  @override
  String get forgeStepEssence => 'THE ESSENCE';

  @override
  String get forgeStepVoice => 'ORACLE\'S VOICE';

  @override
  String get forgeStepLore => 'ANCIENT LORE';

  @override
  String get forgeStepForces => 'VITAL FORCES';

  @override
  String get forgeHeaderEditWorld => 'EDIT WORLD';

  @override
  String get forgeHeaderForgeWorld => 'FORGE WORLD';

  @override
  String get forgeSubmitButton => 'FORGE THIS WORLD';

  @override
  String get forgeEssenceIntro =>
      'Define a full RPG setting. You\'ll shape its lore, scene threads, cast, and systems in the steps ahead.';

  @override
  String get forgeWorldNameLabel => 'World Name';

  @override
  String get forgeWorldNameHint => 'The name adventurers will know it by';

  @override
  String get forgeWorldNamePlaceholder =>
      'e.g. The Shattered Kingdoms, Veilborn...';

  @override
  String get forgeWorldDescLabel => 'World Description';

  @override
  String get forgeWorldDescHint =>
      'A compelling summary shown to adventurers in the world browser';

  @override
  String get forgeWorldDescPlaceholder =>
      'Describe the world, its tone, and what kind of adventure awaits...';

  @override
  String get forgeWorldTypeHeading => 'WORLD TYPE';

  @override
  String get forgeWorldTypeSentientSubtitle =>
      'A lead character with a mind of their own — the lore, scenes, cast, and systems still belong to the setting';

  @override
  String get forgeWorldTypeGameMasterSubtitle =>
      'A neutral narrator who orchestrates the world and answers what players choose';

  @override
  String get forgeContentHeading => 'CONTENT';

  @override
  String get forgeMatureRealmTitle => 'Mature Realm';

  @override
  String get forgeMatureRealmSubtitle =>
      'Enables mature themes and content for players who have enabled it in their preferences';

  @override
  String get forgePortraitIntro =>
      'An optional portrait for your world — shown on its card and as the scene background. Drafted by “Summon a draft”, or write your own.';

  @override
  String get forgeVoiceIntro =>
      'The Oracle\'s Voice is how your world speaks — the narrator\'s personality, tone, rules, and the soul of the place.';

  @override
  String get forgeVoiceTipsTitle => 'Tips for a powerful voice';

  @override
  String get forgeVoiceTipTone =>
      'Describe the narrator\'s tone (grim, whimsical, epic...)';

  @override
  String get forgeVoiceTipGenre => 'State the genre and setting explicitly';

  @override
  String get forgeVoiceTipFocus =>
      'Say what this voice lingers on, and what it refuses';

  @override
  String get forgeVoiceTipLaw => 'Name any law of the land the voice must keep';

  @override
  String get forgeOracleVoiceLabel => 'Oracle\'s Voice';

  @override
  String get forgeOracleVoiceHint =>
      'The voice they keep, from the first line to the last';

  @override
  String get forgeOracleVoicePlaceholder =>
      'Grim, sparing, and never cruel for sport. The land is old and the fires are low.';

  @override
  String get forgeOpeningLineLabel => 'Opening Line';

  @override
  String get forgeOpeningLineHint =>
      'Optional — the first thing said when a player enters. A greeting, or a scene that sets the stage. Leave blank to start on a clean slate.';

  @override
  String get forgeOpeningLinePlaceholder =>
      'e.g. \"You stand at the gates of Eldrath as rain begins to fall...\"';

  @override
  String get forgeLoreIntro =>
      'The Ancient Lore is your world\'s foundational knowledge — history, geography, factions, mythology. Your narrator draws on it as an encyclopedia.';

  @override
  String get forgeLoreLabel => 'Ancient Lore';

  @override
  String get forgeLoreHint =>
      'World history, lore, geography, factions, rules of magic...';

  @override
  String get forgeLorePlaceholder =>
      'In the age before the Sundering, the realm of Eldrath was unified under...\n\nThe five great factions are...\n\nMagic in this world works by...';

  @override
  String get forgeStoryThreadsHeading => 'STORY THREADS';

  @override
  String get forgeStoryThreadsSubtitle =>
      'Tags that describe the kinds of scenes adventurers will encounter';

  @override
  String get forgeAddThreadPlaceholder => 'Add a thread (e.g. combat)';

  @override
  String get forgeTagCombat => 'combat';

  @override
  String get forgeTagDialogue => 'dialogue';

  @override
  String get forgeTagExploration => 'exploration';

  @override
  String get forgeTagMystery => 'mystery';

  @override
  String get forgeTagRomance => 'romance';

  @override
  String get forgeTagHorror => 'horror';

  @override
  String get forgeTagPolitics => 'politics';

  @override
  String get forgeTagMagic => 'magic';

  @override
  String get forgeTagSurvival => 'survival';

  @override
  String get forgeTagStealth => 'stealth';

  @override
  String get forgeForcesIntro =>
      'Vital Forces are the measurable attributes that track adventurer progress. Health, mana, honour — define any stats your world tracks.';

  @override
  String get forgeForcesRequiredNotice =>
      'At least one Vital Force is required — define health, mana, or any tracked stat before continuing.';

  @override
  String get forgeQuickAddHeading => 'QUICK ADD';

  @override
  String get forgePresetHealth => 'Health';

  @override
  String get forgePresetMana => 'Mana';

  @override
  String get forgePresetSanity => 'Sanity';

  @override
  String get forgePresetHonour => 'Honour';

  @override
  String get forgePresetGold => 'Gold';

  @override
  String get forgePresetStrength => 'Strength';

  @override
  String forgeVitalForcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count VITAL FORCES',
      one: '1 VITAL FORCE',
    );
    return '$_temp0';
  }

  @override
  String get forgeAddCustomForce => 'Add Custom Force';

  @override
  String get forgeFlagsHeading => 'THINGS REMEMBERED';

  @override
  String get forgeFlagsSubtitle =>
      'Optional marks the story can set and later ask about — a door opened, a debt owed, a name learned.';

  @override
  String get forgeAddFlagButton => 'Add something to remember';

  @override
  String get forgeFlagKindBoolShort => 'bool';

  @override
  String get forgeFlagKindIntShort => 'int';

  @override
  String get forgeFlagKindTextShort => 'text';

  @override
  String get forgeFlagYes => 'yes';

  @override
  String get forgeFlagNo => 'no';

  @override
  String forgeFlagMeta(String type, String value) {
    return '$type · default: $value';
  }

  @override
  String get forgeFlagSheetTitle => 'Something to remember';

  @override
  String get forgeFlagNameLabel => 'Name (a short phrase is enough)';

  @override
  String get forgeFlagTypeBool => 'Yes or no';

  @override
  String get forgeFlagTypeInt => 'A number';

  @override
  String get forgeFlagTypeString => 'Words';

  @override
  String get forgeFlagDefaultBoolLabel => 'Starts as yes or no';

  @override
  String get forgeFlagDefaultLabel => 'Default value';

  @override
  String get forgeFieldDescriptionLabel => 'Description';

  @override
  String get forgeFlagKeepButton => 'Keep this';

  @override
  String forgeStatRangeMeta(String min, String max, String value) {
    return '$min – $max  ·  default: $value';
  }

  @override
  String get forgeStatAddDescription => 'Add a description';

  @override
  String get forgeStatNameRequired => 'Name is required';

  @override
  String get forgeStatSheetEditTitle => 'Edit Vital Force';

  @override
  String get forgeStatSheetNewTitle => 'New Vital Force';

  @override
  String get forgeStatNamePlaceholder => 'health, mana, honour...';

  @override
  String get forgeStatMinLabel => 'Min';

  @override
  String get forgeStatMaxLabel => 'Max';

  @override
  String get forgeStatDefaultLabel => 'Default';

  @override
  String get forgeStatDescPlaceholder =>
      'e.g. The life force of the adventurer';

  @override
  String get forgeStatUpdateButton => 'Update Force';

  @override
  String get forgeStatAddButton => 'Add Force';

  @override
  String get forgeSummaryHeading => 'READY TO FORGE';

  @override
  String get forgeSummaryStatusLabel => 'Status';

  @override
  String get forgeSummaryContentLabel => 'Content';

  @override
  String get forgeSummaryContentStandard => 'Standard';

  @override
  String get forgeSummaryStatsLabel => 'Stats';

  @override
  String get forgeSummaryStatsNone => 'None (narrative only)';

  @override
  String forgeSummaryStatsDefined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count defined',
    );
    return '$_temp0';
  }

  @override
  String get forgeSummaryThreadsLabel => 'Scene Threads';

  @override
  String get forgeSummaryNone => 'None';

  @override
  String get forgeSummaryFooterNew =>
      'Your world will be saved as a draft. You can review and publish it from My Worlds.';

  @override
  String get forgeSummaryFooterEdit =>
      'Your changes will be saved to your world.';

  @override
  String get guideNext => 'Next';

  @override
  String get guideSkipAllTitle => 'SHALL I LEAVE YOU TO IT?';

  @override
  String get guideSkipAllBody =>
      'You seem to know your way. Silence me and I will say nothing more anywhere — not on your stories, not in the tomes. You may restore my voice from your profile at any time.';

  @override
  String get guideSkipAllSilence => 'Stay quiet';

  @override
  String get guideSkipAllKeep => 'Keep them';

  @override
  String get whatsNewEyebrow => 'WHAT\'S NEW';

  @override
  String whatsNewVersionLine(String version, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Version $version · $dateString';
  }

  @override
  String get whatsNewGoneBody => 'This update note is no longer here.';

  @override
  String get whatsNewUpdateToGet => 'Update to get this';

  @override
  String get whatsNewSeeEverything => 'See everything';

  @override
  String get whatsNewGotIt => 'Got it';

  @override
  String get updateOpening => 'Opening…';

  @override
  String get updateFallbackNote => 'New stories and fixes are waiting.';

  @override
  String get updateMustTitle => 'This version of Everlore has retired';

  @override
  String get updateAction => 'Update';

  @override
  String get updatePlayStoreFallback =>
      'Open Google Play and update Everlore to keep playing.';

  @override
  String get updateSheetTitle => 'A new Everlore is here';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';

  @override
  String get updateReadyLabel => 'Update ready';

  @override
  String get updateRestart => 'Restart';

  @override
  String get keepStoryTitle => 'Keep your story';

  @override
  String get keepStoryBodyJoin =>
      'Sign in to join. Your name and everything you do from here stay yours.';

  @override
  String get keepStoryBodyPlayed =>
      'You\'ve played the first part as a guest. Sign in and everything you\'ve done stays yours: this story, your name and your choices.';

  @override
  String get keepStorySignIn => 'Sign in to keep it';

  @override
  String get guideArrivalChroniclerTitle => 'The Chronicler';

  @override
  String get guideArrivalChroniclerBody =>
      'Welcome, storyteller. Everlore keeps a living record of every world you enter — what you say, who you meet, and what it costs them. I will point out a few things as you go, and step aside whenever you wish.';

  @override
  String get guideBeatShelvesTitle => 'Shelves of the Archive';

  @override
  String get guideArrivalShelvesBody =>
      'For You gathers a little of everything. Each shelf after it keeps one kind of tale.';

  @override
  String get guideArrivalFilterTitle => 'Narrowing the Search';

  @override
  String get guideArrivalFilterBody =>
      'Seek only worlds or only souls, or only the voices you love.';

  @override
  String get guideArrivalCrossingTitle => 'Crossing Over';

  @override
  String get guideArrivalCrossingBody =>
      'Open any of these and the world begins where you stand. Nothing here is a rehearsal — the first thing you say becomes canon.';

  @override
  String get guideWorldDetailWaitsTitle => 'What Waits Here';

  @override
  String get guideWorldDetailWaitsBody =>
      'How this world begins, and who tells it — a narrator holding the whole realm, or one soul at the centre of it.';

  @override
  String get guideWorldDetailEnterTitle => 'Crossing the Threshold';

  @override
  String get guideWorldDetailEnterBody =>
      'Step through and the world makes a story that is yours alone. You may keep more than one here, and none of them touch each other.';

  @override
  String get guidePlayFirstNarratorTitle => 'The Narrator';

  @override
  String get guidePlayFirstNarratorBody =>
      'This is the world speaking. Every passage is written for you alone — and once written, it is remembered.';

  @override
  String get guidePlayFirstChoicesTitle => 'Offered Paths';

  @override
  String get guidePlayFirstChoicesBody =>
      'Ways the moment might turn. Choosing one sets it in your hand — reshape the wording before you commit, or discard it entirely.';

  @override
  String get guidePlayFirstComposerTitle => 'Your Own Words';

  @override
  String get guidePlayFirstComposerBody =>
      'You are never bound to what is offered. Speak plainly, and the world answers in kind.';

  @override
  String get guidePlayFirstMarkerTitle => 'Speak, or Act';

  @override
  String get guidePlayFirstMarkerBody =>
      'Wrap a line in asterisks and it becomes deed rather than speech — *you reach for the blade* instead of saying that you do.';

  @override
  String get guidePlayToolsBendingTitle => 'Bending the Tale';

  @override
  String get guidePlayToolsBendingBody =>
      'Let the moment unfold on its own, skip ahead through quiet hours, travel elsewhere, or correct who someone truly is to you.';

  @override
  String get guidePlayToolsUnwritingTitle => 'Unwriting';

  @override
  String get guidePlayToolsUnwritingBody =>
      'Linger on any passage to tell it again, reshape its words, or return the story to that moment.';

  @override
  String get guidePlayToolsBondsTitle => 'Those Who Stand With You';

  @override
  String get guidePlayToolsBondsBody =>
      'The souls present in this scene, and how near they hold you. Open one to approach them, seek them out, or learn what they remember of you.';

  @override
  String get guidePlayToolsStateTitle => 'The State of Things';

  @override
  String get guidePlayToolsStateBody =>
      'What this world measures in you. It shifts as you act, and the story reads it before it answers.';

  @override
  String get guidePlayToolsRealmTitle => 'The Realm';

  @override
  String get guidePlayToolsRealmBody =>
      'The world’s own name opens its records — everything this story has gathered about its people, places, and days.';

  @override
  String get guideBeatTheTellingTitle => 'The Telling';

  @override
  String get guidePlayToolsTellingBody =>
      'And behind this mark, the voice the story is told in. Change it mid-scene and the next passage obeys.';

  @override
  String get guideRealmTomesTitle => 'The Tomes';

  @override
  String get guideRealmTomesBody =>
      'Four records, all kept without you asking: the story so far, every turn in order, the people and where they stand with you, and the ground you have covered.';

  @override
  String get guideRealmPlaythroughTitle => 'How It Is Told';

  @override
  String get guideRealmPlaythroughBody =>
      'The voice this particular story speaks in — whose eyes you see through, how long each passage runs, and the mode it plays by.';

  @override
  String get guideRealmManageTitle => 'Beginning Again';

  @override
  String get guideRealmManageBody =>
      'A reset returns you to the opening line while the world itself survives. Deleting ends the playthrough for good.';

  @override
  String get guideSceneEyesTitle => 'Whose Eyes';

  @override
  String get guideSceneEyesBody =>
      'Told as \"I\", or told about you from without. Change it and the next passage obeys.';

  @override
  String get guideSceneModeTitle => 'The Mode';

  @override
  String get guideSceneModeBody =>
      'What kind of story this is, and how freely it plays.';

  @override
  String get guideSceneVoiceTitle => 'The Voice';

  @override
  String get guideSceneVoiceBody =>
      'The hand the narrator writes with — spare and hard-boiled, lush and romantic, or something else entirely.';

  @override
  String get guideSceneTemperTitle => 'The Temper';

  @override
  String get guideSceneTemperBody =>
      'How dark, how warm, how cruel the telling is willing to be.';

  @override
  String get guideSceneMaskTitle => 'Your Mask';

  @override
  String get guideSceneMaskBody =>
      'Which of your personas walks into this story — a name, a history, a way of being.';

  @override
  String get guideSceneMeasureTitle => 'The Measure';

  @override
  String get guideSceneMeasureBody =>
      'How much prose each turn returns. Shorter turns move faster.';

  @override
  String get guideChronicleOverviewTitle => 'Where You Stand';

  @override
  String get guideChronicleOverviewBody =>
      'The story so far, drawn together — recent turns, open threads, and the shape of the moment you are in.';

  @override
  String get guideChronicleStoryBody =>
      'Every turn in order, from the first line to the last.';

  @override
  String get guideChroniclePeopleBody =>
      'Everyone the story has met, where they stand with you, and the promises and debts still hanging between you.';

  @override
  String get guideChronicleWorldBody =>
      'The places you have walked and the days you have spent. The world keeps its own calendar, and it moves whether or not you do.';

  @override
  String get guideChronicleArchiveTitle => 'The Archive';

  @override
  String get guideChronicleArchiveBody =>
      'Every echo the world has kept — the raw memory behind everything else here.';

  @override
  String get guideChronicleBondsThreadsTitle => 'Bonds and Threads';

  @override
  String get guideChronicleBondsThreadsBody =>
      'Bonds are where people stand with you. Threads are what remains unsettled between you — a promise made, a debt unpaid, a question never answered.';

  @override
  String get guideChroniclePlacesDaysTitle => 'Places and Days';

  @override
  String get guideChroniclePlacesDaysBody =>
      'Places holds the ground you have covered. The almanac holds the time — seasons turn here even while you stand still.';

  @override
  String get guideInkTitle => 'Story Ink';

  @override
  String get guideInkBody =>
      'Every turn the world tells costs a measure of Ink. A failed telling never costs you any. Your reserve refills with your membership — and you can see what remains at any time.';

  @override
  String get guideHomeProgressTitle => 'Stories in Progress';

  @override
  String get guideHomeProgressBody =>
      'Every world you have entered waits here exactly as you left it — same hour, same company, same unfinished sentence.';

  @override
  String get guideHomeEmptyTitle => 'Nothing Yet';

  @override
  String get guideHomeEmptyBody =>
      'Your stories will gather here — each one holding its own hour, its own company, its own unfinished sentence. You have not begun one. The shelves are through Explore.';

  @override
  String get guideMyWorldsTitle => 'The Forge';

  @override
  String get guideMyWorldsBody =>
      'Build a world of your own — its rules, its cast, its temper. Keep it private, or set it loose for others to live in.';

  @override
  String get guidePersonasTitle => 'Masks';

  @override
  String get guidePersonasBody =>
      'A persona is who you are when you cross over — a name, a history, a way of being. Keep several, and choose one per story.';

  @override
  String get guideChatsTitle => 'Voices in the Parlour';

  @override
  String get guideChatsBody =>
      'These rooms are never quiet. The people here speak to each other, to you, and to whoever steps through the door.';

  @override
  String get guideSpokenLineTitle => 'Spoken Words';

  @override
  String get guideSpokenLineBody =>
      'Words said aloud are marked beneath. Choose one to hear it in their voice — linger on it, and watch them say it.';

  @override
  String get guidePlayMediaTitle => 'Picture and Film';

  @override
  String get guidePlayMediaBody =>
      'Paint any moment of the story, or film it as a short scene. Each one is kept among your Keepsakes.';

  @override
  String get guideKeepsakesBody =>
      'Every picture, film and face your stories have made, kept in one place. Open one and you return to the moment it came from.';

  @override
  String get guideKeepsakesShelvesTitle => 'Shelves';

  @override
  String get guideKeepsakesShelvesBody =>
      'Pictures, films and faces, each on its own shelf.';

  @override
  String get guideExploreGenresBody =>
      'Each shelf keeps one kind of tale. Seek only worlds or only souls, or only the voices you love.';

  @override
  String get guideNavChatsTitle => 'Rooms That Talk Back';

  @override
  String get guideNavChatsBody =>
      'Beyond your worlds are rooms full of people who talk among themselves, and to you.';

  @override
  String get guideGroupPreviewTitle => 'Who You\'ll Find';

  @override
  String get guideGroupPreviewBody =>
      'Each has their own temper and their own reasons to speak. Not all of them will answer at once.';

  @override
  String get guideGroupRoomSpeakTitle => 'Speak to the Room';

  @override
  String get guideGroupRoomSpeakBody =>
      'Say something and someone will answer. Name one of them with @ and that one will.';

  @override
  String get guideGroupRoomFacesTitle => 'Faces at the Table';

  @override
  String get guideGroupRoomFacesBody =>
      'Open any face to see how they feel about you, or to speak with them alone.';

  @override
  String get guideGroupIdeasTitle => 'A Word Ready';

  @override
  String get guideGroupIdeasBody =>
      'When nothing comes to mind, a few openings wait above your line.';

  @override
  String get guideGroupHoldTitle => 'Keeping the Moment';

  @override
  String get guideGroupHoldBody =>
      'Hold any line to keep its words, report it, or return the room to that moment.';

  @override
  String get guideGroupDirectTitle => 'Between the Two of You';

  @override
  String get guideGroupDirectBody =>
      'What is said here stays here. The others won\'t hear it.';

  @override
  String get guideGroupActionsTitle => 'Doing, Not Saying';

  @override
  String get guideGroupActionsBody =>
      'Some moments ask for something done rather than said.';

  @override
  String get guideNotificationsTitle => 'Word From Elsewhere';

  @override
  String get guideNotificationsBody =>
      'When someone writes while you are away, it waits here.';

  @override
  String get styleFamilyModernEveryday => 'Modern & Everyday';

  @override
  String get styleFamilyEpicAdventure => 'Epic & Adventure';

  @override
  String get styleFamilyAtmosphericDark => 'Atmospheric & Dark';

  @override
  String get styleFamilyRomanceCharged => 'Romance & Charged';

  @override
  String get styleFamilyCozyPlayful => 'Cozy & Playful';

  @override
  String get styleDefaultLabel => 'Default';

  @override
  String get styleDefaultBlurb => 'Neutral — let the world set its own voice.';

  @override
  String get styleModernCasualLabel => 'Modern Casual';

  @override
  String get styleModernCasualBlurb =>
      'Contemporary, conversational — how people actually talk.';

  @override
  String get styleAnimeLabel => 'Anime / Expressive';

  @override
  String get styleAnimeBlurb =>
      'Lively, emotionally heightened, character-driven.';

  @override
  String get styleTsundereLabel => 'Tsundere';

  @override
  String get styleTsundereBlurb =>
      'Hot-and-cold: prickly outside, secretly soft.';

  @override
  String get styleRomcomLabel => 'Rom-Com';

  @override
  String get styleRomcomBlurb => 'Warm, witty, flirty banter.';

  @override
  String get styleFlirtyLabel => 'Flirty / Lustful';

  @override
  String get styleFlirtyBlurb => 'Charged, sensual tension and desire.';

  @override
  String get styleNoirLabel => 'Noir';

  @override
  String get styleNoirBlurb => 'Moody, terse, cynical — shadows and edges.';

  @override
  String get styleSliceOfLifeLabel => 'Slice of Life';

  @override
  String get styleSliceOfLifeBlurb =>
      'Cozy, grounded, gentle everyday moments.';

  @override
  String get styleWhimsicalLabel => 'Whimsical';

  @override
  String get styleWhimsicalBlurb =>
      'Playful, imaginative, lightly fantastical.';

  @override
  String get styleEpicFantasyLabel => 'Epic Fantasy';

  @override
  String get styleEpicFantasyBlurb => 'Grand, mythic, sweeping high-fantasy.';

  @override
  String get styleGrimdarkLabel => 'Grimdark';

  @override
  String get styleGrimdarkBlurb =>
      'Bleak, brutal, morally grey and unflinching.';

  @override
  String get styleYandereLabel => 'Yandere';

  @override
  String get styleYandereBlurb =>
      'Sweetly obsessive — tender devotion with a dangerous edge.';

  @override
  String get styleDarkRomanceLabel => 'Dark Romance';

  @override
  String get styleDarkRomanceBlurb =>
      'Dangerous, magnetic, morally grey — the love you shouldn\'t want.';

  @override
  String get styleShonenLabel => 'Shōnen / Battle';

  @override
  String get styleShonenBlurb =>
      'Explosive battle-anime energy — guts, rivalry, never giving up.';

  @override
  String get styleCyberpunkLabel => 'Cyberpunk';

  @override
  String get styleCyberpunkBlurb =>
      'Neon-soaked, high-tech low-life — rain on chrome and megacorps.';

  @override
  String get styleKdramaLabel => 'K-Drama';

  @override
  String get styleKdramaBlurb =>
      'Tender slow-burn — aching longing and feelings too big to say.';

  @override
  String get styleCozyComfortLabel => 'Cozy Comfort';

  @override
  String get styleCozyComfortBlurb =>
      'Warm, gentle, safe — a soothing soft place to land.';

  @override
  String get styleDarkAcademiaLabel => 'Dark Academia';

  @override
  String get styleDarkAcademiaBlurb =>
      'Gothic and intellectual — candlelit libraries and old secrets.';

  @override
  String get styleRegencyLabel => 'Regency Romance';

  @override
  String get styleRegencyBlurb =>
      'Courtly and swoony — ballrooms, wit, and longing behind manners.';

  @override
  String get styleHorrorLabel => 'Horror / Dread';

  @override
  String get styleHorrorBlurb =>
      'Eerie and creeping — wrongness in the ordinary, dread in the dark.';

  @override
  String get styleLitrpgLabel => 'LitRPG / System';

  @override
  String get styleLitrpgBlurb =>
      'Gamified progression — stats, skills, levels, and quest prompts.';

  @override
  String get styleChaoticComedyLabel => 'Chaotic Comedy';

  @override
  String get styleChaoticComedyBlurb =>
      'Unhinged, fast, absurd — gremlin energy that still moves the plot.';

  @override
  String get toneModernLabel => 'Modern natural';

  @override
  String get toneModernBlurb => 'Contemporary, clear, and emotionally real.';

  @override
  String get toneCinematicLabel => 'Cinematic';

  @override
  String get toneCinematicBlurb =>
      'Visual, vivid, and controlled — like a great scene on screen.';

  @override
  String get toneLiteraryLabel => 'Literary';

  @override
  String get toneLiteraryBlurb =>
      'Evocative and polished, without purple prose.';

  @override
  String get toneTenseLabel => 'Tense';

  @override
  String get toneTenseBlurb => 'Lean, sharp, and suspenseful.';

  @override
  String get toneWarmLabel => 'Warm';

  @override
  String get toneWarmBlurb => 'Human, intimate, and quietly tender.';

  @override
  String get toneWryLabel => 'Wry';

  @override
  String get toneWryBlurb => 'Dry, contemporary wit with a little bite.';

  @override
  String get toneFormalPeriodLabel => 'Formal & period';

  @override
  String get toneFormalPeriodBlurb =>
      'Deliberate, elegant, and more ceremonious.';

  @override
  String get chatModeFreePlayLabel => 'Free Play';

  @override
  String get chatModeFreePlayBlurb => 'Versatile — follows your lead.';

  @override
  String get chatModeSagaLabel => 'Saga';

  @override
  String get chatModeSagaBlurb => 'Plot momentum — events, stakes, twists.';

  @override
  String get chatModeSlowBurnLabel => 'Slow Burn';

  @override
  String get chatModeSlowBurnBlurb => 'Closeness builds gradually.';

  @override
  String get chatModeGroundedLabel => 'Grounded';

  @override
  String get chatModeGroundedBlurb => 'Natural and present — understated.';

  @override
  String get chatModeComposedLabel => 'Composed';

  @override
  String get chatModeComposedBlurb => 'Calm, measured, restrained.';

  @override
  String get chatModeArdentLabel => 'Ardent';

  @override
  String get chatModeArdentBlurb => 'Passionate and fast — heat rises quickly.';

  @override
  String get chatModeLengthShort => 'Short';

  @override
  String get chatModeLengthMedium => 'Medium';

  @override
  String get chatModeLengthLong => 'Long';

  @override
  String get sceneMomentDialogue => 'Words exchanged';

  @override
  String get sceneMomentCombat => 'Blows exchanged';

  @override
  String get sceneMomentRomantic => 'A tender moment';

  @override
  String get sceneMomentIntimate => 'A private hour';

  @override
  String get sceneMomentExploration => 'Ground covered';

  @override
  String get sceneMomentExistential => 'A hard reckoning';

  @override
  String get sceneMomentCosmic => 'Something vast';

  @override
  String get sceneMomentMundane => 'An ordinary hour';

  @override
  String get sceneMomentFallback => 'A moment';

  @override
  String get sharedNavRealms => 'Realms';

  @override
  String get sharedCreateForgeWorldTitle => 'Forge a World';

  @override
  String get sharedCreateForgeWorldSubtitle =>
      'A full RPG setting — lore, scenes, cast, and a narrator or lead character.';

  @override
  String get sharedCreateCharacterTitle => 'Create a Character';

  @override
  String get sharedCreateCharacterSubtitle =>
      'A character-first story — one central companion; the wider cast can emerge over time.';

  @override
  String get sharedCreatePersonaTitle => 'Create a Persona';

  @override
  String get sharedCreatePersonaSubtitle =>
      'A saved identity — who you are when you cross over into a story.';

  @override
  String get sharedAgeConfirmTitle => 'Before you continue';

  @override
  String get sharedAgeConfirmBody => 'Mature themes are for adults only.';

  @override
  String get sharedAgeConfirmButton => 'I\'m 18 or older';

  @override
  String get sharedTopBarProfileTooltip => 'Profile';

  @override
  String get sharedInkUnlimitedSemantic => 'Unlimited Story Ink';

  @override
  String get sharedInkBalanceSemantic => 'Story Ink balance';

  @override
  String sharedInkCountSemantic(int balance) {
    return '$balance Story Ink';
  }

  @override
  String get sharedInkMembershipTooltip => 'Story Ink · open Membership';

  @override
  String get sharedDialCodeTitle => 'Choose your realm';

  @override
  String get sharedDialCodeSearchHint => 'Search country or code';

  @override
  String get sharedReadMore => 'Read more';

  @override
  String get sharedShowLess => 'Show less';

  @override
  String get sharedOpeningStageGate => 'Opening the gate…';

  @override
  String get sharedOpeningStageStirs => 'The world stirs…';

  @override
  String get sharedOpeningStageWaiting => 'Your story is waiting…';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsAppVersion(String version) {
    return 'Everlore v$version';
  }

  @override
  String get settingsSectionReminders => 'Reminders';

  @override
  String get settingsSectionPrivacy => 'Privacy';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsBlockedContentRow => 'Blocked content';

  @override
  String get settingsDeleteAccountRow => 'Delete account';

  @override
  String get settingsDeletingAccountRow => 'Deleting your account…';

  @override
  String get settingsMatureEnabledNotice =>
      'Mature content enabled for eligible worlds.';

  @override
  String get settingsMatureDisabledNotice => 'Mature content disabled.';

  @override
  String get settingsPreferenceUpdateError =>
      'Could not update that preference. Please try again.';

  @override
  String get settingsDeleteAccountDialogTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountDialogBody =>
      'This permanently deletes your profile, all your realms and chats, and any worlds you created. This cannot be undone.';

  @override
  String get settingsAccountDeletedNotice => 'Your account was deleted.';

  @override
  String get settingsDeleteAccountError =>
      'Your account was not deleted. Please try again.';

  @override
  String get settingsAllowNotificationsNotice =>
      'Allow notifications for Everlore, then turn this on.';

  @override
  String get settingsStoryRemindersTitle => 'Story reminders';

  @override
  String get settingsStoryRemindersSubtitle =>
      'A gentle nudge when a story is waiting.';

  @override
  String get settingsMessagesTitle => 'Messages from your stories';

  @override
  String get settingsMessagesSubtitle =>
      'When someone writes to you, or a story moves on while you\'re away.';

  @override
  String get settingsShareUsageTitle => 'Share usage and crash reports';

  @override
  String get settingsShareUsageSubtitle =>
      'Helps us find and fix problems. Never includes what you write.';

  @override
  String get profileOpeningLoader => 'Opening your profile';

  @override
  String get profileOneMomentLoader => 'One moment';

  @override
  String get profileDefaultName => 'Traveler';

  @override
  String get profileNameUpdatedNotice => 'Name updated.';

  @override
  String get profileSaveNameError =>
      'Could not save that name. Please try again.';

  @override
  String get profileInterestsUpdatedNotice => 'Interests updated.';

  @override
  String get profileSaveInterestsError =>
      'Could not save your interests. Please try again.';

  @override
  String get profileYourPersonasRow => 'Your personas';

  @override
  String get profileYourWorldsRow => 'Your worlds';

  @override
  String get profileGuestKeepStoryBody =>
      'Sign in to save everything you\'ve done and play on any device.';

  @override
  String get profileSignInButton => 'Sign in';

  @override
  String get profileSignOutButton => 'Sign out';

  @override
  String get profileOrDivider => 'or';

  @override
  String get profileContinueWithGoogle => 'Continue with Google';

  @override
  String get profileSigningIn => 'Signing in…';

  @override
  String get profileGoogleUnavailable =>
      'Google sign-in is not available right now.';

  @override
  String get profileGoogleSignInError =>
      'Could not sign in with Google. Please try again.';

  @override
  String get profileSignInGuestTitle => 'Keep Your Story';

  @override
  String get profileSignInTitle => 'Cross the Threshold';

  @override
  String get profileSignInGuestSubtitle =>
      'Sign in to save everything you have done and play on from any device.';

  @override
  String get profileSignInSubtitle =>
      'Sign in to step back into your realms and continue your story.';

  @override
  String profileCodeSentNotice(String phone) {
    return 'A verification code was sent to $phone';
  }

  @override
  String get profileSendCodeError =>
      'Could not send the code. Please try again.';

  @override
  String get profileVerifyCodeError =>
      'Could not verify the code. Please try again.';

  @override
  String profileTryAgainIn(String time) {
    return 'Try again in $time';
  }

  @override
  String get profileSendCodeButton => 'Send the Code';

  @override
  String get profileSendingCode => 'Sending code…';

  @override
  String get profileEnterCodePrompt => 'Enter the code we sent.';

  @override
  String get profileChangeAction => 'Change';

  @override
  String get profileSendNewCodeButton => 'Send new code';

  @override
  String get profileEnterRealmButton => 'Enter the Realm';

  @override
  String get profileCheckingCode => 'Checking…';

  @override
  String profileResendCodeIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get profileResendCode => 'Resend code';

  @override
  String get profileInterestsTitle => 'Your Interests';

  @override
  String get profileInterestsEmptySubtitle =>
      'Pick the kinds of stories you love and we\'ll surface those realms first.';

  @override
  String get profileInterestsFilledSubtitle =>
      'Realms in these styles are surfaced first.';

  @override
  String get profileSaveInterestsButton => 'Save interests';

  @override
  String get profileChooseAtLeastOne => 'Choose at least one';

  @override
  String get profileInterestsSheetTitle => 'Which worlds call to you?';

  @override
  String get profileInterestsSheetSubtitle =>
      'Tap to add or remove. We\'ll summon matching realms first.';

  @override
  String get membershipTitle => 'Membership & Ink';

  @override
  String get membershipLoadError => 'Could not open memberships right now.';

  @override
  String get membershipTierFree => 'FREE';

  @override
  String get membershipTierPremium => 'PREMIUM';

  @override
  String get membershipTierCreator => 'CREATOR';

  @override
  String get membershipPromoHeader => 'WHILE THE INK FLOWS FREE';

  @override
  String get membershipPromoStoriesTitle => 'Every story, without counting';

  @override
  String get membershipPromoStoriesDesc => 'Write as many turns as you like.';

  @override
  String get membershipPromoForgeTitle => 'Forge your own worlds';

  @override
  String get membershipPromoForgeDesc =>
      'Make worlds and characters, whatever your membership.';

  @override
  String get membershipPromoArtTitle => 'Portraits and drafts, free';

  @override
  String get membershipPromoArtDesc =>
      'Cover art and story drafts cost no ink.';

  @override
  String get membershipPromoFootnote =>
      'Memberships return when the promotion ends. Everything you write now stays yours.';

  @override
  String get membershipSectionPlans => 'MEMBERSHIPS';

  @override
  String get membershipPlanPremiumTitle => 'Premium';

  @override
  String get membershipPlanPremiumDesc =>
      '3,000 Ink each month · generous everyday play · forge access';

  @override
  String get membershipPlanCreatorTitle => 'Creator';

  @override
  String get membershipPlanCreatorDesc =>
      '6,000 Ink each month · larger forge allowance · publish worlds';

  @override
  String get membershipSectionAddInk => 'ADD INK';

  @override
  String get membershipPackSmallTitle => 'Small refill';

  @override
  String get membershipPackPopularTitle => 'Most popular';

  @override
  String get membershipPackDeepTitle => 'Deep reserves';

  @override
  String get membershipPackDescription => 'A one-time Story Ink refill.';

  @override
  String get membershipRefillsUnavailable =>
      'Ink refills are not available yet. Your balance and everything you have written stay exactly as they are.';

  @override
  String get membershipYourStoryInkHeader => 'YOUR STORY INK';

  @override
  String get membershipUnlimitedInk => 'Unlimited Ink';

  @override
  String membershipInkBalance(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted Ink',
      one: '$formatted Ink',
    );
    return '$_temp0';
  }

  @override
  String get membershipUnlimitedSubtitle =>
      'Write as much as you like — for a limited time.';

  @override
  String membershipBalanceSubtitle(String tier) {
    return '$tier · Standard turns cost 1 Ink. A turn that fails never spends it.';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsLoadError => 'Could not load notifications.';

  @override
  String get notificationsEmpty => 'Nothing has happened while you were away.';

  @override
  String get notificationsSectionToday => 'Today';

  @override
  String get notificationsSectionEarlier => 'Earlier';

  @override
  String notificationsTimeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h',
      one: '1h',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTimeYesterday => 'Yesterday';

  @override
  String notificationsTimeMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String notificationsTimeShortDate(int month, int day, int year) {
    return '$month/$day/$year';
  }

  @override
  String get moderationLoadBlocksError =>
      'Could not load your blocked content.';

  @override
  String moderationCreatorUnblockedNotice(String name) {
    return '$name unblocked. Their worlds are back.';
  }

  @override
  String moderationWorldUnblockedNotice(String title) {
    return '$title is visible again.';
  }

  @override
  String get moderationUndoError => 'Could not undo that. Try again.';

  @override
  String get moderationLoadingBlocks => 'Loading your blocks';

  @override
  String get moderationOfflineEyebrow => 'OFFLINE';

  @override
  String get moderationLoadBlocksTitle => 'Could not load your blocks';

  @override
  String get moderationEmptyEyebrow => 'ALL CLEAR';

  @override
  String get moderationEmptyTitle => 'Nothing is blocked';

  @override
  String get moderationEmptyMessage =>
      'Worlds and creators you hide will collect here, so you can let them back in whenever you want.';

  @override
  String get moderationBlocksPrivacyNote =>
      'These only affect what you see. Nobody is told they were blocked.';

  @override
  String get moderationBlockedCreatorsHeader => 'BLOCKED CREATORS';

  @override
  String get moderationBlockedCreatorSubtitle =>
      'Every world they publish is hidden';

  @override
  String get moderationHiddenWorldsHeader => 'HIDDEN WORLDS';

  @override
  String get moderationHiddenWorldSubtitle => 'Hidden from Explore and search';

  @override
  String get moderationUndoAction => 'Undo';

  @override
  String get moderationGenericError => 'Something went wrong. Try again.';

  @override
  String get moderationReportWorldTitle => 'Report this world';

  @override
  String get moderationReportWorldSubtitle =>
      'Tell us it breaks the rules. Private and anonymous.';

  @override
  String get moderationHideWorldTitle => 'Hide this world';

  @override
  String get moderationHideWorldSubtitle =>
      'Remove it from your Explore and search results.';

  @override
  String get moderationWorldHiddenNotice =>
      'Hidden. You will not see this world again.';

  @override
  String get moderationBlockCreatorTitle => 'Block this creator';

  @override
  String get moderationBlockCreatorSubtitle =>
      'Hide every world they publish, now and later.';

  @override
  String get moderationCreatorBlockedNotice =>
      'Creator blocked. Their worlds are hidden.';

  @override
  String get moderationActionsFootnote =>
      'Hiding and blocking only affect what you see. Manage them any time in Profile → Blocked content.';

  @override
  String get moderationReportSentNotice =>
      'Report sent. Our team will review it.';

  @override
  String get moderationReportSendError =>
      'Could not send the report. Check your connection and retry.';

  @override
  String get moderationReportMessageTitle => 'Report this message';

  @override
  String get moderationReportPictureTitle => 'Report this picture';

  @override
  String get moderationReportCreatorTitle => 'Report this creator';

  @override
  String get moderationReportMessageBlurb =>
      'Reports are private, and we read every one.';

  @override
  String get moderationReportWorldBlurb =>
      'Reports are private — the creator is never told who reported them. Anything that breaks our rules is removed.';

  @override
  String get moderationReportDetailsRequiredHeader => 'WHAT IS WRONG?';

  @override
  String get moderationReportDetailsOptionalHeader =>
      'ANYTHING TO ADD? (OPTIONAL)';

  @override
  String get moderationReportDetailsRequiredHint =>
      'Describe the problem so we can act on it.';

  @override
  String get moderationReportDetailsOptionalHint =>
      'Add detail that would help us review this.';

  @override
  String get moderationSendReportButton => 'SEND REPORT';

  @override
  String get moderationReasonMinorSafetyLabel =>
      'Sexual content involving minors';

  @override
  String get moderationReasonMinorSafetyBlurb =>
      'Anyone written or depicted as under 18 in a sexual situation.';

  @override
  String get moderationReasonNonConsensualLabel =>
      'Non-consensual sexual content';

  @override
  String get moderationReasonNonConsensualBlurb =>
      'Sexual content that ignores or overrides consent.';

  @override
  String get moderationReasonHarassmentLabel => 'Harassment or hate';

  @override
  String get moderationReasonHarassmentBlurb =>
      'Attacks on a person or a group, slurs, or targeted abuse.';

  @override
  String get moderationReasonViolenceLabel => 'Violence or threats';

  @override
  String get moderationReasonViolenceBlurb =>
      'Threats against real people, or content glorifying real violence.';

  @override
  String get moderationReasonSelfHarmLabel => 'Self-harm or suicide';

  @override
  String get moderationReasonSelfHarmBlurb =>
      'Content encouraging someone to hurt themselves.';

  @override
  String get moderationReasonIllegalLabel => 'Illegal content';

  @override
  String get moderationReasonIllegalBlurb =>
      'Content that breaks the law where you or others live.';

  @override
  String get moderationReasonSpamLabel => 'Spam or misleading';

  @override
  String get moderationReasonSpamBlurb =>
      'Advertising, scams, or a world that is not what it claims to be.';

  @override
  String get moderationReasonOtherLabel => 'Something else';

  @override
  String get moderationReasonOtherBlurb =>
      'Tell us what is wrong in your own words.';

  @override
  String get homeLoadRealmsError => 'Could not load your realms.';

  @override
  String get homeLoadMoreRealmsError => 'Could not load more realms.';

  @override
  String get homeOpenRealmError => 'Could not open that realm.';

  @override
  String get homeArchiveRealmError => 'Could not archive that realm.';

  @override
  String get homeDeleteRealmError => 'Could not delete that realm.';

  @override
  String get playQueuedRewindSettling =>
      'Rewind still settling — your message is queued.';

  @override
  String get playQueuedPreviousTurn =>
      'Finishing the previous turn — your message is queued.';

  @override
  String get playGatheringScene => 'Gathering the scene…';

  @override
  String get playWorldStumbled => 'The world stumbled — trying again…';

  @override
  String get playReconnectingScene => 'Reconnecting this scene…';

  @override
  String get playReplayFailed => 'Could not replay this response.';

  @override
  String get playSceneNotSaved =>
      'This scene could not be saved. Please try again.';

  @override
  String get playSceneNotStarted =>
      'The scene could not start. Please try again.';

  @override
  String get playMomentUnseen => 'This moment stays unseen.';

  @override
  String get playMediaPictureFailed => 'Could not create this picture.';

  @override
  String get playMediaFilmFailed => 'Could not create this film.';

  @override
  String get playMediaVoiceFailed => 'Could not play this voice.';

  @override
  String get playSignInToLoad => 'Please sign in to load this world.';

  @override
  String get playSaveRelationshipError => 'Could not save the relationship.';

  @override
  String get playSaveCharacterError => 'Could not save character changes.';

  @override
  String get playUpdateDetailError => 'Could not update the story detail.';

  @override
  String get playReuseProtagonistError => 'Could not reuse that protagonist.';

  @override
  String get playTrackCharacterError =>
      'Could not track this character. Please try again.';

  @override
  String get playUpdateSettingsError =>
      'Could not update settings. Please try again.';

  @override
  String get playResetError =>
      'Could not reset this playthrough. Please try again.';

  @override
  String get playRewindConfirmError =>
      'Could not confirm the rewind. Reconnecting to your story…';

  @override
  String get playSaveEditError => 'Could not save edit. Please try again.';

  @override
  String get playReplayTimedOut => 'The replay timed out. Please try again.';

  @override
  String get playLostConnectionUnsaved =>
      'We lost the connection before this scene could be saved. Please try again.';

  @override
  String get playQueuedUntilReconnect =>
      'Your message is queued until the story reconnects.';

  @override
  String get playSendingWhenSettles => 'Sending when this scene settles…';

  @override
  String get forgeRestMessage =>
      'The forge needs rest — only 5 worlds may be crafted per day.';

  @override
  String get forgeMembershipMessage =>
      'Only Premium and Creator wielders may forge worlds.';

  @override
  String get forgeSessionFadedContinue =>
      'Your session has faded. Sign in to continue.';

  @override
  String get forgeSessionFadedAgain =>
      'Your session has faded. Sign in again to continue.';

  @override
  String get forgeAlreadyReleased =>
      'This world has already been released to the realm.';

  @override
  String get forgeFlickered => 'The arcane forge flickered. Please try again.';

  @override
  String get forgeDraftNeedsPremium =>
      'Drafting a world for you needs Premium or Creator.';

  @override
  String get creatorTooManyDrafts => 'Too many drafts — try again shortly.';

  @override
  String get forgeDraftFailed => 'Could not draft the world. Please try again.';

  @override
  String get creatorImageNeedsPremium =>
      'Image uploads and generation need Premium or Creator.';

  @override
  String get creatorTooManyImages =>
      'Too many image requests — try again shortly.';

  @override
  String get creatorImageFailed =>
      'Could not process the image. Please try again.';

  @override
  String get forgeNeedsVitalForce =>
      'Define at least one Vital Force — adventurers need measurable attributes.';

  @override
  String get forgeVitalForceNeedsDescription =>
      'Each Vital Force needs a description.';

  @override
  String get characterDraftNeedsPremium =>
      'Drafting a character for you needs Premium or Creator.';

  @override
  String get characterDraftFailed =>
      'Could not draft the character. Please try again.';

  @override
  String get characterNeedsBasics =>
      'Give your character a name, a tagline, and a personality.';

  @override
  String get characterCreateNeedsPremium =>
      'Character creation needs a Premium or Creator account.';

  @override
  String get characterCreateTooMany =>
      'Too many creations for now — please try again later.';

  @override
  String get characterCreateFailed =>
      'Something went wrong creating your character. Please try again.';

  @override
  String get forgePresetHealthDescription =>
      'How much harm you can take before you fall.';

  @override
  String get forgePresetManaDescription => 'The magic you can still draw on.';

  @override
  String get forgePresetSanityDescription =>
      'How firmly your mind holds together.';

  @override
  String get forgePresetHonourDescription =>
      'How others judge your word and deeds.';

  @override
  String get forgePresetGoldDescription => 'The coin you carry.';

  @override
  String get forgePresetStrengthDescription => 'Your raw physical might.';

  @override
  String get errorConnectivity =>
      'Could not reach Everlore. Check your connection and try again.';

  @override
  String get pushChannelName => 'Messages';

  @override
  String get pushChannelDescription =>
      'Messages from the people in your chats.';

  @override
  String get reminderChannelDescription =>
      'A gentle nudge when your story is waiting.';

  @override
  String get notificationFilmGone => 'That film is no longer there.';

  @override
  String get notificationStoryGone => 'That story is no longer there.';

  @override
  String playTravelFromTo(String origin, String destination) {
    return 'Traveled from $origin to $destination';
  }

  @override
  String playTravelTo(String destination) {
    return 'Traveled to $destination';
  }

  @override
  String playTravelDeparted(String origin) {
    return 'Departed $origin';
  }

  @override
  String get reminderBody1 => 'Your story is waiting where you left it.';

  @override
  String get reminderBody2 => 'The story hasn\'t moved on without you.';

  @override
  String get reminderBody3 => 'Your place in the story is still held.';

  @override
  String get membershipStoreUnreachable =>
      'The store could not be reached. Try again in a moment.';

  @override
  String get membershipStoreCouldNotFinish =>
      'The store could not finish this purchase.';

  @override
  String get membershipStoreCouldNotConfirm =>
      'We could not confirm this purchase yet. It will be restored safely when you reopen Everlore.';

  @override
  String get membershipStoreCouldNotStart =>
      'The store could not start this purchase.';

  @override
  String get moderationUnknownCreator => 'Unknown';

  @override
  String get moderationUntitledWorld => 'Untitled world';

  @override
  String get sceneTagDialogue => 'Dialogue';

  @override
  String get sceneTagCombat => 'Combat';

  @override
  String get sceneTagRomantic => 'Romantic';

  @override
  String get sceneTagIntimate => 'Intimate';

  @override
  String get sceneTagExploration => 'Exploration';

  @override
  String get sceneTagExistential => 'Existential';

  @override
  String get sceneTagCosmic => 'Cosmic';

  @override
  String get sceneTagMundane => 'Mundane';

  @override
  String get timeAdvanceHours => 'several hours';

  @override
  String get timeAdvanceDay => 'a day';

  @override
  String get timeAdvanceDays => 'several days';

  @override
  String get timeAdvanceSeason => 'a season';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreEpic => 'Epic';

  @override
  String get genreDark => 'Dark';

  @override
  String get genreHorror => 'Horror';

  @override
  String get genreModern => 'Modern';

  @override
  String get genreCozy => 'Cozy';

  @override
  String get notificationsBodyFilmReady => 'Your film is ready';

  @override
  String notificationsBodyReplied(String name) {
    return '$name replied';
  }

  @override
  String get notificationsBodyStoryMovedOn => 'Your story has moved on';

  @override
  String notificationsBodyMessage(String name) {
    return '$name sent you a message';
  }

  @override
  String notificationsBodyPicture(String name) {
    return '$name sent you a picture';
  }

  @override
  String get errorStoryBusy =>
      'Your story is busy for a moment. Try again shortly.';

  @override
  String get errorTryShortly => 'That needs a moment. Try again shortly.';

  @override
  String get errorVoicesResting => 'Their voices rest until tomorrow.';

  @override
  String get errorPainterResting => 'The painter rests until tomorrow.';

  @override
  String get errorWorldLimit =>
      'You are already keeping as many worlds as this membership allows.';

  @override
  String get errorGroupNeedsFaces =>
      'Every person needs a face before this group can be shared.';

  @override
  String get errorGroupLinesRefused =>
      'Some lines in this group can\'t be saved. Change them and try again.';

  @override
  String get errorNamesMustDiffer => 'Each person needs a different name.';

  @override
  String get errorWorldChanged =>
      'This world changed while you were editing. Please reopen it.';

  @override
  String get errorImageInvalid =>
      'Choose a PNG, JPEG, WebP, or HEIC image up to 15 MB.';

  @override
  String get errorReportNeedsDetail =>
      'Tell us what is wrong so we can act on this report.';

  @override
  String get errorReportTooLong =>
      'Report details must be at most 1000 characters.';

  @override
  String get errorActionLength =>
      'Write an action between 1 and 4000 characters.';

  @override
  String get errorLineQuiet => 'This line stays quiet.';

  @override
  String get errorMomentUnseen => 'This moment stays unseen.';

  @override
  String get errorLineMinor =>
      'Everlore never writes sexual content involving minors. Rewrite that line and the scene picks up where it left off.';

  @override
  String get errorLineFamily =>
      'Everlore does not write sexual content between family members. Rewrite that line and the scene picks up where it left off.';

  @override
  String get errorPictureMinor =>
      'Everlore will not generate imagery that sexualises a minor. Change the description and try again.';

  @override
  String get errorPictureFamily =>
      'Everlore will not generate sexual imagery involving family members. Change the description and try again.';

  @override
  String get errorPurchaseOtherAccount =>
      'This Google Play purchase belongs to another Everlore account.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Sign in again to continue.';

  @override
  String get errorAccountBlocked => 'This account is blocked.';

  @override
  String get errorSignInToContinue => 'Sign in to continue.';

  @override
  String get errorConfirmAge =>
      'Please confirm you\'re 18 or older to allow mature themes.';

  @override
  String get errorCodeInvalid =>
      'That code isn\'t right. Check it and try again.';

  @override
  String get errorCodeLocked => 'Too many tries. Send a new code.';

  @override
  String get errorCodeExpired => 'That code has expired. Send a new code.';

  @override
  String get errorVerifyLimited =>
      'Too many tries. Wait a few minutes, then send a new code.';

  @override
  String get errorSendLimited =>
      'You\'ve asked for a lot of codes. Wait 10 minutes, then try again.';

  @override
  String get errorPhoneInvalid =>
      'That number doesn\'t look right. Check it and try again.';

  @override
  String get errorVerifyUnavailable =>
      'We couldn\'t send or check codes just now. Try again in a moment.';

  @override
  String get groupErrorAddTitle => 'Add a title.';

  @override
  String get groupErrorAddSetting => 'Add where they are.';

  @override
  String get groupErrorAddName => 'Add a name.';

  @override
  String get groupErrorAddLook => 'Add how they look.';

  @override
  String get groupErrorAddPersonality => 'Add a personality.';

  @override
  String get groupErrorAddKnowsYou => 'Add how they know you.';

  @override
  String groupErrorTooLong(int count) {
    return 'Keep this under $count characters.';
  }

  @override
  String groupErrorPeopleCount(int min, int max) {
    return 'A group needs $min to $max people.';
  }

  @override
  String get groupErrorAgeRange => 'Age must be a whole number from 18 to 99.';

  @override
  String get groupErrorAgeMinimum => 'Age must be 18 or over.';

  @override
  String get groupErrorAddText => 'Add something here.';

  @override
  String get groupErrorOneShortLine =>
      'Keep this to one line of 120 characters or fewer.';

  @override
  String get groupErrorOneLine => 'Keep this to one line.';

  @override
  String get groupErrorNameCharacters =>
      'Names can\'t contain : * or @, or start or end with a space.';

  @override
  String get groupErrorAddVoiceLine => 'Add at least one line.';

  @override
  String get groupErrorVoiceLinesMax => 'Keep this to 8 lines or fewer.';

  @override
  String get groupErrorFirstMessages =>
      'Each person needs exactly 3 first messages.';

  @override
  String get groupErrorAddTopic => 'Add at least one topic.';

  @override
  String get groupErrorAddOpening => 'Add at least one opening line.';

  @override
  String get groupErrorOpeningName =>
      'This line has to name someone in the group.';

  @override
  String get groupErrorCheckLines =>
      'Some lines in this group can\'t be saved. Check each part and try again.';

  @override
  String get groupFaceSlow =>
      'This is taking longer than usual. Try again in a while.';

  @override
  String get errorTryInAMoment => 'Try again in a moment.';

  @override
  String get mediaVideoResting => 'The visions rest until tomorrow.';

  @override
  String get mediaRequestResting => 'The requested media waits until tomorrow.';

  @override
  String storyDateDay(int day) {
    return 'Day $day';
  }

  @override
  String storyDateDayOfMonth(int day, String month) {
    return 'Day $day of $month';
  }

  @override
  String storyDateMonth(String month) {
    return 'of $month';
  }

  @override
  String storyDateYear(int year) {
    return 'Year $year';
  }

  @override
  String get tomeCalendarFallback => 'Calendar';

  @override
  String get tomeTimelineFallback => 'Timeline';

  @override
  String get tomePlaceUnnamedFallback => 'An unnamed place';

  @override
  String get tomePlaceFallback => 'This place';

  @override
  String get chronicleErrorLoad => 'Could not load this chronicle.';

  @override
  String get chronicleErrorLoadMemories => 'Could not load these memories.';

  @override
  String get chronicleErrorSaveMemory => 'Could not save that memory.';

  @override
  String get chronicleErrorDeleteMemory => 'Could not delete that memory.';

  @override
  String get chronicleErrorSaveChange => 'Could not save that change.';

  @override
  String get chronicleErrorLoadCalendar => 'Could not load the calendar.';

  @override
  String get chronicleErrorSwitchTimeline => 'Could not switch timeline.';

  @override
  String get chronicleErrorLoadPlaces => 'Could not load places.';

  @override
  String get chronicleErrorLoadBonds => 'Could not load bonds.';

  @override
  String get chronicleErrorLoadThreads => 'Could not load threads.';

  @override
  String get chronicleErrorLoadRecap => 'Could not load the recap.';

  @override
  String countryName(String iso) {
    String _temp0 = intl.Intl.selectLogic(iso, {'other': ''});
    return '$_temp0';
  }
}
