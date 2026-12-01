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
}
