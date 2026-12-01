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

  @override
  String relativeTimeWeeksAgo(int count) {
    return 'há $count sem';
  }

  @override
  String relativeTimeDaysAgo(int count) {
    return 'há $count d';
  }

  @override
  String relativeTimeHoursAgo(int count) {
    return 'há $count h';
  }

  @override
  String relativeTimeMinutesAgo(int count) {
    return 'há $count min';
  }

  @override
  String get relativeTimeJustNow => 'agora mesmo';

  @override
  String get relativeTimeNow => 'agora';

  @override
  String get homeTitle => 'Seus Reinos';

  @override
  String get homeNoMatchingRealms => 'Nenhum reino encontrado';

  @override
  String get homeNoRealmsYet => 'Nenhum reino ainda';

  @override
  String homeRealmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reinos',
      one: '$count reino',
      zero: '$count reinos',
    );
    return '$_temp0';
  }

  @override
  String get homeCloseSearchTooltip => 'Fechar busca';

  @override
  String get homeSearchRealmsTooltip => 'Buscar reinos';

  @override
  String get homeSearchHint => 'Buscar seus reinos';

  @override
  String get homeUnauthTitle => 'Seus reinos esperam por você';

  @override
  String get homeUnauthMessage =>
      'Entre para acessar suas aventuras e continuar sua história.';

  @override
  String get homeSignIn => 'Entrar';

  @override
  String get homeBrowseWorldsFirst => 'Explorar mundos primeiro';

  @override
  String get homeEmptySearchEyebrow => 'SEM RESULTADOS';

  @override
  String get homeEmptyEyebrow => 'SEUS REINOS';

  @override
  String get homeEmptySearchTitle => 'Nenhum reino encontrado';

  @override
  String get homeEmptyTitle => 'Seu primeiro reino espera por você';

  @override
  String get homeEmptySearchMessage =>
      'Tente outro título ou limpe a busca para ver todos os seus reinos.';

  @override
  String get homeEmptyMessage =>
      'Escolha um mundo, cruze seu limiar e deixe sua história ganhar vida.';

  @override
  String get homeClearSearch => 'Limpar busca';

  @override
  String get homeExploreWorlds => 'Explorar mundos';

  @override
  String get homeErrorTitle => 'Não foi possível carregar os reinos';

  @override
  String get homeTryAgain => 'Tentar novamente';

  @override
  String get homeUntitledStory => 'História sem título';

  @override
  String get homeContinueYourStory => 'Continue sua história';

  @override
  String get homeContinue => 'Continuar';

  @override
  String get homeSignUpToUseApp => 'Cadastre-se para usar o app';

  @override
  String get realmUntitled => 'Reino sem título';

  @override
  String get realmKindSentient => 'Mundo senciente';

  @override
  String get realmKindGameMaster => 'Mundo com narrador';

  @override
  String realmEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '$count evento',
      zero: '$count eventos',
    );
    return '$_temp0';
  }

  @override
  String realmEchoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ecos',
      one: '$count eco',
      zero: '$count ecos',
    );
    return '$_temp0';
  }

  @override
  String realmStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histórias',
      one: '$count história',
      zero: '$count histórias',
    );
    return '$_temp0';
  }

  @override
  String get realmContinueTheStory => 'Continuar a história';

  @override
  String get realmEventsTooltip => 'Eventos';

  @override
  String get realmEchoesTooltip => 'Ecos';

  @override
  String get realmSealOptionTitle => 'Selar reino (Arquivar)';

  @override
  String get realmSealOptionSubtitle =>
      'Guarda sua história, mas a oculta dos reinos ativos';

  @override
  String get realmDestroyOptionTitle => 'Destruir reino (Excluir)';

  @override
  String get realmDestroyOptionSubtitle =>
      'Apaga permanentemente este reino e todos os seus ecos';

  @override
  String get realmDestroyDialogTitle => 'Destruir este reino?';

  @override
  String get realmDestroyDialogBody =>
      'Isso excluirá permanentemente seu reino e toda a sua história, memórias e ecos. Essa ação não pode ser desfeita.';

  @override
  String get realmDestroyDialogKeep => 'Manter reino';

  @override
  String get realmDestroyDialogConfirm => 'Destruir para sempre';

  @override
  String get realmPlaythroughsLoadError =>
      'Não foi possível carregar estas histórias.';

  @override
  String get realmPlaythroughsDefaultTitle => 'Suas histórias';

  @override
  String get realmBeginNewStory => 'Começar uma nova história';

  @override
  String get realmPlaythroughsErrorTitle =>
      'Não foi possível acessar suas histórias';

  @override
  String get realmPlaythroughsEmptyEyebrow => 'CAPÍTULO EM BRANCO';

  @override
  String get realmPlaythroughsEmptyTitle =>
      'Nenhuma história neste reino ainda';

  @override
  String get realmPlaythroughsEmptyMessage =>
      'Comece uma nova história e este reino guardará cada capítulo aqui.';

  @override
  String get realmBeginAStory => 'Começar uma história';

  @override
  String get realmPickUpWhereLeftOff => 'Retome de onde parou';

  @override
  String realmStoriesInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histórias em andamento',
      one: '$count história em andamento',
      zero: '$count histórias em andamento',
    );
    return '$_temp0';
  }

  @override
  String get realmArchiveError => 'Não foi possível arquivar essa história.';

  @override
  String get realmDeleteError => 'Não foi possível excluir essa história.';

  @override
  String realmStoryNumber(int index) {
    return 'História $index';
  }

  @override
  String realmTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turnos',
      one: '$count turno',
      zero: '$count turnos',
    );
    return '$_temp0';
  }

  @override
  String get realmSealStoryTitle => 'Selar esta história';

  @override
  String get realmSealStorySubtitle => 'Ocultar dos seus reinos ativos';

  @override
  String get realmDestroyStoryTitle => 'Destruir esta história';

  @override
  String get realmDestroyStorySubtitle =>
      'Apagar esta história e todos os seus ecos para sempre';

  @override
  String get realmDestroyStoryDialogTitle => 'Destruir esta história?';

  @override
  String get realmDestroyStoryDialogBody =>
      'Isso apagará permanentemente esta história e tudo o que aconteceu nela.';

  @override
  String get realmKeepIt => 'Manter';

  @override
  String get realmDestroyForever => 'Destruir para sempre';

  @override
  String get realmEnterError => 'Não foi possível entrar nesse reino.';

  @override
  String get realmPersonaSheetTitle => 'Quem entra nesta história?';

  @override
  String get realmPersonaSheetSubtitle =>
      'Uma persona é quem você é ao atravessar — um nome, uma história, um jeito de ser.';

  @override
  String get realmPersonaSheetHeading => 'SUAS PERSONAS';

  @override
  String get realmContinueWithoutPersona => 'Continuar sem persona';

  @override
  String get realmCreatePersona => 'Criar uma';

  @override
  String get realmContinueSheetTitle => 'Você já esteve aqui antes';

  @override
  String realmContinueSheetMultiple(String worldTitle) {
    return 'Suas histórias em $worldTitle estão esperando. Retome uma ou comece do zero.';
  }

  @override
  String realmContinueSheetSingle(String worldTitle) {
    return 'Sua história em $worldTitle espera por você. Continue de onde parou ou comece uma nova jornada.';
  }

  @override
  String get realmBeginAnew => 'Começar de novo';

  @override
  String realmLastVisited(String time) {
    return 'Última visita $time';
  }

  @override
  String get realmReadyToContinue => 'Pode continuar';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get exploreSubtitle => 'Encontre mundos e personagens';

  @override
  String get exploreSearchTooltip => 'Buscar em Explorar';

  @override
  String get exploreSearchHint => 'Buscar mundos e personagens';

  @override
  String get exploreLoadError => 'Não foi possível carregar os mundos.';

  @override
  String get exploreClear => 'Limpar';

  @override
  String get exploreTabForYou => 'Para você';

  @override
  String get exploreTabGroupChats => 'Chats em grupo';

  @override
  String get exploreFilterTooltip => 'Filtrar Explorar';

  @override
  String get exploreGroupEmptyEyebrow => 'ENCONTRO';

  @override
  String get exploreNoMatchesTitle => 'Nenhum resultado';

  @override
  String get exploreNoGroupsTitle => 'Nenhum chat em grupo por aqui';

  @override
  String get exploreNoGroupsSearchMessage =>
      'Tente ajustar sua busca para descobrir mais chats em grupo.';

  @override
  String get exploreNoGroupsMessage =>
      'Novos chats em grupo estão sempre sendo forjados. Volte em breve.';

  @override
  String get exploreErrorTitle => 'Não foi possível acessar o reino';

  @override
  String get exploreEmptyEyebrow => 'ARQUIVO';

  @override
  String get exploreNoWorldsTitle => 'Nenhum mundo por aqui';

  @override
  String get exploreNoWorldsSearchMessage =>
      'Tente ajustar seus filtros ou sua busca para descobrir mais reinos.';

  @override
  String get exploreNoWorldsMessage =>
      'Tente outra seção ou volte em breve — novos reinos estão sempre sendo forjados.';

  @override
  String get exploreClearFilters => 'Limpar filtros';

  @override
  String get exploreShowEverything => 'Mostrar tudo';

  @override
  String get exploreKindCharacter => 'Personagem';

  @override
  String get exploreKindSentient => 'Guiado por uma alma';

  @override
  String get exploreKindWorld => 'Mundo';

  @override
  String get exploreFiltersTitle => 'Filtros';

  @override
  String get exploreFilterCloseTooltip => 'Fechar';

  @override
  String get exploreFilterShowHeading => 'MOSTRAR';

  @override
  String get exploreFilterAll => 'Todos';

  @override
  String get exploreFilterWorlds => 'Mundos';

  @override
  String get exploreFilterCharacters => 'Personagens';

  @override
  String get exploreFilterInterestsHeading => 'INTERESSES';

  @override
  String exploreFilterInterestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interesses',
      one: '$count interesse',
      zero: '$count interesses',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilterSortHeading => 'ORDENAR';

  @override
  String get exploreFilterNewest => 'Mais novos';

  @override
  String get exploreFilterApply => 'Aplicar';

  @override
  String get exploreBrowseTitle => 'Explorar mundos';

  @override
  String get exploreBrowseSubtitle => 'Escolha sua próxima aventura';

  @override
  String get exploreBrowseSearchHint => 'Buscar um mundo...';

  @override
  String get exploreBrowseErrorTitle => 'Não foi possível conectar ao Everlore';

  @override
  String get exploreBrowseEmptyCharEyebrow => 'FORJA DE PERSONAGENS';

  @override
  String get exploreBrowseEmptyEyebrow => 'EXPLORAR';

  @override
  String get exploreBrowseEmptyCharTitle => 'Nenhum personagem por aqui ainda';

  @override
  String get exploreBrowseEmptySearchTitle => 'Nada encontrado para essa busca';

  @override
  String get exploreBrowseEmptyCharMessage =>
      'Crie um personagem para dar a esta seção sua primeira voz.';

  @override
  String get exploreBrowseEmptySearchMessage =>
      'Tente outra busca ou limpe o campo para ver todos os reinos.';

  @override
  String get exploreBrowseCreateCharacter => 'Criar personagem';

  @override
  String exploreBrowseCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PERSONAGENS',
      one: '$count PERSONAGEM',
      zero: '$count PERSONAGENS',
    );
    return '$_temp0';
  }

  @override
  String exploreBrowseWorldsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count MUNDOS ENCONTRADOS',
      one: '$count MUNDO ENCONTRADO',
      zero: '$count MUNDOS ENCONTRADOS',
    );
    return '$_temp0';
  }

  @override
  String get worldFallbackTitle => 'este mundo';

  @override
  String get worldNotFoundAppBar => 'Mundo não encontrado';

  @override
  String get worldNotFoundEyebrow => 'REINO PERDIDO';

  @override
  String get worldNotFoundTitle => 'Este mundo está além do véu';

  @override
  String get worldNotFoundMessage =>
      'Ele pode ter sido movido ou removido. Volte para encontrar outra história.';

  @override
  String get worldReportOrHideTooltip => 'Denunciar ou ocultar este mundo';

  @override
  String get worldBadgeCharacterStory => 'História de personagem';

  @override
  String get worldBadgeLedByOneSoul => 'Guiado por uma alma';

  @override
  String get worldBadgeToldByNarrator => 'Contado por um narrador';

  @override
  String get worldWhatAwaits => 'O QUE TE ESPERA';

  @override
  String get worldAtAGlance => 'RESUMO DO MUNDO';

  @override
  String get worldFactCharacterFirst => 'História focada no personagem';

  @override
  String get worldFactFullWorldLead => 'Mundo inteiro · personagem guia';

  @override
  String get worldFactFullWorldNarrator => 'Mundo inteiro · narrador neutro';

  @override
  String get worldFactOpenEnded => 'História aberta';

  @override
  String get worldFactChoicesShapePath => 'Escolhas moldam o caminho';

  @override
  String worldStoryThreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fios narrativos',
      one: '$count fio narrativo',
      zero: '$count fios narrativos',
    );
    return '$_temp0';
  }

  @override
  String get worldFromGuide => 'DO GUIA DO MUNDO';

  @override
  String get worldWhereYouBegin => 'ONDE VOCÊ COMEÇA';

  @override
  String get worldKindsOfScenes => 'TIPOS DE CENA';

  @override
  String get worldEnterCta => 'ENTRAR NESTE MUNDO';

  @override
  String get worldDefaultInvitation =>
      'Inicie um reino e deixe suas escolhas revelarem o que este mundo reserva.';

  @override
  String get worldScopeCharacter =>
      'Uma história focada no personagem. O passado desse personagem pode trazer naturalmente personagens secundários e novas cenas.';

  @override
  String get worldScopeSentient =>
      'Um mundo inteiro, guiado por um personagem, com espaço para lendas, companhia e as cenas que você percorre.';

  @override
  String get worldScopeGameMaster =>
      'Um mundo inteiro, contado por um narrador que não faz parte dos seus habitantes.';

  @override
  String get storyLanguageOfferQuestion => 'Prefere jogar em português?';

  @override
  String get storyLanguageOfferAccept => 'Sim';

  @override
  String get storyLanguageOfferDecline => 'Agora não';

  @override
  String get groupLanguageOfferQuestion => 'Prefere conversar em português?';
}
