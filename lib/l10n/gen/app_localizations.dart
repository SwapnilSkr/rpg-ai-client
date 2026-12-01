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
