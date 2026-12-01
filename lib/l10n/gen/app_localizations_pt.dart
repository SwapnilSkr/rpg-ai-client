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

  @override
  String onboardingHello(String name) {
    return 'Então. Você chegou a Everlore. Eu sou a $name. Em menos de um minuto, você já está numa história.';
  }

  @override
  String get onboardingLanguageHint =>
      'Aliás, as histórias e o app também podem ser em português. É só mudar em Perfil → Idioma.';

  @override
  String get onboardingName => 'Primeiro, como devo chamar você?';

  @override
  String get onboardingInterests => 'O que te atrai? Escolha até cinco.';

  @override
  String get onboardingInterestsPicked =>
      'Bom gosto. Escolha mais, ou siga em frente.';

  @override
  String get onboardingInterestsFive => 'Cinco. Sem rodeios. Gostei.';

  @override
  String get onboardingInterestsLimit => 'Cinco já basta. Tire um se precisar.';

  @override
  String get onboardingGender => 'E como a história deve ver você?';

  @override
  String get onboardingMature =>
      'Algumas histórias… esquentam. Você tem mais de 18?';

  @override
  String get onboardingPick => 'Escolha uma. Eu percebo se você enrolar.';

  @override
  String get onboardingPickFinding =>
      'Deixa eu achar histórias com a sua cara…';

  @override
  String get onboardingPickAlmost => 'Quase lá… essas são das boas.';

  @override
  String get onboardingPicked => 'Boa escolha.';

  @override
  String get onboardingInterestEpic => 'Fantasia épica';

  @override
  String get onboardingInterestBattle => 'Anime e batalhas';

  @override
  String get onboardingInterestRomance => 'Romance a fogo lento';

  @override
  String get onboardingInterestFlirty => 'Flerte e provocação';

  @override
  String get onboardingInterestDarkrom => 'Romance sombrio';

  @override
  String get onboardingInterestNoir => 'Mistério e noir';

  @override
  String get onboardingInterestCyber => 'Cyberpunk';

  @override
  String get onboardingInterestAcademia => 'Dark academia';

  @override
  String get onboardingInterestHorror => 'Terror';

  @override
  String get onboardingInterestEveryday => 'Cotidiano';

  @override
  String get onboardingInterestComedy => 'Comédia';

  @override
  String get onboardingInterestCozy => 'Aconchegante e mágico';

  @override
  String get onboardingHelloBegin => 'Vamos começar';

  @override
  String get onboardingNameLabel => 'Seu nome';

  @override
  String get onboardingNameSaveError =>
      'Não foi possível salvar seu nome. Tente novamente.';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingSaving => 'Salvando…';

  @override
  String get onboardingGenderPrompt => 'Você é…';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingGenderMale => 'Homem';

  @override
  String get onboardingGenderFemale => 'Mulher';

  @override
  String get onboardingGenderNonBinary => 'Não binário';

  @override
  String get onboardingInterestsHeading => 'O QUE VOCÊ CURTE';

  @override
  String onboardingInterestsCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String onboardingInterestsPickedSemantics(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de $max selecionados',
      one: '$count de $max selecionado',
    );
    return '$_temp0';
  }

  @override
  String get onboardingInterestsSurprise => 'Me surpreenda';

  @override
  String get onboardingMatureGentle => 'Manter mais leve';

  @override
  String get onboardingMatureAllow => 'Permitir temas adultos';

  @override
  String get onboardingMatureFootnote =>
      'Você pode mudar isso quando quiser no seu perfil.';

  @override
  String get onboardingMatureSaveError =>
      'Não foi possível atualizar suas preferências. Tente novamente.';

  @override
  String get onboardingPickShowOthers => 'Mostrar outras';

  @override
  String get welcomeTagline => 'Entre em uma história que se lembra de você';

  @override
  String get welcomeFeatureMemory => 'Um mundo vivo que se lembra de tudo';

  @override
  String get welcomeFeatureChoices =>
      'Sua história, escrita pelas suas escolhas';

  @override
  String get welcomeFeatureCommunity =>
      'Mundos infinitos criados pela nossa comunidade';

  @override
  String get welcomeBegin => 'COMECE SUA JORNADA';

  @override
  String get welcomeExistingAccount => 'Já tenho uma conta';
}
