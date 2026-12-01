import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// Profile section holding the two language rows.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// Row that picks the language of menus and buttons.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguageLabel;

  /// Row that picks the language stories are written in.
  ///
  /// In en, this message translates to:
  /// **'Story language'**
  String get storyLanguageLabel;

  /// Settings switch title.
  ///
  /// In en, this message translates to:
  /// **'Allow mature themes'**
  String get settingsMatureTitle;

  /// Settings switch subtitle under the mature themes title.
  ///
  /// In en, this message translates to:
  /// **'Needed before a world with mature themes will open.'**
  String get settingsMatureSubtitle;

  /// Text put in the message box when the player picks a bond action; written in the story's language, not the app's.
  ///
  /// In en, this message translates to:
  /// **'*I approach {name}.* '**
  String bondDraftApproach(String name);

  /// Text put in the message box when the player picks a bond action; written in the story's language, not the app's.
  ///
  /// In en, this message translates to:
  /// **'*I turn to {name}.* \"How are you feeling?\" '**
  String bondDraftCheckIn(String name);

  /// Text put in the message box when the player picks a bond action; written in the story's language, not the app's.
  ///
  /// In en, this message translates to:
  /// **'*I set out to find {name}.* '**
  String bondDraftSeekOut(String name);

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get relationSister;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get relationBrother;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relationDaughter;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relationSon;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Aunt'**
  String get relationAunt;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Uncle'**
  String get relationUncle;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Grandmother'**
  String get relationGrandmother;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Grandfather'**
  String get relationGrandfather;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Niece'**
  String get relationNiece;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Nephew'**
  String get relationNephew;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Cousin'**
  String get relationCousin;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Wife'**
  String get relationWife;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Husband'**
  String get relationHusband;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Fiancé'**
  String get relationFiance;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Fiancée'**
  String get relationFiancee;

  /// A family relationship as the player picks it; the value sent to the server stays English.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get relationPartner;

  /// Noa's greeting on the first onboarding step. Keep concise for the speech bubble.
  ///
  /// In en, this message translates to:
  /// **'So. You found your way to Everlore. I\'m {name}. I\'ll have you in a story in under a minute.'**
  String onboardingHello(String name);

  /// One-time note from Noa on the hello step when the phone is in pt or es and the switch is on.
  ///
  /// In en, this message translates to:
  /// **'By the way, stories and the app can be in your language too. Change it in Profile → Language.'**
  String get onboardingLanguageHint;

  /// Noa's line on the name step.
  ///
  /// In en, this message translates to:
  /// **'First, what should I call you?'**
  String get onboardingName;

  /// Noa's opening line on the interests step. Short for the tight bubble.
  ///
  /// In en, this message translates to:
  /// **'What pulls you in? Pick up to five.'**
  String get onboardingInterests;

  /// Noa's line after the player picks 1-4 interests. Short for the tight bubble.
  ///
  /// In en, this message translates to:
  /// **'Good taste. Keep going, or carry on.'**
  String get onboardingInterestsPicked;

  /// Noa's line when the player reaches 5 interests. Short for the tight bubble.
  ///
  /// In en, this message translates to:
  /// **'Five. Decisive. I like that.'**
  String get onboardingInterestsFive;

  /// Noa's line when the player taps a 6th interest. Short for the tight bubble.
  ///
  /// In en, this message translates to:
  /// **'Five is plenty. Drop one if you must.'**
  String get onboardingInterestsLimit;

  /// Noa's line on the gender step.
  ///
  /// In en, this message translates to:
  /// **'And how should the story see you?'**
  String get onboardingGender;

  /// Noa's line on the mature themes step.
  ///
  /// In en, this message translates to:
  /// **'Some stories get… warm. Are you over 18?'**
  String get onboardingMature;

  /// Noa's line on the pick step once the starter cards turn over.
  ///
  /// In en, this message translates to:
  /// **'Pick one. I\'ll know if you\'re stalling.'**
  String get onboardingPick;

  /// Noa's line on the pick step while starter cards are dealt.
  ///
  /// In en, this message translates to:
  /// **'Let me find stories that suit you…'**
  String get onboardingPickFinding;

  /// Noa's second waiting line on the pick step before cards flip.
  ///
  /// In en, this message translates to:
  /// **'Almost… these are good ones.'**
  String get onboardingPickAlmost;

  /// Noa's line once the player picks a starter story.
  ///
  /// In en, this message translates to:
  /// **'Good choice.'**
  String get onboardingPicked;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Epic fantasy'**
  String get onboardingInterestEpic;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Anime & battles'**
  String get onboardingInterestBattle;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Slow-burn romance'**
  String get onboardingInterestRomance;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Flirty & teasing'**
  String get onboardingInterestFlirty;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Dark romance'**
  String get onboardingInterestDarkrom;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Mystery & noir'**
  String get onboardingInterestNoir;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Cyberpunk'**
  String get onboardingInterestCyber;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Dark academia'**
  String get onboardingInterestAcademia;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Horror'**
  String get onboardingInterestHorror;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Everyday life'**
  String get onboardingInterestEveryday;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Comedy'**
  String get onboardingInterestComedy;

  /// Interest tile label (max 2 short lines).
  ///
  /// In en, this message translates to:
  /// **'Cozy & whimsical'**
  String get onboardingInterestCozy;

  /// Primary button on the onboarding hello step.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get onboardingHelloBegin;

  /// Field label and hint on the onboarding name step.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboardingNameLabel;

  /// Fallback error shown under the name field when saving fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save your name. Please try again.'**
  String get onboardingNameSaveError;

  /// Continue button on onboarding steps.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Loading label on onboarding Continue buttons.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get onboardingSaving;

  /// Heading above the gender options on onboarding.
  ///
  /// In en, this message translates to:
  /// **'You are…'**
  String get onboardingGenderPrompt;

  /// Skip action on the onboarding gender step.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Male option label on the onboarding gender step.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingGenderMale;

  /// Female option label on the onboarding gender step.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingGenderFemale;

  /// Non-binary option label on the onboarding gender step.
  ///
  /// In en, this message translates to:
  /// **'Non-binary'**
  String get onboardingGenderNonBinary;

  /// Uppercase section label above the onboarding interests grid (1 line).
  ///
  /// In en, this message translates to:
  /// **'WHAT YOU LIKE'**
  String get onboardingInterestsHeading;

  /// Counter showing picked interests out of the maximum.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String onboardingInterestsCount(int count, int max);

  /// Screen reader announcement for the picked interests count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} of {max} picked}}'**
  String onboardingInterestsPickedSemantics(int count, int max);

  /// Skip button on the onboarding interests step.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get onboardingInterestsSurprise;

  /// Non-mature choice card on the onboarding mature step.
  ///
  /// In en, this message translates to:
  /// **'Keep it gentle'**
  String get onboardingMatureGentle;

  /// Mature choice card on the onboarding mature step.
  ///
  /// In en, this message translates to:
  /// **'Allow mature themes'**
  String get onboardingMatureAllow;

  /// Helper note under the mature themes choice cards.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in your profile.'**
  String get onboardingMatureFootnote;

  /// Fallback error when saving the mature themes preference fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update your preferences. Please try again.'**
  String get onboardingMatureSaveError;

  /// Button to swap the four starter stories on the pick step.
  ///
  /// In en, this message translates to:
  /// **'Show me others'**
  String get onboardingPickShowOthers;

  /// Subtitle under the EVERLORE wordmark on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Step into a story that remembers you'**
  String get welcomeTagline;

  /// First feature highlight on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'A living world that remembers everything'**
  String get welcomeFeatureMemory;

  /// Second feature highlight on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Your story, written by your choices'**
  String get welcomeFeatureChoices;

  /// Third feature highlight on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Infinite worlds crafted by our community'**
  String get welcomeFeatureCommunity;

  /// Primary uppercase button on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'BEGIN YOUR JOURNEY'**
  String get welcomeBegin;

  /// Secondary sign-in link on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeExistingAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
