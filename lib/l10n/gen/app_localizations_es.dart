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

  @override
  String bondDraftApproach(String name) {
    return '*Me acerco a $name.* ';
  }

  @override
  String bondDraftCheckIn(String name) {
    return '*Me vuelvo hacia $name.* \"¿Cómo te sientes?\" ';
  }

  @override
  String bondDraftSeekOut(String name) {
    return '*Salgo a buscar a $name.* ';
  }

  @override
  String get relationMother => 'Madre';

  @override
  String get relationFather => 'Padre';

  @override
  String get relationSister => 'Hermana';

  @override
  String get relationBrother => 'Hermano';

  @override
  String get relationDaughter => 'Hija';

  @override
  String get relationSon => 'Hijo';

  @override
  String get relationAunt => 'Tía';

  @override
  String get relationUncle => 'Tío';

  @override
  String get relationGrandmother => 'Abuela';

  @override
  String get relationGrandfather => 'Abuelo';

  @override
  String get relationNiece => 'Sobrina';

  @override
  String get relationNephew => 'Sobrino';

  @override
  String get relationCousin => 'Primo/a';

  @override
  String get relationWife => 'Esposa';

  @override
  String get relationHusband => 'Esposo';

  @override
  String get relationFiance => 'Prometido';

  @override
  String get relationFiancee => 'Prometida';

  @override
  String get relationPartner => 'Pareja';
}
