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

  /// Short relative time in weeks.
  ///
  /// In en, this message translates to:
  /// **'{count}w ago'**
  String relativeTimeWeeksAgo(int count);

  /// Short relative time in days.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String relativeTimeDaysAgo(int count);

  /// Short relative time in hours.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String relativeTimeHoursAgo(int count);

  /// Short relative time in minutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String relativeTimeMinutesAgo(int count);

  /// Short relative time under one minute (standard form).
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get relativeTimeJustNow;

  /// Short relative time under one minute (compact card form).
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get relativeTimeNow;

  /// Top bar title on the Realms home tab.
  ///
  /// In en, this message translates to:
  /// **'Your Realms'**
  String get homeTitle;

  /// Top bar subtitle on Home when a search returns no realms.
  ///
  /// In en, this message translates to:
  /// **'No matching realms'**
  String get homeNoMatchingRealms;

  /// Top bar subtitle on Home when the player has no realms.
  ///
  /// In en, this message translates to:
  /// **'No realms yet'**
  String get homeNoRealmsYet;

  /// Top bar subtitle showing how many realms the player has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} realm} other{{count} realms}}'**
  String homeRealmCount(int count);

  /// Tooltip for closing the search bar on Home and Explore.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get homeCloseSearchTooltip;

  /// Tooltip for opening the search bar on Home.
  ///
  /// In en, this message translates to:
  /// **'Search realms'**
  String get homeSearchRealmsTooltip;

  /// Hint text inside the Home search field.
  ///
  /// In en, this message translates to:
  /// **'Search your realms'**
  String get homeSearchHint;

  /// Heading on Home when signed out.
  ///
  /// In en, this message translates to:
  /// **'Your realms await'**
  String get homeUnauthTitle;

  /// Body copy on Home when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your adventures and continue your story.'**
  String get homeUnauthMessage;

  /// Primary sign-in button on Home when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get homeSignIn;

  /// Secondary button on Home when signed out.
  ///
  /// In en, this message translates to:
  /// **'Browse Worlds First'**
  String get homeBrowseWorldsFirst;

  /// Uppercase eyebrow when Home search finds no realms.
  ///
  /// In en, this message translates to:
  /// **'NO MATCHES'**
  String get homeEmptySearchEyebrow;

  /// Uppercase eyebrow when Home has no realms yet.
  ///
  /// In en, this message translates to:
  /// **'YOUR REALMS'**
  String get homeEmptyEyebrow;

  /// Title when Home search finds no realms.
  ///
  /// In en, this message translates to:
  /// **'No realms found'**
  String get homeEmptySearchTitle;

  /// Title when Home has no realms yet.
  ///
  /// In en, this message translates to:
  /// **'Your first realm awaits'**
  String get homeEmptyTitle;

  /// Message when Home search finds no realms.
  ///
  /// In en, this message translates to:
  /// **'Try another title or clear the search to see all your realms.'**
  String get homeEmptySearchMessage;

  /// Message when Home has no realms yet.
  ///
  /// In en, this message translates to:
  /// **'Choose a world, step through its threshold, and let your story take its first breath.'**
  String get homeEmptyMessage;

  /// Action button to clear an active search.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeClearSearch;

  /// Action button to go to Explore.
  ///
  /// In en, this message translates to:
  /// **'Explore worlds'**
  String get homeExploreWorlds;

  /// Heading on Home when loading realms fails.
  ///
  /// In en, this message translates to:
  /// **'Could not summon realms'**
  String get homeErrorTitle;

  /// Retry button label on error states.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get homeTryAgain;

  /// Fallback title on the Continue Story card.
  ///
  /// In en, this message translates to:
  /// **'Untitled Story'**
  String get homeUntitledStory;

  /// Subtitle on Continue Story card and primary button on single-story continue sheet.
  ///
  /// In en, this message translates to:
  /// **'Continue your story'**
  String get homeContinueYourStory;

  /// Short Continue CTA label on realm and continue cards.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeContinue;

  /// Button label on the legacy MyHomePage placeholder screen.
  ///
  /// In en, this message translates to:
  /// **'Sign up to use the app'**
  String get homeSignUpToUseApp;

  /// Fallback title for a realm card.
  ///
  /// In en, this message translates to:
  /// **'Untitled Realm'**
  String get realmUntitled;

  /// Kind subtitle for a sentient world.
  ///
  /// In en, this message translates to:
  /// **'Sentient World'**
  String get realmKindSentient;

  /// Kind subtitle for a game master world.
  ///
  /// In en, this message translates to:
  /// **'Game Master World'**
  String get realmKindGameMaster;

  /// Event count on a realm card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} event} other{{count} events}}'**
  String realmEventCount(int count);

  /// Echo count on a realm card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} echo} other{{count} echoes}}'**
  String realmEchoCount(int count);

  /// Story count chip on a realm group card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} story} other{{count} stories}}'**
  String realmStoryCount(int count);

  /// Fallback scene label on a realm group card when scene tag is empty.
  ///
  /// In en, this message translates to:
  /// **'Continue the story'**
  String get realmContinueTheStory;

  /// Tooltip for events stat on a world card.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get realmEventsTooltip;

  /// Tooltip for echoes stat on a world card.
  ///
  /// In en, this message translates to:
  /// **'Echoes'**
  String get realmEchoesTooltip;

  /// Action sheet title to archive a realm.
  ///
  /// In en, this message translates to:
  /// **'Seal Realm (Archive)'**
  String get realmSealOptionTitle;

  /// Action sheet subtitle to archive a realm.
  ///
  /// In en, this message translates to:
  /// **'Preserve your story but hide it from active realms'**
  String get realmSealOptionSubtitle;

  /// Action sheet title to delete a realm.
  ///
  /// In en, this message translates to:
  /// **'Destroy Realm (Delete)'**
  String get realmDestroyOptionTitle;

  /// Action sheet subtitle to delete a realm.
  ///
  /// In en, this message translates to:
  /// **'Permanently erase this realm and all its echoes'**
  String get realmDestroyOptionSubtitle;

  /// Confirmation dialog title when deleting a realm.
  ///
  /// In en, this message translates to:
  /// **'Destroy This Realm?'**
  String get realmDestroyDialogTitle;

  /// Confirmation dialog body when deleting a realm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your realm and all its history, memories, and echoes. This action cannot be undone.'**
  String get realmDestroyDialogBody;

  /// Cancel button in the destroy realm dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep Realm'**
  String get realmDestroyDialogKeep;

  /// Destructive confirm button in the destroy realm dialog.
  ///
  /// In en, this message translates to:
  /// **'Destroy Forever'**
  String get realmDestroyDialogConfirm;

  /// Fallback error when loading playthroughs for a realm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load these playthroughs.'**
  String get realmPlaythroughsLoadError;

  /// Fallback app bar title on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'Your stories'**
  String get realmPlaythroughsDefaultTitle;

  /// Button to start a fresh story in a realm.
  ///
  /// In en, this message translates to:
  /// **'Begin a new story'**
  String get realmBeginNewStory;

  /// Error heading on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'Could not reach your stories'**
  String get realmPlaythroughsErrorTitle;

  /// Uppercase eyebrow when a realm has no stories yet.
  ///
  /// In en, this message translates to:
  /// **'UNWRITTEN CHAPTER'**
  String get realmPlaythroughsEmptyEyebrow;

  /// Empty state title on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'No stories in this realm yet'**
  String get realmPlaythroughsEmptyTitle;

  /// Empty state message on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'Begin a fresh playthrough and this realm will keep every chapter here.'**
  String get realmPlaythroughsEmptyMessage;

  /// Empty state CTA on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'Begin a story'**
  String get realmBeginAStory;

  /// Section header on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get realmPickUpWhereLeftOff;

  /// Subtitle count of stories in progress on the realm playthroughs screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} story in progress} other{{count} stories in progress}}'**
  String realmStoriesInProgress(int count);

  /// Fallback error notice when archiving a playthrough fails.
  ///
  /// In en, this message translates to:
  /// **'Could not archive that playthrough.'**
  String get realmArchiveError;

  /// Fallback error notice when deleting a playthrough fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete that playthrough.'**
  String get realmDeleteError;

  /// Numbered title for a playthrough in a realm.
  ///
  /// In en, this message translates to:
  /// **'Story {index}'**
  String realmStoryNumber(int index);

  /// Turn count on a story card or picker tile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} turn} other{{count} turns}}'**
  String realmTurnCount(int count);

  /// Action sheet title to archive a single story.
  ///
  /// In en, this message translates to:
  /// **'Seal this story'**
  String get realmSealStoryTitle;

  /// Action sheet subtitle to archive a single story.
  ///
  /// In en, this message translates to:
  /// **'Hide it from your active realms'**
  String get realmSealStorySubtitle;

  /// Action sheet title to delete a single story.
  ///
  /// In en, this message translates to:
  /// **'Destroy this story'**
  String get realmDestroyStoryTitle;

  /// Action sheet subtitle to delete a single story.
  ///
  /// In en, this message translates to:
  /// **'Erase it and all its echoes forever'**
  String get realmDestroyStorySubtitle;

  /// Confirmation dialog title when deleting a story.
  ///
  /// In en, this message translates to:
  /// **'Destroy this story?'**
  String get realmDestroyStoryDialogTitle;

  /// Confirmation dialog body when deleting a story.
  ///
  /// In en, this message translates to:
  /// **'This will permanently erase this story and everything that happened in it.'**
  String get realmDestroyStoryDialogBody;

  /// Cancel button in the destroy story dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get realmKeepIt;

  /// Destructive confirm button in the destroy story dialog.
  ///
  /// In en, this message translates to:
  /// **'Destroy forever'**
  String get realmDestroyForever;

  /// Fallback error notice when entering a realm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not enter that realm.'**
  String get realmEnterError;

  /// Title of the persona picker sheet when starting a sentient story.
  ///
  /// In en, this message translates to:
  /// **'Who enters this story?'**
  String get realmPersonaSheetTitle;

  /// Explanation on the persona picker sheet.
  ///
  /// In en, this message translates to:
  /// **'A persona is who you are when you cross over — a name, a history, a way of being.'**
  String get realmPersonaSheetSubtitle;

  /// Uppercase label above the list of saved personas.
  ///
  /// In en, this message translates to:
  /// **'YOUR PERSONAS'**
  String get realmPersonaSheetHeading;

  /// Button to skip choosing a persona when starting a story.
  ///
  /// In en, this message translates to:
  /// **'Continue without one'**
  String get realmContinueWithoutPersona;

  /// Button to create a new persona from the story entry sheet.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get realmCreatePersona;

  /// Heading on the sheet shown when entering a world with existing stories.
  ///
  /// In en, this message translates to:
  /// **'You\'ve wandered here before'**
  String get realmContinueSheetTitle;

  /// Subtitle on the continue sheet when multiple stories exist.
  ///
  /// In en, this message translates to:
  /// **'Your stories in {worldTitle} are waiting. Pick one up or begin anew.'**
  String realmContinueSheetMultiple(String worldTitle);

  /// Subtitle on the continue sheet when one story exists.
  ///
  /// In en, this message translates to:
  /// **'Your story in {worldTitle} awaits. Continue where you left off, or begin a fresh journey.'**
  String realmContinueSheetSingle(String worldTitle);

  /// Secondary button on the single-story continue sheet.
  ///
  /// In en, this message translates to:
  /// **'Begin anew'**
  String get realmBeginAnew;

  /// Subtitle on a story pick tile when turn count is zero and a last visited time exists.
  ///
  /// In en, this message translates to:
  /// **'Last visited {time}'**
  String realmLastVisited(String time);

  /// Fallback subtitle on a story pick tile.
  ///
  /// In en, this message translates to:
  /// **'Ready to continue'**
  String get realmReadyToContinue;

  /// Top bar title on the Explore tab.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// Top bar subtitle on the Explore tab.
  ///
  /// In en, this message translates to:
  /// **'Find worlds and characters'**
  String get exploreSubtitle;

  /// Tooltip for opening the search bar on Explore.
  ///
  /// In en, this message translates to:
  /// **'Search Explore'**
  String get exploreSearchTooltip;

  /// Hint text inside the Explore search field.
  ///
  /// In en, this message translates to:
  /// **'Search worlds and characters'**
  String get exploreSearchHint;

  /// Fallback error when loading published worlds fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load worlds.'**
  String get exploreLoadError;

  /// Short clear button on the filter summary line and filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get exploreClear;

  /// First tab pill and default sort option on Explore.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get exploreTabForYou;

  /// Second tab pill on Explore.
  ///
  /// In en, this message translates to:
  /// **'Group chats'**
  String get exploreTabGroupChats;

  /// Tooltip for the Explore filter button.
  ///
  /// In en, this message translates to:
  /// **'Filter Explore'**
  String get exploreFilterTooltip;

  /// Uppercase eyebrow on the empty Group chats tab.
  ///
  /// In en, this message translates to:
  /// **'GATHERING'**
  String get exploreGroupEmptyEyebrow;

  /// Empty state title when Explore search or filters find nothing.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get exploreNoMatchesTitle;

  /// Empty state title on the Group chats tab when none exist.
  ///
  /// In en, this message translates to:
  /// **'No group chats in view'**
  String get exploreNoGroupsTitle;

  /// Empty state message on Group chats tab when searching.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search terms to uncover more group chats.'**
  String get exploreNoGroupsSearchMessage;

  /// Empty state message on Group chats tab when none exist.
  ///
  /// In en, this message translates to:
  /// **'New group chats are always being forged. Check back soon.'**
  String get exploreNoGroupsMessage;

  /// Error heading on Explore.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the realm'**
  String get exploreErrorTitle;

  /// Uppercase eyebrow on the empty Explore grid.
  ///
  /// In en, this message translates to:
  /// **'ARCHIVE'**
  String get exploreEmptyEyebrow;

  /// Empty state title on Explore when a shelf has no worlds.
  ///
  /// In en, this message translates to:
  /// **'No worlds in view'**
  String get exploreNoWorldsTitle;

  /// Empty state message on Explore when filters or search return nothing.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters or search terms to uncover more realms.'**
  String get exploreNoWorldsSearchMessage;

  /// Empty state message on Explore when a shelf is empty.
  ///
  /// In en, this message translates to:
  /// **'Try another shelf or return soon—new realms are always being forged.'**
  String get exploreNoWorldsMessage;

  /// Action button to clear filters and search on Explore.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get exploreClearFilters;

  /// Action button to return to the For You tab from an empty genre tab.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get exploreShowEverything;

  /// Fallback genre chip label for a character template.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get exploreKindCharacter;

  /// Fallback genre chip label for a sentient world card on Explore.
  ///
  /// In en, this message translates to:
  /// **'Led by a soul'**
  String get exploreKindSentient;

  /// Fallback genre chip label for a standard world card on Explore.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get exploreKindWorld;

  /// Title of the Explore filter bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get exploreFiltersTitle;

  /// Tooltip on the close icon of the Explore filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get exploreFilterCloseTooltip;

  /// Uppercase section label for the kind filter in the Explore filter sheet.
  ///
  /// In en, this message translates to:
  /// **'SHOW'**
  String get exploreFilterShowHeading;

  /// All option in kind filter chips.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exploreFilterAll;

  /// Worlds option in kind filter chips and filter summary.
  ///
  /// In en, this message translates to:
  /// **'Worlds'**
  String get exploreFilterWorlds;

  /// Characters option in kind filter chips and filter summary.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get exploreFilterCharacters;

  /// Uppercase section label for the style filter in the Explore filter sheet.
  ///
  /// In en, this message translates to:
  /// **'INTERESTS'**
  String get exploreFilterInterestsHeading;

  /// Count of selected interests shown in the Explore filter summary line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} interest} other{{count} interests}}'**
  String exploreFilterInterestsCount(int count);

  /// Uppercase section label for the sort options in the Explore filter sheet.
  ///
  /// In en, this message translates to:
  /// **'SORT'**
  String get exploreFilterSortHeading;

  /// Newest sort option in the Explore filter sheet and filter summary.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get exploreFilterNewest;

  /// Primary Apply button on the Explore filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get exploreFilterApply;

  /// App bar title on the browse templates screen.
  ///
  /// In en, this message translates to:
  /// **'Explore Worlds'**
  String get exploreBrowseTitle;

  /// App bar subtitle on the browse templates screen.
  ///
  /// In en, this message translates to:
  /// **'Choose your next adventure'**
  String get exploreBrowseSubtitle;

  /// Search input hint on the browse templates screen.
  ///
  /// In en, this message translates to:
  /// **'Search for a world...'**
  String get exploreBrowseSearchHint;

  /// Error heading on the browse templates screen.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Everlore'**
  String get exploreBrowseErrorTitle;

  /// Uppercase eyebrow when browse templates has no characters.
  ///
  /// In en, this message translates to:
  /// **'CHARACTER FORGE'**
  String get exploreBrowseEmptyCharEyebrow;

  /// Uppercase eyebrow when browse templates search has no results.
  ///
  /// In en, this message translates to:
  /// **'EXPLORE'**
  String get exploreBrowseEmptyEyebrow;

  /// Empty state title when browse templates has no characters.
  ///
  /// In en, this message translates to:
  /// **'No characters here yet'**
  String get exploreBrowseEmptyCharTitle;

  /// Empty state title when browse templates search has no results.
  ///
  /// In en, this message translates to:
  /// **'Nothing answered that search'**
  String get exploreBrowseEmptySearchTitle;

  /// Empty state message when browse templates has no characters.
  ///
  /// In en, this message translates to:
  /// **'Create a character to give this shelf its first voice.'**
  String get exploreBrowseEmptyCharMessage;

  /// Empty state message when browse templates search has no results.
  ///
  /// In en, this message translates to:
  /// **'Try a different phrase, or clear the search to see every realm.'**
  String get exploreBrowseEmptySearchMessage;

  /// Action button to create a character from the empty browse screen.
  ///
  /// In en, this message translates to:
  /// **'Create character'**
  String get exploreBrowseCreateCharacter;

  /// Uppercase section header count of characters on the browse screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} CHARACTER} other{{count} CHARACTERS}}'**
  String exploreBrowseCharacterCount(int count);

  /// Uppercase section header count of worlds found on the browse screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} WORLD FOUND} other{{count} WORLDS FOUND}}'**
  String exploreBrowseWorldsFoundCount(int count);

  /// Fallback title passed to the entry flow if a world title is missing.
  ///
  /// In en, this message translates to:
  /// **'this world'**
  String get worldFallbackTitle;

  /// App bar title when a world cannot be found.
  ///
  /// In en, this message translates to:
  /// **'World Not Found'**
  String get worldNotFoundAppBar;

  /// Uppercase eyebrow on the world not found screen.
  ///
  /// In en, this message translates to:
  /// **'LOST REALM'**
  String get worldNotFoundEyebrow;

  /// Heading on the world not found screen.
  ///
  /// In en, this message translates to:
  /// **'This world is beyond the veil'**
  String get worldNotFoundTitle;

  /// Body copy on the world not found screen.
  ///
  /// In en, this message translates to:
  /// **'It may have been moved or withdrawn. Return to the shelves to find another story.'**
  String get worldNotFoundMessage;

  /// Tooltip on the safety menu button on the World page.
  ///
  /// In en, this message translates to:
  /// **'Report or hide this world'**
  String get worldReportOrHideTooltip;

  /// Hero badge for a character story on the World page.
  ///
  /// In en, this message translates to:
  /// **'Character Story'**
  String get worldBadgeCharacterStory;

  /// Hero badge for a sentient world on the World page.
  ///
  /// In en, this message translates to:
  /// **'Led by one soul'**
  String get worldBadgeLedByOneSoul;

  /// Hero badge for a game master world on the World page.
  ///
  /// In en, this message translates to:
  /// **'Told by a narrator'**
  String get worldBadgeToldByNarrator;

  /// Uppercase panel label for the world's opening invitation.
  ///
  /// In en, this message translates to:
  /// **'WHAT AWAITS'**
  String get worldWhatAwaits;

  /// Uppercase section header on the World page.
  ///
  /// In en, this message translates to:
  /// **'WORLD AT A GLANCE'**
  String get worldAtAGlance;

  /// Fact pill for a character story on the World page.
  ///
  /// In en, this message translates to:
  /// **'Character-first story'**
  String get worldFactCharacterFirst;

  /// Fact pill for a sentient world on the World page.
  ///
  /// In en, this message translates to:
  /// **'Full world · lead character'**
  String get worldFactFullWorldLead;

  /// Fact pill for a game master world on the World page.
  ///
  /// In en, this message translates to:
  /// **'Full world · neutral narrator'**
  String get worldFactFullWorldNarrator;

  /// Fallback style fact pill on the World page when no style is set.
  ///
  /// In en, this message translates to:
  /// **'Open-ended story'**
  String get worldFactOpenEnded;

  /// Fallback threads fact pill on the World page when no scene tags exist.
  ///
  /// In en, this message translates to:
  /// **'Choices shape the path'**
  String get worldFactChoicesShapePath;

  /// Fact pill showing the number of story threads on the World page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} story thread} other{{count} story threads}}'**
  String worldStoryThreadCount(int count);

  /// Uppercase panel label for the world's lore section.
  ///
  /// In en, this message translates to:
  /// **'FROM THE WORLD GUIDE'**
  String get worldFromGuide;

  /// Uppercase section header above starting stats on the World page.
  ///
  /// In en, this message translates to:
  /// **'WHERE YOU BEGIN'**
  String get worldWhereYouBegin;

  /// Uppercase section header above scene tags on the World page.
  ///
  /// In en, this message translates to:
  /// **'KINDS OF SCENES'**
  String get worldKindsOfScenes;

  /// Primary uppercase button at the bottom of the World page.
  ///
  /// In en, this message translates to:
  /// **'ENTER THIS WORLD'**
  String get worldEnterCta;

  /// Fallback text in the What Awaits panel when a world has no opening line.
  ///
  /// In en, this message translates to:
  /// **'Begin a realm and let your choices reveal what this world has in store.'**
  String get worldDefaultInvitation;

  /// Scope description under World at a Glance for a character story.
  ///
  /// In en, this message translates to:
  /// **'A focused character-first story. Their backstory can naturally bring supporting characters and scenes into play.'**
  String get worldScopeCharacter;

  /// Scope description under World at a Glance for a sentient world.
  ///
  /// In en, this message translates to:
  /// **'A whole world, guided by one character, with room for lore, company, and the scenes you walk.'**
  String get worldScopeSentient;

  /// Scope description under World at a Glance for a game master world.
  ///
  /// In en, this message translates to:
  /// **'A whole world, told by a narrator who is not one of its people.'**
  String get worldScopeGameMaster;

  /// One-time offer line in a solo story asking if the player wants to switch to their phone's language. Template only in English (English is never offered).
  ///
  /// In en, this message translates to:
  /// **'Prefer to play in English?'**
  String get storyLanguageOfferQuestion;

  /// Accept button on the story and group-chat language offer line.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get storyLanguageOfferAccept;

  /// Decline button on the story and group-chat language offer line.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get storyLanguageOfferDecline;

  /// One-time offer line in a group chat asking if the player wants to switch to their phone's language. Template only in English (English is never offered).
  ///
  /// In en, this message translates to:
  /// **'Prefer to chat in English?'**
  String get groupLanguageOfferQuestion;

  /// Tooltip on the hourglass time-advance button.
  ///
  /// In en, this message translates to:
  /// **'Let time pass'**
  String get playAdvanceTimeTooltip;

  /// Uppercase title of the advance-time bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'LET TIME PASS'**
  String get playAdvanceTimeTitle;

  /// Subtitle under LET TIME PASS in the advance-time sheet.
  ///
  /// In en, this message translates to:
  /// **'The world lives on while you are silent.'**
  String get playAdvanceTimeSubtitle;

  /// Option to continue the story without a calendar skip.
  ///
  /// In en, this message translates to:
  /// **'A quiet moment passes'**
  String get playAdvanceTimeQuietMoment;

  /// Option to advance story time by hours.
  ///
  /// In en, this message translates to:
  /// **'Hours slip by'**
  String get playAdvanceTimeHours;

  /// Option to advance story time by a day.
  ///
  /// In en, this message translates to:
  /// **'A day passes'**
  String get playAdvanceTimeDay;

  /// Option to advance story time by days.
  ///
  /// In en, this message translates to:
  /// **'Days drift past'**
  String get playAdvanceTimeDays;

  /// Option to advance story time by a season.
  ///
  /// In en, this message translates to:
  /// **'A season turns'**
  String get playAdvanceTimeSeason;

  /// Turn media menu action to generate an image.
  ///
  /// In en, this message translates to:
  /// **'Picture this'**
  String get playMediaMenuPictureThis;

  /// Turn media menu action to generate a video.
  ///
  /// In en, this message translates to:
  /// **'Film this'**
  String get playMediaMenuFilmThis;

  /// Accessibility barrier label for anchored popup menus.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get playMenuDismissLabel;

  /// Label for the trust relationship meter.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get playBondTrust;

  /// Label for the affection relationship meter.
  ///
  /// In en, this message translates to:
  /// **'Affection'**
  String get playBondAffection;

  /// Label for the fear relationship meter.
  ///
  /// In en, this message translates to:
  /// **'Fear'**
  String get playBondFear;

  /// Label for the rivalry relationship meter.
  ///
  /// In en, this message translates to:
  /// **'Rivalry'**
  String get playBondRivalry;

  /// Summary line below bond meters showing the latest shift and quote.
  ///
  /// In en, this message translates to:
  /// **'{meter} is {stage} · {delta} · “{evidence}”'**
  String playBondLatestSummary(
    String meter,
    String stage,
    String delta,
    String evidence,
  );

  /// Fear meter stage below 20.
  ///
  /// In en, this message translates to:
  /// **'unafraid'**
  String get playBondStageUnafraid;

  /// Fear meter stage 20-39.
  ///
  /// In en, this message translates to:
  /// **'uneasy'**
  String get playBondStageUneasy;

  /// Fear meter stage 40-59.
  ///
  /// In en, this message translates to:
  /// **'wary'**
  String get playBondStageWary;

  /// Fear meter stage 60-79.
  ///
  /// In en, this message translates to:
  /// **'afraid'**
  String get playBondStageAfraid;

  /// Fear meter stage 80+.
  ///
  /// In en, this message translates to:
  /// **'terrified'**
  String get playBondStageTerrified;

  /// Rivalry meter stage below 20.
  ///
  /// In en, this message translates to:
  /// **'uncompetitive'**
  String get playBondStageUncompetitive;

  /// Rivalry meter stage 20-39.
  ///
  /// In en, this message translates to:
  /// **'watchful'**
  String get playBondStageWatchful;

  /// Rivalry meter stage 40-59.
  ///
  /// In en, this message translates to:
  /// **'competitive'**
  String get playBondStageCompetitive;

  /// Hostile stage for rivalry 60-79 or trust below 20.
  ///
  /// In en, this message translates to:
  /// **'hostile'**
  String get playBondStageHostile;

  /// Rivalry meter stage 80+.
  ///
  /// In en, this message translates to:
  /// **'consumed by rivalry'**
  String get playBondStageConsumedByRivalry;

  /// Affection meter stage below 20.
  ///
  /// In en, this message translates to:
  /// **'closed off'**
  String get playBondStageClosedOff;

  /// Trust meter stage 20-39.
  ///
  /// In en, this message translates to:
  /// **'guarded'**
  String get playBondStageGuarded;

  /// Affection meter stage 20-39.
  ///
  /// In en, this message translates to:
  /// **'reserved'**
  String get playBondStageReserved;

  /// Trust or affection meter stage 40-59.
  ///
  /// In en, this message translates to:
  /// **'tentative'**
  String get playBondStageTentative;

  /// Trust meter stage 60-79.
  ///
  /// In en, this message translates to:
  /// **'trusting'**
  String get playBondStageTrusting;

  /// Affection meter stage 60-79.
  ///
  /// In en, this message translates to:
  /// **'warm'**
  String get playBondStageWarm;

  /// Trust meter stage 80+.
  ///
  /// In en, this message translates to:
  /// **'deeply loyal'**
  String get playBondStageDeeplyLoyal;

  /// Affection meter stage 80+.
  ///
  /// In en, this message translates to:
  /// **'deeply attached'**
  String get playBondStageDeeplyAttached;

  /// Accessibility label for the inline story language offer bar.
  ///
  /// In en, this message translates to:
  /// **'Story language suggestion'**
  String get playLanguageOfferSemantics;

  /// Uppercase eyebrow on the milestone toast banner.
  ///
  /// In en, this message translates to:
  /// **'A PAGE TURNS'**
  String get playMilestoneEyebrow;

  /// Loading label inside a turn bubble while a replay variant is generating.
  ///
  /// In en, this message translates to:
  /// **'Re-weaving this turn'**
  String get playReweavingTurn;

  /// Default loading label inside a turn bubble while prose is generating.
  ///
  /// In en, this message translates to:
  /// **'The world is weaving'**
  String get playWorldIsWeaving;

  /// Ornamental divider caption for a time-passage turn with no duration label.
  ///
  /// In en, this message translates to:
  /// **'TIME PASSES'**
  String get playTimePasses;

  /// Ornamental divider caption for a time-passage turn with a duration label.
  ///
  /// In en, this message translates to:
  /// **'TIME PASSES — {label}'**
  String playTimePassesWithLabel(String label);

  /// Sub-caption under a time-passage divider when a fate thread triggers.
  ///
  /// In en, this message translates to:
  /// **'✦ fate stirs ✦'**
  String get playFateStirs;

  /// Fallback travel divider caption when no destination label is present.
  ///
  /// In en, this message translates to:
  /// **'Traveled'**
  String get playTraveledFallback;

  /// Tooltip on the continue-story button under a narrator bubble.
  ///
  /// In en, this message translates to:
  /// **'Let the story continue on its own'**
  String get playContinueTurnTooltip;

  /// Short button label to replay the latest turn.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get playReplayButton;

  /// Short notice shown after copying a narrator turn.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get playCopiedNotice;

  /// Short button label to copy a narrator turn.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get playCopyButton;

  /// Tooltip on the Media button under a narrator bubble.
  ///
  /// In en, this message translates to:
  /// **'Picture or film this moment'**
  String get playMediaTooltip;

  /// Short button label for the turn media menu.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get playMediaButton;

  /// Small disclaimer line below the Play composer.
  ///
  /// In en, this message translates to:
  /// **'Everlore is A.I. — stories are imagined, not real.'**
  String get playAiDisclaimer;

  /// Status and composer hint while reconnecting to the story socket.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get playReconnecting;

  /// Composer hint while the narrator is generating.
  ///
  /// In en, this message translates to:
  /// **'The story unfolds…'**
  String get playHintStoryUnfolds;

  /// Composer hint when a player message is queued behind an in-flight turn.
  ///
  /// In en, this message translates to:
  /// **'Sending when this scene settles…'**
  String get playHintSendingWhenSettled;

  /// Composer hint when prose finished but post-turn bookkeeping is still running.
  ///
  /// In en, this message translates to:
  /// **'You can reply — the scene is still settling.'**
  String get playHintSceneSettling;

  /// Compact composer hint on narrow phones or large text scale.
  ///
  /// In en, this message translates to:
  /// **'What now?'**
  String get playHintWhatNow;

  /// Default composer hint on the Play screen.
  ///
  /// In en, this message translates to:
  /// **'What do you do?'**
  String get playHintWhatDoYouDo;

  /// Tooltip on the ** action-marker button in the composer.
  ///
  /// In en, this message translates to:
  /// **'Wrap selection in *action* markers'**
  String get playNarrationMarkerTooltip;

  /// Heading of the in-story reminder opt-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Want a nudge when your story\'s waiting?'**
  String get playReminderTitle;

  /// Body copy of the in-story reminder opt-in sheet.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know now and then, never at night.'**
  String get playReminderBody;

  /// Primary confirm button on the reminder opt-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Yes, remind me'**
  String get playReminderAccept;

  /// Secondary decline button on the reminder opt-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get playReminderDecline;

  /// Link shown on a starter story to browse other worlds.
  ///
  /// In en, this message translates to:
  /// **'Pick a different story'**
  String get playStarterPickDifferent;

  /// Title of the story timeline sheet and realm menu entry.
  ///
  /// In en, this message translates to:
  /// **'Story Timeline'**
  String get timelineTitle;

  /// Subtitle of the story timeline sheet and realm menu entry.
  ///
  /// In en, this message translates to:
  /// **'The landmarks your story has crossed.'**
  String get timelineSubtitle;

  /// Empty state copy in the story timeline sheet.
  ///
  /// In en, this message translates to:
  /// **'No landmarks yet — vows, first kisses, victories and betrayals will be sealed here as your story turns.'**
  String get timelineEmpty;

  /// Footer button in the story timeline sheet.
  ///
  /// In en, this message translates to:
  /// **'Open full Chronicle'**
  String get timelineOpenChronicle;

  /// Turn number label under a milestone in the story timeline.
  ///
  /// In en, this message translates to:
  /// **'Turn {sequence}'**
  String timelineTurnLabel(int sequence);

  /// Title and barrier label for the daily resting limit screen.
  ///
  /// In en, this message translates to:
  /// **'The Ink Rests'**
  String get inkRestsTitle;

  /// Body copy on The Ink Rests screen.
  ///
  /// In en, this message translates to:
  /// **'Your story has run long today, and the quill needs a moment. Everything you\'ve written is kept exactly where you left it.'**
  String get inkRestsBody;

  /// Reset time line on The Ink Rests screen.
  ///
  /// In en, this message translates to:
  /// **'Your tale continues at {time}'**
  String inkRestsContinuesAt(String time);

  /// Primary button on The Ink Rests screen.
  ///
  /// In en, this message translates to:
  /// **'Back to my worlds'**
  String get inkRestsBackToWorlds;

  /// Accessibility barrier label for the low-Ink modal.
  ///
  /// In en, this message translates to:
  /// **'Story Ink reserve'**
  String get inkReserveBarrierLabel;

  /// Status line when cached Ink balance is zero.
  ///
  /// In en, this message translates to:
  /// **'Your reserve is empty'**
  String get inkReserveEmpty;

  /// Title of the low-Ink recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'The Ink Runs Low'**
  String get inkReserveTitle;

  /// Body copy of the low-Ink recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'Every realm pauses between chapters. Restore your Story Ink when you are ready, and this moment will be waiting.'**
  String get inkReserveBody;

  /// Uppercase primary button on the low-Ink recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'RESTORE STORY INK'**
  String get inkReserveRestoreCta;

  /// Dismiss button on the low-Ink recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'Return to the scene'**
  String get inkReserveReturnCta;

  /// Uppercase header label on the collapsible world state bar.
  ///
  /// In en, this message translates to:
  /// **'REALM STATUS'**
  String get playRealmStatus;

  /// Tooltip line showing a stat's min and max bounds.
  ///
  /// In en, this message translates to:
  /// **'Range: {min}–{max}'**
  String playStatRange(int min, int max);

  /// Tooltip on the composer's world actions button.
  ///
  /// In en, this message translates to:
  /// **'World actions'**
  String get worldActionsTooltip;

  /// Uppercase heading of the world actions bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'WORLD ACTIONS'**
  String get worldActionsTitle;

  /// Subtitle under WORLD ACTIONS.
  ///
  /// In en, this message translates to:
  /// **'Make the change. The story follows.'**
  String get worldActionsSubtitle;

  /// Tile title to let the story continue.
  ///
  /// In en, this message translates to:
  /// **'Continue story'**
  String get worldActionsContinueTitle;

  /// Tile subtitle under Continue story.
  ///
  /// In en, this message translates to:
  /// **'Let the present moment unfold'**
  String get worldActionsContinueSubtitle;

  /// Uppercase section label for time-skip pills in world actions.
  ///
  /// In en, this message translates to:
  /// **'LET TIME PASS'**
  String get worldActionsLetTimePass;

  /// Time-skip chip label for hours.
  ///
  /// In en, this message translates to:
  /// **'Later today'**
  String get worldActionsTimeLaterToday;

  /// Time-skip chip label for a day.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get worldActionsTimeTomorrow;

  /// Time-skip chip label for several days.
  ///
  /// In en, this message translates to:
  /// **'A few days'**
  String get worldActionsTimeFewDays;

  /// Time-skip chip label for a season.
  ///
  /// In en, this message translates to:
  /// **'Next season'**
  String get worldActionsTimeNextSeason;

  /// Uppercase section label and sheet title for pending story detail candidates.
  ///
  /// In en, this message translates to:
  /// **'REVIEW STORY DETAILS'**
  String get worldActionsReviewDetailsHeading;

  /// Action tile title for reviewing pending story details.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review story detail} other{Review story details}}'**
  String worldActionsReviewDetailsTitle(int count);

  /// Action tile subtitle when multiple pending story details await review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} detail awaits your decision} other{{count} details await your decision}}'**
  String worldActionsDetailsAwait(int count);

  /// Uppercase section label above Travel and Set a relationship.
  ///
  /// In en, this message translates to:
  /// **'MAKE A DELIBERATE CHANGE'**
  String get worldActionsMakeChangeHeading;

  /// Action tile title to open the travel planner.
  ///
  /// In en, this message translates to:
  /// **'Travel to…'**
  String get worldActionsTravelTitle;

  /// Action tile subtitle under Travel to….
  ///
  /// In en, this message translates to:
  /// **'Choose a destination and who comes'**
  String get worldActionsTravelSubtitle;

  /// Action tile title to open the relationship sheet.
  ///
  /// In en, this message translates to:
  /// **'Set a relationship'**
  String get worldActionsRelationshipTitle;

  /// Action tile subtitle under Set a relationship.
  ///
  /// In en, this message translates to:
  /// **'Confirm or correct story canon'**
  String get worldActionsRelationshipSubtitle;

  /// Subtitle on the Review Story Details sheet.
  ///
  /// In en, this message translates to:
  /// **'Nothing becomes canon until you confirm it.'**
  String get worldActionsReviewSubtitle;

  /// Uppercase header on the relationship candidate detail sheet.
  ///
  /// In en, this message translates to:
  /// **'POSSIBLE RELATIONSHIP'**
  String get worldActionsPossibleRelationshipTitle;

  /// Subtitle sentence on the relationship candidate detail sheet.
  ///
  /// In en, this message translates to:
  /// **'{name} may be your {relation}.'**
  String worldActionsMayBeRelationSentence(String name, String relation);

  /// Uppercase field label above the story quote supporting a candidate.
  ///
  /// In en, this message translates to:
  /// **'STORY EVIDENCE'**
  String get worldActionsStoryEvidence;

  /// Uppercase field label above the relationship selector.
  ///
  /// In en, this message translates to:
  /// **'RELATION TO YOU'**
  String get worldActionsRelationToYou;

  /// Dropdown hint for choosing a relationship.
  ///
  /// In en, this message translates to:
  /// **'Choose relationship'**
  String get worldActionsChooseRelationshipHint;

  /// Primary button to confirm a relationship.
  ///
  /// In en, this message translates to:
  /// **'Confirm relationship'**
  String get worldActionsConfirmRelationship;

  /// Button to reject a relationship candidate.
  ///
  /// In en, this message translates to:
  /// **'Not related'**
  String get worldActionsNotRelated;

  /// Button to defer a candidate review.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get worldActionsNotNow;

  /// Fallback name when an identity candidate lacks a proposed name.
  ///
  /// In en, this message translates to:
  /// **'this identity'**
  String get worldActionsThisIdentityFallback;

  /// Uppercase header for an identity merge candidate.
  ///
  /// In en, this message translates to:
  /// **'POSSIBLE SAME PERSON'**
  String get worldActionsPossibleSamePersonTitle;

  /// Uppercase header for an identity rename candidate.
  ///
  /// In en, this message translates to:
  /// **'POSSIBLE NAME REVEAL'**
  String get worldActionsPossibleNameRevealTitle;

  /// Subtitle for an identity merge candidate.
  ///
  /// In en, this message translates to:
  /// **'Nothing is merged until you confirm it.'**
  String get worldActionsPossibleSamePersonSubtitle;

  /// Subtitle for an identity rename candidate.
  ///
  /// In en, this message translates to:
  /// **'The old name stays as an alias if you confirm it.'**
  String get worldActionsPossibleNameRevealSubtitle;

  /// Body sentence for an identity merge candidate.
  ///
  /// In en, this message translates to:
  /// **'{character} and {other} may be the same person.'**
  String worldActionsSamePersonSentence(String character, String other);

  /// Body sentence for an identity rename candidate.
  ///
  /// In en, this message translates to:
  /// **'{character} may actually be {revealed}.'**
  String worldActionsNameRevealSentence(String character, String revealed);

  /// Primary button to confirm merging two character identities.
  ///
  /// In en, this message translates to:
  /// **'Merge identities'**
  String get worldActionsMergeIdentities;

  /// Primary button to confirm a character name reveal.
  ///
  /// In en, this message translates to:
  /// **'Confirm name reveal'**
  String get worldActionsConfirmNameReveal;

  /// Success notice after merging two character identities.
  ///
  /// In en, this message translates to:
  /// **'Identity merged — {character} is {revealed}.'**
  String worldActionsIdentityMergedNotice(String character, String revealed);

  /// Success notice after confirming a character name reveal.
  ///
  /// In en, this message translates to:
  /// **'Name revealed — {character} is {revealed}.'**
  String worldActionsNameRevealedNotice(String character, String revealed);

  /// Button to reject an identity merge or rename candidate.
  ///
  /// In en, this message translates to:
  /// **'Keep separate'**
  String get worldActionsKeepSeparate;

  /// Uppercase header for a kinship revision candidate.
  ///
  /// In en, this message translates to:
  /// **'POSSIBLE FAMILY RETCON'**
  String get worldActionsPossibleRetconTitle;

  /// Subtitle for a kinship revision candidate.
  ///
  /// In en, this message translates to:
  /// **'This changes structural canon only if you confirm it.'**
  String get worldActionsPossibleRetconSubtitle;

  /// Prompt question for a kinship revision candidate.
  ///
  /// In en, this message translates to:
  /// **'Mark {character} as not your {relation}?'**
  String worldActionsRetconQuestion(String character, String relation);

  /// Primary button to confirm a kinship revision.
  ///
  /// In en, this message translates to:
  /// **'Confirm retcon'**
  String get worldActionsConfirmRetcon;

  /// Success notice after confirming a kinship revision.
  ///
  /// In en, this message translates to:
  /// **'Family canon updated — {character} is no longer your {relation}.'**
  String worldActionsRetconNotice(String character, String relation);

  /// Button to reject a kinship revision candidate.
  ///
  /// In en, this message translates to:
  /// **'Keep canon'**
  String get worldActionsKeepCanon;

  /// Uppercase header on the travel sheet.
  ///
  /// In en, this message translates to:
  /// **'PLAN A JOURNEY'**
  String get worldActionsPlanJourneyTitle;

  /// Subtitle on the travel sheet.
  ///
  /// In en, this message translates to:
  /// **'Your selection becomes the world state.'**
  String get worldActionsPlanJourneySubtitle;

  /// Uppercase field label above the travel destination field.
  ///
  /// In en, this message translates to:
  /// **'WHERE ARE YOU GOING?'**
  String get worldActionsWhereGoing;

  /// Hint text inside the travel destination field.
  ///
  /// In en, this message translates to:
  /// **'Name a known or new destination'**
  String get worldActionsDestinationHint;

  /// Uppercase label above known destination chips.
  ///
  /// In en, this message translates to:
  /// **'KNOWN DESTINATIONS'**
  String get worldActionsKnownDestinations;

  /// Helper copy under KNOWN DESTINATIONS.
  ///
  /// In en, this message translates to:
  /// **'Choose a place already in this world, or name somewhere new.'**
  String get worldActionsKnownDestinationsHint;

  /// Uppercase label above travel companion chips.
  ///
  /// In en, this message translates to:
  /// **'WHO TRAVELS WITH YOU?'**
  String get worldActionsWhoTravels;

  /// Helper copy when no travel companions are selected.
  ///
  /// In en, this message translates to:
  /// **'Just you — everyone else remains behind.'**
  String get worldActionsTravelSolo;

  /// Helper copy listing selected travel companions.
  ///
  /// In en, this message translates to:
  /// **'{names} will travel with you.'**
  String worldActionsTravelCompanions(String names);

  /// Empty state copy when no other characters are present in the scene.
  ///
  /// In en, this message translates to:
  /// **'No one else is in this scene to travel with you.'**
  String get worldActionsNoOneInScene;

  /// Uppercase label above time-skip chips on the travel sheet.
  ///
  /// In en, this message translates to:
  /// **'HOW MUCH TIME PASSES?'**
  String get worldActionsHowMuchTime;

  /// Chip label for traveling without a stated time skip.
  ///
  /// In en, this message translates to:
  /// **'No stated skip'**
  String get worldActionsNoStatedSkip;

  /// Disabled primary button label on the travel sheet before a destination is entered.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination'**
  String get worldActionsChooseDestinationCta;

  /// Enabled primary button label on the travel sheet.
  ///
  /// In en, this message translates to:
  /// **'Begin journey'**
  String get worldActionsBeginJourneyCta;

  /// Uppercase header on the Set a Relationship sheet.
  ///
  /// In en, this message translates to:
  /// **'SET A RELATIONSHIP'**
  String get worldActionsSetRelationshipHeading;

  /// Subtitle on the Set a Relationship sheet.
  ///
  /// In en, this message translates to:
  /// **'This writes confirmed story canon.'**
  String get worldActionsSetRelationshipSubtitle;

  /// Empty state copy when there are no non-protagonist characters yet.
  ///
  /// In en, this message translates to:
  /// **'Meet or establish a character before setting a relationship.'**
  String get worldActionsNoCharactersForRelation;

  /// Uppercase field label above the character name input.
  ///
  /// In en, this message translates to:
  /// **'CHARACTER'**
  String get worldActionsCharacterLabel;

  /// Hint text inside the character name field.
  ///
  /// In en, this message translates to:
  /// **'Name this character'**
  String get worldActionsNameCharacterHint;

  /// Tooltip on the dropdown arrow to pick an established character.
  ///
  /// In en, this message translates to:
  /// **'Choose established character'**
  String get worldActionsChooseCharacterTooltip;

  /// Helper copy under the character name field when unchanged.
  ///
  /// In en, this message translates to:
  /// **'Type to rename this character, or use the arrow to choose another.'**
  String get worldActionsRenameCharacterHint;

  /// Helper copy under the character name field when the name has been edited.
  ///
  /// In en, this message translates to:
  /// **'Saving renames {name} and keeps their story ties intact.'**
  String worldActionsRenameCharacterNotice(String name);

  /// Switch title on the Set a Relationship sheet.
  ///
  /// In en, this message translates to:
  /// **'Replace an existing relationship'**
  String get worldActionsReplaceRelationTitle;

  /// Switch subtitle on the Set a Relationship sheet.
  ///
  /// In en, this message translates to:
  /// **'Choose the earlier relation to remove before saving this one.'**
  String get worldActionsReplaceRelationSubtitle;

  /// Uppercase label above the earlier-relationship dropdown.
  ///
  /// In en, this message translates to:
  /// **'REPLACE'**
  String get worldActionsReplaceLabel;

  /// Hint text inside the earlier-relationship dropdown.
  ///
  /// In en, this message translates to:
  /// **'Choose earlier relationship'**
  String get worldActionsChooseEarlierRelationHint;

  /// Primary button label when replacing an existing relationship.
  ///
  /// In en, this message translates to:
  /// **'Correct relationship'**
  String get worldActionsCorrectRelationship;

  /// Fallback label in an identity rename candidate title.
  ///
  /// In en, this message translates to:
  /// **'someone else'**
  String get worldActionsSomeoneElseFallback;

  /// Fallback label in an identity merge candidate title.
  ///
  /// In en, this message translates to:
  /// **'another character'**
  String get worldActionsAnotherCharacterFallback;

  /// Candidate list title for an identity rename.
  ///
  /// In en, this message translates to:
  /// **'{character} may actually be {proposed}'**
  String worldActionsCandidateRenameTitle(String character, String proposed);

  /// Candidate list title for an identity merge.
  ///
  /// In en, this message translates to:
  /// **'{character} and {other} may be the same person'**
  String worldActionsCandidateMergeTitle(String character, String other);

  /// Candidate list title for a kinship revision.
  ///
  /// In en, this message translates to:
  /// **'{character} may not be your {relation}'**
  String worldActionsCandidateRetconTitle(String character, String relation);

  /// Candidate list title for a new relationship.
  ///
  /// In en, this message translates to:
  /// **'{character} may be your {relation}'**
  String worldActionsCandidateRelationTitle(String character, String relation);

  /// Success notice after correcting a relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship updated — {character} is your {relation}.'**
  String worldActionsRelationUpdatedNotice(String character, String relation);

  /// Success notice after confirming a relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship confirmed — {character} is your {relation}.'**
  String worldActionsRelationConfirmedNotice(String character, String relation);

  /// Tooltip on the back arrow in world action sub-sheets.
  ///
  /// In en, this message translates to:
  /// **'Back to world actions'**
  String get worldActionsBackTooltip;

  /// Uppercase eyebrow when RealmScreen is opened without args.
  ///
  /// In en, this message translates to:
  /// **'REALM MAP'**
  String get realmScreenEmptyEyebrow;

  /// Empty state title on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'This realm is waiting'**
  String get realmScreenEmptyTitle;

  /// Empty state message on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Open a realm from its story to see its living details.'**
  String get realmScreenEmptyMessage;

  /// Uppercase sub-header under the realm title showing the current scene.
  ///
  /// In en, this message translates to:
  /// **'YOUR REALM · {scene}'**
  String realmScreenYourRealmScene(String scene);

  /// Uppercase section label above Chronicle links on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'ENTER THE TOMES'**
  String get realmScreenEnterTheTomes;

  /// Title of the Chronicle overview action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Chronicle overview'**
  String get realmScreenChronicleOverviewTitle;

  /// Subtitle of the Chronicle overview action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Your story so far, current place, and what matters now.'**
  String get realmScreenChronicleOverviewSubtitle;

  /// Title of the Story timeline action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Story timeline'**
  String get realmScreenStoryTimelineTitle;

  /// Subtitle of the Story timeline action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Read, revisit, and manage the turns that led here.'**
  String get realmScreenStoryTimelineSubtitle;

  /// Title of the People & bonds action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'People & bonds'**
  String get realmScreenPeopleBondsTitle;

  /// Subtitle of People & bonds when no characters are known yet.
  ///
  /// In en, this message translates to:
  /// **'The cast will gather here as the story unfolds.'**
  String get realmScreenPeopleBondsEmpty;

  /// Subtitle of People & bonds showing how many characters are known.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} known character and their evolving bonds.} other{{count} known characters and their evolving bonds.}}'**
  String realmScreenPeopleBondsCount(int count);

  /// Title of the World atlas action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'World atlas'**
  String get realmScreenWorldAtlasTitle;

  /// Subtitle of the World atlas action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Places, time, and the shape of the world you have discovered.'**
  String get realmScreenWorldAtlasSubtitle;

  /// Title of the Echo archive action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Echo archive'**
  String get realmScreenEchoArchiveTitle;

  /// Subtitle of Echo archive when no echoes exist yet.
  ///
  /// In en, this message translates to:
  /// **'Kept moments will be gathered here.'**
  String get realmScreenEchoArchiveEmpty;

  /// Subtitle of Echo archive when echoes exist.
  ///
  /// In en, this message translates to:
  /// **'Search, revisit, and tend the moments worth keeping.'**
  String get realmScreenEchoArchiveSubtitle;

  /// Uppercase section label above playthrough settings summary on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'THIS PLAYTHROUGH'**
  String get realmScreenThisPlaythrough;

  /// Info row label for narration POV on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Narration'**
  String get realmScreenNarrationLabel;

  /// Info row label for reply length on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Reply length'**
  String get realmScreenReplyLengthLabel;

  /// Info row label for chat mode on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get realmScreenModeLabel;

  /// Uppercase section label above Reset and Delete on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'MANAGE THIS PLAYTHROUGH'**
  String get realmScreenManagePlaythrough;

  /// Title for the reset playthrough action.
  ///
  /// In en, this message translates to:
  /// **'Reset this playthrough'**
  String get realmScreenResetTitle;

  /// Subtitle for the reset playthrough action on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'Return to the opening line while keeping the world.'**
  String get realmScreenResetSubtitle;

  /// Title for the delete playthrough action.
  ///
  /// In en, this message translates to:
  /// **'Delete this playthrough'**
  String get realmScreenDeleteTitle;

  /// Uppercase stat label for turn count on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{TURN} other{TURNS}}'**
  String realmScreenStatTurns(int count);

  /// Uppercase stat label for character count on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{PERSON} other{PEOPLE}}'**
  String realmScreenStatPeople(int count);

  /// Uppercase stat label for echo count on RealmScreen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ECHO} other{ECHOES}}'**
  String realmScreenStatEchoes(int count);

  /// Long-press turn menu action to replay the AI response.
  ///
  /// In en, this message translates to:
  /// **'Replay response'**
  String get playTurnMenuReplay;

  /// Long-press turn menu action to copy the AI response.
  ///
  /// In en, this message translates to:
  /// **'Copy response'**
  String get playTurnMenuCopy;

  /// Long-press turn menu action to edit the AI response.
  ///
  /// In en, this message translates to:
  /// **'Edit response'**
  String get playTurnMenuEdit;

  /// Long-press turn menu action to report a turn.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get playTurnMenuReport;

  /// Long-press turn menu action to rewind the story to this turn.
  ///
  /// In en, this message translates to:
  /// **'Rewind to here'**
  String get playTurnMenuRewind;

  /// Notice shown when a deep-linked turn no longer exists.
  ///
  /// In en, this message translates to:
  /// **'That moment was rewritten. Here\'s where the story stands.'**
  String get playMomentRewrittenNotice;

  /// Helper line in the bond actions sheet.
  ///
  /// In en, this message translates to:
  /// **'Your choice plays out in the story.'**
  String get playBondChoicePlaysOut;

  /// Bond action label to approach a present character.
  ///
  /// In en, this message translates to:
  /// **'Approach {name}'**
  String playBondApproach(String name);

  /// Bond action label to check in with a present character.
  ///
  /// In en, this message translates to:
  /// **'Check in with {name}'**
  String playBondCheckIn(String name);

  /// Bond action label to seek out an absent character.
  ///
  /// In en, this message translates to:
  /// **'Seek out {name}'**
  String playBondSeekOut(String name);

  /// Bond action label to open a character's memories of the player.
  ///
  /// In en, this message translates to:
  /// **'What {name} remembers of you'**
  String playBondWhatRemembersOfYou(String name);

  /// Title of the character memories sheet.
  ///
  /// In en, this message translates to:
  /// **'What {name} remembers'**
  String playBondWhatRemembersTitle(String name);

  /// Empty state copy inside a character's memories sheet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet — your story together is still unwritten.'**
  String get playBondMemoriesEmpty;

  /// Empty state copy inside a lore entity's memories sheet.
  ///
  /// In en, this message translates to:
  /// **'The story has not marked {name} yet.'**
  String playEntityMemoriesEmpty(String name);

  /// Accessibility barrier label for the Scene Settings drawer.
  ///
  /// In en, this message translates to:
  /// **'Close scene settings'**
  String get playCloseSceneSettingsLabel;

  /// First-person narration POV label.
  ///
  /// In en, this message translates to:
  /// **'First person'**
  String get playPovFirstPerson;

  /// Third-person narration POV label.
  ///
  /// In en, this message translates to:
  /// **'Third person'**
  String get playPovThirdPerson;

  /// Confirmation notice after saving scene settings.
  ///
  /// In en, this message translates to:
  /// **'{summary} — applies from your next message.'**
  String playSettingsAppliedNotice(String summary);

  /// Confirmation notice after focusing the story on a named character.
  ///
  /// In en, this message translates to:
  /// **'Now focusing on {name} — applies from your next message.'**
  String playFocusOnNotice(String name);

  /// Confirmation notice after updating focus when character name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Focus updated — applies from your next message.'**
  String get playFocusUpdatedNotice;

  /// Confirmation notice after clearing character focus.
  ///
  /// In en, this message translates to:
  /// **'Focus cleared — applies from your next message.'**
  String get playFocusClearedNotice;

  /// Cancel button label in Play dialogs and sheets.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get playCancel;

  /// Confirmation dialog title when resetting a playthrough.
  ///
  /// In en, this message translates to:
  /// **'Reset this playthrough?'**
  String get playResetDialogTitle;

  /// Confirmation dialog body when resetting a playthrough.
  ///
  /// In en, this message translates to:
  /// **'The entire story, its memories, and everything that happened will be wiped, and it will start over from the opening line. The world and character themselves are kept. This cannot be undone.'**
  String get playResetDialogBody;

  /// Confirm button in the reset playthrough dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get playResetConfirm;

  /// Success notice shown after resetting a playthrough.
  ///
  /// In en, this message translates to:
  /// **'Chat reset — starting over from the beginning.'**
  String get playResetSuccessNotice;

  /// Confirmation dialog title when deleting a playthrough.
  ///
  /// In en, this message translates to:
  /// **'Delete this playthrough?'**
  String get playDeleteDialogTitle;

  /// Confirmation dialog body when deleting a playthrough.
  ///
  /// In en, this message translates to:
  /// **'This playthrough, its entire story, and all its memories will be permanently deleted. This cannot be undone.'**
  String get playDeleteDialogBody;

  /// Destructive confirm button in the delete playthrough dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get playDeleteConfirm;

  /// Error notice when deleting a playthrough fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this playthrough. Try again.'**
  String get playDeleteErrorNotice;

  /// Dialog title for editing a narrator turn.
  ///
  /// In en, this message translates to:
  /// **'Edit this turn'**
  String get playEditTurnTitle;

  /// Hint text inside the edit-turn text field.
  ///
  /// In en, this message translates to:
  /// **'Rewrite this passage...'**
  String get playEditTurnHint;

  /// Confirm button in the edit-turn dialog.
  ///
  /// In en, this message translates to:
  /// **'Save edit'**
  String get playEditTurnSave;

  /// Confirmation dialog title when rewinding the story.
  ///
  /// In en, this message translates to:
  /// **'Rewind the tale?'**
  String get playRewindDialogTitle;

  /// Confirmation dialog body when rewinding the story.
  ///
  /// In en, this message translates to:
  /// **'This turn and everything after it will be permanently removed, and the world will roll back to this point. This cannot be undone.'**
  String get playRewindDialogBody;

  /// Confirm button in the rewind dialog.
  ///
  /// In en, this message translates to:
  /// **'Rewind'**
  String get playRewindConfirm;

  /// Tooltip on the header menu button opening Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Scene settings'**
  String get playSceneSettingsTooltip;

  /// Quiet hint shown while suggested choices are still loading.
  ///
  /// In en, this message translates to:
  /// **'Weaving your options…'**
  String get playWeavingOptions;

  /// Loading label on the older-history pill at the top of the story.
  ///
  /// In en, this message translates to:
  /// **'Unfurling earlier chapters…'**
  String get playUnfurlingChapters;

  /// Button label at the top of the story to load older turns when total count is known.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Load earlier chapters ({count} turn)} other{Load earlier chapters ({count} turns)}}'**
  String playLoadEarlierChaptersCount(int count);

  /// Button label at the top of the story to load older turns when total count is zero.
  ///
  /// In en, this message translates to:
  /// **'Load earlier chapters'**
  String get playLoadEarlierChapters;

  /// Heading of the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Realm Menu'**
  String get playRealmMenuTitle;

  /// Subtitle of the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Chronicle, cast, and how this story flows.'**
  String get playRealmMenuSubtitle;

  /// Chronicle choice title in the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Chronicle'**
  String get playRealmMenuChronicleTitle;

  /// Chronicle choice subtitle in the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Read every turn in this story.'**
  String get playRealmMenuChronicleSubtitle;

  /// Cast choice title in the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Characters & You'**
  String get playRealmMenuCastTitle;

  /// Cast choice subtitle in the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'View the cast and edit your protagonist.'**
  String get playRealmMenuCastSubtitle;

  /// Title of the Scene Settings drawer and realm menu entry.
  ///
  /// In en, this message translates to:
  /// **'Scene Settings'**
  String get playSceneSettingsTitle;

  /// Scene Settings choice subtitle in the realm menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Voice, length, and narration style.'**
  String get playRealmMenuSettingsSubtitle;

  /// Connection status label under the Play header title when connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get playConnected;

  /// Loading label while opening a story.
  ///
  /// In en, this message translates to:
  /// **'Opening the tome…'**
  String get playOpeningTome;

  /// Overlay label while rewinding the story.
  ///
  /// In en, this message translates to:
  /// **'Rewinding to this turn…'**
  String get playRewindingToTurn;

  /// Empty story heading when no events exist yet.
  ///
  /// In en, this message translates to:
  /// **'Your Tale Awaits'**
  String get playEmptyTitle;

  /// Empty story subtitle when no events exist yet.
  ///
  /// In en, this message translates to:
  /// **'The story begins with your first words.'**
  String get playEmptySubtitle;

  /// Uppercase eyebrow above Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'YOUR NARRATIVE'**
  String get playSceneSettingsEyebrow;

  /// Uppercase section label for Narration POV in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'NARRATION'**
  String get playSettingsNarrationLabel;

  /// Uppercase section label for Mode in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'MODE'**
  String get playSettingsModeLabel;

  /// Explanatory blurb shown when Ardent mode is selected in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Ardent turns up the passion. Mature scenes appear only in mature worlds, and only if you\'ve allowed mature content in your settings.'**
  String get playSettingsArdentBlurb;

  /// Uppercase section label for Narrative Voice in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'NARRATIVE VOICE'**
  String get playSettingsVoiceLabel;

  /// Dropdown option for keeping the world's authored narrative voice.
  ///
  /// In en, this message translates to:
  /// **'World default — {voice}'**
  String playSettingsWorldDefaultVoice(String voice);

  /// Dropdown option for clearing any narrative voice preset.
  ///
  /// In en, this message translates to:
  /// **'Neutral / no voice preset'**
  String get playSettingsNeutralVoice;

  /// Blurb under Narrative Voice when World default is selected.
  ///
  /// In en, this message translates to:
  /// **'Uses this world\'s authored voice. Your choice affects only this save.'**
  String get playSettingsWorldDefaultBlurb;

  /// Uppercase section label for Narration Tone in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'NARRATION TONE'**
  String get playSettingsToneLabel;

  /// Uppercase section label for Persona in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'YOUR PERSONA'**
  String get playSettingsPersonaLabel;

  /// Link button next to YOUR PERSONA in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get playSettingsManage;

  /// Dropdown option for using no persona in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get playSettingsPersonaNone;

  /// Blurb under the persona selector in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'This is who you are when you step in. Changing it later does not rewrite what has already been told.'**
  String get playSettingsPersonaBlurb;

  /// Uppercase section label for Reply Length in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'REPLY LENGTH'**
  String get playSettingsReplyLengthLabel;

  /// Uppercase section label for Story Language in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'STORY LANGUAGE'**
  String get playSettingsStoryLanguageLabel;

  /// Blurb under Story Language in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Replies from your next message are in this language.'**
  String get playSettingsStoryLanguageBlurb;

  /// Apply button label while scene settings are saving.
  ///
  /// In en, this message translates to:
  /// **'Saving settings…'**
  String get playSettingsSaving;

  /// Apply button label when scene settings have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Apply changes'**
  String get playSettingsApplyChanges;

  /// Disabled apply button label when scene settings have no changes.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get playSettingsNoChanges;

  /// Row and dialog title for destructive playthrough actions in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Manage this playthrough'**
  String get playManagePlaythroughTitle;

  /// Subtitle on the Manage this playthrough row in Scene Settings.
  ///
  /// In en, this message translates to:
  /// **'Reset it or remove it entirely'**
  String get playManagePlaythroughSubtitle;

  /// Subtitle on the reset option inside the manage playthrough dialog.
  ///
  /// In en, this message translates to:
  /// **'Start again from the opening line.'**
  String get playManageResetSubtitle;

  /// Subtitle on the delete option inside the manage playthrough dialog.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove this playthrough.'**
  String get playManageDeleteSubtitle;

  /// Heading of the cast and inner thoughts sheet.
  ///
  /// In en, this message translates to:
  /// **'You & the Cast'**
  String get playThoughtsTitle;

  /// Subtitle of the cast sheet in a sentient world.
  ///
  /// In en, this message translates to:
  /// **'Private attitudes and inner thoughts inferred from the story. These are not spoken dialogue.'**
  String get playThoughtsSentientSubtitle;

  /// Subtitle of the cast sheet in a game master world.
  ///
  /// In en, this message translates to:
  /// **'Your protagonist is kept separate from the people you meet. Edit your own card with the pencil icon. Private thoughts are inferred from the story, not spoken dialogue.'**
  String get playThoughtsGmSubtitle;

  /// Button to clear the focused character in the cast sheet.
  ///
  /// In en, this message translates to:
  /// **'Clear focus'**
  String get playThoughtsClearFocus;

  /// Empty state copy in the cast sheet.
  ///
  /// In en, this message translates to:
  /// **'No side-character profiles yet. Keep playing and the codex will build itself.'**
  String get playThoughtsEmpty;

  /// Section header for the protagonist in a sentient world.
  ///
  /// In en, this message translates to:
  /// **'Main character'**
  String get playThoughtsMainCharacter;

  /// Section header for the player protagonist in a game master world.
  ///
  /// In en, this message translates to:
  /// **'Your protagonist'**
  String get playThoughtsYourProtagonist;

  /// Section header for side characters when scene presence is unknown.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get playThoughtsPeople;

  /// Presence pill and section header for characters in the current scene.
  ///
  /// In en, this message translates to:
  /// **'Here now'**
  String get playPresenceHereNow;

  /// Presence pill and section header for characters not in the current scene.
  ///
  /// In en, this message translates to:
  /// **'Elsewhere'**
  String get playPresenceElsewhere;

  /// Uppercase badge next to a sentient world's protagonist.
  ///
  /// In en, this message translates to:
  /// **'MAIN CHARACTER'**
  String get playThoughtsMainCharacterBadge;

  /// Uppercase badge next to the player's protagonist.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get playThoughtsYouBadge;

  /// Line showing a character's attitude toward the player.
  ///
  /// In en, this message translates to:
  /// **'Toward you: {disposition}'**
  String playThoughtsTowardYou(String disposition);

  /// Tooltip on the bond-action button in the cast sheet.
  ///
  /// In en, this message translates to:
  /// **'Act'**
  String get playThoughtsActTooltip;

  /// Tooltip on the edit-character button in the cast sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get playThoughtsEditTooltip;

  /// Disabled button label when a character is currently focused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get playThoughtsFocused;

  /// Button label to focus the story on a character.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get playThoughtsFocus;

  /// Retry button label in the Play error banner.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get playRetry;

  /// Title of the protagonist onboarding sheet in a GM world.
  ///
  /// In en, this message translates to:
  /// **'Who are you in this world?'**
  String get playProtagonistTitle;

  /// Subtitle of the protagonist onboarding sheet.
  ///
  /// In en, this message translates to:
  /// **'Name your character — the world will remember you and the story will revolve around your journey.'**
  String get playProtagonistSubtitle;

  /// Uppercase section label above reusable protagonists.
  ///
  /// In en, this message translates to:
  /// **'RETURN AS'**
  String get playProtagonistReturnAs;

  /// Helper copy under RETURN AS.
  ///
  /// In en, this message translates to:
  /// **'Copies a protagonist from another playthrough of this world. Their stories stay separate.'**
  String get playProtagonistReturnAsSubtitle;

  /// Loading label on a reusable protagonist chip while copying.
  ///
  /// In en, this message translates to:
  /// **'Bringing them forward…'**
  String get playProtagonistBringingForward;

  /// Uppercase divider label above the new protagonist inputs.
  ///
  /// In en, this message translates to:
  /// **'OR CREATE SOMEONE NEW'**
  String get playProtagonistOrCreateNew;

  /// Hint text for the protagonist name field.
  ///
  /// In en, this message translates to:
  /// **'Your name (e.g. Kael, Aria…)'**
  String get playProtagonistNameHint;

  /// Hint text for the optional protagonist identity field.
  ///
  /// In en, this message translates to:
  /// **'Optional: who are you? (a wandering knight…)'**
  String get playProtagonistIdentityHint;

  /// Skip button on the protagonist onboarding sheet.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get playProtagonistSkip;

  /// Primary button on the protagonist onboarding sheet.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get playProtagonistBegin;

  /// Title of the character edit sheet when editing the player's protagonist.
  ///
  /// In en, this message translates to:
  /// **'Edit Protagonist'**
  String get playEditProtagonistTitle;

  /// Title of the character edit sheet when editing a cast member.
  ///
  /// In en, this message translates to:
  /// **'Edit Character'**
  String get playEditCharacterTitle;

  /// Subtitle of the character edit sheet.
  ///
  /// In en, this message translates to:
  /// **'Your edits are canon — the story honors them next turn. Removing a fact also lets go of echoes that only existed because of it.'**
  String get playEditCharacterSubtitle;

  /// Field label for character name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playEditFieldName;

  /// Field label for character role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get playEditFieldRole;

  /// Field label for character appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get playEditFieldAppearance;

  /// Field label for character persona.
  ///
  /// In en, this message translates to:
  /// **'Persona'**
  String get playEditFieldPersona;

  /// Field label for character immutable facts.
  ///
  /// In en, this message translates to:
  /// **'Facts (one per line)'**
  String get playEditFieldFacts;

  /// Field label for character mutable state.
  ///
  /// In en, this message translates to:
  /// **'Current state (one per line)'**
  String get playEditFieldCurrentState;

  /// Field label for character disposition toward the player.
  ///
  /// In en, this message translates to:
  /// **'How they stand toward you'**
  String get playEditFieldTowardYou;

  /// Field label for character hidden thought.
  ///
  /// In en, this message translates to:
  /// **'What they do not say'**
  String get playEditFieldHiddenThought;

  /// Save button label on the character edit sheet.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playSave;

  /// Relative time for 1 day ago in Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get relativeTimeYesterday;

  /// Short relative time in months in Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}mo ago}}'**
  String relativeTimeMonthsAgo(int count);

  /// Header title of the Lore Tome (Chronicle) screen.
  ///
  /// In en, this message translates to:
  /// **'Lore Tome'**
  String get tomeTitle;

  /// Overview tab pill in the Lore Tome header.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tomeTabOverview;

  /// Story tab pill in the Lore Tome header.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get tomeTabStory;

  /// Archive tab pill in the Lore Tome header.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get tomeTabArchive;

  /// First segment of the People collection switch in the Lore Tome.
  ///
  /// In en, this message translates to:
  /// **'Bonds'**
  String get tomeSwitchBonds;

  /// Second segment of the People collection switch in the Lore Tome.
  ///
  /// In en, this message translates to:
  /// **'Threads'**
  String get tomeSwitchThreads;

  /// First segment of the World collection switch in the Lore Tome.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get tomeSwitchPlaces;

  /// Second segment of the World collection switch in the Lore Tome.
  ///
  /// In en, this message translates to:
  /// **'Almanac'**
  String get tomeSwitchAlmanac;

  /// Uppercase eyebrow on generic Lore Tome empty states.
  ///
  /// In en, this message translates to:
  /// **'CHRONICLE'**
  String get tomeEmptyEyebrow;

  /// Empty state title on the Story tab.
  ///
  /// In en, this message translates to:
  /// **'No story yet'**
  String get tomeTimelineEmptyTitle;

  /// Empty state subtitle on the Story tab.
  ///
  /// In en, this message translates to:
  /// **'Your adventures will be recorded here.'**
  String get tomeTimelineEmptySubtitle;

  /// Empty state title when the almanac has not loaded data yet.
  ///
  /// In en, this message translates to:
  /// **'No almanac yet'**
  String get tomeAlmanacEmptyTitle;

  /// Empty state subtitle on the Almanac tab.
  ///
  /// In en, this message translates to:
  /// **'The days of your story will be charted here.'**
  String get tomeAlmanacEmptySubtitle;

  /// Empty state title when places data is null.
  ///
  /// In en, this message translates to:
  /// **'No places yet'**
  String get tomePlacesEmptyTitle;

  /// Empty state subtitle on the Places tab.
  ///
  /// In en, this message translates to:
  /// **'The places your story visits will be remembered here.'**
  String get tomePlacesEmptySubtitle;

  /// Empty state title when bonds data is null.
  ///
  /// In en, this message translates to:
  /// **'No bonds yet'**
  String get tomeBondsEmptyTitle;

  /// Empty state subtitle on the Bonds tab.
  ///
  /// In en, this message translates to:
  /// **'Where others stand with you will be charted here.'**
  String get tomeBondsEmptySubtitle;

  /// Empty state title when recap data is null.
  ///
  /// In en, this message translates to:
  /// **'No recap yet'**
  String get tomeRecapEmptyTitle;

  /// Empty state subtitle on the Overview tab.
  ///
  /// In en, this message translates to:
  /// **'Your story so far will be gathered here.'**
  String get tomeRecapEmptySubtitle;

  /// Empty state title when threads data is null.
  ///
  /// In en, this message translates to:
  /// **'No threads yet'**
  String get tomeThreadsEmptyTitle;

  /// Empty state subtitle on the Threads tab.
  ///
  /// In en, this message translates to:
  /// **'Promises, debts, and open questions will gather here.'**
  String get tomeThreadsEmptySubtitle;

  /// Subtitle under the character name on the character memory screen.
  ///
  /// In en, this message translates to:
  /// **'What they remember about you'**
  String get tomeCharacterMemorySubtitle;

  /// Uppercase eyebrow on the character memory empty/error state.
  ///
  /// In en, this message translates to:
  /// **'REMEMBRANCE'**
  String get tomeCharacterMemoryEyebrow;

  /// Empty/error state title on the character memory screen.
  ///
  /// In en, this message translates to:
  /// **'Their memories are still quiet'**
  String get tomeCharacterMemoryEmptyTitle;

  /// Error message on the character memory screen.
  ///
  /// In en, this message translates to:
  /// **'Their memories stay their own for now.'**
  String get tomeCharacterMemoryError;

  /// Empty message when a character has no recorded memories of the player.
  ///
  /// In en, this message translates to:
  /// **'{name} carries nothing of you yet.'**
  String tomeCharacterMemoryEmpty(String name);

  /// Chip label on an unresolved memory entry.
  ///
  /// In en, this message translates to:
  /// **'unresolved'**
  String get tomeMemoryUnresolvedChip;

  /// Subtitle under the place name on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'What happened here before'**
  String get tomeLocationJournalSubtitle;

  /// Uppercase eyebrow on the location journal empty/error state.
  ///
  /// In en, this message translates to:
  /// **'PLACE MEMORY'**
  String get tomeLocationJournalEyebrow;

  /// Empty/error state title on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'This place keeps its silence'**
  String get tomeLocationJournalEmptyTitle;

  /// Error message on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'The place keeps its silence for now.'**
  String get tomeLocationJournalError;

  /// Empty message on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been recorded here yet.'**
  String get tomeLocationJournalEmpty;

  /// Section heading for permanent facts on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'WHAT IS TRUE OF THIS PLACE'**
  String get tomeLocationFactsHeading;

  /// Section heading for current state on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'HOW IT STANDS NOW'**
  String get tomeLocationCurrentStateHeading;

  /// Section heading for memories on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'WHAT THIS PLACE HOLDS'**
  String get tomeLocationMemoriesHeading;

  /// Section heading for events on the location journal screen.
  ///
  /// In en, this message translates to:
  /// **'MOMENTS HERE'**
  String get tomeLocationMomentsHeading;

  /// Uppercase eyebrow on the Almanac empty state.
  ///
  /// In en, this message translates to:
  /// **'ALMANAC'**
  String get tomeAlmanacEyebrow;

  /// Empty state title inside AlmanacView when there are no dated events.
  ///
  /// In en, this message translates to:
  /// **'No days marked yet'**
  String get tomeAlmanacNoDaysTitle;

  /// Empty state message inside AlmanacView.
  ///
  /// In en, this message translates to:
  /// **'As your story unfolds, its days and turning points will be recorded here.'**
  String get tomeAlmanacNoDaysMessage;

  /// Fallback date label when an almanac anchor has no formatted date.
  ///
  /// In en, this message translates to:
  /// **'Unrecorded time'**
  String get tomeAlmanacUnrecordedTime;

  /// Uppercase label on the current story-time card in AlmanacView.
  ///
  /// In en, this message translates to:
  /// **'PRESENT MOMENT'**
  String get tomeAlmanacPresentMoment;

  /// Uppercase section label above timeline branch chips in AlmanacView.
  ///
  /// In en, this message translates to:
  /// **'REALITIES'**
  String get tomeAlmanacRealities;

  /// Dialog title when confirming switching timeline branches.
  ///
  /// In en, this message translates to:
  /// **'Step Into This Reality?'**
  String get tomeAlmanacSwitchTitle;

  /// Dialog body when confirming switching timeline branches.
  ///
  /// In en, this message translates to:
  /// **'Your story will continue along \"{branchName}\". The path you are on now remains preserved, untouched.'**
  String tomeAlmanacSwitchBody(String branchName);

  /// Cancel button on the switch-reality dialog.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get tomeAlmanacSwitchStay;

  /// Confirm button on the switch-reality dialog.
  ///
  /// In en, this message translates to:
  /// **'Cross Over'**
  String get tomeAlmanacSwitchConfirm;

  /// Sub-line on an almanac event row when time advances.
  ///
  /// In en, this message translates to:
  /// **'time passes — {label}'**
  String tomeAlmanacTimePasses(String label);

  /// Uppercase eyebrow on the Bonds empty state.
  ///
  /// In en, this message translates to:
  /// **'RELATIONSHIPS'**
  String get tomeBondsEyebrow;

  /// Empty state title inside BondsView.
  ///
  /// In en, this message translates to:
  /// **'Bonds are still forming'**
  String get tomeBondsFormingTitle;

  /// Empty state message inside BondsView.
  ///
  /// In en, this message translates to:
  /// **'As you meet people and your choices matter to them, their feelings toward you will be charted here.'**
  String get tomeBondsFormingMessage;

  /// Compact button to regenerate a character portrait in BondsView.
  ///
  /// In en, this message translates to:
  /// **'Repaint'**
  String get tomeBondsRepaint;

  /// Uppercase sub-heading above bond moments in BondsView.
  ///
  /// In en, this message translates to:
  /// **'WHAT PASSED BETWEEN YOU'**
  String get tomeBondsPassedBetween;

  /// Uppercase eyebrow on the Places empty state.
  ///
  /// In en, this message translates to:
  /// **'LOCATION ATLAS'**
  String get tomePlacesEyebrow;

  /// Empty state title inside PlacesView.
  ///
  /// In en, this message translates to:
  /// **'No places recorded yet'**
  String get tomePlacesEmptyAtlasTitle;

  /// Empty state message inside PlacesView.
  ///
  /// In en, this message translates to:
  /// **'When your journey carries you somewhere new, each place will remember what happened there.'**
  String get tomePlacesEmptyAtlasMessage;

  /// Uppercase eyebrow on the current place banner in PlacesView.
  ///
  /// In en, this message translates to:
  /// **'YOU ARE HERE'**
  String get tomePlacesYouAreHere;

  /// Fallback subtitle for a place with no kind, moments, or echoes.
  ///
  /// In en, this message translates to:
  /// **'Not yet visited'**
  String get tomePlacesNotVisited;

  /// Moment count in a place row subtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} moment} other{{count} moments}}'**
  String tomePlacesMomentCount(int count);

  /// Place kind label for region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get tomePlaceKindRegion;

  /// Place kind label for settlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get tomePlaceKindSettlement;

  /// Place kind label for building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get tomePlaceKindBuilding;

  /// Place kind label for area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get tomePlaceKindArea;

  /// Place kind label for room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get tomePlaceKindRoom;

  /// Uppercase eyebrow on the Recap empty state.
  ///
  /// In en, this message translates to:
  /// **'STORY SO FAR'**
  String get tomeRecapEyebrow;

  /// Empty state title inside RecapView.
  ///
  /// In en, this message translates to:
  /// **'The tale is just beginning'**
  String get tomeRecapBeginningTitle;

  /// Empty state message inside RecapView.
  ///
  /// In en, this message translates to:
  /// **'Once a few scenes have passed, a living recap will be waiting here whenever you return.'**
  String get tomeRecapBeginningMessage;

  /// Uppercase heading on the recap prose spine card.
  ///
  /// In en, this message translates to:
  /// **'THE STORY SO FAR'**
  String get tomeRecapCardHeading;

  /// Uppercase section label for open threads in RecapView.
  ///
  /// In en, this message translates to:
  /// **'STILL HANGING'**
  String get tomeRecapStillHanging;

  /// Uppercase section label for bonds in RecapView.
  ///
  /// In en, this message translates to:
  /// **'WHERE YOU STAND'**
  String get tomeRecapWhereYouStand;

  /// Lowercase trust spark label in RecapView.
  ///
  /// In en, this message translates to:
  /// **'trust'**
  String get tomeRecapTrustLabel;

  /// Lowercase warmth/affection spark label in RecapView.
  ///
  /// In en, this message translates to:
  /// **'warmth'**
  String get tomeRecapWarmthLabel;

  /// Uppercase eyebrow on the Threads empty state.
  ///
  /// In en, this message translates to:
  /// **'OPEN THREADS'**
  String get tomeThreadsEyebrow;

  /// Empty state title inside ThreadsView.
  ///
  /// In en, this message translates to:
  /// **'Nothing is hanging yet'**
  String get tomeThreadsEmptyListTitle;

  /// Empty state message inside ThreadsView.
  ///
  /// In en, this message translates to:
  /// **'Promises made, debts owed, and unanswered questions will gather here when the story gives them weight.'**
  String get tomeThreadsEmptyListMessage;

  /// Uppercase section heading for open threads in ThreadsView.
  ///
  /// In en, this message translates to:
  /// **'STILL UNRESOLVED'**
  String get tomeThreadsUnresolvedHeading;

  /// Uppercase section heading for resolved threads in ThreadsView.
  ///
  /// In en, this message translates to:
  /// **'LAID TO REST'**
  String get tomeThreadsResolvedHeading;

  /// Empty state title on the Archive tab when search/filters match nothing.
  ///
  /// In en, this message translates to:
  /// **'No matching echoes'**
  String get echoesEmptySearchTitle;

  /// Empty state title on the Archive tab when there are no memories.
  ///
  /// In en, this message translates to:
  /// **'No echoes yet'**
  String get echoesEmptyTitle;

  /// Empty state subtitle on the Archive tab when search/filters match nothing.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear the filters.'**
  String get echoesEmptySearchSubtitle;

  /// Empty state subtitle on the Archive tab when there are no memories.
  ///
  /// In en, this message translates to:
  /// **'Memories from your journey will appear here.'**
  String get echoesEmptySubtitle;

  /// Confirmation dialog title when deleting an echo.
  ///
  /// In en, this message translates to:
  /// **'Erase This Echo?'**
  String get echoesDeleteDialogTitle;

  /// Confirmation dialog body when deleting an echo.
  ///
  /// In en, this message translates to:
  /// **'This memory will be permanently forgotten and lost from the world.'**
  String get echoesDeleteDialogBody;

  /// Cancel button on the erase-echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get echoesDeleteKeep;

  /// Confirm button on the erase-echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get echoesDeleteConfirm;

  /// Hint text in the echoes search field.
  ///
  /// In en, this message translates to:
  /// **'Search echoes…'**
  String get echoesSearchHint;

  /// Filter chip for unresolved echoes.
  ///
  /// In en, this message translates to:
  /// **'Unresolved'**
  String get echoesFilterUnresolved;

  /// Filter chip for high-importance echoes.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get echoesFilterImportant;

  /// Filter chip for relationship echoes.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get echoesFilterRelationship;

  /// Filter chip for promise echoes.
  ///
  /// In en, this message translates to:
  /// **'Promise'**
  String get echoesFilterPromise;

  /// Filter chip for observation echoes.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get echoesFilterObservation;

  /// Filter chip for emotion echoes.
  ///
  /// In en, this message translates to:
  /// **'Emotion'**
  String get echoesFilterEmotion;

  /// Echo type badge/chip label for relationship.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get echoesTypeBond;

  /// Echo type badge/chip label for promise.
  ///
  /// In en, this message translates to:
  /// **'Oath'**
  String get echoesTypeOath;

  /// Echo type badge/chip label and filter chip for lore.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get echoesTypeLore;

  /// Echo type badge/chip label for observation.
  ///
  /// In en, this message translates to:
  /// **'Sight'**
  String get echoesTypeSight;

  /// Echo type badge/chip label for emotion.
  ///
  /// In en, this message translates to:
  /// **'Feeling'**
  String get echoesTypeFeeling;

  /// Echo type badge/chip label and filter chip for secret.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get echoesTypeSecret;

  /// Dialog title for editing an echo.
  ///
  /// In en, this message translates to:
  /// **'Edit Echo'**
  String get echoesEditTitle;

  /// Field label for memory text in the edit echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get echoesEditMemoryLabel;

  /// Hint text for memory text in the edit echo dialog.
  ///
  /// In en, this message translates to:
  /// **'What was remembered...'**
  String get echoesEditMemoryHint;

  /// Section label for memory type in the edit echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get echoesEditTypeLabel;

  /// Section label for importance stars in the edit echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Importance'**
  String get echoesEditImportanceLabel;

  /// Save button in the edit echo dialog.
  ///
  /// In en, this message translates to:
  /// **'Save Echo'**
  String get echoesEditSave;

  /// Footer label on an archived memory card.
  ///
  /// In en, this message translates to:
  /// **'Faded — no longer active'**
  String get echoesCardFaded;

  /// Top bar title on the Keepsakes tab.
  ///
  /// In en, this message translates to:
  /// **'Keepsakes'**
  String get keepsakesTitle;

  /// Closing line at the end of the Keepsakes list.
  ///
  /// In en, this message translates to:
  /// **'That\'s everything you\'ve kept.'**
  String get keepsakesEndOfList;

  /// Nudge button at the end of a short Keepsakes list.
  ///
  /// In en, this message translates to:
  /// **'Picture another moment'**
  String get keepsakesPictureAnother;

  /// Error copy when loading the next page of Keepsakes fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the rest.'**
  String get keepsakesPagingError;

  /// Retry button on Keepsakes error states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get keepsakesTryAgain;

  /// Empty state title when the Pictures filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No pictures yet'**
  String get keepsakesEmptyPicturesTitle;

  /// Empty state body when the Pictures filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No pictures yet. Long-press a moment and choose Picture this.'**
  String get keepsakesEmptyPicturesBody;

  /// Empty state title when the Films filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No films yet'**
  String get keepsakesEmptyFilmsTitle;

  /// Empty state body when the Films filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No films yet. Long-press a moment and choose Film this, or long-press a spoken line.'**
  String get keepsakesEmptyFilmsBody;

  /// Empty state title when the Faces filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No faces yet'**
  String get keepsakesEmptyFacesTitle;

  /// Empty state body when the Faces filter has no items.
  ///
  /// In en, this message translates to:
  /// **'No faces yet. They appear when you picture or film the people in your stories.'**
  String get keepsakesEmptyFacesBody;

  /// Empty state title when the player has no Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Nothing kept yet'**
  String get keepsakesEmptyAllTitle;

  /// Button to reset the Keepsakes filter to All.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get keepsakesShowAll;

  /// Empty state body when the player has saves but no Keepsakes yet.
  ///
  /// In en, this message translates to:
  /// **'Long-press any moment in a story to picture it or film it. What you make gathers here.'**
  String get keepsakesEmptyWithSavesBody;

  /// CTA button to go to Realms from empty Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Open your realms'**
  String get keepsakesOpenRealms;

  /// Empty state body when the player has no saves and no Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Begin a story, then picture or film the moments worth keeping.'**
  String get keepsakesEmptyNoSavesBody;

  /// CTA button to go to Explore from empty Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Find a world'**
  String get keepsakesFindWorld;

  /// Error title when initial Keepsakes load fails.
  ///
  /// In en, this message translates to:
  /// **'Out of reach'**
  String get keepsakesErrorTitle;

  /// Error body when initial Keepsakes load fails.
  ///
  /// In en, this message translates to:
  /// **'Your keepsakes are out of reach. Check your connection and try again.'**
  String get keepsakesErrorBody;

  /// Fallback text on a faded Keepsake media tile.
  ///
  /// In en, this message translates to:
  /// **'This keepsake has faded'**
  String get keepsakesFadedTile;

  /// Menu option and confirmation title for hiding a Keepsake.
  ///
  /// In en, this message translates to:
  /// **'Remove from Keepsakes'**
  String get keepsakesRemoveTitle;

  /// Confirmation body for hiding a Keepsake.
  ///
  /// In en, this message translates to:
  /// **'This hides this piece from your Keepsakes. It stays in your story.'**
  String get keepsakesRemoveBody;

  /// Confirm button for hiding a Keepsake.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get keepsakesRemoveConfirm;

  /// Expand link under a truncated Keepsake caption.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get keepsakesCaptionMore;

  /// Action button to jump back to the story turn of a Keepsake.
  ///
  /// In en, this message translates to:
  /// **'Return to this moment'**
  String get keepsakesReturnToMoment;

  /// Action button on a portrait Keepsake to open the character's memory screen.
  ///
  /// In en, this message translates to:
  /// **'Open their card'**
  String get keepsakesOpenTheirCard;

  /// Fallback world title when the Keepsake's world was deleted.
  ///
  /// In en, this message translates to:
  /// **'A story no longer here'**
  String get keepsakesStoryNoLongerHere;

  /// Fallback world title when a Keepsake's world has an empty title.
  ///
  /// In en, this message translates to:
  /// **'A story'**
  String get keepsakesStoryFallback;

  /// Pictures filter pill on Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get keepsakesFilterPictures;

  /// Films filter pill on Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get keepsakesFilterFilms;

  /// Faces filter pill on Keepsakes.
  ///
  /// In en, this message translates to:
  /// **'Faces'**
  String get keepsakesFilterFaces;

  /// Tooltip for switching Keepsakes to feed mode.
  ///
  /// In en, this message translates to:
  /// **'Feed view'**
  String get keepsakesFeedViewTooltip;

  /// Tooltip for switching Keepsakes to grid mode.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get keepsakesGridViewTooltip;

  /// Top bar title on the Personas screen.
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get personasTitle;

  /// Top bar subtitle on Personas when total is zero.
  ///
  /// In en, this message translates to:
  /// **'Saved identities'**
  String get personasSubtitleEmpty;

  /// Top bar subtitle on Personas when total is non-zero.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} saved identities}}'**
  String personasSavedIdentitiesCount(int count);

  /// Tooltip and hint text for searching personas.
  ///
  /// In en, this message translates to:
  /// **'Search personas'**
  String get personasSearchLabel;

  /// Pill button to create a new persona when the list is non-empty.
  ///
  /// In en, this message translates to:
  /// **'New persona'**
  String get personasNewButton;

  /// Error message when loading personas fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load personas.'**
  String get personasLoadError;

  /// Empty state message when persona search has no results.
  ///
  /// In en, this message translates to:
  /// **'No personas match that search.'**
  String get personasEmptySearch;

  /// Fallback empty state text when there are no personas.
  ///
  /// In en, this message translates to:
  /// **'No personas yet.'**
  String get personasEmpty;

  /// Primary button on the empty Personas screen.
  ///
  /// In en, this message translates to:
  /// **'Create persona'**
  String get personasCreateButton;

  /// Action link on a persona card to generate its portrait.
  ///
  /// In en, this message translates to:
  /// **'Give yourself a face'**
  String get personasGiveFace;

  /// Uppercase eyebrow on the initial empty Personas state.
  ///
  /// In en, this message translates to:
  /// **'PERSONA VAULT'**
  String get personasEmptyEyebrow;

  /// Uppercase eyebrow on the Personas error/no-match state.
  ///
  /// In en, this message translates to:
  /// **'CONNECTION LOST'**
  String get personasErrorEyebrow;

  /// Title on the initial empty Personas state.
  ///
  /// In en, this message translates to:
  /// **'Who will you become?'**
  String get personasEmptyTitle;

  /// Title on the Personas error state.
  ///
  /// In en, this message translates to:
  /// **'Your personas are out of reach'**
  String get personasErrorTitle;

  /// Message on the initial empty Personas state.
  ///
  /// In en, this message translates to:
  /// **'Create a reusable identity for your journeys. Your name, voice, and story begin here.'**
  String get personasEmptyMessage;

  /// Sheet title when creating a persona.
  ///
  /// In en, this message translates to:
  /// **'New Persona'**
  String get personasEditorNewTitle;

  /// Sheet title when editing a persona.
  ///
  /// In en, this message translates to:
  /// **'Edit Persona'**
  String get personasEditorEditTitle;

  /// Sheet subtitle when creating a persona.
  ///
  /// In en, this message translates to:
  /// **'A reusable identity for your journeys.'**
  String get personasEditorNewSubtitle;

  /// Sheet subtitle when editing a persona.
  ///
  /// In en, this message translates to:
  /// **'Refine the identity carried into your journeys.'**
  String get personasEditorEditSubtitle;

  /// Hint text for the persona name field.
  ///
  /// In en, this message translates to:
  /// **'The name you want to be known by'**
  String get personasFieldNameHint;

  /// Uppercase section label for persona gender chips.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY'**
  String get personasFieldIdentityLabel;

  /// Field label for persona age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get personasFieldAgeLabel;

  /// Hint text for persona age.
  ///
  /// In en, this message translates to:
  /// **'Optional · 13–120'**
  String get personasFieldAgeHint;

  /// Field label for persona description.
  ///
  /// In en, this message translates to:
  /// **'Persona essence'**
  String get personasFieldEssenceLabel;

  /// Hint text for persona description.
  ///
  /// In en, this message translates to:
  /// **'A few traits, a voice, or a past they carry.'**
  String get personasFieldEssenceHint;

  /// Helper text for persona description.
  ///
  /// In en, this message translates to:
  /// **'This helps a world recognize who you are.'**
  String get personasFieldEssenceHelper;

  /// Field label for persona private notes.
  ///
  /// In en, this message translates to:
  /// **'Private notes'**
  String get personasFieldNotesLabel;

  /// Hint text for persona private notes.
  ///
  /// In en, this message translates to:
  /// **'Anything else you want remembered.'**
  String get personasFieldNotesHint;

  /// Helper text for persona private notes.
  ///
  /// In en, this message translates to:
  /// **'Optional details for future journeys.'**
  String get personasFieldNotesHelper;

  /// Button label while saving a persona.
  ///
  /// In en, this message translates to:
  /// **'Saving persona…'**
  String get personasEditorSaving;

  /// Button label to save a persona.
  ///
  /// In en, this message translates to:
  /// **'Save persona'**
  String get personasEditorSave;

  /// Uppercase badge on a required persona form field.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED'**
  String get personasFieldRequired;

  /// Uppercase badge on an optional persona form field.
  ///
  /// In en, this message translates to:
  /// **'OPTIONAL'**
  String get personasFieldOptional;

  /// Label on the floating audio mini-player while a spoken line plays.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get mediaSpeaking;

  /// Placeholder label while media or a portrait is generating.
  ///
  /// In en, this message translates to:
  /// **'Taking shape…'**
  String get mediaTakingShape;

  /// Overlay prompt on a failed video thumbnail or player.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get mediaTapToTryAgain;

  /// Accessibility barrier label for the fullscreen media viewer.
  ///
  /// In en, this message translates to:
  /// **'Media viewer'**
  String get mediaViewerBarrierLabel;

  /// Spoken-line menu item to play voice audio.
  ///
  /// In en, this message translates to:
  /// **'Hear it'**
  String get mediaSpokenHearIt;

  /// Spoken-line menu item to generate a line film.
  ///
  /// In en, this message translates to:
  /// **'See them say it'**
  String get mediaSpokenSeeThemSayIt;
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
