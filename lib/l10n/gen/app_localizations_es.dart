// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get appLanguageLabel => 'Idioma de la app';

  @override
  String get storyLanguageLabel => 'Idioma de las historias';

  @override
  String get settingsMatureTitle => 'Permitir temas para adultos';

  @override
  String get settingsMatureSubtitle =>
      'Necesario para abrir un mundo con temas para adultos.';
}
