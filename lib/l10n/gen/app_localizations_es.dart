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

  @override
  String onboardingHello(String name) {
    return 'Vaya. Llegaste a Everlore. Soy $name. En menos de un minuto te tengo dentro de una historia.';
  }

  @override
  String get onboardingLanguageHint =>
      'Por cierto, las historias y la app también pueden estar en español. Puedes cambiarlo en Perfil → Idioma.';

  @override
  String get onboardingName => 'Primero, ¿cómo te llamo?';

  @override
  String get onboardingInterests => '¿Qué te atrapa? Elige hasta cinco.';

  @override
  String get onboardingInterestsPicked =>
      'Buen gusto. Sigue eligiendo, o avanza.';

  @override
  String get onboardingInterestsFive => 'Cinco. Sin dudar. Me gusta.';

  @override
  String get onboardingInterestsLimit =>
      'Con cinco basta. Quita uno si quieres.';

  @override
  String get onboardingGender => '¿Y cómo debería verte la historia?';

  @override
  String get onboardingMature =>
      'Algunas historias suben… de tono. ¿Tienes más de 18?';

  @override
  String get onboardingPick => 'Elige una. Sabré si estás haciendo tiempo.';

  @override
  String get onboardingPickFinding => 'Déjame buscar historias para ti…';

  @override
  String get onboardingPickAlmost => 'Casi… estas son muy buenas.';

  @override
  String get onboardingPicked => 'Buena elección.';

  @override
  String get onboardingInterestEpic => 'Fantasía épica';

  @override
  String get onboardingInterestBattle => 'Anime y batallas';

  @override
  String get onboardingInterestRomance => 'Romance a fuego lento';

  @override
  String get onboardingInterestFlirty => 'Coqueteo y picardía';

  @override
  String get onboardingInterestDarkrom => 'Romance oscuro';

  @override
  String get onboardingInterestNoir => 'Misterio y noir';

  @override
  String get onboardingInterestCyber => 'Cyberpunk';

  @override
  String get onboardingInterestAcademia => 'Dark academia';

  @override
  String get onboardingInterestHorror => 'Terror';

  @override
  String get onboardingInterestEveryday => 'Vida cotidiana';

  @override
  String get onboardingInterestComedy => 'Comedia';

  @override
  String get onboardingInterestCozy => 'Acogedor y mágico';

  @override
  String get onboardingHelloBegin => 'Comencemos';

  @override
  String get onboardingNameLabel => 'Tu nombre';

  @override
  String get onboardingNameSaveError =>
      'No se pudo guardar tu nombre. Inténtalo de nuevo.';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingSaving => 'Guardando…';

  @override
  String get onboardingGenderPrompt => 'Eres…';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingGenderMale => 'Hombre';

  @override
  String get onboardingGenderFemale => 'Mujer';

  @override
  String get onboardingGenderNonBinary => 'No binario';

  @override
  String get onboardingInterestsHeading => 'LO QUE TE GUSTA';

  @override
  String onboardingInterestsCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String onboardingInterestsPickedSemantics(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de $max seleccionados',
      one: '$count de $max seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get onboardingInterestsSurprise => 'Sorpréndeme';

  @override
  String get onboardingMatureGentle => 'Mantenerlo suave';

  @override
  String get onboardingMatureAllow => 'Permitir temas para adultos';

  @override
  String get onboardingMatureFootnote =>
      'Puedes cambiar esto cuando quieras en tu perfil.';

  @override
  String get onboardingMatureSaveError =>
      'No se pudieron actualizar tus preferencias. Inténtalo de nuevo.';

  @override
  String get onboardingPickShowOthers => 'Mostrar otras';

  @override
  String get welcomeTagline => 'Entra en una historia que no te olvida';

  @override
  String get welcomeFeatureMemory => 'Un mundo vivo que lo recuerda todo';

  @override
  String get welcomeFeatureChoices => 'Tu historia, escrita por tus elecciones';

  @override
  String get welcomeFeatureCommunity =>
      'Mundos infinitos creados por nuestra comunidad';

  @override
  String get welcomeBegin => 'COMIENZA TU VIAJE';

  @override
  String get welcomeExistingAccount => 'Ya tengo una cuenta';
}
