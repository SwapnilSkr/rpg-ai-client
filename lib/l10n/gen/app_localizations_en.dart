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
}
