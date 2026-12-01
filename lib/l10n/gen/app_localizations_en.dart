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
      'By the way, stories and the app can be in your language too. Change it in Profile → Language.';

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
  String get storyLanguageOfferQuestion => 'Prefer to play in English?';

  @override
  String get storyLanguageOfferAccept => 'Yes';

  @override
  String get storyLanguageOfferDecline => 'Not now';

  @override
  String get groupLanguageOfferQuestion => 'Prefer to chat in English?';
}
