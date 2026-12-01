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
