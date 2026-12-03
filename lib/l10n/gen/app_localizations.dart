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
  /// **'By the way, the app and your stories come in several languages. You can change them in Profile → Language.'**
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

  /// Title of the one-time note listing the app's languages. Neutral: it never says which language we think the player speaks.
  ///
  /// In en, this message translates to:
  /// **'Everlore speaks more languages'**
  String get appLanguageOfferTitle;

  /// Under the title, above the list of every app language.
  ///
  /// In en, this message translates to:
  /// **'The app is available in these languages. Pick the one you like; you can change it any time in Profile → Language. Your stories stay as they are.'**
  String get appLanguageOfferBody;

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

  /// Top bar title on the All Groups screen.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get groupChatJoinGroupTitle;

  /// Empty state text on the All Groups screen.
  ///
  /// In en, this message translates to:
  /// **'No groups to join right now.'**
  String get groupChatNoGroupsToJoin;

  /// Top bar title on the Chats tab.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get groupChatTitle;

  /// Banner title on Chats screen to create a new group.
  ///
  /// In en, this message translates to:
  /// **'Make your own group'**
  String get groupChatMakeYourOwn;

  /// Banner subtitle on Chats screen under Make your own group.
  ///
  /// In en, this message translates to:
  /// **'Your people, your words.'**
  String get groupChatYourPeople;

  /// Button and screen title for the player's own created groups.
  ///
  /// In en, this message translates to:
  /// **'Your groups'**
  String get groupChatYourGroups;

  /// Intro copy on Chats screen when the player has no active conversations.
  ///
  /// In en, this message translates to:
  /// **'Group chats are always going. Walk in and say something.'**
  String get groupChatEmptyPrompt;

  /// Uppercase section header above joinable groups on Chats screen.
  ///
  /// In en, this message translates to:
  /// **'JOIN A GROUP'**
  String get groupChatJoinGroupHeading;

  /// Action link to view all joinable groups.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get groupChatSeeAll;

  /// Conversation preview prefix when the last message was sent by the player.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String groupChatPreviewYou(String text);

  /// Compact relative time in minutes on the Chats list.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String groupChatTimeMinutes(int count);

  /// Compact relative time in hours on the Chats list.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String groupChatTimeHours(int count);

  /// Compact relative time in days on the Chats list.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String groupChatTimeDays(int count);

  /// Compact month/day date on the Chats list for messages older than a week.
  ///
  /// In en, this message translates to:
  /// **'{month}/{day}'**
  String groupChatTimeDate(int month, int day);

  /// Tooltip and empty-state CTA on Your groups screen.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get groupChatCreateGroup;

  /// Empty state title on Your groups screen.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t made a group yet.'**
  String get groupChatNoCreatedGroupsTitle;

  /// Empty state message on Your groups screen.
  ///
  /// In en, this message translates to:
  /// **'Write a few people and they start talking.'**
  String get groupChatNoCreatedGroupsMessage;

  /// Loading message when joining a group from preview.
  ///
  /// In en, this message translates to:
  /// **'Entering group'**
  String get groupChatEnteringGroup;

  /// Fallback error notice when joining a group fails.
  ///
  /// In en, this message translates to:
  /// **'Could not join that group.'**
  String get groupChatJoinError;

  /// Fallback title on group preview when template title is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Group Chat'**
  String get groupChatFallbackTitle;

  /// Collapse link for an expanded group description.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get groupChatShowLess;

  /// Expand link for a truncated group description.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get groupChatShowMore;

  /// Uppercase section header above the cast list on preview, form, and editor.
  ///
  /// In en, this message translates to:
  /// **'WHO\'S IN IT'**
  String get groupChatWhosInIt;

  /// Semantics label for the back button on group preview.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get groupChatBackLabel;

  /// Primary button on group preview when the player already joined.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get groupChatOpenButton;

  /// Primary button on group preview to join the group.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get groupChatJoinButton;

  /// Error notice when the player runs out of ink in group chat.
  ///
  /// In en, this message translates to:
  /// **'The story ink runs low. Restore your reserve to continue.'**
  String get groupRoomErrorInsufficientInk;

  /// Notice when group chat is offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Reconnecting…'**
  String get groupRoomErrorOffline;

  /// Notice when another reply is already in flight.
  ///
  /// In en, this message translates to:
  /// **'Someone is already replying. One moment…'**
  String get groupRoomErrorBusy;

  /// Notice when sending too quickly in group chat.
  ///
  /// In en, this message translates to:
  /// **'Slow down a moment before sending again.'**
  String get groupRoomErrorRateLimited;

  /// Notice when sign-in is required to send messages.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send messages.'**
  String get groupRoomErrorSignInRequired;

  /// Notice when the service is temporarily resting.
  ///
  /// In en, this message translates to:
  /// **'The ink is resting. It will return soon.'**
  String get groupRoomErrorResting;

  /// Notice when a group conversation is not found.
  ///
  /// In en, this message translates to:
  /// **'That conversation could not be found.'**
  String get groupRoomErrorNotFound;

  /// Notice when a message is rejected.
  ///
  /// In en, this message translates to:
  /// **'That message could not be sent.'**
  String get groupRoomErrorRejected;

  /// Generic error notice in group chat.
  ///
  /// In en, this message translates to:
  /// **'Could not complete that request.'**
  String get groupRoomErrorFailed;

  /// Body copy in the low-ink bottom sheet in group room.
  ///
  /// In en, this message translates to:
  /// **'Your ink reserve has run dry. Restore your Story Ink to keep the words flowing.'**
  String get groupRoomInkDryBody;

  /// Loading message while opening a group chat room.
  ///
  /// In en, this message translates to:
  /// **'Entering chat'**
  String get groupRoomEnteringChat;

  /// Error title when opening a group chat fails.
  ///
  /// In en, this message translates to:
  /// **'Could not open chat'**
  String get groupRoomOpenErrorTitle;

  /// Error body when opening a group chat fails.
  ///
  /// In en, this message translates to:
  /// **'The connection could not be established. Check your network and try again.'**
  String get groupRoomOpenErrorBody;

  /// Tooltip on the info button and heading inside the group intro sheet.
  ///
  /// In en, this message translates to:
  /// **'About this group'**
  String get groupRoomAboutTooltip;

  /// Chat tab label in group room.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get groupRoomTabChat;

  /// Actions tab label in group room.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get groupRoomTabActions;

  /// Empty state title on the Actions tab.
  ///
  /// In en, this message translates to:
  /// **'No actions yet'**
  String get groupRoomNoActionsTitle;

  /// Empty state body on the Actions tab.
  ///
  /// In en, this message translates to:
  /// **'Say what you do in the chat, and they\'ll react.'**
  String get groupRoomNoActionsBody;

  /// Uppercase badge on an action card in the Actions tab.
  ///
  /// In en, this message translates to:
  /// **'ACTION'**
  String get groupRoomActionBadge;

  /// Uppercase section header in the group bond sheet.
  ///
  /// In en, this message translates to:
  /// **'BOND'**
  String get groupRoomBondHeading;

  /// Toggle label to manually adjust bond sliders.
  ///
  /// In en, this message translates to:
  /// **'Set it yourself'**
  String get groupRoomSetBondYourself;

  /// Uppercase section header above recent bond moments.
  ///
  /// In en, this message translates to:
  /// **'RECENT MOMENTS'**
  String get groupRoomRecentMomentsHeading;

  /// Primary button in the character sheet to open a direct thread.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get groupRoomMessageButton;

  /// Composer hint when action mode is enabled.
  ///
  /// In en, this message translates to:
  /// **'Say what you do. They\'ll react.'**
  String get groupRoomComposerActionHint;

  /// Default composer hint in group and direct chats.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get groupRoomComposerMessageHint;

  /// Tooltip for the action toggle when active.
  ///
  /// In en, this message translates to:
  /// **'Action mode on'**
  String get groupRoomActionModeOnTooltip;

  /// Tooltip for the action toggle when inactive.
  ///
  /// In en, this message translates to:
  /// **'Write an action'**
  String get groupRoomWriteActionTooltip;

  /// Typing bar text showing which character is typing.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String groupRoomTypingIndicator(String name);

  /// Primary button on the group intro sheet on first visit.
  ///
  /// In en, this message translates to:
  /// **'Join the chat'**
  String get groupRoomIntroJoinCta;

  /// Primary button on the group intro sheet when reopened.
  ///
  /// In en, this message translates to:
  /// **'Back to the chat'**
  String get groupRoomIntroBackCta;

  /// Section heading above the member list in the group intro sheet.
  ///
  /// In en, this message translates to:
  /// **'Who\'s here'**
  String get groupRoomIntroWhosHere;

  /// Row label for the group's reply language in the intro sheet.
  ///
  /// In en, this message translates to:
  /// **'Chat language'**
  String get groupRoomChatLanguage;

  /// Uppercase header in the chat language picker sheet.
  ///
  /// In en, this message translates to:
  /// **'CHAT LANGUAGE'**
  String get groupRoomChatLanguageHeading;

  /// Confirmation dialog title when rewinding a group or direct chat.
  ///
  /// In en, this message translates to:
  /// **'Rewind the chat?'**
  String get groupRoomRewindDialogTitle;

  /// Confirmation dialog body when rewinding a group or direct chat.
  ///
  /// In en, this message translates to:
  /// **'This turn and everything after it will be removed, including later messages in the group and in direct chats. This can\'t be undone.'**
  String get groupRoomRewindDialogBody;

  /// Fallback speaker name when a character name is empty.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get groupRoomSomeoneFallback;

  /// Menu item to request a selfie for a character's line.
  ///
  /// In en, this message translates to:
  /// **'Ask for a selfie'**
  String get groupRoomAskForSelfie;

  /// Delivery status label under a queued player message.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get groupRoomStatusQueued;

  /// Delivery status label under a sending player message.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get groupRoomStatusSending;

  /// Empty message list prompt in a group room.
  ///
  /// In en, this message translates to:
  /// **'The conversation begins with you.'**
  String get groupRoomEmptyList;

  /// Loading overlay text while rewinding a group chat.
  ///
  /// In en, this message translates to:
  /// **'Rewinding the chat'**
  String get groupRoomRewinding;

  /// Error notice when trying to rewind while a reply is in flight.
  ///
  /// In en, this message translates to:
  /// **'Wait for the reply to finish, then try again.'**
  String get groupRoomRewindErrorBusy;

  /// Error notice when trying to rewind while offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Try again once you are back.'**
  String get groupRoomRewindErrorOffline;

  /// Error notice when sign-in is required to rewind.
  ///
  /// In en, this message translates to:
  /// **'Sign in to rewind this chat.'**
  String get groupRoomRewindErrorSignIn;

  /// Generic error notice when rewinding fails.
  ///
  /// In en, this message translates to:
  /// **'Could not rewind the chat. Please try again.'**
  String get groupRoomRewindErrorFailed;

  /// Placeholder message when a selfie fails to generate.
  ///
  /// In en, this message translates to:
  /// **'This picture didn\'t come through.'**
  String get groupRoomSelfieFailed;

  /// Resting notice on a selfie frame when the limit resets tomorrow.
  ///
  /// In en, this message translates to:
  /// **'More pictures tomorrow at {time}'**
  String groupRoomSelfieRestingTomorrow(String time);

  /// Resting notice on a selfie frame when the limit resets later today.
  ///
  /// In en, this message translates to:
  /// **'More pictures at {time}'**
  String groupRoomSelfieRestingToday(String time);

  /// Prompt on a selfie frame once the resting window has expired.
  ///
  /// In en, this message translates to:
  /// **'Tap for the picture'**
  String get groupRoomSelfieTapForPicture;

  /// Subtitle in members sheet when no direct thread exists yet.
  ///
  /// In en, this message translates to:
  /// **'No direct messages yet'**
  String get groupRoomNoDirectMessagesYet;

  /// Uppercase header in the members sheet.
  ///
  /// In en, this message translates to:
  /// **'MEMBERS'**
  String get groupRoomMembersHeading;

  /// Empty state text in the members sheet.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get groupRoomNoMembersFound;

  /// Badge on a member row who has a pending direct message.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get groupRoomMemberWaiting;

  /// Title of the push notification ask sheet in group chat.
  ///
  /// In en, this message translates to:
  /// **'Hear when they write back?'**
  String get groupRoomPushAskTitle;

  /// Body of the push notification ask sheet in group chat.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know when someone in your chats writes to you. Never at night.'**
  String get groupRoomPushAskBody;

  /// Confirm button on the push notification ask sheet.
  ///
  /// In en, this message translates to:
  /// **'Yes, let me know'**
  String get groupRoomPushAskConfirm;

  /// Top bar title when creating a new group.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get groupCreateTitleNew;

  /// Top bar title while loading a group to edit.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupCreateTitleLoading;

  /// Top bar title when editing a drafted or saved group.
  ///
  /// In en, this message translates to:
  /// **'Your group'**
  String get groupCreateTitleEditing;

  /// Status text in top bar when the group has no unsaved edits.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get groupCreateSaved;

  /// Menu item and confirmation button to return to the group form.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get groupCreateStartOver;

  /// Menu item to delete a saved group.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get groupCreateDeleteGroup;

  /// Closeness option label for acquaintance.
  ///
  /// In en, this message translates to:
  /// **'Just met'**
  String get groupCreateClosenessJustMet;

  /// Closeness option label for friend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get groupCreateClosenessFriend;

  /// Closeness option label for unrequited attraction.
  ///
  /// In en, this message translates to:
  /// **'Has a crush on you'**
  String get groupCreateClosenessCrush;

  /// Closeness option label for rival.
  ///
  /// In en, this message translates to:
  /// **'Rival'**
  String get groupCreateClosenessRival;

  /// Confirmation sheet title before deleting a group.
  ///
  /// In en, this message translates to:
  /// **'Delete this group?'**
  String get groupCreateDeleteTitle;

  /// Confirmation sheet body before deleting a group.
  ///
  /// In en, this message translates to:
  /// **'Chats already started with it keep going.'**
  String get groupCreateDeleteBody;

  /// Confirmation sheet title when leaving with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get groupCreateLeaveTitle;

  /// Confirmation sheet body when leaving with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get groupCreateLeaveBody;

  /// Confirm button on leave without saving sheet.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get groupCreateLeaveConfirm;

  /// Cancel button on leave without saving sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get groupCreateLeaveCancel;

  /// Confirmation sheet title before starting over.
  ///
  /// In en, this message translates to:
  /// **'Start over?'**
  String get groupCreateStartOverTitle;

  /// Confirmation sheet body before starting over.
  ///
  /// In en, this message translates to:
  /// **'This goes back to what you typed. The writing here will be lost.'**
  String get groupCreateStartOverBody;

  /// Cancel button on start over confirmation sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep this'**
  String get groupCreateStartOverCancel;

  /// Confirmation sheet title when backing out while drafting.
  ///
  /// In en, this message translates to:
  /// **'Stop writing this group?'**
  String get groupCreateStopDraftingTitle;

  /// Confirmation sheet body when backing out while drafting.
  ///
  /// In en, this message translates to:
  /// **'You can always write it again from the form.'**
  String get groupCreateStopDraftingBody;

  /// Confirm button to stop drafting a group.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get groupCreateStopDraftingConfirm;

  /// Cancel button to keep waiting while drafting.
  ///
  /// In en, this message translates to:
  /// **'Keep waiting'**
  String get groupCreateStopDraftingCancel;

  /// Generic rotating drafting line 1.
  ///
  /// In en, this message translates to:
  /// **'Finding out what they want'**
  String get groupCreateDraftingGenericWants;

  /// Generic rotating drafting line 2.
  ///
  /// In en, this message translates to:
  /// **'Working out how they talk'**
  String get groupCreateDraftingGenericTalks;

  /// Generic rotating drafting line 3.
  ///
  /// In en, this message translates to:
  /// **'Deciding who they look at first'**
  String get groupCreateDraftingGenericLooks;

  /// Final rotating drafting line.
  ///
  /// In en, this message translates to:
  /// **'Giving them something to argue about'**
  String get groupCreateDraftingArgue;

  /// Personalized rotating drafting line for a character's wants.
  ///
  /// In en, this message translates to:
  /// **'Finding out what {name} wants'**
  String groupCreateDraftingPersonWants(String name);

  /// Personalized rotating drafting line for a character's speech.
  ///
  /// In en, this message translates to:
  /// **'Working out how {name} talks'**
  String groupCreateDraftingPersonTalks(String name);

  /// Personalized rotating drafting line for a character's first look.
  ///
  /// In en, this message translates to:
  /// **'Deciding who {name} looks at first'**
  String groupCreateDraftingPersonLooks(String name);

  /// Main heading on the group drafting wait screen.
  ///
  /// In en, this message translates to:
  /// **'Writing your group'**
  String get groupCreateDraftingTitle;

  /// Duration note on the group drafting wait screen.
  ///
  /// In en, this message translates to:
  /// **'Usually under a minute.'**
  String get groupCreateDraftingEta;

  /// Fallback heading for an unnamed person in the group form or editor.
  ///
  /// In en, this message translates to:
  /// **'Person {index}'**
  String groupCreatePersonNumber(int index);

  /// Hint text for a person's name field.
  ///
  /// In en, this message translates to:
  /// **'Their name…'**
  String get groupCreatePersonNameHint;

  /// Label above the closeness picker.
  ///
  /// In en, this message translates to:
  /// **'To you, they are'**
  String get groupCreateClosenessLabel;

  /// Field label for a person's appearance.
  ///
  /// In en, this message translates to:
  /// **'How they look'**
  String get groupCreateLookLabel;

  /// Hint text for a person's appearance.
  ///
  /// In en, this message translates to:
  /// **'Tall, lean, dark curls, wireframe glasses…'**
  String get groupCreateLookHint;

  /// Field label for a person's personality.
  ///
  /// In en, this message translates to:
  /// **'Their personality'**
  String get groupCreatePersonalityLabel;

  /// Hint text for a person's personality.
  ///
  /// In en, this message translates to:
  /// **'Dry humor, warm underneath, fiercely loyal…'**
  String get groupCreatePersonalityHint;

  /// Field label for how a person knows the player.
  ///
  /// In en, this message translates to:
  /// **'How they know you'**
  String get groupCreateKnowsYouLabel;

  /// Hint text for how a person knows the player.
  ///
  /// In en, this message translates to:
  /// **'Met through a climbing partner two summers ago…'**
  String get groupCreateKnowsYouHint;

  /// Button to remove a person from the group form.
  ///
  /// In en, this message translates to:
  /// **'Remove this person'**
  String get groupCreateRemovePerson;

  /// Done button on person form and editor sheets.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get groupCreateDone;

  /// Title input hint on the group creation form.
  ///
  /// In en, this message translates to:
  /// **'Name your group'**
  String get groupCreateFormTitleHint;

  /// Setting input label on the group creation form.
  ///
  /// In en, this message translates to:
  /// **'Where do they all know each other from?'**
  String get groupCreateFormSettingLabel;

  /// Setting input hint on the group creation form.
  ///
  /// In en, this message translates to:
  /// **'A bouldering gym in Lisbon, old friends…'**
  String get groupCreateFormSettingHint;

  /// Switch title for mature group conversations.
  ///
  /// In en, this message translates to:
  /// **'Mature conversations'**
  String get groupCreateMatureTitle;

  /// Switch subtitle for mature group conversations.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the group is an adult.'**
  String get groupCreateMatureSubtitle;

  /// Primary CTA on the group creation form.
  ///
  /// In en, this message translates to:
  /// **'Write my group'**
  String get groupCreateWriteMyGroup;

  /// Person card error when both name and appearance are missing.
  ///
  /// In en, this message translates to:
  /// **'Still needs a name and a look'**
  String get groupCreateNeedsNameAndLook;

  /// Person card error when name is missing.
  ///
  /// In en, this message translates to:
  /// **'Still needs a name'**
  String get groupCreateNeedsName;

  /// Person card error when appearance is missing.
  ///
  /// In en, this message translates to:
  /// **'Still needs a look'**
  String get groupCreateNeedsLook;

  /// Person card error when age is missing.
  ///
  /// In en, this message translates to:
  /// **'Still needs an age'**
  String get groupCreateNeedsAge;

  /// Person card error when other details are missing.
  ///
  /// In en, this message translates to:
  /// **'Still needs more detail'**
  String get groupCreateNeedsMoreDetail;

  /// Person card error badge in the group editor when a field has an error.
  ///
  /// In en, this message translates to:
  /// **'Needs a look'**
  String get groupCreateEditorNeedsLook;

  /// Badge on a person card when appearance edits will reset the face after saving.
  ///
  /// In en, this message translates to:
  /// **'New face after you save'**
  String get groupCreateNewFaceAfterSave;

  /// Label on the add-person card slot in the group form.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get groupCreateAddPerson;

  /// Fallback name on an empty person card.
  ///
  /// In en, this message translates to:
  /// **'Someone new'**
  String get groupCreateSomeoneNew;

  /// Subtitle on an empty person card in the group form.
  ///
  /// In en, this message translates to:
  /// **'Tap to describe them'**
  String get groupCreateTapToDescribe;

  /// Status label while painting a character's portrait.
  ///
  /// In en, this message translates to:
  /// **'Painting…'**
  String get groupCreatePainting;

  /// Button to repaint an existing portrait.
  ///
  /// In en, this message translates to:
  /// **'Paint again'**
  String get groupCreatePaintAgain;

  /// Button to paint a character's portrait.
  ///
  /// In en, this message translates to:
  /// **'Paint a face'**
  String get groupCreatePaintFace;

  /// Inline error when a field is refused by content checks.
  ///
  /// In en, this message translates to:
  /// **'This line can\'t be saved. Change it.'**
  String get groupCreateRefusedLine;

  /// Disabled reason for public publishing when portraits are missing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person still needs a face.} other{{count} people still need a face.}}'**
  String groupCreateMissingFaces(int count);

  /// Sheet title when picking the speaker of an opening line.
  ///
  /// In en, this message translates to:
  /// **'Who is speaking?'**
  String get groupCreateWhoIsSpeaking;

  /// Title input hint in the group editor.
  ///
  /// In en, this message translates to:
  /// **'Group title…'**
  String get groupCreateEditorTitleHint;

  /// Description input hint in the group editor.
  ///
  /// In en, this message translates to:
  /// **'About this group…'**
  String get groupCreateEditorDescriptionHint;

  /// Action link to paint portraits for all unpainted cast members.
  ///
  /// In en, this message translates to:
  /// **'Paint everyone'**
  String get groupCreatePaintEveryone;

  /// Helper line under the cast grid when no portraits exist yet.
  ///
  /// In en, this message translates to:
  /// **'Tap anyone to read or change them.'**
  String get groupCreateTapAnyoneHint;

  /// Uppercase section header above the story folds in the group editor.
  ///
  /// In en, this message translates to:
  /// **'THE STORY'**
  String get groupCreateTheStoryHeading;

  /// Fold section title for the group's seed prompt.
  ///
  /// In en, this message translates to:
  /// **'How it begins'**
  String get groupCreateFoldHowItBegins;

  /// Hint text for the seed prompt field.
  ///
  /// In en, this message translates to:
  /// **'Direction for how the group behaves…'**
  String get groupCreateSeedPromptHint;

  /// Fold section title for the group's setting / global lore.
  ///
  /// In en, this message translates to:
  /// **'The setting'**
  String get groupCreateFoldSetting;

  /// Hint text for the setting / global lore field.
  ///
  /// In en, this message translates to:
  /// **'Where this group is and background lore…'**
  String get groupCreateGlobalLoreHint;

  /// Fold section title for the group's topics.
  ///
  /// In en, this message translates to:
  /// **'What they talk about'**
  String get groupCreateFoldTopics;

  /// Summary count on the topics fold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} topics}}'**
  String groupCreateTopicsCount(int count);

  /// Fold section title for the group's opening lines.
  ///
  /// In en, this message translates to:
  /// **'The first conversation'**
  String get groupCreateFoldOpening;

  /// Summary count on the opening lines and sample voice lines folds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} lines}}'**
  String groupCreateLinesCount(int count);

  /// Hint text for a single topic field.
  ///
  /// In en, this message translates to:
  /// **'A topic they talk about…'**
  String get groupCreateTopicHint;

  /// Button to add a topic row.
  ///
  /// In en, this message translates to:
  /// **'Add a topic'**
  String get groupCreateAddTopic;

  /// Button to add an opening line row.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get groupCreateAddLine;

  /// Fallback label when an opening line has no speaker selected.
  ///
  /// In en, this message translates to:
  /// **'Select speaker'**
  String get groupCreateSelectSpeaker;

  /// Hint text for an opening line input.
  ///
  /// In en, this message translates to:
  /// **'Opening line…'**
  String get groupCreateOpeningLineHint;

  /// Bottom bar button to open the share/publish sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get groupCreateShareButton;

  /// Primary bottom bar button in the group editor.
  ///
  /// In en, this message translates to:
  /// **'Start chatting'**
  String get groupCreateStartChatting;

  /// Field label for a character's role.
  ///
  /// In en, this message translates to:
  /// **'Who they are'**
  String get groupCreateRoleLabel;

  /// Hint text for a character's role.
  ///
  /// In en, this message translates to:
  /// **'e.g. The regular, Barista, Rookie…'**
  String get groupCreateRoleHint;

  /// Helper caption under Paint a face in the person editor.
  ///
  /// In en, this message translates to:
  /// **'Painted from how they look.'**
  String get groupCreatePaintedFromLook;

  /// Notice in person editor header when appearance edits will reset the face.
  ///
  /// In en, this message translates to:
  /// **'This face will be painted again after you save.'**
  String get groupCreateFaceWillReset;

  /// Fold section title in the person editor.
  ///
  /// In en, this message translates to:
  /// **'How they talk and what they want'**
  String get groupCreateFoldTalkAndWants;

  /// Field label for speech style.
  ///
  /// In en, this message translates to:
  /// **'How they talk'**
  String get groupCreateSpeechLabel;

  /// Hint text for speech style.
  ///
  /// In en, this message translates to:
  /// **'Short, punchy sentences. Often drops pronouns.'**
  String get groupCreateSpeechHint;

  /// Field label for character motivation.
  ///
  /// In en, this message translates to:
  /// **'What they want'**
  String get groupCreateWantsLabel;

  /// Hint text for character motivation.
  ///
  /// In en, this message translates to:
  /// **'To push everyone to beat their best times.'**
  String get groupCreateWantsHint;

  /// Label above the talkativeness segmented control.
  ///
  /// In en, this message translates to:
  /// **'How much they talk'**
  String get groupCreateTalkativenessLabel;

  /// Low talkativeness segment label.
  ///
  /// In en, this message translates to:
  /// **'Mostly listens'**
  String get groupCreateTalkativenessQuiet;

  /// Medium talkativeness segment label.
  ///
  /// In en, this message translates to:
  /// **'Joins in'**
  String get groupCreateTalkativenessBalanced;

  /// High talkativeness segment label.
  ///
  /// In en, this message translates to:
  /// **'Talks a lot'**
  String get groupCreateTalkativenessChatty;

  /// Field label for intimacy style on mature groups.
  ///
  /// In en, this message translates to:
  /// **'When it gets intimate'**
  String get groupCreateIntimacyLabel;

  /// Hint text for intimacy style.
  ///
  /// In en, this message translates to:
  /// **'Direct, attentive, forgets the competition.'**
  String get groupCreateIntimacyHint;

  /// Fold section title for sample voice lines.
  ///
  /// In en, this message translates to:
  /// **'Things they say'**
  String get groupCreateFoldVoice;

  /// Fold section title for direct-thread first texts.
  ///
  /// In en, this message translates to:
  /// **'First messages to you'**
  String get groupCreateFoldFirstTexts;

  /// Summary count on the first messages fold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String groupCreateMessagesCount(int count);

  /// Fold section title for daily status slots.
  ///
  /// In en, this message translates to:
  /// **'Their day'**
  String get groupCreateFoldDay;

  /// Summary text on the daily statuses fold.
  ///
  /// In en, this message translates to:
  /// **'Morning to Night'**
  String get groupCreateDaySummary;

  /// Label above the sample voice lines list.
  ///
  /// In en, this message translates to:
  /// **'Sample lines'**
  String get groupCreateSampleLines;

  /// Short button to add a sample voice line.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get groupCreateAddButton;

  /// Hint text for a sample voice line.
  ///
  /// In en, this message translates to:
  /// **'Line they might say…'**
  String get groupCreateVoiceLineHint;

  /// Field label for a numbered first message.
  ///
  /// In en, this message translates to:
  /// **'Message {index}'**
  String groupCreateMessageNumber(int index);

  /// Hint text for a first message field.
  ///
  /// In en, this message translates to:
  /// **'First text they send…'**
  String get groupCreateFirstTextHint;

  /// Morning status field label.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get groupCreateStatusMorning;

  /// Afternoon status field label.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get groupCreateStatusAfternoon;

  /// Evening status field label.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get groupCreateStatusEvening;

  /// Night status field label.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get groupCreateStatusNight;

  /// Hint text for the morning status field.
  ///
  /// In en, this message translates to:
  /// **'What they are doing at morning…'**
  String get groupCreateStatusMorningHint;

  /// Hint text for the afternoon status field.
  ///
  /// In en, this message translates to:
  /// **'What they are doing at afternoon…'**
  String get groupCreateStatusAfternoonHint;

  /// Hint text for the evening status field.
  ///
  /// In en, this message translates to:
  /// **'What they are doing at evening…'**
  String get groupCreateStatusEveningHint;

  /// Hint text for the night status field.
  ///
  /// In en, this message translates to:
  /// **'What they are doing at night…'**
  String get groupCreateStatusNightHint;

  /// Remaining character countdown under a group text field.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String groupCreateCharsLeft(int count);

  /// Title on the Forge route gate when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to forge'**
  String get forgeRouteSignInTitle;

  /// Body on the Forge route gate when signed out.
  ///
  /// In en, this message translates to:
  /// **'You need an account to use the arcane forge.'**
  String get forgeRouteSignInBody;

  /// Title on the Forge route gate when the player needs a higher tier.
  ///
  /// In en, this message translates to:
  /// **'Ascend to forge'**
  String get forgeRouteUpgradeTitle;

  /// Body on the Forge route gate when the player needs a higher tier.
  ///
  /// In en, this message translates to:
  /// **'World creation is granted to Premium and Creator wielders. You can upgrade from your profile.'**
  String get forgeRouteUpgradeBody;

  /// Loading label while fetching an existing world for forging.
  ///
  /// In en, this message translates to:
  /// **'Loading world…'**
  String get forgeRouteLoadingWorld;

  /// Error title when fetching a world for forging fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load world'**
  String get forgeRouteLoadErrorTitle;

  /// Fallback error message when fetching a world for forging fails.
  ///
  /// In en, this message translates to:
  /// **'Could not open this world for forging.'**
  String get forgeRouteLoadErrorFallback;

  /// Subtitle under the Worlds top bar while loading or gated.
  ///
  /// In en, this message translates to:
  /// **'Your creations'**
  String get myWorldsSubtitle;

  /// Subtitle in the Worlds top bar when a search has zero results.
  ///
  /// In en, this message translates to:
  /// **'No matching worlds'**
  String get myWorldsNoMatching;

  /// Subtitle in the Worlds top bar when the player has created no worlds.
  ///
  /// In en, this message translates to:
  /// **'No worlds yet'**
  String get myWorldsNoWorldsYet;

  /// Count of worlds in the My Worlds top bar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 world} other{{count} worlds}}'**
  String myWorldsCount(int count);

  /// Tooltip for the search button in the My Worlds top bar.
  ///
  /// In en, this message translates to:
  /// **'Search worlds'**
  String get myWorldsSearchTooltip;

  /// Section header above draft worlds in My Worlds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} DRAFTS}}'**
  String myWorldsDraftsSection(int count);

  /// Section header above published worlds in My Worlds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} PUBLISHED}}'**
  String myWorldsPublishedSection(int count);

  /// Title on the My Worlds unauthenticated gate.
  ///
  /// In en, this message translates to:
  /// **'Sign in to forge worlds'**
  String get myWorldsUnauthTitle;

  /// Body on the My Worlds unauthenticated gate.
  ///
  /// In en, this message translates to:
  /// **'Only authenticated creators may wield the arcane forge and breathe life into new realms.'**
  String get myWorldsUnauthBody;

  /// Heading on the My Worlds upgrade gate.
  ///
  /// In en, this message translates to:
  /// **'ASCEND TO FORGE'**
  String get myWorldsUpgradeTitle;

  /// Body on the My Worlds upgrade gate.
  ///
  /// In en, this message translates to:
  /// **'World creation is granted to Premium and Creator wielders. Upgrade your pact to unlock the arcane forge.'**
  String get myWorldsUpgradeBody;

  /// First upgrade feature title on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Create & Publish Worlds'**
  String get myWorldsUpgradeFeaturePublishTitle;

  /// First upgrade feature subtitle on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Share your realms with all adventurers'**
  String get myWorldsUpgradeFeaturePublishSubtitle;

  /// Second upgrade feature title on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Custom Voices'**
  String get myWorldsUpgradeFeatureVoicesTitle;

  /// Second upgrade feature subtitle on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Define the Oracle\'s voice and soul'**
  String get myWorldsUpgradeFeatureVoicesSubtitle;

  /// Third upgrade feature title on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Shape what the world measures'**
  String get myWorldsUpgradeFeatureStatsTitle;

  /// Third upgrade feature subtitle on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Health, mana, honour — your rules'**
  String get myWorldsUpgradeFeatureStatsSubtitle;

  /// Fourth upgrade feature title on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Forge Scene Threads'**
  String get myWorldsUpgradeFeatureThreadsTitle;

  /// Fourth upgrade feature subtitle on the My Worlds gate.
  ///
  /// In en, this message translates to:
  /// **'Shape combat, dialogue, exploration'**
  String get myWorldsUpgradeFeatureThreadsSubtitle;

  /// Footer hint on the My Worlds upgrade gate.
  ///
  /// In en, this message translates to:
  /// **'Upgrade available through your profile'**
  String get myWorldsUpgradeFooter;

  /// Eyebrow on the empty My Worlds screen.
  ///
  /// In en, this message translates to:
  /// **'THE FORGE'**
  String get myWorldsEmptyEyebrow;

  /// Empty-state title when a My Worlds search has no results.
  ///
  /// In en, this message translates to:
  /// **'No worlds found'**
  String get myWorldsEmptySearchTitle;

  /// Empty-state title when the player has not created any worlds yet.
  ///
  /// In en, this message translates to:
  /// **'Your forge awaits'**
  String get myWorldsEmptyTitle;

  /// Empty-state message when a My Worlds search has no results.
  ///
  /// In en, this message translates to:
  /// **'Try another title or clear the search to see all your creations.'**
  String get myWorldsEmptySearchMessage;

  /// Empty-state message when the player has not created any worlds yet.
  ///
  /// In en, this message translates to:
  /// **'Shape the lore, set the rules, and release a world for adventurers to discover.'**
  String get myWorldsEmptyMessage;

  /// Primary CTA on the empty My Worlds screen.
  ///
  /// In en, this message translates to:
  /// **'Forge your first world'**
  String get myWorldsEmptyAction;

  /// Hint text in the My Worlds search field.
  ///
  /// In en, this message translates to:
  /// **'Search your worlds'**
  String get myWorldsSearchHint;

  /// Status chip label while a world is being published.
  ///
  /// In en, this message translates to:
  /// **'Publishing…'**
  String get myWorldsStatusPublishing;

  /// Status chip label for an unpublished draft world.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get myWorldsStatusDraft;

  /// Status chip and publish option label for a private world.
  ///
  /// In en, this message translates to:
  /// **'Just for you'**
  String get myWorldsStatusPrivate;

  /// Status chip label for a public world awaiting review.
  ///
  /// In en, this message translates to:
  /// **'Awaiting the seal'**
  String get myWorldsStatusPending;

  /// Status chip label for an approved public world.
  ///
  /// In en, this message translates to:
  /// **'Shared with all'**
  String get myWorldsStatusApproved;

  /// Status chip label for a world that needs changes.
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get myWorldsStatusChangesRequested;

  /// Notice heading when a world needs changes after review.
  ///
  /// In en, this message translates to:
  /// **'{title} needs changes'**
  String myWorldsReviewNeedsChanges(String title);

  /// Notice heading when a world is approved for public discovery.
  ///
  /// In en, this message translates to:
  /// **'{title} is now shared with every traveller'**
  String myWorldsReviewApproved(String title);

  /// Button label on the review notice card to edit a world.
  ///
  /// In en, this message translates to:
  /// **'Edit world'**
  String get myWorldsReviewEditWorld;

  /// Label for a sentient world type.
  ///
  /// In en, this message translates to:
  /// **'Conscious Soul'**
  String get forgeWorldTypeSentient;

  /// Label for a Game Master world type.
  ///
  /// In en, this message translates to:
  /// **'Game Master'**
  String get forgeWorldTypeGameMaster;

  /// Stat count chip on a world card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stat} other{{count} stats}}'**
  String myWorldsStatCount(int count);

  /// Creation timestamp line on a world card.
  ///
  /// In en, this message translates to:
  /// **'Forged {timeAgo}'**
  String myWorldsForgedAgo(String timeAgo);

  /// Long-form months-ago label used on My Worlds cards.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} months ago}}'**
  String myWorldsTimeMonthsAgo(int count);

  /// Progress label on a draft world card while publishing.
  ///
  /// In en, this message translates to:
  /// **'Releasing…'**
  String get myWorldsActionReleasing;

  /// Button label to publish a world.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get myWorldsActionPublish;

  /// Button label to preview a published world.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get myWorldsActionPreview;

  /// Tooltip for the overflow menu on a published world card.
  ///
  /// In en, this message translates to:
  /// **'World options'**
  String get myWorldsOptionsTooltip;

  /// Menu action to change a world to private.
  ///
  /// In en, this message translates to:
  /// **'Make it just for you'**
  String get myWorldsOptionMakePrivate;

  /// Menu action to submit a world for public discovery.
  ///
  /// In en, this message translates to:
  /// **'Share with every traveller'**
  String get myWorldsOptionShareWithAll;

  /// Delete confirmation dialog title for a draft world.
  ///
  /// In en, this message translates to:
  /// **'Unforge This World?'**
  String get myWorldsDeleteDraftTitle;

  /// Delete confirmation dialog title for a published world.
  ///
  /// In en, this message translates to:
  /// **'Destroy This World?'**
  String get myWorldsDeletePublishedTitle;

  /// Delete confirmation dialog body for a draft world.
  ///
  /// In en, this message translates to:
  /// **'This draft will be permanently deleted. This action cannot be undone.'**
  String get myWorldsDeleteDraftBody;

  /// Delete confirmation dialog body for a published world.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your world and all adventurer realms created from it. This action cannot be undone.'**
  String get myWorldsDeletePublishedBody;

  /// Cancel button in the delete world confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep World'**
  String get myWorldsDeleteKeepButton;

  /// Error shown inside the delete world dialog if deletion fails.
  ///
  /// In en, this message translates to:
  /// **'The deletion could not be completed. This world is still here — try again.'**
  String get myWorldsDeleteError;

  /// Progress label inside the delete world dialog while deleting.
  ///
  /// In en, this message translates to:
  /// **'Destroying…'**
  String get myWorldsDeleting;

  /// Error message shown in the publish sheet when publishing fails.
  ///
  /// In en, this message translates to:
  /// **'Could not publish right now. Please try again.'**
  String get forgePublishError;

  /// Title of the publish sheet when publishing a group.
  ///
  /// In en, this message translates to:
  /// **'Who can join this group?'**
  String get forgePublishGroupTitle;

  /// Title of the publish sheet when publishing a world.
  ///
  /// In en, this message translates to:
  /// **'Who can enter this world?'**
  String get forgePublishWorldTitle;

  /// Description for the private option when publishing a group.
  ///
  /// In en, this message translates to:
  /// **'Ready to chat now. Only you will see it.'**
  String get forgePublishGroupPrivateDesc;

  /// Description for the private option when publishing a world.
  ///
  /// In en, this message translates to:
  /// **'Ready to play now. Only you will see it.'**
  String get forgePublishWorldPrivateDesc;

  /// Title for the public option when publishing a group.
  ///
  /// In en, this message translates to:
  /// **'For everyone'**
  String get forgePublishGroupPublicTitle;

  /// Title for the public option when publishing a world.
  ///
  /// In en, this message translates to:
  /// **'For every traveller'**
  String get forgePublishWorldPublicTitle;

  /// Description for the public option when publishing a group.
  ///
  /// In en, this message translates to:
  /// **'We read every shared group first, usually within a day. You can chat in it while you wait.'**
  String get forgePublishGroupPublicDesc;

  /// Description for the public option when publishing a world.
  ///
  /// In en, this message translates to:
  /// **'We read every shared world first, usually within a day. You can play it while you wait.'**
  String get forgePublishWorldPublicDesc;

  /// Submit button label on the publish sheet when choiceButtonLabels is true and public is selected.
  ///
  /// In en, this message translates to:
  /// **'Share with everyone'**
  String get forgePublishActionShareEveryone;

  /// Submit button label on the publish sheet when choiceButtonLabels is true and private is selected.
  ///
  /// In en, this message translates to:
  /// **'Keep it just for me'**
  String get forgePublishActionKeepPrivate;

  /// Subtitle under the publish sheet heading.
  ///
  /// In en, this message translates to:
  /// **'You can change this later.'**
  String get forgePublishChangeLater;

  /// Default disabled reason on the public option when allowPublic is false.
  ///
  /// In en, this message translates to:
  /// **'Every person needs a face first.'**
  String get forgePublishNeedsFacesFallback;

  /// Title on the autofill launcher card while a draft is in flight.
  ///
  /// In en, this message translates to:
  /// **'Drafting…'**
  String get forgeAutofillDrafting;

  /// Title on the autofill launcher card when idle.
  ///
  /// In en, this message translates to:
  /// **'Summon a draft'**
  String get forgeAutofillSummon;

  /// Busy subtitle on the autofill launcher card for a world or character.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, character{Conjuring your character — one moment.} other{Conjuring your world — one moment.}}'**
  String forgeAutofillConjuring(String kind);

  /// Idle subtitle on the autofill launcher card.
  ///
  /// In en, this message translates to:
  /// **'Describe your idea and set the tone — everything is drafted for you to edit.'**
  String get forgeAutofillSubtitle;

  /// Example prompt hint in the autofill sheet for a character.
  ///
  /// In en, this message translates to:
  /// **'e.g. a tsundere childhood friend who is secretly an idol'**
  String get forgeAutofillCharacterHint;

  /// Example prompt hint in the autofill sheet for a world.
  ///
  /// In en, this message translates to:
  /// **'e.g. a cozy magical coffee shop in a floating sky-city'**
  String get forgeAutofillWorldHint;

  /// Eyebrow heading at the top of the autofill modal sheet.
  ///
  /// In en, this message translates to:
  /// **'CONJURE A DRAFT'**
  String get forgeAutofillSheetEyebrow;

  /// Prompt instruction inside the autofill modal sheet for a world or character.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, character{What should this character be? Describe it however you like — a few words is plenty. The draft fills in every detail (including the image prompt), and you can edit all of it afterward.} other{What should this world be? Describe it however you like — a few words is plenty. The draft fills in every detail (including the image prompt), and you can edit all of it afterward.}}'**
  String forgeAutofillSheetPrompt(String kind);

  /// Primary button label in the autofill modal sheet.
  ///
  /// In en, this message translates to:
  /// **'Draft it'**
  String get forgeAutofillDraftButton;

  /// Heading above the steering controls in the autofill sheet.
  ///
  /// In en, this message translates to:
  /// **'STEERS THIS DRAFT'**
  String get forgeAutofillSteersHeading;

  /// Label for the world type segmented control in the autofill sheet.
  ///
  /// In en, this message translates to:
  /// **'World Type'**
  String get forgeAutofillWorldTypeLabel;

  /// Label for mature content toggle and summary value.
  ///
  /// In en, this message translates to:
  /// **'Mature'**
  String get forgeMatureLabel;

  /// Subtitle when mature toggle is on in the autofill sheet.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, character{The draft may explore mature themes for this character.} other{The draft may explore mature themes for this world.}}'**
  String forgeAutofillMatureOn(String kind);

  /// Subtitle when mature toggle is off in the autofill sheet.
  ///
  /// In en, this message translates to:
  /// **'The draft stays within safe-for-all themes.'**
  String get forgeAutofillMatureOff;

  /// Default heading label for the VoicePicker widget.
  ///
  /// In en, this message translates to:
  /// **'VOICE & STYLE'**
  String get forgeVoicePickerDefaultLabel;

  /// Helper text under the VoicePicker heading.
  ///
  /// In en, this message translates to:
  /// **'How it should read — diction, energy, and rhythm. This is locked to your world; players can\'t change it.'**
  String get forgeVoicePickerSubtitle;

  /// Label above the custom voice notes field.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM NOTES (OPTIONAL)'**
  String get forgeVoicePickerNotesLabel;

  /// Hint text inside the custom voice notes field.
  ///
  /// In en, this message translates to:
  /// **'Refine the voice — e.g. \"she swears when flustered; dry, deadpan humor\".'**
  String get forgeVoicePickerNotesHint;

  /// Heading of the ImageForge widget.
  ///
  /// In en, this message translates to:
  /// **'AVATAR & BACKGROUND'**
  String get forgeImageHeading;

  /// Helper text under the ImageForge heading.
  ///
  /// In en, this message translates to:
  /// **'Summon a portrait or upload your own. One image appears on the card and as the scene background; uploads are preserved and optimized for fast loading. PNG, JPEG, WebP, and HEIC are supported.'**
  String get forgeImageSubtitle;

  /// Spinner label while loading an existing portrait preview.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get forgeImageLoading;

  /// Fallback label when the portrait preview fails to load.
  ///
  /// In en, this message translates to:
  /// **'Image failed to load'**
  String get forgeImageLoadFailed;

  /// Semantic label for the world artwork image preview.
  ///
  /// In en, this message translates to:
  /// **'World artwork'**
  String get forgeImageSemanticLabel;

  /// Spinner label while conjuring a replacement portrait.
  ///
  /// In en, this message translates to:
  /// **'Conjuring a new take…'**
  String get forgeImageConjuringNew;

  /// Spinner label while conjuring the first portrait.
  ///
  /// In en, this message translates to:
  /// **'Conjuring your image…'**
  String get forgeImageConjuring;

  /// Placeholder label when no portrait image exists yet.
  ///
  /// In en, this message translates to:
  /// **'No image yet'**
  String get forgeImageEmpty;

  /// Label for the portrait visual description field.
  ///
  /// In en, this message translates to:
  /// **'How it should look'**
  String get forgeImagePromptLabel;

  /// Hint text for the portrait visual description field.
  ///
  /// In en, this message translates to:
  /// **'Describe the look, or use “Summon a draft” to fill it in.'**
  String get forgeImagePromptHint;

  /// Button label to conjure a new portrait when one already exists.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get forgeImageRegenerate;

  /// Button label to conjure a portrait from the description.
  ///
  /// In en, this message translates to:
  /// **'Generate image'**
  String get forgeImageGenerate;

  /// Button label to replace an existing portrait with an uploaded image.
  ///
  /// In en, this message translates to:
  /// **'Replace with upload'**
  String get forgeImageReplaceUpload;

  /// Button label to upload an image from the device.
  ///
  /// In en, this message translates to:
  /// **'Upload your own'**
  String get forgeImageUploadOwn;

  /// Step heading for the portrait step in Forge and Create Character.
  ///
  /// In en, this message translates to:
  /// **'PORTRAIT'**
  String get forgeStepPortrait;

  /// Body of the leave-without-saving confirmation dialog in Forge and Create Character.
  ///
  /// In en, this message translates to:
  /// **'Nothing you have written here has been saved yet. Leaving now discards it.'**
  String get forgeDiscardBody;

  /// Cancel button in the leave-without-saving confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep forging'**
  String get forgeDiscardKeepButton;

  /// Confirm button in the leave-without-saving confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get forgeDiscardConfirmButton;

  /// Step 1 heading in Create Character.
  ///
  /// In en, this message translates to:
  /// **'WHO THEY ARE'**
  String get createCharacterStepWho;

  /// Step 2 heading in Create Character.
  ///
  /// In en, this message translates to:
  /// **'VOICE & STORY'**
  String get createCharacterStepVoice;

  /// Discard dialog title in Create Character.
  ///
  /// In en, this message translates to:
  /// **'Leave this character unfinished?'**
  String get createCharacterDiscardTitle;

  /// Intro text on step 1 of Create Character.
  ///
  /// In en, this message translates to:
  /// **'Create someone to talk to. They\'ll remember your conversations and grow with them. Their backstory can bring a supporting cast into play — no world systems are required.'**
  String get createCharacterWhoIntro;

  /// Hint for the character name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mira, Captain Vale, Aria…'**
  String get createCharacterNameHint;

  /// Label for the character tagline field.
  ///
  /// In en, this message translates to:
  /// **'Tagline'**
  String get createCharacterTaglineLabel;

  /// Hint for the character tagline field.
  ///
  /// In en, this message translates to:
  /// **'A short line — who are they at a glance?'**
  String get createCharacterTaglineHint;

  /// Label for the character personality field.
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get createCharacterPersonalityLabel;

  /// Hint for the character personality field.
  ///
  /// In en, this message translates to:
  /// **'How do they think, talk, and treat you? Their mood, quirks, and relationship to you.'**
  String get createCharacterPersonalityHint;

  /// Intro text on step 2 of Create Character.
  ///
  /// In en, this message translates to:
  /// **'How they sound, and what they always know. All optional — skip and they\'ll still come alive.'**
  String get createCharacterVoiceIntro;

  /// Label for the character greeting field.
  ///
  /// In en, this message translates to:
  /// **'Greeting'**
  String get createCharacterGreetingLabel;

  /// Hint for the character greeting field.
  ///
  /// In en, this message translates to:
  /// **'The first thing they say when the story opens.'**
  String get createCharacterGreetingHint;

  /// Label for the character backstory field.
  ///
  /// In en, this message translates to:
  /// **'Backstory & world'**
  String get createCharacterBackstoryLabel;

  /// Hint for the character backstory field.
  ///
  /// In en, this message translates to:
  /// **'Anything they should always know — their past, setting, relationships.'**
  String get createCharacterBackstoryHint;

  /// Intro text on step 3 of Create Character.
  ///
  /// In en, this message translates to:
  /// **'An optional portrait — shown on their card and as the scene background. Drafted by “Summon a draft”, or write your own.'**
  String get createCharacterPortraitIntro;

  /// Header eyebrow in Create Character.
  ///
  /// In en, this message translates to:
  /// **'NEW CHARACTER'**
  String get createCharacterHeaderTitle;

  /// Title of the mature toggle card in Create Character.
  ///
  /// In en, this message translates to:
  /// **'Mature character'**
  String get createCharacterMatureTitle;

  /// Subtitle of the mature toggle card in Create Character.
  ///
  /// In en, this message translates to:
  /// **'Allows mature themes if you enable them in preferences. Also steers “Summon a draft”.'**
  String get createCharacterMatureSubtitle;

  /// Final CTA button in Create Character.
  ///
  /// In en, this message translates to:
  /// **'Create & Chat'**
  String get createCharacterSubmitButton;

  /// Dialog title when saving meaningful edits to a shared world.
  ///
  /// In en, this message translates to:
  /// **'Send it to be read again?'**
  String get forgeResubmitTitle;

  /// Dialog body when saving meaningful edits to a shared world.
  ///
  /// In en, this message translates to:
  /// **'Changes to a shared world are read again before it returns to Discover. You can keep playing it meanwhile.'**
  String get forgeResubmitBody;

  /// Confirm button in the resubmit confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Save and resubmit'**
  String get forgeResubmitConfirm;

  /// Discard dialog title in Forge World.
  ///
  /// In en, this message translates to:
  /// **'Leave this world unfinished?'**
  String get forgeDiscardWorldTitle;

  /// Step 1 heading in Forge World.
  ///
  /// In en, this message translates to:
  /// **'THE ESSENCE'**
  String get forgeStepEssence;

  /// Step 2 heading in Forge World.
  ///
  /// In en, this message translates to:
  /// **'ORACLE\'S VOICE'**
  String get forgeStepVoice;

  /// Step 3 heading in Forge World.
  ///
  /// In en, this message translates to:
  /// **'ANCIENT LORE'**
  String get forgeStepLore;

  /// Step 4 heading in Forge World.
  ///
  /// In en, this message translates to:
  /// **'VITAL FORCES'**
  String get forgeStepForces;

  /// Header eyebrow in Forge World when editing an existing world.
  ///
  /// In en, this message translates to:
  /// **'EDIT WORLD'**
  String get forgeHeaderEditWorld;

  /// Header eyebrow in Forge World when creating a new world.
  ///
  /// In en, this message translates to:
  /// **'FORGE WORLD'**
  String get forgeHeaderForgeWorld;

  /// Final CTA button in Forge World.
  ///
  /// In en, this message translates to:
  /// **'FORGE THIS WORLD'**
  String get forgeSubmitButton;

  /// Intro card text on step 0 (Essence) of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Define a full RPG setting. You\'ll shape its lore, scene threads, cast, and systems in the steps ahead.'**
  String get forgeEssenceIntro;

  /// Label for the world name field.
  ///
  /// In en, this message translates to:
  /// **'World Name'**
  String get forgeWorldNameLabel;

  /// Helper hint under the world name field.
  ///
  /// In en, this message translates to:
  /// **'The name adventurers will know it by'**
  String get forgeWorldNameHint;

  /// Placeholder inside the world name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. The Shattered Kingdoms, Veilborn...'**
  String get forgeWorldNamePlaceholder;

  /// Label for the world description field.
  ///
  /// In en, this message translates to:
  /// **'World Description'**
  String get forgeWorldDescLabel;

  /// Helper hint under the world description field.
  ///
  /// In en, this message translates to:
  /// **'A compelling summary shown to adventurers in the world browser'**
  String get forgeWorldDescHint;

  /// Placeholder inside the world description field.
  ///
  /// In en, this message translates to:
  /// **'Describe the world, its tone, and what kind of adventure awaits...'**
  String get forgeWorldDescPlaceholder;

  /// Section heading for World Type on step 0 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'WORLD TYPE'**
  String get forgeWorldTypeHeading;

  /// Subtitle for the Conscious Soul option in Forge World.
  ///
  /// In en, this message translates to:
  /// **'A lead character with a mind of their own — the lore, scenes, cast, and systems still belong to the setting'**
  String get forgeWorldTypeSentientSubtitle;

  /// Subtitle for the Game Master option in Forge World.
  ///
  /// In en, this message translates to:
  /// **'A neutral narrator who orchestrates the world and answers what players choose'**
  String get forgeWorldTypeGameMasterSubtitle;

  /// Section heading for Content on step 0 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'CONTENT'**
  String get forgeContentHeading;

  /// Title of the mature realm toggle card in Forge World.
  ///
  /// In en, this message translates to:
  /// **'Mature Realm'**
  String get forgeMatureRealmTitle;

  /// Subtitle of the mature realm toggle card in Forge World.
  ///
  /// In en, this message translates to:
  /// **'Enables mature themes and content for players who have enabled it in their preferences'**
  String get forgeMatureRealmSubtitle;

  /// Intro card text on step 4 (Portrait) of Forge World.
  ///
  /// In en, this message translates to:
  /// **'An optional portrait for your world — shown on its card and as the scene background. Drafted by “Summon a draft”, or write your own.'**
  String get forgePortraitIntro;

  /// Intro card text on step 1 (Voice) of Forge World.
  ///
  /// In en, this message translates to:
  /// **'The Oracle\'s Voice is how your world speaks — the narrator\'s personality, tone, rules, and the soul of the place.'**
  String get forgeVoiceIntro;

  /// Title of the tips box on step 1 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Tips for a powerful voice'**
  String get forgeVoiceTipsTitle;

  /// First voice tip on step 1 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Describe the narrator\'s tone (grim, whimsical, epic...)'**
  String get forgeVoiceTipTone;

  /// Second voice tip on step 1 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'State the genre and setting explicitly'**
  String get forgeVoiceTipGenre;

  /// Third voice tip on step 1 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Say what this voice lingers on, and what it refuses'**
  String get forgeVoiceTipFocus;

  /// Fourth voice tip on step 1 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Name any law of the land the voice must keep'**
  String get forgeVoiceTipLaw;

  /// Field label for the Oracle's Voice prompt.
  ///
  /// In en, this message translates to:
  /// **'Oracle\'s Voice'**
  String get forgeOracleVoiceLabel;

  /// Helper hint for the Oracle's Voice field.
  ///
  /// In en, this message translates to:
  /// **'The voice they keep, from the first line to the last'**
  String get forgeOracleVoiceHint;

  /// Placeholder inside the Oracle's Voice field.
  ///
  /// In en, this message translates to:
  /// **'Grim, sparing, and never cruel for sport. The land is old and the fires are low.'**
  String get forgeOracleVoicePlaceholder;

  /// Field label for the optional opening line.
  ///
  /// In en, this message translates to:
  /// **'Opening Line'**
  String get forgeOpeningLineLabel;

  /// Helper hint for the opening line field.
  ///
  /// In en, this message translates to:
  /// **'Optional — the first thing said when a player enters. A greeting, or a scene that sets the stage. Leave blank to start on a clean slate.'**
  String get forgeOpeningLineHint;

  /// Placeholder inside the opening line field.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"You stand at the gates of Eldrath as rain begins to fall...\"'**
  String get forgeOpeningLinePlaceholder;

  /// Intro card text on step 2 (Lore) of Forge World.
  ///
  /// In en, this message translates to:
  /// **'The Ancient Lore is your world\'s foundational knowledge — history, geography, factions, mythology. Your narrator draws on it as an encyclopedia.'**
  String get forgeLoreIntro;

  /// Field label for Ancient Lore.
  ///
  /// In en, this message translates to:
  /// **'Ancient Lore'**
  String get forgeLoreLabel;

  /// Helper hint for Ancient Lore.
  ///
  /// In en, this message translates to:
  /// **'World history, lore, geography, factions, rules of magic...'**
  String get forgeLoreHint;

  /// Placeholder inside the Ancient Lore field.
  ///
  /// In en, this message translates to:
  /// **'In the age before the Sundering, the realm of Eldrath was unified under...\n\nThe five great factions are...\n\nMagic in this world works by...'**
  String get forgeLorePlaceholder;

  /// Section heading for Story Threads on step 2 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'STORY THREADS'**
  String get forgeStoryThreadsHeading;

  /// Subtitle under Story Threads.
  ///
  /// In en, this message translates to:
  /// **'Tags that describe the kinds of scenes adventurers will encounter'**
  String get forgeStoryThreadsSubtitle;

  /// Placeholder for the custom scene tag input.
  ///
  /// In en, this message translates to:
  /// **'Add a thread (e.g. combat)'**
  String get forgeAddThreadPlaceholder;

  /// Suggested scene thread tag: combat.
  ///
  /// In en, this message translates to:
  /// **'combat'**
  String get forgeTagCombat;

  /// Suggested scene thread tag: dialogue.
  ///
  /// In en, this message translates to:
  /// **'dialogue'**
  String get forgeTagDialogue;

  /// Suggested scene thread tag: exploration.
  ///
  /// In en, this message translates to:
  /// **'exploration'**
  String get forgeTagExploration;

  /// Suggested scene thread tag: mystery.
  ///
  /// In en, this message translates to:
  /// **'mystery'**
  String get forgeTagMystery;

  /// Suggested scene thread tag: romance.
  ///
  /// In en, this message translates to:
  /// **'romance'**
  String get forgeTagRomance;

  /// Suggested scene thread tag: horror.
  ///
  /// In en, this message translates to:
  /// **'horror'**
  String get forgeTagHorror;

  /// Suggested scene thread tag: politics.
  ///
  /// In en, this message translates to:
  /// **'politics'**
  String get forgeTagPolitics;

  /// Suggested scene thread tag: magic.
  ///
  /// In en, this message translates to:
  /// **'magic'**
  String get forgeTagMagic;

  /// Suggested scene thread tag: survival.
  ///
  /// In en, this message translates to:
  /// **'survival'**
  String get forgeTagSurvival;

  /// Suggested scene thread tag: stealth.
  ///
  /// In en, this message translates to:
  /// **'stealth'**
  String get forgeTagStealth;

  /// Intro card text on step 3 (Vital Forces) of Forge World.
  ///
  /// In en, this message translates to:
  /// **'Vital Forces are the measurable attributes that track adventurer progress. Health, mana, honour — define any stats your world tracks.'**
  String get forgeForcesIntro;

  /// Notice explaining that at least one Vital Force is required.
  ///
  /// In en, this message translates to:
  /// **'At least one Vital Force is required — define health, mana, or any tracked stat before continuing.'**
  String get forgeForcesRequiredNotice;

  /// Heading above quick-add stat preset chips.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get forgeQuickAddHeading;

  /// Quick-add stat preset label: Health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get forgePresetHealth;

  /// Quick-add stat preset label: Mana.
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get forgePresetMana;

  /// Quick-add stat preset label: Sanity.
  ///
  /// In en, this message translates to:
  /// **'Sanity'**
  String get forgePresetSanity;

  /// Quick-add stat preset label: Honour.
  ///
  /// In en, this message translates to:
  /// **'Honour'**
  String get forgePresetHonour;

  /// Quick-add stat preset label: Gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get forgePresetGold;

  /// Quick-add stat preset label: Strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get forgePresetStrength;

  /// Count heading above the list of added Vital Forces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 VITAL FORCE} other{{count} VITAL FORCES}}'**
  String forgeVitalForcesCount(int count);

  /// Button label to add a custom Vital Force.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Force'**
  String get forgeAddCustomForce;

  /// Section heading for story flags on step 3 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'THINGS REMEMBERED'**
  String get forgeFlagsHeading;

  /// Subtitle under Things Remembered.
  ///
  /// In en, this message translates to:
  /// **'Optional marks the story can set and later ask about — a door opened, a debt owed, a name learned.'**
  String get forgeFlagsSubtitle;

  /// Button label to add a new story flag.
  ///
  /// In en, this message translates to:
  /// **'Add something to remember'**
  String get forgeAddFlagButton;

  /// Short type label for boolean flag.
  ///
  /// In en, this message translates to:
  /// **'bool'**
  String get forgeFlagKindBoolShort;

  /// Short type label for integer flag.
  ///
  /// In en, this message translates to:
  /// **'int'**
  String get forgeFlagKindIntShort;

  /// Short type label for string flag.
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get forgeFlagKindTextShort;

  /// The starting value of a yes/no remembered thing, inside forgeFlagMeta.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get forgeFlagYes;

  /// The starting value of a yes/no remembered thing, inside forgeFlagMeta.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get forgeFlagNo;

  /// Metadata line under a flag name showing its type and default value.
  ///
  /// In en, this message translates to:
  /// **'{type} · default: {value}'**
  String forgeFlagMeta(String type, String value);

  /// Title of the flag editor bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Something to remember'**
  String get forgeFlagSheetTitle;

  /// Label for the flag name field.
  ///
  /// In en, this message translates to:
  /// **'Name (a short phrase is enough)'**
  String get forgeFlagNameLabel;

  /// Dropdown option for boolean flag.
  ///
  /// In en, this message translates to:
  /// **'Yes or no'**
  String get forgeFlagTypeBool;

  /// Dropdown option for integer flag.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get forgeFlagTypeInt;

  /// Dropdown option for string flag.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get forgeFlagTypeString;

  /// Label for the default value field of a boolean flag.
  ///
  /// In en, this message translates to:
  /// **'Starts as yes or no'**
  String get forgeFlagDefaultBoolLabel;

  /// Label for the default value field of a non-boolean flag.
  ///
  /// In en, this message translates to:
  /// **'Default value'**
  String get forgeFlagDefaultLabel;

  /// Label for a description field in the stat and flag editors.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get forgeFieldDescriptionLabel;

  /// Save button label in the flag editor bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep this'**
  String get forgeFlagKeepButton;

  /// Range and default line on a Vital Force card.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}  ·  default: {value}'**
  String forgeStatRangeMeta(String min, String max, String value);

  /// Warning text on a Vital Force card when its description is empty.
  ///
  /// In en, this message translates to:
  /// **'Add a description'**
  String get forgeStatAddDescription;

  /// Validation error in the Vital Force editor when name is empty.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get forgeStatNameRequired;

  /// Title of the Vital Force editor when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit Vital Force'**
  String get forgeStatSheetEditTitle;

  /// Title of the Vital Force editor when creating.
  ///
  /// In en, this message translates to:
  /// **'New Vital Force'**
  String get forgeStatSheetNewTitle;

  /// Placeholder inside the Vital Force name field.
  ///
  /// In en, this message translates to:
  /// **'health, mana, honour...'**
  String get forgeStatNamePlaceholder;

  /// Label for the minimum stat value.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get forgeStatMinLabel;

  /// Label for the maximum stat value.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get forgeStatMaxLabel;

  /// Label for the default stat value.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get forgeStatDefaultLabel;

  /// Placeholder inside the Vital Force description field.
  ///
  /// In en, this message translates to:
  /// **'e.g. The life force of the adventurer'**
  String get forgeStatDescPlaceholder;

  /// Submit button in the Vital Force editor when updating.
  ///
  /// In en, this message translates to:
  /// **'Update Force'**
  String get forgeStatUpdateButton;

  /// Submit button in the Vital Force editor when adding.
  ///
  /// In en, this message translates to:
  /// **'Add Force'**
  String get forgeStatAddButton;

  /// Heading of the review summary card on step 3 of Forge World.
  ///
  /// In en, this message translates to:
  /// **'READY TO FORGE'**
  String get forgeSummaryHeading;

  /// Status row label in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get forgeSummaryStatusLabel;

  /// Content row label in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get forgeSummaryContentLabel;

  /// Value for standard (non-mature) content in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get forgeSummaryContentStandard;

  /// Stats row label in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get forgeSummaryStatsLabel;

  /// Value when no stats are defined in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'None (narrative only)'**
  String get forgeSummaryStatsNone;

  /// Value showing how many stats are defined in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} defined}}'**
  String forgeSummaryStatsDefined(int count);

  /// Scene Threads row label in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'Scene Threads'**
  String get forgeSummaryThreadsLabel;

  /// Value when no scene threads are set in the Forge summary card.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get forgeSummaryNone;

  /// Footer note in the Forge summary card when creating a new world.
  ///
  /// In en, this message translates to:
  /// **'Your world will be saved as a draft. You can review and publish it from My Worlds.'**
  String get forgeSummaryFooterNew;

  /// Footer note in the Forge summary card when editing an existing world.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be saved to your world.'**
  String get forgeSummaryFooterEdit;

  /// Button on the Chronicler guide speech card that advances to the next beat.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// Heading on the Chronicler's one-time prompt offering to silence all remaining guide arcs.
  ///
  /// In en, this message translates to:
  /// **'SHALL I LEAVE YOU TO IT?'**
  String get guideSkipAllTitle;

  /// Body copy on the Chronicler's one-time prompt offering to silence all remaining guide arcs.
  ///
  /// In en, this message translates to:
  /// **'You seem to know your way. Silence me and I will say nothing more anywhere — not on your stories, not in the tomes. You may restore my voice from your profile at any time.'**
  String get guideSkipAllBody;

  /// Secondary button that silences all remaining Chronicler guide arcs.
  ///
  /// In en, this message translates to:
  /// **'Stay quiet'**
  String get guideSkipAllSilence;

  /// Primary button that keeps the Chronicler's guide arcs active.
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get guideSkipAllKeep;

  /// Gold uppercase eyebrow label on the What's new page and sheet.
  ///
  /// In en, this message translates to:
  /// **'WHAT\'S NEW'**
  String get whatsNewEyebrow;

  /// Version and release date line on the What's new page.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {date}'**
  String whatsNewVersionLine(String version, DateTime date);

  /// Empty state message when a What's new release note is no longer available.
  ///
  /// In en, this message translates to:
  /// **'This update note is no longer here.'**
  String get whatsNewGoneBody;

  /// Primary button on the What's new page when the player's build is behind the note's build.
  ///
  /// In en, this message translates to:
  /// **'Update to get this'**
  String get whatsNewUpdateToGet;

  /// Primary button on the What's new bottom sheet that opens the full release note page.
  ///
  /// In en, this message translates to:
  /// **'See everything'**
  String get whatsNewSeeEverything;

  /// Dismiss button on the What's new bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewGotIt;

  /// Loading label shown while opening Google Play for an update.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get updateOpening;

  /// Fallback release note line shown when the server provides no update notes.
  ///
  /// In en, this message translates to:
  /// **'New stories and fixes are waiting.'**
  String get updateFallbackNote;

  /// Headline on the blocking must-update screen.
  ///
  /// In en, this message translates to:
  /// **'This version of Everlore has retired'**
  String get updateMustTitle;

  /// Primary button label on the blocking must-update screen.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// Fallback instruction shown if opening Google Play fails on the must-update screen.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play and update Everlore to keep playing.'**
  String get updatePlayStoreFallback;

  /// Headline on the optional update bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'A new Everlore is here'**
  String get updateSheetTitle;

  /// Primary button label on the optional update bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// Secondary button label on the optional update bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// Status text in the top banner when a background app update is ready to install.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get updateReadyLabel;

  /// Action button in the top update-ready banner to restart and apply the update.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestart;

  /// Headline on the guest sign-in bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep your story'**
  String get keepStoryTitle;

  /// Body copy on the guest sign-in sheet when the guest has not played any turns yet.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join. Your name and everything you do from here stay yours.'**
  String get keepStoryBodyJoin;

  /// Body copy on the guest sign-in sheet after the guest has played at least one turn.
  ///
  /// In en, this message translates to:
  /// **'You\'ve played the first part as a guest. Sign in and everything you\'ve done stays yours: this story, your name and your choices.'**
  String get keepStoryBodyPlayed;

  /// Primary button label on the guest sign-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep it'**
  String get keepStorySignIn;

  /// Guide beat title: arrival beat 1 (The Chronicler).
  ///
  /// In en, this message translates to:
  /// **'The Chronicler'**
  String get guideArrivalChroniclerTitle;

  /// Guide beat body: arrival beat 1.
  ///
  /// In en, this message translates to:
  /// **'Welcome, storyteller. Everlore keeps a living record of every world you enter — what you say, who you meet, and what it costs them. I will point out a few things as you go, and step aside whenever you wish.'**
  String get guideArrivalChroniclerBody;

  /// Guide beat title shared by arrival beat 2 and explore_genres beat 1.
  ///
  /// In en, this message translates to:
  /// **'Shelves of the Archive'**
  String get guideBeatShelvesTitle;

  /// Guide beat body: arrival beat 2.
  ///
  /// In en, this message translates to:
  /// **'For You gathers a little of everything. Each shelf after it keeps one kind of tale.'**
  String get guideArrivalShelvesBody;

  /// Guide beat title: arrival beat 3.
  ///
  /// In en, this message translates to:
  /// **'Narrowing the Search'**
  String get guideArrivalFilterTitle;

  /// Guide beat body: arrival beat 3.
  ///
  /// In en, this message translates to:
  /// **'Seek only worlds or only souls, or only the voices you love.'**
  String get guideArrivalFilterBody;

  /// Guide beat title: arrival beat 4.
  ///
  /// In en, this message translates to:
  /// **'Crossing Over'**
  String get guideArrivalCrossingTitle;

  /// Guide beat body: arrival beat 4.
  ///
  /// In en, this message translates to:
  /// **'Open any of these and the world begins where you stand. Nothing here is a rehearsal — the first thing you say becomes canon.'**
  String get guideArrivalCrossingBody;

  /// Guide beat title: world_detail beat 1.
  ///
  /// In en, this message translates to:
  /// **'What Waits Here'**
  String get guideWorldDetailWaitsTitle;

  /// Guide beat body: world_detail beat 1.
  ///
  /// In en, this message translates to:
  /// **'How this world begins, and who tells it — a narrator holding the whole realm, or one soul at the centre of it.'**
  String get guideWorldDetailWaitsBody;

  /// Guide beat title: world_detail beat 2.
  ///
  /// In en, this message translates to:
  /// **'Crossing the Threshold'**
  String get guideWorldDetailEnterTitle;

  /// Guide beat body: world_detail beat 2.
  ///
  /// In en, this message translates to:
  /// **'Step through and the world makes a story that is yours alone. You may keep more than one here, and none of them touch each other.'**
  String get guideWorldDetailEnterBody;

  /// Guide beat title: play.first beat 1.
  ///
  /// In en, this message translates to:
  /// **'The Narrator'**
  String get guidePlayFirstNarratorTitle;

  /// Guide beat body: play.first beat 1.
  ///
  /// In en, this message translates to:
  /// **'This is the world speaking. Every passage is written for you alone — and once written, it is remembered.'**
  String get guidePlayFirstNarratorBody;

  /// Guide beat title: play.first beat 2.
  ///
  /// In en, this message translates to:
  /// **'Offered Paths'**
  String get guidePlayFirstChoicesTitle;

  /// Guide beat body: play.first beat 2.
  ///
  /// In en, this message translates to:
  /// **'Ways the moment might turn. Choosing one sets it in your hand — reshape the wording before you commit, or discard it entirely.'**
  String get guidePlayFirstChoicesBody;

  /// Guide beat title: play.first beat 3.
  ///
  /// In en, this message translates to:
  /// **'Your Own Words'**
  String get guidePlayFirstComposerTitle;

  /// Guide beat body: play.first beat 3.
  ///
  /// In en, this message translates to:
  /// **'You are never bound to what is offered. Speak plainly, and the world answers in kind.'**
  String get guidePlayFirstComposerBody;

  /// Guide beat title: play.first beat 4.
  ///
  /// In en, this message translates to:
  /// **'Speak, or Act'**
  String get guidePlayFirstMarkerTitle;

  /// Guide beat body: play.first beat 4.
  ///
  /// In en, this message translates to:
  /// **'Wrap a line in asterisks and it becomes deed rather than speech — *you reach for the blade* instead of saying that you do.'**
  String get guidePlayFirstMarkerBody;

  /// Guide beat title: play.tools beat 1.
  ///
  /// In en, this message translates to:
  /// **'Bending the Tale'**
  String get guidePlayToolsBendingTitle;

  /// Guide beat body: play.tools beat 1.
  ///
  /// In en, this message translates to:
  /// **'Let the moment unfold on its own, skip ahead through quiet hours, travel elsewhere, or correct who someone truly is to you.'**
  String get guidePlayToolsBendingBody;

  /// Guide beat title: play.tools beat 2.
  ///
  /// In en, this message translates to:
  /// **'Unwriting'**
  String get guidePlayToolsUnwritingTitle;

  /// Guide beat body: play.tools beat 2.
  ///
  /// In en, this message translates to:
  /// **'Linger on any passage to tell it again, reshape its words, or return the story to that moment.'**
  String get guidePlayToolsUnwritingBody;

  /// Guide beat title: play.tools beat 3.
  ///
  /// In en, this message translates to:
  /// **'Those Who Stand With You'**
  String get guidePlayToolsBondsTitle;

  /// Guide beat body: play.tools beat 3.
  ///
  /// In en, this message translates to:
  /// **'The souls present in this scene, and how near they hold you. Open one to approach them, seek them out, or learn what they remember of you.'**
  String get guidePlayToolsBondsBody;

  /// Guide beat title: play.tools beat 4.
  ///
  /// In en, this message translates to:
  /// **'The State of Things'**
  String get guidePlayToolsStateTitle;

  /// Guide beat body: play.tools beat 4.
  ///
  /// In en, this message translates to:
  /// **'What this world measures in you. It shifts as you act, and the story reads it before it answers.'**
  String get guidePlayToolsStateBody;

  /// Guide beat title: play.tools beat 5.
  ///
  /// In en, this message translates to:
  /// **'The Realm'**
  String get guidePlayToolsRealmTitle;

  /// Guide beat body: play.tools beat 5.
  ///
  /// In en, this message translates to:
  /// **'The world’s own name opens its records — everything this story has gathered about its people, places, and days.'**
  String get guidePlayToolsRealmBody;

  /// Guide beat title shared by play.tools beat 6 and chronicle beat 2.
  ///
  /// In en, this message translates to:
  /// **'The Telling'**
  String get guideBeatTheTellingTitle;

  /// Guide beat body: play.tools beat 6.
  ///
  /// In en, this message translates to:
  /// **'And behind this mark, the voice the story is told in. Change it mid-scene and the next passage obeys.'**
  String get guidePlayToolsTellingBody;

  /// Guide beat title: realm beat 1.
  ///
  /// In en, this message translates to:
  /// **'The Tomes'**
  String get guideRealmTomesTitle;

  /// Guide beat body: realm beat 1.
  ///
  /// In en, this message translates to:
  /// **'Four records, all kept without you asking: the story so far, every turn in order, the people and where they stand with you, and the ground you have covered.'**
  String get guideRealmTomesBody;

  /// Guide beat title: realm beat 2.
  ///
  /// In en, this message translates to:
  /// **'How It Is Told'**
  String get guideRealmPlaythroughTitle;

  /// Guide beat body: realm beat 2.
  ///
  /// In en, this message translates to:
  /// **'The voice this particular story speaks in — whose eyes you see through, how long each passage runs, and the mode it plays by.'**
  String get guideRealmPlaythroughBody;

  /// Guide beat title: realm beat 3.
  ///
  /// In en, this message translates to:
  /// **'Beginning Again'**
  String get guideRealmManageTitle;

  /// Guide beat body: realm beat 3.
  ///
  /// In en, this message translates to:
  /// **'A reset returns you to the opening line while the world itself survives. Deleting ends the playthrough for good.'**
  String get guideRealmManageBody;

  /// Guide beat title: scene_settings beat 1.
  ///
  /// In en, this message translates to:
  /// **'Whose Eyes'**
  String get guideSceneEyesTitle;

  /// Guide beat body: scene_settings beat 1.
  ///
  /// In en, this message translates to:
  /// **'Told as \"I\", or told about you from without. Change it and the next passage obeys.'**
  String get guideSceneEyesBody;

  /// Guide beat title: scene_settings beat 2.
  ///
  /// In en, this message translates to:
  /// **'The Mode'**
  String get guideSceneModeTitle;

  /// Guide beat body: scene_settings beat 2.
  ///
  /// In en, this message translates to:
  /// **'What kind of story this is, and how freely it plays.'**
  String get guideSceneModeBody;

  /// Guide beat title: scene_settings beat 3.
  ///
  /// In en, this message translates to:
  /// **'The Voice'**
  String get guideSceneVoiceTitle;

  /// Guide beat body: scene_settings beat 3.
  ///
  /// In en, this message translates to:
  /// **'The hand the narrator writes with — spare and hard-boiled, lush and romantic, or something else entirely.'**
  String get guideSceneVoiceBody;

  /// Guide beat title: scene_settings beat 4.
  ///
  /// In en, this message translates to:
  /// **'The Temper'**
  String get guideSceneTemperTitle;

  /// Guide beat body: scene_settings beat 4.
  ///
  /// In en, this message translates to:
  /// **'How dark, how warm, how cruel the telling is willing to be.'**
  String get guideSceneTemperBody;

  /// Guide beat title: scene_settings beat 5.
  ///
  /// In en, this message translates to:
  /// **'Your Mask'**
  String get guideSceneMaskTitle;

  /// Guide beat body: scene_settings beat 5.
  ///
  /// In en, this message translates to:
  /// **'Which of your personas walks into this story — a name, a history, a way of being.'**
  String get guideSceneMaskBody;

  /// Guide beat title: scene_settings beat 6.
  ///
  /// In en, this message translates to:
  /// **'The Measure'**
  String get guideSceneMeasureTitle;

  /// Guide beat body: scene_settings beat 6.
  ///
  /// In en, this message translates to:
  /// **'How much prose each turn returns. Shorter turns move faster.'**
  String get guideSceneMeasureBody;

  /// Guide beat title: chronicle beat 1.
  ///
  /// In en, this message translates to:
  /// **'Where You Stand'**
  String get guideChronicleOverviewTitle;

  /// Guide beat body: chronicle beat 1.
  ///
  /// In en, this message translates to:
  /// **'The story so far, drawn together — recent turns, open threads, and the shape of the moment you are in.'**
  String get guideChronicleOverviewBody;

  /// Guide beat body: chronicle beat 2.
  ///
  /// In en, this message translates to:
  /// **'Every turn in order, from the first line to the last.'**
  String get guideChronicleStoryBody;

  /// Guide beat body: chronicle beat 3.
  ///
  /// In en, this message translates to:
  /// **'Everyone the story has met, where they stand with you, and the promises and debts still hanging between you.'**
  String get guideChroniclePeopleBody;

  /// Guide beat body: chronicle beat 4.
  ///
  /// In en, this message translates to:
  /// **'The places you have walked and the days you have spent. The world keeps its own calendar, and it moves whether or not you do.'**
  String get guideChronicleWorldBody;

  /// Guide beat title: chronicle beat 5.
  ///
  /// In en, this message translates to:
  /// **'The Archive'**
  String get guideChronicleArchiveTitle;

  /// Guide beat body: chronicle beat 5.
  ///
  /// In en, this message translates to:
  /// **'Every echo the world has kept — the raw memory behind everything else here.'**
  String get guideChronicleArchiveBody;

  /// Guide beat title: chronicle.people beat 1.
  ///
  /// In en, this message translates to:
  /// **'Bonds and Threads'**
  String get guideChronicleBondsThreadsTitle;

  /// Guide beat body: chronicle.people beat 1.
  ///
  /// In en, this message translates to:
  /// **'Bonds are where people stand with you. Threads are what remains unsettled between you — a promise made, a debt unpaid, a question never answered.'**
  String get guideChronicleBondsThreadsBody;

  /// Guide beat title: chronicle.world beat 1.
  ///
  /// In en, this message translates to:
  /// **'Places and Days'**
  String get guideChroniclePlacesDaysTitle;

  /// Guide beat body: chronicle.world beat 1.
  ///
  /// In en, this message translates to:
  /// **'Places holds the ground you have covered. The almanac holds the time — seasons turn here even while you stand still.'**
  String get guideChroniclePlacesDaysBody;

  /// Guide beat title: ink beat 1.
  ///
  /// In en, this message translates to:
  /// **'Story Ink'**
  String get guideInkTitle;

  /// Guide beat body: ink beat 1.
  ///
  /// In en, this message translates to:
  /// **'Every turn the world tells costs a measure of Ink. A failed telling never costs you any. Your reserve refills with your membership — and you can see what remains at any time.'**
  String get guideInkBody;

  /// Guide beat title: home beat 1.
  ///
  /// In en, this message translates to:
  /// **'Stories in Progress'**
  String get guideHomeProgressTitle;

  /// Guide beat body: home beat 1.
  ///
  /// In en, this message translates to:
  /// **'Every world you have entered waits here exactly as you left it — same hour, same company, same unfinished sentence.'**
  String get guideHomeProgressBody;

  /// Guide beat title: home.empty beat 1.
  ///
  /// In en, this message translates to:
  /// **'Nothing Yet'**
  String get guideHomeEmptyTitle;

  /// Guide beat body: home.empty beat 1.
  ///
  /// In en, this message translates to:
  /// **'Your stories will gather here — each one holding its own hour, its own company, its own unfinished sentence. You have not begun one. The shelves are through Explore.'**
  String get guideHomeEmptyBody;

  /// Guide beat title: my_worlds beat 1.
  ///
  /// In en, this message translates to:
  /// **'The Forge'**
  String get guideMyWorldsTitle;

  /// Guide beat body: my_worlds beat 1.
  ///
  /// In en, this message translates to:
  /// **'Build a world of your own — its rules, its cast, its temper. Keep it private, or set it loose for others to live in.'**
  String get guideMyWorldsBody;

  /// Guide beat title: personas beat 1.
  ///
  /// In en, this message translates to:
  /// **'Masks'**
  String get guidePersonasTitle;

  /// Guide beat body: personas beat 1.
  ///
  /// In en, this message translates to:
  /// **'A persona is who you are when you cross over — a name, a history, a way of being. Keep several, and choose one per story.'**
  String get guidePersonasBody;

  /// Guide beat title: chats beat 1.
  ///
  /// In en, this message translates to:
  /// **'Voices in the Parlour'**
  String get guideChatsTitle;

  /// Guide beat body: chats beat 1.
  ///
  /// In en, this message translates to:
  /// **'These rooms are never quiet. The people here speak to each other, to you, and to whoever steps through the door.'**
  String get guideChatsBody;

  /// Guide beat title: play.spoken_line beat 1.
  ///
  /// In en, this message translates to:
  /// **'Spoken Words'**
  String get guideSpokenLineTitle;

  /// Guide beat body: play.spoken_line beat 1.
  ///
  /// In en, this message translates to:
  /// **'Words said aloud are marked beneath. Choose one to hear it in their voice — linger on it, and watch them say it.'**
  String get guideSpokenLineBody;

  /// Guide beat title: play.media beat 1.
  ///
  /// In en, this message translates to:
  /// **'Picture and Film'**
  String get guidePlayMediaTitle;

  /// Guide beat body: play.media beat 1.
  ///
  /// In en, this message translates to:
  /// **'Paint any moment of the story, or film it as a short scene. Each one is kept among your Keepsakes.'**
  String get guidePlayMediaBody;

  /// Guide beat body: keepsakes beat 1.
  ///
  /// In en, this message translates to:
  /// **'Every picture, film and face your stories have made, kept in one place. Open one and you return to the moment it came from.'**
  String get guideKeepsakesBody;

  /// Guide beat title: keepsakes beat 2.
  ///
  /// In en, this message translates to:
  /// **'Shelves'**
  String get guideKeepsakesShelvesTitle;

  /// Guide beat body: keepsakes beat 2.
  ///
  /// In en, this message translates to:
  /// **'Pictures, films and faces, each on its own shelf.'**
  String get guideKeepsakesShelvesBody;

  /// Guide beat body: explore_genres beat 1.
  ///
  /// In en, this message translates to:
  /// **'Each shelf keeps one kind of tale. Seek only worlds or only souls, or only the voices you love.'**
  String get guideExploreGenresBody;

  /// Guide beat title: nav.chats beat 1.
  ///
  /// In en, this message translates to:
  /// **'Rooms That Talk Back'**
  String get guideNavChatsTitle;

  /// Guide beat body: nav.chats beat 1.
  ///
  /// In en, this message translates to:
  /// **'Beyond your worlds are rooms full of people who talk among themselves, and to you.'**
  String get guideNavChatsBody;

  /// Guide beat title: group.preview beat 1.
  ///
  /// In en, this message translates to:
  /// **'Who You\'ll Find'**
  String get guideGroupPreviewTitle;

  /// Guide beat body: group.preview beat 1.
  ///
  /// In en, this message translates to:
  /// **'Each has their own temper and their own reasons to speak. Not all of them will answer at once.'**
  String get guideGroupPreviewBody;

  /// Guide beat title: group.room beat 1.
  ///
  /// In en, this message translates to:
  /// **'Speak to the Room'**
  String get guideGroupRoomSpeakTitle;

  /// Guide beat body: group.room beat 1.
  ///
  /// In en, this message translates to:
  /// **'Say something and someone will answer. Name one of them with @ and that one will.'**
  String get guideGroupRoomSpeakBody;

  /// Guide beat title: group.room beat 2.
  ///
  /// In en, this message translates to:
  /// **'Faces at the Table'**
  String get guideGroupRoomFacesTitle;

  /// Guide beat body: group.room beat 2.
  ///
  /// In en, this message translates to:
  /// **'Open any face to see how they feel about you, or to speak with them alone.'**
  String get guideGroupRoomFacesBody;

  /// Guide beat title: group.ideas beat 1.
  ///
  /// In en, this message translates to:
  /// **'A Word Ready'**
  String get guideGroupIdeasTitle;

  /// Guide beat body: group.ideas beat 1.
  ///
  /// In en, this message translates to:
  /// **'When nothing comes to mind, a few openings wait above your line.'**
  String get guideGroupIdeasBody;

  /// Guide beat title: group.hold beat 1.
  ///
  /// In en, this message translates to:
  /// **'Keeping the Moment'**
  String get guideGroupHoldTitle;

  /// Guide beat body: group.hold beat 1.
  ///
  /// In en, this message translates to:
  /// **'Hold any line to keep its words, report it, or return the room to that moment.'**
  String get guideGroupHoldBody;

  /// Guide beat title: group.direct beat 1.
  ///
  /// In en, this message translates to:
  /// **'Between the Two of You'**
  String get guideGroupDirectTitle;

  /// Guide beat body: group.direct beat 1.
  ///
  /// In en, this message translates to:
  /// **'What is said here stays here. The others won\'t hear it.'**
  String get guideGroupDirectBody;

  /// Guide beat title: group.actions beat 1.
  ///
  /// In en, this message translates to:
  /// **'Doing, Not Saying'**
  String get guideGroupActionsTitle;

  /// Guide beat body: group.actions beat 1.
  ///
  /// In en, this message translates to:
  /// **'Some moments ask for something done rather than said.'**
  String get guideGroupActionsBody;

  /// Guide beat title: notifications beat 1.
  ///
  /// In en, this message translates to:
  /// **'Word From Elsewhere'**
  String get guideNotificationsTitle;

  /// Guide beat body: notifications beat 1.
  ///
  /// In en, this message translates to:
  /// **'When someone writes while you are away, it waits here.'**
  String get guideNotificationsBody;

  /// No description provided for @styleFamilyModernEveryday.
  ///
  /// In en, this message translates to:
  /// **'Modern & Everyday'**
  String get styleFamilyModernEveryday;

  /// No description provided for @styleFamilyEpicAdventure.
  ///
  /// In en, this message translates to:
  /// **'Epic & Adventure'**
  String get styleFamilyEpicAdventure;

  /// No description provided for @styleFamilyAtmosphericDark.
  ///
  /// In en, this message translates to:
  /// **'Atmospheric & Dark'**
  String get styleFamilyAtmosphericDark;

  /// No description provided for @styleFamilyRomanceCharged.
  ///
  /// In en, this message translates to:
  /// **'Romance & Charged'**
  String get styleFamilyRomanceCharged;

  /// No description provided for @styleFamilyCozyPlayful.
  ///
  /// In en, this message translates to:
  /// **'Cozy & Playful'**
  String get styleFamilyCozyPlayful;

  /// No description provided for @styleDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get styleDefaultLabel;

  /// No description provided for @styleDefaultBlurb.
  ///
  /// In en, this message translates to:
  /// **'Neutral — let the world set its own voice.'**
  String get styleDefaultBlurb;

  /// No description provided for @styleModernCasualLabel.
  ///
  /// In en, this message translates to:
  /// **'Modern Casual'**
  String get styleModernCasualLabel;

  /// No description provided for @styleModernCasualBlurb.
  ///
  /// In en, this message translates to:
  /// **'Contemporary, conversational — how people actually talk.'**
  String get styleModernCasualBlurb;

  /// No description provided for @styleAnimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Anime / Expressive'**
  String get styleAnimeLabel;

  /// No description provided for @styleAnimeBlurb.
  ///
  /// In en, this message translates to:
  /// **'Lively, emotionally heightened, character-driven.'**
  String get styleAnimeBlurb;

  /// No description provided for @styleTsundereLabel.
  ///
  /// In en, this message translates to:
  /// **'Tsundere'**
  String get styleTsundereLabel;

  /// No description provided for @styleTsundereBlurb.
  ///
  /// In en, this message translates to:
  /// **'Hot-and-cold: prickly outside, secretly soft.'**
  String get styleTsundereBlurb;

  /// No description provided for @styleRomcomLabel.
  ///
  /// In en, this message translates to:
  /// **'Rom-Com'**
  String get styleRomcomLabel;

  /// No description provided for @styleRomcomBlurb.
  ///
  /// In en, this message translates to:
  /// **'Warm, witty, flirty banter.'**
  String get styleRomcomBlurb;

  /// No description provided for @styleFlirtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Flirty / Lustful'**
  String get styleFlirtyLabel;

  /// No description provided for @styleFlirtyBlurb.
  ///
  /// In en, this message translates to:
  /// **'Charged, sensual tension and desire.'**
  String get styleFlirtyBlurb;

  /// No description provided for @styleNoirLabel.
  ///
  /// In en, this message translates to:
  /// **'Noir'**
  String get styleNoirLabel;

  /// No description provided for @styleNoirBlurb.
  ///
  /// In en, this message translates to:
  /// **'Moody, terse, cynical — shadows and edges.'**
  String get styleNoirBlurb;

  /// No description provided for @styleSliceOfLifeLabel.
  ///
  /// In en, this message translates to:
  /// **'Slice of Life'**
  String get styleSliceOfLifeLabel;

  /// No description provided for @styleSliceOfLifeBlurb.
  ///
  /// In en, this message translates to:
  /// **'Cozy, grounded, gentle everyday moments.'**
  String get styleSliceOfLifeBlurb;

  /// No description provided for @styleWhimsicalLabel.
  ///
  /// In en, this message translates to:
  /// **'Whimsical'**
  String get styleWhimsicalLabel;

  /// No description provided for @styleWhimsicalBlurb.
  ///
  /// In en, this message translates to:
  /// **'Playful, imaginative, lightly fantastical.'**
  String get styleWhimsicalBlurb;

  /// No description provided for @styleEpicFantasyLabel.
  ///
  /// In en, this message translates to:
  /// **'Epic Fantasy'**
  String get styleEpicFantasyLabel;

  /// No description provided for @styleEpicFantasyBlurb.
  ///
  /// In en, this message translates to:
  /// **'Grand, mythic, sweeping high-fantasy.'**
  String get styleEpicFantasyBlurb;

  /// No description provided for @styleGrimdarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Grimdark'**
  String get styleGrimdarkLabel;

  /// No description provided for @styleGrimdarkBlurb.
  ///
  /// In en, this message translates to:
  /// **'Bleak, brutal, morally grey and unflinching.'**
  String get styleGrimdarkBlurb;

  /// No description provided for @styleYandereLabel.
  ///
  /// In en, this message translates to:
  /// **'Yandere'**
  String get styleYandereLabel;

  /// No description provided for @styleYandereBlurb.
  ///
  /// In en, this message translates to:
  /// **'Sweetly obsessive — tender devotion with a dangerous edge.'**
  String get styleYandereBlurb;

  /// No description provided for @styleDarkRomanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark Romance'**
  String get styleDarkRomanceLabel;

  /// No description provided for @styleDarkRomanceBlurb.
  ///
  /// In en, this message translates to:
  /// **'Dangerous, magnetic, morally grey — the love you shouldn\'t want.'**
  String get styleDarkRomanceBlurb;

  /// No description provided for @styleShonenLabel.
  ///
  /// In en, this message translates to:
  /// **'Shōnen / Battle'**
  String get styleShonenLabel;

  /// No description provided for @styleShonenBlurb.
  ///
  /// In en, this message translates to:
  /// **'Explosive battle-anime energy — guts, rivalry, never giving up.'**
  String get styleShonenBlurb;

  /// No description provided for @styleCyberpunkLabel.
  ///
  /// In en, this message translates to:
  /// **'Cyberpunk'**
  String get styleCyberpunkLabel;

  /// No description provided for @styleCyberpunkBlurb.
  ///
  /// In en, this message translates to:
  /// **'Neon-soaked, high-tech low-life — rain on chrome and megacorps.'**
  String get styleCyberpunkBlurb;

  /// No description provided for @styleKdramaLabel.
  ///
  /// In en, this message translates to:
  /// **'K-Drama'**
  String get styleKdramaLabel;

  /// No description provided for @styleKdramaBlurb.
  ///
  /// In en, this message translates to:
  /// **'Tender slow-burn — aching longing and feelings too big to say.'**
  String get styleKdramaBlurb;

  /// No description provided for @styleCozyComfortLabel.
  ///
  /// In en, this message translates to:
  /// **'Cozy Comfort'**
  String get styleCozyComfortLabel;

  /// No description provided for @styleCozyComfortBlurb.
  ///
  /// In en, this message translates to:
  /// **'Warm, gentle, safe — a soothing soft place to land.'**
  String get styleCozyComfortBlurb;

  /// No description provided for @styleDarkAcademiaLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark Academia'**
  String get styleDarkAcademiaLabel;

  /// No description provided for @styleDarkAcademiaBlurb.
  ///
  /// In en, this message translates to:
  /// **'Gothic and intellectual — candlelit libraries and old secrets.'**
  String get styleDarkAcademiaBlurb;

  /// No description provided for @styleRegencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Regency Romance'**
  String get styleRegencyLabel;

  /// No description provided for @styleRegencyBlurb.
  ///
  /// In en, this message translates to:
  /// **'Courtly and swoony — ballrooms, wit, and longing behind manners.'**
  String get styleRegencyBlurb;

  /// No description provided for @styleHorrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Horror / Dread'**
  String get styleHorrorLabel;

  /// No description provided for @styleHorrorBlurb.
  ///
  /// In en, this message translates to:
  /// **'Eerie and creeping — wrongness in the ordinary, dread in the dark.'**
  String get styleHorrorBlurb;

  /// No description provided for @styleLitrpgLabel.
  ///
  /// In en, this message translates to:
  /// **'LitRPG / System'**
  String get styleLitrpgLabel;

  /// No description provided for @styleLitrpgBlurb.
  ///
  /// In en, this message translates to:
  /// **'Gamified progression — stats, skills, levels, and quest prompts.'**
  String get styleLitrpgBlurb;

  /// No description provided for @styleChaoticComedyLabel.
  ///
  /// In en, this message translates to:
  /// **'Chaotic Comedy'**
  String get styleChaoticComedyLabel;

  /// No description provided for @styleChaoticComedyBlurb.
  ///
  /// In en, this message translates to:
  /// **'Unhinged, fast, absurd — gremlin energy that still moves the plot.'**
  String get styleChaoticComedyBlurb;

  /// No description provided for @toneModernLabel.
  ///
  /// In en, this message translates to:
  /// **'Modern natural'**
  String get toneModernLabel;

  /// No description provided for @toneModernBlurb.
  ///
  /// In en, this message translates to:
  /// **'Contemporary, clear, and emotionally real.'**
  String get toneModernBlurb;

  /// No description provided for @toneCinematicLabel.
  ///
  /// In en, this message translates to:
  /// **'Cinematic'**
  String get toneCinematicLabel;

  /// No description provided for @toneCinematicBlurb.
  ///
  /// In en, this message translates to:
  /// **'Visual, vivid, and controlled — like a great scene on screen.'**
  String get toneCinematicBlurb;

  /// No description provided for @toneLiteraryLabel.
  ///
  /// In en, this message translates to:
  /// **'Literary'**
  String get toneLiteraryLabel;

  /// No description provided for @toneLiteraryBlurb.
  ///
  /// In en, this message translates to:
  /// **'Evocative and polished, without purple prose.'**
  String get toneLiteraryBlurb;

  /// No description provided for @toneTenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Tense'**
  String get toneTenseLabel;

  /// No description provided for @toneTenseBlurb.
  ///
  /// In en, this message translates to:
  /// **'Lean, sharp, and suspenseful.'**
  String get toneTenseBlurb;

  /// No description provided for @toneWarmLabel.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get toneWarmLabel;

  /// No description provided for @toneWarmBlurb.
  ///
  /// In en, this message translates to:
  /// **'Human, intimate, and quietly tender.'**
  String get toneWarmBlurb;

  /// No description provided for @toneWryLabel.
  ///
  /// In en, this message translates to:
  /// **'Wry'**
  String get toneWryLabel;

  /// No description provided for @toneWryBlurb.
  ///
  /// In en, this message translates to:
  /// **'Dry, contemporary wit with a little bite.'**
  String get toneWryBlurb;

  /// No description provided for @toneFormalPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Formal & period'**
  String get toneFormalPeriodLabel;

  /// No description provided for @toneFormalPeriodBlurb.
  ///
  /// In en, this message translates to:
  /// **'Deliberate, elegant, and more ceremonious.'**
  String get toneFormalPeriodBlurb;

  /// No description provided for @chatModeFreePlayLabel.
  ///
  /// In en, this message translates to:
  /// **'Free Play'**
  String get chatModeFreePlayLabel;

  /// No description provided for @chatModeFreePlayBlurb.
  ///
  /// In en, this message translates to:
  /// **'Versatile — follows your lead.'**
  String get chatModeFreePlayBlurb;

  /// No description provided for @chatModeSagaLabel.
  ///
  /// In en, this message translates to:
  /// **'Saga'**
  String get chatModeSagaLabel;

  /// No description provided for @chatModeSagaBlurb.
  ///
  /// In en, this message translates to:
  /// **'Plot momentum — events, stakes, twists.'**
  String get chatModeSagaBlurb;

  /// No description provided for @chatModeSlowBurnLabel.
  ///
  /// In en, this message translates to:
  /// **'Slow Burn'**
  String get chatModeSlowBurnLabel;

  /// No description provided for @chatModeSlowBurnBlurb.
  ///
  /// In en, this message translates to:
  /// **'Closeness builds gradually.'**
  String get chatModeSlowBurnBlurb;

  /// No description provided for @chatModeGroundedLabel.
  ///
  /// In en, this message translates to:
  /// **'Grounded'**
  String get chatModeGroundedLabel;

  /// No description provided for @chatModeGroundedBlurb.
  ///
  /// In en, this message translates to:
  /// **'Natural and present — understated.'**
  String get chatModeGroundedBlurb;

  /// No description provided for @chatModeComposedLabel.
  ///
  /// In en, this message translates to:
  /// **'Composed'**
  String get chatModeComposedLabel;

  /// No description provided for @chatModeComposedBlurb.
  ///
  /// In en, this message translates to:
  /// **'Calm, measured, restrained.'**
  String get chatModeComposedBlurb;

  /// No description provided for @chatModeArdentLabel.
  ///
  /// In en, this message translates to:
  /// **'Ardent'**
  String get chatModeArdentLabel;

  /// No description provided for @chatModeArdentBlurb.
  ///
  /// In en, this message translates to:
  /// **'Passionate and fast — heat rises quickly.'**
  String get chatModeArdentBlurb;

  /// No description provided for @chatModeLengthShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get chatModeLengthShort;

  /// No description provided for @chatModeLengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get chatModeLengthMedium;

  /// No description provided for @chatModeLengthLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get chatModeLengthLong;

  /// No description provided for @sceneMomentDialogue.
  ///
  /// In en, this message translates to:
  /// **'Words exchanged'**
  String get sceneMomentDialogue;

  /// No description provided for @sceneMomentCombat.
  ///
  /// In en, this message translates to:
  /// **'Blows exchanged'**
  String get sceneMomentCombat;

  /// No description provided for @sceneMomentRomantic.
  ///
  /// In en, this message translates to:
  /// **'A tender moment'**
  String get sceneMomentRomantic;

  /// No description provided for @sceneMomentIntimate.
  ///
  /// In en, this message translates to:
  /// **'A private hour'**
  String get sceneMomentIntimate;

  /// No description provided for @sceneMomentExploration.
  ///
  /// In en, this message translates to:
  /// **'Ground covered'**
  String get sceneMomentExploration;

  /// No description provided for @sceneMomentExistential.
  ///
  /// In en, this message translates to:
  /// **'A hard reckoning'**
  String get sceneMomentExistential;

  /// No description provided for @sceneMomentCosmic.
  ///
  /// In en, this message translates to:
  /// **'Something vast'**
  String get sceneMomentCosmic;

  /// No description provided for @sceneMomentMundane.
  ///
  /// In en, this message translates to:
  /// **'An ordinary hour'**
  String get sceneMomentMundane;

  /// No description provided for @sceneMomentFallback.
  ///
  /// In en, this message translates to:
  /// **'A moment'**
  String get sceneMomentFallback;

  /// No description provided for @sharedNavRealms.
  ///
  /// In en, this message translates to:
  /// **'Realms'**
  String get sharedNavRealms;

  /// No description provided for @sharedCreateForgeWorldTitle.
  ///
  /// In en, this message translates to:
  /// **'Forge a World'**
  String get sharedCreateForgeWorldTitle;

  /// No description provided for @sharedCreateForgeWorldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A full RPG setting — lore, scenes, cast, and a narrator or lead character.'**
  String get sharedCreateForgeWorldSubtitle;

  /// No description provided for @sharedCreateCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a Character'**
  String get sharedCreateCharacterTitle;

  /// No description provided for @sharedCreateCharacterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A character-first story — one central companion; the wider cast can emerge over time.'**
  String get sharedCreateCharacterSubtitle;

  /// No description provided for @sharedCreatePersonaTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a Persona'**
  String get sharedCreatePersonaTitle;

  /// No description provided for @sharedCreatePersonaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A saved identity — who you are when you cross over into a story.'**
  String get sharedCreatePersonaSubtitle;

  /// No description provided for @sharedAgeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you continue'**
  String get sharedAgeConfirmTitle;

  /// No description provided for @sharedAgeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Mature themes are for adults only.'**
  String get sharedAgeConfirmBody;

  /// No description provided for @sharedAgeConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'I\'m 18 or older'**
  String get sharedAgeConfirmButton;

  /// No description provided for @sharedTopBarProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get sharedTopBarProfileTooltip;

  /// No description provided for @sharedInkUnlimitedSemantic.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Story Ink'**
  String get sharedInkUnlimitedSemantic;

  /// No description provided for @sharedInkBalanceSemantic.
  ///
  /// In en, this message translates to:
  /// **'Story Ink balance'**
  String get sharedInkBalanceSemantic;

  /// No description provided for @sharedInkCountSemantic.
  ///
  /// In en, this message translates to:
  /// **'{balance} Story Ink'**
  String sharedInkCountSemantic(int balance);

  /// No description provided for @sharedInkMembershipTooltip.
  ///
  /// In en, this message translates to:
  /// **'Story Ink · open Membership'**
  String get sharedInkMembershipTooltip;

  /// No description provided for @sharedDialCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your realm'**
  String get sharedDialCodeTitle;

  /// No description provided for @sharedDialCodeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search country or code'**
  String get sharedDialCodeSearchHint;

  /// No description provided for @sharedReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get sharedReadMore;

  /// No description provided for @sharedShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get sharedShowLess;

  /// No description provided for @sharedOpeningStageGate.
  ///
  /// In en, this message translates to:
  /// **'Opening the gate…'**
  String get sharedOpeningStageGate;

  /// No description provided for @sharedOpeningStageStirs.
  ///
  /// In en, this message translates to:
  /// **'The world stirs…'**
  String get sharedOpeningStageStirs;

  /// No description provided for @sharedOpeningStageWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your story is waiting…'**
  String get sharedOpeningStageWaiting;

  /// App bar title and profile row label for Settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Version footer at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'Everlore v{version}'**
  String settingsAppVersion(String version);

  /// Section header in Settings for notification switches.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsSectionReminders;

  /// Section header in Settings for privacy rows.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsSectionPrivacy;

  /// Section header in Settings for account actions.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// Row label in Settings and title of the Blocked content screen.
  ///
  /// In en, this message translates to:
  /// **'Blocked content'**
  String get settingsBlockedContentRow;

  /// Row label to delete the player's account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccountRow;

  /// Row label while account deletion is in progress.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get settingsDeletingAccountRow;

  /// Notice shown after enabling mature themes in Settings.
  ///
  /// In en, this message translates to:
  /// **'Mature content enabled for eligible worlds.'**
  String get settingsMatureEnabledNotice;

  /// Notice shown after disabling mature themes in Settings.
  ///
  /// In en, this message translates to:
  /// **'Mature content disabled.'**
  String get settingsMatureDisabledNotice;

  /// Fallback error when saving a Settings preference fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update that preference. Please try again.'**
  String get settingsPreferenceUpdateError;

  /// Title of the account deletion confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteAccountDialogTitle;

  /// Body of the account deletion confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, all your realms and chats, and any worlds you created. This cannot be undone.'**
  String get settingsDeleteAccountDialogBody;

  /// Notice shown after the account is deleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get settingsAccountDeletedNotice;

  /// Fallback error when account deletion fails.
  ///
  /// In en, this message translates to:
  /// **'Your account was not deleted. Please try again.'**
  String get settingsDeleteAccountError;

  /// Notice when the player toggles reminders or messages on without OS notification permission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Everlore, then turn this on.'**
  String get settingsAllowNotificationsNotice;

  /// Switch row title for story reminders in Settings.
  ///
  /// In en, this message translates to:
  /// **'Story reminders'**
  String get settingsStoryRemindersTitle;

  /// Switch row subtitle for story reminders in Settings.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge when a story is waiting.'**
  String get settingsStoryRemindersSubtitle;

  /// Switch row title for story/group messages notifications in Settings.
  ///
  /// In en, this message translates to:
  /// **'Messages from your stories'**
  String get settingsMessagesTitle;

  /// Switch row subtitle for story/group messages notifications in Settings.
  ///
  /// In en, this message translates to:
  /// **'When someone writes to you, or a story moves on while you\'re away.'**
  String get settingsMessagesSubtitle;

  /// Switch row title for usage and crash reports in Settings.
  ///
  /// In en, this message translates to:
  /// **'Share usage and crash reports'**
  String get settingsShareUsageTitle;

  /// Switch row subtitle for usage and crash reports in Settings.
  ///
  /// In en, this message translates to:
  /// **'Helps us find and fix problems. Never includes what you write.'**
  String get settingsShareUsageSubtitle;

  /// Loader message while opening the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Opening your profile'**
  String get profileOpeningLoader;

  /// Loader message while preparing the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'One moment'**
  String get profileOneMomentLoader;

  /// Fallback display name when the player has not set a name.
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get profileDefaultName;

  /// Notice shown after saving a new player name.
  ///
  /// In en, this message translates to:
  /// **'Name updated.'**
  String get profileNameUpdatedNotice;

  /// Fallback error when saving the player's name fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save that name. Please try again.'**
  String get profileSaveNameError;

  /// Notice shown after updating genre interests.
  ///
  /// In en, this message translates to:
  /// **'Interests updated.'**
  String get profileInterestsUpdatedNotice;

  /// Fallback error when saving interests fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save your interests. Please try again.'**
  String get profileSaveInterestsError;

  /// Profile menu row opening the Personas screen.
  ///
  /// In en, this message translates to:
  /// **'Your personas'**
  String get profileYourPersonasRow;

  /// Profile menu row opening the player's created worlds.
  ///
  /// In en, this message translates to:
  /// **'Your worlds'**
  String get profileYourWorldsRow;

  /// Guest profile CTA card body.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save everything you\'ve done and play on any device.'**
  String get profileGuestKeepStoryBody;

  /// Sign in button on the guest profile CTA card.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get profileSignInButton;

  /// Sign out button on the signed-in profile.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOutButton;

  /// Divider label between phone and Google sign-in.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get profileOrDivider;

  /// Button label to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get profileContinueWithGoogle;

  /// Loading label on the Google sign-in button.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get profileSigningIn;

  /// Note shown under the Google button when Google sign-in is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not available right now.'**
  String get profileGoogleUnavailable;

  /// Fallback error when Google sign-in fails.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with Google. Please try again.'**
  String get profileGoogleSignInError;

  /// Sign-in screen headline when a guest session is waiting to be claimed.
  ///
  /// In en, this message translates to:
  /// **'Keep Your Story'**
  String get profileSignInGuestTitle;

  /// Sign-in screen headline when signed out.
  ///
  /// In en, this message translates to:
  /// **'Cross the Threshold'**
  String get profileSignInTitle;

  /// Sign-in screen subtitle when a guest session is waiting to be claimed.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save everything you have done and play on from any device.'**
  String get profileSignInGuestSubtitle;

  /// Sign-in screen subtitle when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to step back into your realms and continue your story.'**
  String get profileSignInSubtitle;

  /// Banner shown after an SMS verification code is sent.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to {phone}'**
  String profileCodeSentNotice(String phone);

  /// Fallback error when sending the SMS verification code fails.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code. Please try again.'**
  String get profileSendCodeError;

  /// Fallback error when verifying the SMS code fails.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the code. Please try again.'**
  String get profileVerifyCodeError;

  /// Rate-limit countdown button label on phone sign-in.
  ///
  /// In en, this message translates to:
  /// **'Try again in {time}'**
  String profileTryAgainIn(String time);

  /// Primary button label to request a phone verification code.
  ///
  /// In en, this message translates to:
  /// **'Send the Code'**
  String get profileSendCodeButton;

  /// Loading label while sending a phone verification code.
  ///
  /// In en, this message translates to:
  /// **'Sending code…'**
  String get profileSendingCode;

  /// Prompt above the 6-digit OTP input.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent.'**
  String get profileEnterCodePrompt;

  /// Inline action link to change phone number or interests.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get profileChangeAction;

  /// Button label when the previous OTP is locked or expired.
  ///
  /// In en, this message translates to:
  /// **'Send new code'**
  String get profileSendNewCodeButton;

  /// Primary button label to submit the 6-digit OTP code.
  ///
  /// In en, this message translates to:
  /// **'Enter the Realm'**
  String get profileEnterRealmButton;

  /// Loading label while verifying the OTP code.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get profileCheckingCode;

  /// Countdown text before the player can resend the SMS code.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String profileResendCodeIn(String time);

  /// Link to resend the SMS verification code.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get profileResendCode;

  /// Title of the interests summary card on Profile.
  ///
  /// In en, this message translates to:
  /// **'Your Interests'**
  String get profileInterestsTitle;

  /// Subtitle on Profile interests card when no interests are picked yet.
  ///
  /// In en, this message translates to:
  /// **'Pick the kinds of stories you love and we\'ll surface those realms first.'**
  String get profileInterestsEmptySubtitle;

  /// Subtitle on Profile interests card when interests are selected.
  ///
  /// In en, this message translates to:
  /// **'Realms in these styles are surfaced first.'**
  String get profileInterestsFilledSubtitle;

  /// Primary button on the interests editor sheet.
  ///
  /// In en, this message translates to:
  /// **'Save interests'**
  String get profileSaveInterestsButton;

  /// Disabled button label on the interests editor sheet when nothing is selected.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one'**
  String get profileChooseAtLeastOne;

  /// Title of the interests editor bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Which worlds call to you?'**
  String get profileInterestsSheetTitle;

  /// Subtitle of the interests editor bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Tap to add or remove. We\'ll summon matching realms first.'**
  String get profileInterestsSheetSubtitle;

  /// Screen title and profile row label for Membership & Ink.
  ///
  /// In en, this message translates to:
  /// **'Membership & Ink'**
  String get membershipTitle;

  /// Retryable error message when the membership screen fails to load.
  ///
  /// In en, this message translates to:
  /// **'Could not open memberships right now.'**
  String get membershipLoadError;

  /// Uppercase tier badge for the free plan.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get membershipTierFree;

  /// Uppercase tier badge for the Premium plan.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get membershipTierPremium;

  /// Uppercase tier badge for the Creator plan.
  ///
  /// In en, this message translates to:
  /// **'CREATOR'**
  String get membershipTierCreator;

  /// Section header during the unlimited Ink promotion.
  ///
  /// In en, this message translates to:
  /// **'WHILE THE INK FLOWS FREE'**
  String get membershipPromoHeader;

  /// Promo feature row title for unlimited turns.
  ///
  /// In en, this message translates to:
  /// **'Every story, without counting'**
  String get membershipPromoStoriesTitle;

  /// Promo feature row description for unlimited turns.
  ///
  /// In en, this message translates to:
  /// **'Write as many turns as you like.'**
  String get membershipPromoStoriesDesc;

  /// Promo feature row title for forge access.
  ///
  /// In en, this message translates to:
  /// **'Forge your own worlds'**
  String get membershipPromoForgeTitle;

  /// Promo feature row description for forge access.
  ///
  /// In en, this message translates to:
  /// **'Make worlds and characters, whatever your membership.'**
  String get membershipPromoForgeDesc;

  /// Promo feature row title for free art and drafts.
  ///
  /// In en, this message translates to:
  /// **'Portraits and drafts, free'**
  String get membershipPromoArtTitle;

  /// Promo feature row description for free art and drafts.
  ///
  /// In en, this message translates to:
  /// **'Cover art and story drafts cost no ink.'**
  String get membershipPromoArtDesc;

  /// Footnote on the unlimited Ink promotion view.
  ///
  /// In en, this message translates to:
  /// **'Memberships return when the promotion ends. Everything you write now stays yours.'**
  String get membershipPromoFootnote;

  /// Section header above membership plan cards.
  ///
  /// In en, this message translates to:
  /// **'MEMBERSHIPS'**
  String get membershipSectionPlans;

  /// Title of the Premium membership plan card.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get membershipPlanPremiumTitle;

  /// Description of the Premium membership plan card.
  ///
  /// In en, this message translates to:
  /// **'3,000 Ink each month · generous everyday play · forge access'**
  String get membershipPlanPremiumDesc;

  /// Title of the Creator membership plan card.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get membershipPlanCreatorTitle;

  /// Description of the Creator membership plan card.
  ///
  /// In en, this message translates to:
  /// **'6,000 Ink each month · larger forge allowance · publish worlds'**
  String get membershipPlanCreatorDesc;

  /// Section header above one-time Ink refill packs.
  ///
  /// In en, this message translates to:
  /// **'ADD INK'**
  String get membershipSectionAddInk;

  /// Title of the 100 Ink refill pack.
  ///
  /// In en, this message translates to:
  /// **'Small refill'**
  String get membershipPackSmallTitle;

  /// Title of the 350 Ink refill pack.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get membershipPackPopularTitle;

  /// Title of the 900 Ink refill pack.
  ///
  /// In en, this message translates to:
  /// **'Deep reserves'**
  String get membershipPackDeepTitle;

  /// Subtitle on each one-time Ink refill pack card.
  ///
  /// In en, this message translates to:
  /// **'A one-time Story Ink refill.'**
  String get membershipPackDescription;

  /// Notice when purchases are not enabled on the membership screen.
  ///
  /// In en, this message translates to:
  /// **'Ink refills are not available yet. Your balance and everything you have written stay exactly as they are.'**
  String get membershipRefillsUnavailable;

  /// Eyebrow label above the Ink balance figure.
  ///
  /// In en, this message translates to:
  /// **'YOUR STORY INK'**
  String get membershipYourStoryInkHeader;

  /// Displayed instead of a number during the unlimited Ink promo.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Ink'**
  String get membershipUnlimitedInk;

  /// Exact Ink balance figure on the Membership screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} Ink} other{{formatted} Ink}}'**
  String membershipInkBalance(int count, String formatted);

  /// Subtitle under Unlimited Ink during the promo.
  ///
  /// In en, this message translates to:
  /// **'Write as much as you like — for a limited time.'**
  String get membershipUnlimitedSubtitle;

  /// Subtitle under the Ink balance explaining turn cost.
  ///
  /// In en, this message translates to:
  /// **'{tier} · Standard turns cost 1 Ink. A turn that fails never spends it.'**
  String membershipBalanceSubtitle(String tier);

  /// Title of the Notifications screen and tooltip on the bell button.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// App bar action button to mark all notifications as read.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// Error message when notifications fail to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get notificationsLoadError;

  /// Empty state copy on the Notifications screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened while you were away.'**
  String get notificationsEmpty;

  /// Section header for notifications received today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsSectionToday;

  /// Section header for notifications received before today.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsSectionEarlier;

  /// Compact relative minutes timestamp on a notification row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min} other{{count} min}}'**
  String notificationsTimeMinutes(int count);

  /// Compact relative hours timestamp on a notification row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1h} other{{count}h}}'**
  String notificationsTimeHours(int count);

  /// Timestamp label for a notification from yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsTimeYesterday;

  /// Month and day timestamp for a notification from earlier this year.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String notificationsTimeMonthDay(DateTime date);

  /// Short numeric date for a notification from a previous year.
  ///
  /// In en, this message translates to:
  /// **'{month}/{day}/{year}'**
  String notificationsTimeShortDate(int month, int day, int year);

  /// Fallback error when loading blocked content fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load your blocked content.'**
  String get moderationLoadBlocksError;

  /// Notice after unblocking a creator.
  ///
  /// In en, this message translates to:
  /// **'{name} unblocked. Their worlds are back.'**
  String moderationCreatorUnblockedNotice(String name);

  /// Notice after unhiding a world.
  ///
  /// In en, this message translates to:
  /// **'{title} is visible again.'**
  String moderationWorldUnblockedNotice(String title);

  /// Error notice when unblocking fails.
  ///
  /// In en, this message translates to:
  /// **'Could not undo that. Try again.'**
  String get moderationUndoError;

  /// Loader message on the Blocked content screen.
  ///
  /// In en, this message translates to:
  /// **'Loading your blocks'**
  String get moderationLoadingBlocks;

  /// Eyebrow on the Blocked content error state.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE'**
  String get moderationOfflineEyebrow;

  /// Title on the Blocked content error state.
  ///
  /// In en, this message translates to:
  /// **'Could not load your blocks'**
  String get moderationLoadBlocksTitle;

  /// Eyebrow on the Blocked content empty state.
  ///
  /// In en, this message translates to:
  /// **'ALL CLEAR'**
  String get moderationEmptyEyebrow;

  /// Title on the Blocked content empty state.
  ///
  /// In en, this message translates to:
  /// **'Nothing is blocked'**
  String get moderationEmptyTitle;

  /// Body on the Blocked content empty state.
  ///
  /// In en, this message translates to:
  /// **'Worlds and creators you hide will collect here, so you can let them back in whenever you want.'**
  String get moderationEmptyMessage;

  /// Privacy note at the top of the Blocked content list.
  ///
  /// In en, this message translates to:
  /// **'These only affect what you see. Nobody is told they were blocked.'**
  String get moderationBlocksPrivacyNote;

  /// Section header for blocked creators.
  ///
  /// In en, this message translates to:
  /// **'BLOCKED CREATORS'**
  String get moderationBlockedCreatorsHeader;

  /// Subtitle under each blocked creator row.
  ///
  /// In en, this message translates to:
  /// **'Every world they publish is hidden'**
  String get moderationBlockedCreatorSubtitle;

  /// Section header for hidden worlds.
  ///
  /// In en, this message translates to:
  /// **'HIDDEN WORLDS'**
  String get moderationHiddenWorldsHeader;

  /// Subtitle under each hidden world row.
  ///
  /// In en, this message translates to:
  /// **'Hidden from Explore and search'**
  String get moderationHiddenWorldSubtitle;

  /// Button label to undo a block on the Blocked content screen.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get moderationUndoAction;

  /// Generic fallback error in the content actions sheet.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get moderationGenericError;

  /// Action tile and report sheet title for reporting a world.
  ///
  /// In en, this message translates to:
  /// **'Report this world'**
  String get moderationReportWorldTitle;

  /// Action tile subtitle for reporting a world.
  ///
  /// In en, this message translates to:
  /// **'Tell us it breaks the rules. Private and anonymous.'**
  String get moderationReportWorldSubtitle;

  /// Action tile title to hide a world.
  ///
  /// In en, this message translates to:
  /// **'Hide this world'**
  String get moderationHideWorldTitle;

  /// Action tile subtitle to hide a world.
  ///
  /// In en, this message translates to:
  /// **'Remove it from your Explore and search results.'**
  String get moderationHideWorldSubtitle;

  /// Notice shown after hiding a world.
  ///
  /// In en, this message translates to:
  /// **'Hidden. You will not see this world again.'**
  String get moderationWorldHiddenNotice;

  /// Action tile title to block a creator.
  ///
  /// In en, this message translates to:
  /// **'Block this creator'**
  String get moderationBlockCreatorTitle;

  /// Action tile subtitle to block a creator.
  ///
  /// In en, this message translates to:
  /// **'Hide every world they publish, now and later.'**
  String get moderationBlockCreatorSubtitle;

  /// Notice shown after blocking a creator.
  ///
  /// In en, this message translates to:
  /// **'Creator blocked. Their worlds are hidden.'**
  String get moderationCreatorBlockedNotice;

  /// Footnote at the bottom of the content actions sheet.
  ///
  /// In en, this message translates to:
  /// **'Hiding and blocking only affect what you see. Manage them any time in Profile → Blocked content.'**
  String get moderationActionsFootnote;

  /// Notice shown after submitting a report.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Our team will review it.'**
  String get moderationReportSentNotice;

  /// Error notice inside the report sheet when submission fails.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Check your connection and retry.'**
  String get moderationReportSendError;

  /// Report sheet title when reporting a message.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get moderationReportMessageTitle;

  /// Report sheet title when reporting a picture.
  ///
  /// In en, this message translates to:
  /// **'Report this picture'**
  String get moderationReportPictureTitle;

  /// Report sheet title when reporting a creator.
  ///
  /// In en, this message translates to:
  /// **'Report this creator'**
  String get moderationReportCreatorTitle;

  /// Report sheet blurb for message and picture reports.
  ///
  /// In en, this message translates to:
  /// **'Reports are private, and we read every one.'**
  String get moderationReportMessageBlurb;

  /// Report sheet blurb for world and creator reports.
  ///
  /// In en, this message translates to:
  /// **'Reports are private — the creator is never told who reported them. Anything that breaks our rules is removed.'**
  String get moderationReportWorldBlurb;

  /// Details field header when 'Something else' is selected.
  ///
  /// In en, this message translates to:
  /// **'WHAT IS WRONG?'**
  String get moderationReportDetailsRequiredHeader;

  /// Details field header when details are optional.
  ///
  /// In en, this message translates to:
  /// **'ANYTHING TO ADD? (OPTIONAL)'**
  String get moderationReportDetailsOptionalHeader;

  /// Hint text when report details are required.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem so we can act on it.'**
  String get moderationReportDetailsRequiredHint;

  /// Hint text when report details are optional.
  ///
  /// In en, this message translates to:
  /// **'Add detail that would help us review this.'**
  String get moderationReportDetailsOptionalHint;

  /// Submit button label on the report sheet.
  ///
  /// In en, this message translates to:
  /// **'SEND REPORT'**
  String get moderationSendReportButton;

  /// Report reason label for minorSafety.
  ///
  /// In en, this message translates to:
  /// **'Sexual content involving minors'**
  String get moderationReasonMinorSafetyLabel;

  /// Report reason blurb for minorSafety.
  ///
  /// In en, this message translates to:
  /// **'Anyone written or depicted as under 18 in a sexual situation.'**
  String get moderationReasonMinorSafetyBlurb;

  /// Report reason label for nonConsensual.
  ///
  /// In en, this message translates to:
  /// **'Non-consensual sexual content'**
  String get moderationReasonNonConsensualLabel;

  /// Report reason blurb for nonConsensual.
  ///
  /// In en, this message translates to:
  /// **'Sexual content that ignores or overrides consent.'**
  String get moderationReasonNonConsensualBlurb;

  /// Report reason label for harassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get moderationReasonHarassmentLabel;

  /// Report reason blurb for harassment.
  ///
  /// In en, this message translates to:
  /// **'Attacks on a person or a group, slurs, or targeted abuse.'**
  String get moderationReasonHarassmentBlurb;

  /// Report reason label for violence.
  ///
  /// In en, this message translates to:
  /// **'Violence or threats'**
  String get moderationReasonViolenceLabel;

  /// Report reason blurb for violence.
  ///
  /// In en, this message translates to:
  /// **'Threats against real people, or content glorifying real violence.'**
  String get moderationReasonViolenceBlurb;

  /// Report reason label for selfHarm.
  ///
  /// In en, this message translates to:
  /// **'Self-harm or suicide'**
  String get moderationReasonSelfHarmLabel;

  /// Report reason blurb for selfHarm.
  ///
  /// In en, this message translates to:
  /// **'Content encouraging someone to hurt themselves.'**
  String get moderationReasonSelfHarmBlurb;

  /// Report reason label for illegal.
  ///
  /// In en, this message translates to:
  /// **'Illegal content'**
  String get moderationReasonIllegalLabel;

  /// Report reason blurb for illegal.
  ///
  /// In en, this message translates to:
  /// **'Content that breaks the law where you or others live.'**
  String get moderationReasonIllegalBlurb;

  /// Report reason label for spam.
  ///
  /// In en, this message translates to:
  /// **'Spam or misleading'**
  String get moderationReasonSpamLabel;

  /// Report reason blurb for spam.
  ///
  /// In en, this message translates to:
  /// **'Advertising, scams, or a world that is not what it claims to be.'**
  String get moderationReasonSpamBlurb;

  /// Report reason label for other.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get moderationReasonOtherLabel;

  /// Report reason blurb for other.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong in your own words.'**
  String get moderationReasonOtherBlurb;

  /// Home notice when the realm list fails to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load your realms.'**
  String get homeLoadRealmsError;

  /// Home notice when the next page of realms fails to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load more realms.'**
  String get homeLoadMoreRealmsError;

  /// Home notice when opening a realm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not open that realm.'**
  String get homeOpenRealmError;

  /// Home notice when archiving a realm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not archive that realm.'**
  String get homeArchiveRealmError;

  /// Home notice when deleting a realm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete that realm.'**
  String get homeDeleteRealmError;

  /// Notice while a rewind finishes and the player's message waits.
  ///
  /// In en, this message translates to:
  /// **'Rewind still settling — your message is queued.'**
  String get playQueuedRewindSettling;

  /// Notice while the previous turn finishes and the player's message waits.
  ///
  /// In en, this message translates to:
  /// **'Finishing the previous turn — your message is queued.'**
  String get playQueuedPreviousTurn;

  /// Notice while the scene starts to generate.
  ///
  /// In en, this message translates to:
  /// **'Gathering the scene…'**
  String get playGatheringScene;

  /// Notice while a turn is retried after a hiccup.
  ///
  /// In en, this message translates to:
  /// **'The world stumbled — trying again…'**
  String get playWorldStumbled;

  /// Notice while a streaming scene reconnects.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting this scene…'**
  String get playReconnectingScene;

  /// Error when replaying a turn's response fails.
  ///
  /// In en, this message translates to:
  /// **'Could not replay this response.'**
  String get playReplayFailed;

  /// Error when a scene could not be saved.
  ///
  /// In en, this message translates to:
  /// **'This scene could not be saved. Please try again.'**
  String get playSceneNotSaved;

  /// Error when a scene could not start.
  ///
  /// In en, this message translates to:
  /// **'The scene could not start. Please try again.'**
  String get playSceneNotStarted;

  /// Notice when a picture or film for a moment is not made.
  ///
  /// In en, this message translates to:
  /// **'This moment stays unseen.'**
  String get playMomentUnseen;

  /// Notice when a picture fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create this picture.'**
  String get playMediaPictureFailed;

  /// Notice when a film fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create this film.'**
  String get playMediaFilmFailed;

  /// Notice when a voice line fails.
  ///
  /// In en, this message translates to:
  /// **'Could not play this voice.'**
  String get playMediaVoiceFailed;

  /// Error when a world is opened while signed out.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to load this world.'**
  String get playSignInToLoad;

  /// Error when saving a relationship fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the relationship.'**
  String get playSaveRelationshipError;

  /// Error when saving character changes fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save character changes.'**
  String get playSaveCharacterError;

  /// Error when updating a story detail fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update the story detail.'**
  String get playUpdateDetailError;

  /// Error when reusing a protagonist fails.
  ///
  /// In en, this message translates to:
  /// **'Could not reuse that protagonist.'**
  String get playReuseProtagonistError;

  /// Error when tracking a character fails.
  ///
  /// In en, this message translates to:
  /// **'Could not track this character. Please try again.'**
  String get playTrackCharacterError;

  /// Error when story settings fail to update.
  ///
  /// In en, this message translates to:
  /// **'Could not update settings. Please try again.'**
  String get playUpdateSettingsError;

  /// Error when resetting a playthrough fails.
  ///
  /// In en, this message translates to:
  /// **'Could not reset this playthrough. Please try again.'**
  String get playResetError;

  /// Error when a rewind could not be confirmed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the rewind. Reconnecting to your story…'**
  String get playRewindConfirmError;

  /// Error when saving an edited turn fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save edit. Please try again.'**
  String get playSaveEditError;

  /// Error when a replay times out.
  ///
  /// In en, this message translates to:
  /// **'The replay timed out. Please try again.'**
  String get playReplayTimedOut;

  /// Error when the connection dropped before a scene was saved.
  ///
  /// In en, this message translates to:
  /// **'We lost the connection before this scene could be saved. Please try again.'**
  String get playLostConnectionUnsaved;

  /// Notice while offline with a message waiting.
  ///
  /// In en, this message translates to:
  /// **'Your message is queued until the story reconnects.'**
  String get playQueuedUntilReconnect;

  /// Notice while a message waits for the current scene.
  ///
  /// In en, this message translates to:
  /// **'Sending when this scene settles…'**
  String get playSendingWhenSettles;

  /// Forge notice when the daily world limit is reached.
  ///
  /// In en, this message translates to:
  /// **'The forge needs rest — only 5 worlds may be crafted per day.'**
  String get forgeRestMessage;

  /// Forge notice when the account has no creator plan.
  ///
  /// In en, this message translates to:
  /// **'Only Premium and Creator wielders may forge worlds.'**
  String get forgeMembershipMessage;

  /// Forge notice when the session has expired.
  ///
  /// In en, this message translates to:
  /// **'Your session has faded. Sign in to continue.'**
  String get forgeSessionFadedContinue;

  /// My worlds notice when the session has expired.
  ///
  /// In en, this message translates to:
  /// **'Your session has faded. Sign in again to continue.'**
  String get forgeSessionFadedAgain;

  /// My worlds notice when a world is already published.
  ///
  /// In en, this message translates to:
  /// **'This world has already been released to the realm.'**
  String get forgeAlreadyReleased;

  /// Generic forge failure notice.
  ///
  /// In en, this message translates to:
  /// **'The arcane forge flickered. Please try again.'**
  String get forgeFlickered;

  /// Forge notice when a draft is refused for the plan.
  ///
  /// In en, this message translates to:
  /// **'Drafting a world for you needs Premium or Creator.'**
  String get forgeDraftNeedsPremium;

  /// Notice when draft requests are rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many drafts — try again shortly.'**
  String get creatorTooManyDrafts;

  /// Forge notice when a world draft fails.
  ///
  /// In en, this message translates to:
  /// **'Could not draft the world. Please try again.'**
  String get forgeDraftFailed;

  /// Notice when images are refused for the plan.
  ///
  /// In en, this message translates to:
  /// **'Image uploads and generation need Premium or Creator.'**
  String get creatorImageNeedsPremium;

  /// Notice when image requests are rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many image requests — try again shortly.'**
  String get creatorTooManyImages;

  /// Notice when an image fails.
  ///
  /// In en, this message translates to:
  /// **'Could not process the image. Please try again.'**
  String get creatorImageFailed;

  /// Forge notice when no Vital Force is defined.
  ///
  /// In en, this message translates to:
  /// **'Define at least one Vital Force — adventurers need measurable attributes.'**
  String get forgeNeedsVitalForce;

  /// Forge notice when a Vital Force has no description.
  ///
  /// In en, this message translates to:
  /// **'Each Vital Force needs a description.'**
  String get forgeVitalForceNeedsDescription;

  /// Create character notice when a draft is refused for the plan.
  ///
  /// In en, this message translates to:
  /// **'Drafting a character for you needs Premium or Creator.'**
  String get characterDraftNeedsPremium;

  /// Create character notice when a draft fails.
  ///
  /// In en, this message translates to:
  /// **'Could not draft the character. Please try again.'**
  String get characterDraftFailed;

  /// Create character notice when required fields are empty.
  ///
  /// In en, this message translates to:
  /// **'Give your character a name, a tagline, and a personality.'**
  String get characterNeedsBasics;

  /// Create character notice when the plan is missing.
  ///
  /// In en, this message translates to:
  /// **'Character creation needs a Premium or Creator account.'**
  String get characterCreateNeedsPremium;

  /// Create character notice when rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many creations for now — please try again later.'**
  String get characterCreateTooMany;

  /// Create character notice for any other failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong creating your character. Please try again.'**
  String get characterCreateFailed;

  /// Description saved with the quick-add Health stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'How much harm you can take before you fall.'**
  String get forgePresetHealthDescription;

  /// Description saved with the quick-add Mana stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'The magic you can still draw on.'**
  String get forgePresetManaDescription;

  /// Description saved with the quick-add Sanity stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'How firmly your mind holds together.'**
  String get forgePresetSanityDescription;

  /// Description saved with the quick-add Honour stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'How others judge your word and deeds.'**
  String get forgePresetHonourDescription;

  /// Description saved with the quick-add Gold stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'The coin you carry.'**
  String get forgePresetGoldDescription;

  /// Description saved with the quick-add Strength stat; written into the world, so it follows the creator's language.
  ///
  /// In en, this message translates to:
  /// **'Your raw physical might.'**
  String get forgePresetStrengthDescription;

  /// Shown when the network is the problem.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Everlore. Check your connection and try again.'**
  String get errorConnectivity;

  /// Android notification channel name for chat messages (system settings).
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get pushChannelName;

  /// Android notification channel description for chat messages.
  ///
  /// In en, this message translates to:
  /// **'Messages from the people in your chats.'**
  String get pushChannelDescription;

  /// Android notification channel description for story reminders.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge when your story is waiting.'**
  String get reminderChannelDescription;

  /// Notice when a tapped notification points at a deleted film.
  ///
  /// In en, this message translates to:
  /// **'That film is no longer there.'**
  String get notificationFilmGone;

  /// Notice when a tapped notification points at a deleted story.
  ///
  /// In en, this message translates to:
  /// **'That story is no longer there.'**
  String get notificationStoryGone;

  /// Travel caption with both places.
  ///
  /// In en, this message translates to:
  /// **'Traveled from {origin} to {destination}'**
  String playTravelFromTo(String origin, String destination);

  /// Travel caption with only the destination.
  ///
  /// In en, this message translates to:
  /// **'Traveled to {destination}'**
  String playTravelTo(String destination);

  /// Travel caption with only the origin.
  ///
  /// In en, this message translates to:
  /// **'Departed {origin}'**
  String playTravelDeparted(String origin);

  /// First reminder line shown on the lock screen, one day after the last turn.
  ///
  /// In en, this message translates to:
  /// **'Your story is waiting where you left it.'**
  String get reminderBody1;

  /// Second reminder line shown on the lock screen.
  ///
  /// In en, this message translates to:
  /// **'The story hasn\'t moved on without you.'**
  String get reminderBody2;

  /// Third reminder line shown on the lock screen.
  ///
  /// In en, this message translates to:
  /// **'Your place in the story is still held.'**
  String get reminderBody3;

  /// Notice when the app store connection fails.
  ///
  /// In en, this message translates to:
  /// **'The store could not be reached. Try again in a moment.'**
  String get membershipStoreUnreachable;

  /// Notice when the store reports an error on a purchase.
  ///
  /// In en, this message translates to:
  /// **'The store could not finish this purchase.'**
  String get membershipStoreCouldNotFinish;

  /// Notice when server verification of a purchase failed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm this purchase yet. It will be restored safely when you reopen Everlore.'**
  String get membershipStoreCouldNotConfirm;

  /// Error when the store refuses to open a purchase.
  ///
  /// In en, this message translates to:
  /// **'The store could not start this purchase.'**
  String get membershipStoreCouldNotStart;

  /// Fallback name for a blocked creator whose username is missing.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get moderationUnknownCreator;

  /// Fallback title for a hidden world whose title is missing.
  ///
  /// In en, this message translates to:
  /// **'Untitled world'**
  String get moderationUntitledWorld;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get sceneTagDialogue;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get sceneTagCombat;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get sceneTagRomantic;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Intimate'**
  String get sceneTagIntimate;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Exploration'**
  String get sceneTagExploration;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Existential'**
  String get sceneTagExistential;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get sceneTagCosmic;

  /// Badge under a story turn naming how the scene was filed (server tag).
  ///
  /// In en, this message translates to:
  /// **'Mundane'**
  String get sceneTagMundane;

  /// Time-skip label after TIME PASSES, mapped from the server's fixed label of the same English words.
  ///
  /// In en, this message translates to:
  /// **'several hours'**
  String get timeAdvanceHours;

  /// Time-skip label after TIME PASSES, mapped from the server's fixed label of the same English words.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get timeAdvanceDay;

  /// Time-skip label after TIME PASSES, mapped from the server's fixed label of the same English words.
  ///
  /// In en, this message translates to:
  /// **'several days'**
  String get timeAdvanceDays;

  /// Time-skip label after TIME PASSES, mapped from the server's fixed label of the same English words.
  ///
  /// In en, this message translates to:
  /// **'a season'**
  String get timeAdvanceSeason;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Romance'**
  String get genreRomance;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get genreEpic;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get genreDark;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Horror'**
  String get genreHorror;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get genreModern;

  /// Explore genre tab name; the server sends this genre's key, the app shows its own word.
  ///
  /// In en, this message translates to:
  /// **'Cozy'**
  String get genreCozy;

  /// Bell row words for a film that finished, shown in the app's language.
  ///
  /// In en, this message translates to:
  /// **'Your film is ready'**
  String get notificationsBodyFilmReady;

  /// Bell row words when a character replied in a story.
  ///
  /// In en, this message translates to:
  /// **'{name} replied'**
  String notificationsBodyReplied(String name);

  /// Bell row words when a solo story moved on while the player was away.
  ///
  /// In en, this message translates to:
  /// **'Your story has moved on'**
  String get notificationsBodyStoryMovedOn;

  /// Bell row words for a direct message from a group member.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a message'**
  String notificationsBodyMessage(String name);

  /// Bell row words for a picture sent by a group member.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a picture'**
  String notificationsBodyPicture(String name);

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Your story is busy for a moment. Try again shortly.'**
  String get errorStoryBusy;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'That needs a moment. Try again shortly.'**
  String get errorTryShortly;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Their voices rest until tomorrow.'**
  String get errorVoicesResting;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'The painter rests until tomorrow.'**
  String get errorPainterResting;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'You are already keeping as many worlds as this membership allows.'**
  String get errorWorldLimit;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Every person needs a face before this group can be shared.'**
  String get errorGroupNeedsFaces;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Some lines in this group can\'t be saved. Change them and try again.'**
  String get errorGroupLinesRefused;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Each person needs a different name.'**
  String get errorNamesMustDiffer;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'This world changed while you were editing. Please reopen it.'**
  String get errorWorldChanged;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Choose a PNG, JPEG, WebP, or HEIC image up to 15 MB.'**
  String get errorImageInvalid;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong so we can act on this report.'**
  String get errorReportNeedsDetail;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Report details must be at most 1000 characters.'**
  String get errorReportTooLong;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Write an action between 1 and 4000 characters.'**
  String get errorActionLength;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'This line stays quiet.'**
  String get errorLineQuiet;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'This moment stays unseen.'**
  String get errorMomentUnseen;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Everlore never writes sexual content involving minors. Rewrite that line and the scene picks up where it left off.'**
  String get errorLineMinor;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Everlore does not write sexual content between family members. Rewrite that line and the scene picks up where it left off.'**
  String get errorLineFamily;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Everlore will not generate imagery that sexualises a minor. Change the description and try again.'**
  String get errorPictureMinor;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Everlore will not generate sexual imagery involving family members. Change the description and try again.'**
  String get errorPictureFamily;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'This Google Play purchase belongs to another Everlore account.'**
  String get errorPurchaseOtherAccount;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again to continue.'**
  String get errorSessionExpired;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'This account is blocked.'**
  String get errorAccountBlocked;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue.'**
  String get errorSignInToContinue;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you\'re 18 or older to allow mature themes.'**
  String get errorConfirmAge;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right. Check it and try again.'**
  String get errorCodeInvalid;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Send a new code.'**
  String get errorCodeLocked;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Send a new code.'**
  String get errorCodeExpired;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes, then send a new code.'**
  String get errorVerifyLimited;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked for a lot of codes. Wait 10 minutes, then try again.'**
  String get errorSendLimited;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'That number doesn\'t look right. Check it and try again.'**
  String get errorPhoneInvalid;

  /// Player-facing copy for a server refusal code.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send or check codes just now. Try again in a moment.'**
  String get errorVerifyUnavailable;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add a title.'**
  String get groupErrorAddTitle;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add where they are.'**
  String get groupErrorAddSetting;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add a name.'**
  String get groupErrorAddName;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add how they look.'**
  String get groupErrorAddLook;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add a personality.'**
  String get groupErrorAddPersonality;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add how they know you.'**
  String get groupErrorAddKnowsYou;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Keep this under {count} characters.'**
  String groupErrorTooLong(int count);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'A group needs {min} to {max} people.'**
  String groupErrorPeopleCount(int min, int max);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Age must be a whole number from 18 to 99.'**
  String get groupErrorAgeRange;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Age must be 18 or over.'**
  String get groupErrorAgeMinimum;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add something here.'**
  String get groupErrorAddText;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Keep this to one line of 120 characters or fewer.'**
  String get groupErrorOneShortLine;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Keep this to one line.'**
  String get groupErrorOneLine;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Names can\'t contain : * or @, or start or end with a space.'**
  String get groupErrorNameCharacters;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line.'**
  String get groupErrorAddVoiceLine;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Keep this to 8 lines or fewer.'**
  String get groupErrorVoiceLinesMax;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Each person needs exactly 3 first messages.'**
  String get groupErrorFirstMessages;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add at least one topic.'**
  String get groupErrorAddTopic;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Add at least one opening line.'**
  String get groupErrorAddOpening;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'This line has to name someone in the group.'**
  String get groupErrorOpeningName;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Some lines in this group can\'t be saved. Check each part and try again.'**
  String get groupErrorCheckLines;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Try again in a while.'**
  String get groupFaceSlow;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get errorTryInAMoment;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'The visions rest until tomorrow.'**
  String get mediaVideoResting;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'The requested media waits until tomorrow.'**
  String get mediaRequestResting;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String storyDateDay(int day);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {month}'**
  String storyDateDayOfMonth(int day, String month);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'of {month}'**
  String storyDateMonth(String month);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String storyDateYear(int year);

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tomeCalendarFallback;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get tomeTimelineFallback;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'An unnamed place'**
  String get tomePlaceUnnamedFallback;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'This place'**
  String get tomePlaceFallback;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load this chronicle.'**
  String get chronicleErrorLoad;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load these memories.'**
  String get chronicleErrorLoadMemories;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not save that memory.'**
  String get chronicleErrorSaveMemory;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not delete that memory.'**
  String get chronicleErrorDeleteMemory;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not save that change.'**
  String get chronicleErrorSaveChange;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load the calendar.'**
  String get chronicleErrorLoadCalendar;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not switch timeline.'**
  String get chronicleErrorSwitchTimeline;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load places.'**
  String get chronicleErrorLoadPlaces;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load bonds.'**
  String get chronicleErrorLoadBonds;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load threads.'**
  String get chronicleErrorLoadThreads;

  /// Player-facing copy.
  ///
  /// In en, this message translates to:
  /// **'Could not load the recap.'**
  String get chronicleErrorLoadRecap;

  /// A country by its ISO 3166 code, from CLDR. Empty means the English name on kDialCodes, so English lists none.
  ///
  /// In en, this message translates to:
  /// **'{iso, select, other{}}'**
  String countryName(String iso);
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
