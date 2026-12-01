// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get appLanguageLabel => 'Idioma do app';

  @override
  String get storyLanguageLabel => 'Idioma das histórias';

  @override
  String get settingsMatureTitle => 'Permitir temas adultos';

  @override
  String get settingsMatureSubtitle =>
      'Necessário para abrir um mundo com temas adultos.';
}
