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

  @override
  String bondDraftApproach(String name) {
    return '*Me aproximo de $name.* ';
  }

  @override
  String bondDraftCheckIn(String name) {
    return '*Me volto para $name.* \"Como você está se sentindo?\" ';
  }

  @override
  String bondDraftSeekOut(String name) {
    return '*Saio em busca de $name.* ';
  }

  @override
  String get relationMother => 'Mãe';

  @override
  String get relationFather => 'Pai';

  @override
  String get relationSister => 'Irmã';

  @override
  String get relationBrother => 'Irmão';

  @override
  String get relationDaughter => 'Filha';

  @override
  String get relationSon => 'Filho';

  @override
  String get relationAunt => 'Tia';

  @override
  String get relationUncle => 'Tio';

  @override
  String get relationGrandmother => 'Avó';

  @override
  String get relationGrandfather => 'Avô';

  @override
  String get relationNiece => 'Sobrinha';

  @override
  String get relationNephew => 'Sobrinho';

  @override
  String get relationCousin => 'Primo(a)';

  @override
  String get relationWife => 'Esposa';

  @override
  String get relationHusband => 'Marido';

  @override
  String get relationFiance => 'Noivo';

  @override
  String get relationFiancee => 'Noiva';

  @override
  String get relationPartner => 'Parceiro(a)';
}
