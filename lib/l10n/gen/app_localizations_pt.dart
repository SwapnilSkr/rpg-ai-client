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
      'Aliás, o app e as histórias estão disponíveis em vários idiomas. É só mudar em Perfil → Idioma.';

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
  String get worldFactFullWorldNarrator => 'Mundo inteiro · narrador';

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
  String get appLanguageOfferTitle => 'O Everlore fala mais idiomas';

  @override
  String get appLanguageOfferBody =>
      'O app está disponível nestes idiomas. Escolha o que preferir; você pode mudar quando quiser em Perfil → Idioma. Suas histórias continuam como estão.';

  @override
  String get storyLanguageOfferQuestion => 'Prefere jogar em português?';

  @override
  String get storyLanguageOfferAccept => 'Sim';

  @override
  String get storyLanguageOfferDecline => 'Agora não';

  @override
  String get groupLanguageOfferQuestion => 'Prefere conversar em português?';

  @override
  String get playAdvanceTimeTooltip => 'Deixar o tempo passar';

  @override
  String get playAdvanceTimeTitle => 'DEIXAR O TEMPO PASSAR';

  @override
  String get playAdvanceTimeSubtitle =>
      'O mundo segue vivo enquanto você silencia.';

  @override
  String get playAdvanceTimeQuietMoment => 'Um breve momento passa';

  @override
  String get playAdvanceTimeHours => 'Horas se passam';

  @override
  String get playAdvanceTimeDay => 'Um dia se passa';

  @override
  String get playAdvanceTimeDays => 'Dias se passam';

  @override
  String get playAdvanceTimeSeason => 'Uma estação muda';

  @override
  String get playMediaMenuPictureThis => 'Criar imagem';

  @override
  String get playMediaMenuFilmThis => 'Criar vídeo';

  @override
  String get playMenuDismissLabel => 'Fechar';

  @override
  String get playBondTrust => 'Confiança';

  @override
  String get playBondAffection => 'Afeto';

  @override
  String get playBondFear => 'Medo';

  @override
  String get playBondRivalry => 'Rivalidade';

  @override
  String playBondLatestSummary(
    String meter,
    String stage,
    String delta,
    String evidence,
  ) {
    return '$meter: $stage · $delta · “$evidence”';
  }

  @override
  String get playBondStageUnafraid => 'sem medo';

  @override
  String get playBondStageUneasy => 'inquietude';

  @override
  String get playBondStageWary => 'cautela';

  @override
  String get playBondStageAfraid => 'temor';

  @override
  String get playBondStageTerrified => 'pavor';

  @override
  String get playBondStageUncompetitive => 'sem disputa';

  @override
  String get playBondStageWatchful => 'em alerta';

  @override
  String get playBondStageCompetitive => 'em disputa';

  @override
  String get playBondStageHostile => 'hostil';

  @override
  String get playBondStageConsumedByRivalry => 'em rivalidade intensa';

  @override
  String get playBondStageClosedOff => 'distância';

  @override
  String get playBondStageGuarded => 'na defensiva';

  @override
  String get playBondStageReserved => 'reserva';

  @override
  String get playBondStageTentative => 'hesitação';

  @override
  String get playBondStageTrusting => 'firme';

  @override
  String get playBondStageWarm => 'calor';

  @override
  String get playBondStageDeeplyLoyal => 'lealdade profunda';

  @override
  String get playBondStageDeeplyAttached => 'apego profundo';

  @override
  String get playLanguageOfferSemantics => 'Sugestão de idioma da história';

  @override
  String get playMilestoneEyebrow => 'UMA PÁGINA VIRA';

  @override
  String get playReweavingTurn => 'Retecendo este turno';

  @override
  String get playWorldIsWeaving => 'O mundo está tecendo';

  @override
  String get playTimePasses => 'O TEMPO PASSA';

  @override
  String playTimePassesWithLabel(String label) {
    return 'O TEMPO PASSA — $label';
  }

  @override
  String get playFateStirs => '✦ o destino se move ✦';

  @override
  String get playTraveledFallback => 'Viagem';

  @override
  String get playContinueTurnTooltip => 'Deixar a história continuar sozinha';

  @override
  String get playReplayButton => 'Refazer';

  @override
  String get playCopiedNotice => 'Copiado';

  @override
  String get playCopyButton => 'Copiar';

  @override
  String get playMediaTooltip => 'Criar imagem ou vídeo deste momento';

  @override
  String get playMediaButton => 'Mídia';

  @override
  String get playAiDisclaimer =>
      'Everlore usa I.A. — as histórias são imaginadas, não reais.';

  @override
  String get playReconnecting => 'Reconectando…';

  @override
  String get playHintStoryUnfolds => 'A história se desenrola…';

  @override
  String get playHintSendingWhenSettled =>
      'Enviando assim que a cena assentar…';

  @override
  String get playHintSceneSettling =>
      'Pode responder — a cena ainda está assentando.';

  @override
  String get playHintWhatNow => 'E agora?';

  @override
  String get playHintWhatDoYouDo => 'O que você faz?';

  @override
  String get playNarrationMarkerTooltip => 'Envolver seleção com *ação*';

  @override
  String get playReminderTitle => 'Quer um aviso quando sua história esperar?';

  @override
  String get playReminderBody => 'Avisamos de vez em quando, nunca à noite.';

  @override
  String get playReminderAccept => 'Sim, me avise';

  @override
  String get playReminderDecline => 'Agora não';

  @override
  String get playStarterPickDifferent => 'Escolher outra história';

  @override
  String get timelineTitle => 'Linha do tempo';

  @override
  String get timelineSubtitle => 'Os marcos que sua história atravessou.';

  @override
  String get timelineEmpty =>
      'Nenhum marco ainda — juras, primeiros beijos, vitórias e traições ficarão selados aqui conforme sua história avança.';

  @override
  String get timelineOpenChronicle => 'Abrir Crônica completa';

  @override
  String timelineTurnLabel(int sequence) {
    return 'Turno $sequence';
  }

  @override
  String get inkRestsTitle => 'A tinta descansa';

  @override
  String get inkRestsBody =>
      'Sua história foi longa hoje, e a pena precisa de uma pausa. Tudo o que você escreveu continua exatamente onde parou.';

  @override
  String inkRestsContinuesAt(String time) {
    return 'Sua história continua às $time';
  }

  @override
  String get inkRestsBackToWorlds => 'Voltar aos meus mundos';

  @override
  String get inkReserveBarrierLabel => 'Reserva de Tinta';

  @override
  String get inkReserveEmpty => 'Sua reserva está vazia';

  @override
  String get inkReserveTitle => 'A tinta está acabando';

  @override
  String get inkReserveBody =>
      'Todo reino faz uma pausa entre capítulos. Recarregue sua Tinta quando quiser, e este momento estará esperando.';

  @override
  String get inkReserveRestoreCta => 'RECARREGAR TINTA';

  @override
  String get inkReserveReturnCta => 'Voltar à cena';

  @override
  String get playRealmStatus => 'ESTADO DO REINO';

  @override
  String playStatRange(int min, int max) {
    return 'Faixa: $min–$max';
  }

  @override
  String get worldActionsTooltip => 'Ações do mundo';

  @override
  String get worldActionsTitle => 'AÇÕES DO MUNDO';

  @override
  String get worldActionsSubtitle => 'Faça a mudança. A história acompanha.';

  @override
  String get worldActionsContinueTitle => 'Continuar história';

  @override
  String get worldActionsContinueSubtitle =>
      'Deixar o momento atual se desenrolar';

  @override
  String get worldActionsLetTimePass => 'DEIXAR O TEMPO PASSAR';

  @override
  String get worldActionsTimeLaterToday => 'Mais tarde hoje';

  @override
  String get worldActionsTimeTomorrow => 'Amanhã';

  @override
  String get worldActionsTimeFewDays => 'Alguns dias';

  @override
  String get worldActionsTimeNextSeason => 'Próxima estação';

  @override
  String get worldActionsReviewDetailsHeading => 'REVISAR DETALHES DA HISTÓRIA';

  @override
  String worldActionsReviewDetailsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar detalhes da história',
      one: 'Revisar detalhe da história',
      zero: 'Revisar detalhes da história',
    );
    return '$_temp0';
  }

  @override
  String worldActionsDetailsAwait(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count detalhes aguardam sua decisão',
      one: '$count detalhe aguarda sua decisão',
      zero: '$count detalhes aguardam sua decisão',
    );
    return '$_temp0';
  }

  @override
  String get worldActionsMakeChangeHeading => 'FAZER UMA MUDANÇA DIRETA';

  @override
  String get worldActionsTravelTitle => 'Viajar para…';

  @override
  String get worldActionsTravelSubtitle =>
      'Escolha um destino e quem vai junto';

  @override
  String get worldActionsRelationshipTitle => 'Definir um vínculo';

  @override
  String get worldActionsRelationshipSubtitle =>
      'Confirmar ou corrigir o cânone da história';

  @override
  String get worldActionsReviewSubtitle =>
      'Nada vira cânone até você confirmar.';

  @override
  String get worldActionsPossibleRelationshipTitle => 'POSSÍVEL VÍNCULO';

  @override
  String worldActionsMayBeRelationSentence(String name, String relation) {
    return '$name pode ter vínculo de $relation com você.';
  }

  @override
  String get worldActionsStoryEvidence => 'INDÍCIO NA HISTÓRIA';

  @override
  String get worldActionsRelationToYou => 'VÍNCULO COM VOCÊ';

  @override
  String get worldActionsChooseRelationshipHint => 'Escolha o vínculo';

  @override
  String get worldActionsConfirmRelationship => 'Confirmar vínculo';

  @override
  String get worldActionsNotRelated => 'Sem vínculo';

  @override
  String get worldActionsNotNow => 'Agora não';

  @override
  String get worldActionsThisIdentityFallback => 'esta identidade';

  @override
  String get worldActionsPossibleSamePersonTitle => 'POSSÍVEL MESMA PESSOA';

  @override
  String get worldActionsPossibleNameRevealTitle => 'POSSÍVEL NOME REVELADO';

  @override
  String get worldActionsPossibleSamePersonSubtitle =>
      'Nada é unido até você confirmar.';

  @override
  String get worldActionsPossibleNameRevealSubtitle =>
      'O nome antigo continua como apelido se você confirmar.';

  @override
  String worldActionsSamePersonSentence(String character, String other) {
    return '$character e $other podem ser a mesma pessoa.';
  }

  @override
  String worldActionsNameRevealSentence(String character, String revealed) {
    return '$character pode na verdade ser $revealed.';
  }

  @override
  String get worldActionsMergeIdentities => 'Unir identidades';

  @override
  String get worldActionsConfirmNameReveal => 'Confirmar nome revelado';

  @override
  String worldActionsIdentityMergedNotice(String character, String revealed) {
    return 'Identidades unidas — $character é $revealed.';
  }

  @override
  String worldActionsNameRevealedNotice(String character, String revealed) {
    return 'Nome revelado — $character é $revealed.';
  }

  @override
  String get worldActionsKeepSeparate => 'Manter separados';

  @override
  String get worldActionsPossibleRetconTitle => 'POSSÍVEL AJUSTE DE FAMÍLIA';

  @override
  String get worldActionsPossibleRetconSubtitle =>
      'Isso só altera o cânone se você confirmar.';

  @override
  String worldActionsRetconQuestion(String character, String relation) {
    return 'Marcar que $character não tem vínculo de $relation com você?';
  }

  @override
  String get worldActionsConfirmRetcon => 'Confirmar ajuste';

  @override
  String worldActionsRetconNotice(String character, String relation) {
    return 'Cânone atualizado — $character não tem mais vínculo de $relation com você.';
  }

  @override
  String get worldActionsKeepCanon => 'Manter cânone';

  @override
  String get worldActionsPlanJourneyTitle => 'PLANEJAR UMA JORNADA';

  @override
  String get worldActionsPlanJourneySubtitle =>
      'Sua escolha passa a valer no mundo.';

  @override
  String get worldActionsWhereGoing => 'PARA ONDE VOCÊ VAI?';

  @override
  String get worldActionsDestinationHint => 'Nomeie um lugar conhecido ou novo';

  @override
  String get worldActionsKnownDestinations => 'DESTINOS CONHECIDOS';

  @override
  String get worldActionsKnownDestinationsHint =>
      'Escolha um lugar já visto neste mundo ou crie um novo.';

  @override
  String get worldActionsWhoTravels => 'QUEM VIAJA COM VOCÊ?';

  @override
  String get worldActionsTravelSolo => 'Só você — todo mundo fica para trás.';

  @override
  String worldActionsTravelCompanions(String names) {
    return 'Companhia na viagem: $names.';
  }

  @override
  String get worldActionsNoOneInScene =>
      'Não há mais ninguém nesta cena para viajar com você.';

  @override
  String get worldActionsHowMuchTime => 'QUANTO TEMPO PASSA?';

  @override
  String get worldActionsNoStatedSkip => 'Sem salto de tempo';

  @override
  String get worldActionsChooseDestinationCta => 'Escolha um destino';

  @override
  String get worldActionsBeginJourneyCta => 'Iniciar jornada';

  @override
  String get worldActionsSetRelationshipHeading => 'DEFINIR UM VÍNCULO';

  @override
  String get worldActionsSetRelationshipSubtitle =>
      'Isso grava um vínculo confirmado na história.';

  @override
  String get worldActionsNoCharactersForRelation =>
      'Conheça ou estabeleça um personagem antes de definir um vínculo.';

  @override
  String get worldActionsCharacterLabel => 'PERSONAGEM';

  @override
  String get worldActionsNameCharacterHint => 'Nome deste personagem';

  @override
  String get worldActionsChooseCharacterTooltip =>
      'Escolher personagem conhecido';

  @override
  String get worldActionsRenameCharacterHint =>
      'Digite para renomear ou use a seta para escolher outro.';

  @override
  String worldActionsRenameCharacterNotice(String name) {
    return 'Salvar renomeia $name mantendo seus laços na história.';
  }

  @override
  String get worldActionsReplaceRelationTitle =>
      'Substituir um vínculo existente';

  @override
  String get worldActionsReplaceRelationSubtitle =>
      'Escolha o vínculo anterior para remover antes de salvar este.';

  @override
  String get worldActionsReplaceLabel => 'SUBSTITUIR';

  @override
  String get worldActionsChooseEarlierRelationHint =>
      'Escolha o vínculo anterior';

  @override
  String get worldActionsCorrectRelationship => 'Corrigir vínculo';

  @override
  String get worldActionsSomeoneElseFallback => 'outra pessoa';

  @override
  String get worldActionsAnotherCharacterFallback => 'outro personagem';

  @override
  String worldActionsCandidateRenameTitle(String character, String proposed) {
    return '$character pode na verdade ser $proposed';
  }

  @override
  String worldActionsCandidateMergeTitle(String character, String other) {
    return '$character e $other podem ser a mesma pessoa';
  }

  @override
  String worldActionsCandidateRetconTitle(String character, String relation) {
    return '$character pode não ter vínculo de $relation';
  }

  @override
  String worldActionsCandidateRelationTitle(String character, String relation) {
    return '$character pode ter vínculo de $relation';
  }

  @override
  String worldActionsRelationUpdatedNotice(String character, String relation) {
    return 'Vínculo atualizado — $character: $relation.';
  }

  @override
  String worldActionsRelationConfirmedNotice(
    String character,
    String relation,
  ) {
    return 'Vínculo confirmado — $character: $relation.';
  }

  @override
  String get worldActionsBackTooltip => 'Voltar às ações do mundo';

  @override
  String get realmScreenEmptyEyebrow => 'MAPA DO REINO';

  @override
  String get realmScreenEmptyTitle => 'Este reino está esperando';

  @override
  String get realmScreenEmptyMessage =>
      'Abra um reino a partir da história para ver seus detalhes vivos.';

  @override
  String realmScreenYourRealmScene(String scene) {
    return 'SEU REINO · $scene';
  }

  @override
  String get realmScreenEnterTheTomes => 'ENTRAR NOS TOMOS';

  @override
  String get realmScreenChronicleOverviewTitle => 'Visão geral da Crônica';

  @override
  String get realmScreenChronicleOverviewSubtitle =>
      'Sua história até aqui, onde você está e o que importa agora.';

  @override
  String get realmScreenStoryTimelineTitle => 'Linha do tempo';

  @override
  String get realmScreenStoryTimelineSubtitle =>
      'Leia, revisite e gerencie os turnos que levaram até aqui.';

  @override
  String get realmScreenPeopleBondsTitle => 'Pessoas e laços';

  @override
  String get realmScreenPeopleBondsEmpty =>
      'O elenco vai se reunir aqui conforme a história se desenrola.';

  @override
  String realmScreenPeopleBondsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personagens conhecidos e seus laços em evolução.',
      one: '$count personagem conhecido e seus laços em evolução.',
      zero: '$count personagens conhecidos e seus laços em evolução.',
    );
    return '$_temp0';
  }

  @override
  String get realmScreenWorldAtlasTitle => 'Atlas do mundo';

  @override
  String get realmScreenWorldAtlasSubtitle =>
      'Lugares, tempo e o desenho do mundo que você descobriu.';

  @override
  String get realmScreenEchoArchiveTitle => 'Arquivo de Ecos';

  @override
  String get realmScreenEchoArchiveEmpty =>
      'Os momentos guardados aparecerão aqui.';

  @override
  String get realmScreenEchoArchiveSubtitle =>
      'Busque, revisite e cuide dos momentos que valem guardar.';

  @override
  String get realmScreenThisPlaythrough => 'ESTA HISTÓRIA';

  @override
  String get realmScreenNarrationLabel => 'Narração';

  @override
  String get realmScreenReplyLengthLabel => 'Tamanho da resposta';

  @override
  String get realmScreenModeLabel => 'Modo';

  @override
  String get realmScreenManagePlaythrough => 'GERENCIAR ESTA HISTÓRIA';

  @override
  String get realmScreenResetTitle => 'Reiniciar esta história';

  @override
  String get realmScreenResetSubtitle =>
      'Voltar à linha inicial mantendo o mundo.';

  @override
  String get realmScreenDeleteTitle => 'Excluir esta história';

  @override
  String realmScreenStatTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TURNOS',
      one: 'TURNO',
      zero: 'TURNOS',
    );
    return '$_temp0';
  }

  @override
  String realmScreenStatPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PESSOAS',
      one: 'PESSOA',
      zero: 'PESSOAS',
    );
    return '$_temp0';
  }

  @override
  String realmScreenStatEchoes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ECOS',
      one: 'ECO',
      zero: 'ECOS',
    );
    return '$_temp0';
  }

  @override
  String get playTurnMenuReplay => 'Refazer resposta';

  @override
  String get playTurnMenuCopy => 'Copiar resposta';

  @override
  String get playTurnMenuEdit => 'Editar resposta';

  @override
  String get playTurnMenuReport => 'Denunciar';

  @override
  String get playTurnMenuRewind => 'Voltar até aqui';

  @override
  String get playMomentRewrittenNotice =>
      'Esse momento foi reescrito. A história continua daqui.';

  @override
  String get playBondChoicePlaysOut => 'Sua escolha se desenrola na história.';

  @override
  String playBondApproach(String name) {
    return 'Aproximar-se de $name';
  }

  @override
  String playBondCheckIn(String name) {
    return 'Conversar com $name';
  }

  @override
  String playBondSeekOut(String name) {
    return 'Procurar $name';
  }

  @override
  String playBondWhatRemembersOfYou(String name) {
    return 'O que $name lembra de você';
  }

  @override
  String playBondWhatRemembersTitle(String name) {
    return 'O que $name lembra';
  }

  @override
  String get playBondMemoriesEmpty =>
      'Nada ainda — a história de vocês ainda está sendo escrita.';

  @override
  String playEntityMemoriesEmpty(String name) {
    return 'A história ainda não marcou $name.';
  }

  @override
  String get playCloseSceneSettingsLabel => 'Fechar ajustes da cena';

  @override
  String get playPovFirstPerson => 'Primeira pessoa';

  @override
  String get playPovThirdPerson => 'Terceira pessoa';

  @override
  String playSettingsAppliedNotice(String summary) {
    return '$summary — vale a partir da próxima mensagem.';
  }

  @override
  String playFocusOnNotice(String name) {
    return 'Agora com foco em $name — vale a partir da próxima mensagem.';
  }

  @override
  String get playFocusUpdatedNotice =>
      'Foco atualizado — vale a partir da próxima mensagem.';

  @override
  String get playFocusClearedNotice =>
      'Foco limpo — vale a partir da próxima mensagem.';

  @override
  String get playCancel => 'Cancelar';

  @override
  String get playResetDialogTitle => 'Reiniciar esta história?';

  @override
  String get playResetDialogBody =>
      'Toda a história, suas memórias e tudo o que aconteceu serão apagados, recomeçando da linha inicial. O mundo e o personagem continuam salvos. Isso não pode ser desfeito.';

  @override
  String get playResetConfirm => 'Reiniciar';

  @override
  String get playResetSuccessNotice =>
      'História reiniciada — começando de novo do início.';

  @override
  String get playDeleteDialogTitle => 'Excluir esta história?';

  @override
  String get playDeleteDialogBody =>
      'Esta história, todo o seu enredo e suas memórias serão excluídos para sempre. Isso não pode ser desfeito.';

  @override
  String get playDeleteConfirm => 'Excluir';

  @override
  String get playDeleteErrorNotice =>
      'Não foi possível excluir esta história. Tente de novo.';

  @override
  String get playEditTurnTitle => 'Editar este turno';

  @override
  String get playEditTurnHint => 'Reescreva esta passagem...';

  @override
  String get playEditTurnSave => 'Salvar edição';

  @override
  String get playRewindDialogTitle => 'Voltar a história até aqui?';

  @override
  String get playRewindDialogBody =>
      'Este turno e tudo o que veio depois serão removidos para sempre, e o mundo voltará a este ponto. Isso não pode ser desfeito.';

  @override
  String get playRewindConfirm => 'Voltar';

  @override
  String get playSceneSettingsTooltip => 'Ajustes da cena';

  @override
  String get playWeavingOptions => 'Tecendo suas opções…';

  @override
  String get playUnfurlingChapters => 'Abrindo capítulos anteriores…';

  @override
  String playLoadEarlierChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carregar capítulos anteriores ($count turnos)',
      one: 'Carregar capítulos anteriores ($count turno)',
      zero: 'Carregar capítulos anteriores ($count turnos)',
    );
    return '$_temp0';
  }

  @override
  String get playLoadEarlierChapters => 'Carregar capítulos anteriores';

  @override
  String get playRealmMenuTitle => 'Menu do Reino';

  @override
  String get playRealmMenuSubtitle =>
      'Crônica, elenco e como esta história flui.';

  @override
  String get playRealmMenuChronicleTitle => 'Crônica';

  @override
  String get playRealmMenuChronicleSubtitle =>
      'Leia cada turno desta história.';

  @override
  String get playRealmMenuCastTitle => 'Personagens e você';

  @override
  String get playRealmMenuCastSubtitle =>
      'Veja o elenco e edite seu protagonista.';

  @override
  String get playSceneSettingsTitle => 'Ajustes da cena';

  @override
  String get playRealmMenuSettingsSubtitle =>
      'Voz, tamanho e estilo da narração.';

  @override
  String get playConnected => 'Conectado';

  @override
  String get playOpeningTome => 'Abrindo o tomo…';

  @override
  String get playRewindingToTurn => 'Voltando a este turno…';

  @override
  String get playEmptyTitle => 'Sua história espera';

  @override
  String get playEmptySubtitle =>
      'A história começa com suas primeiras palavras.';

  @override
  String get playSceneSettingsEyebrow => 'SUA NARRATIVA';

  @override
  String get playSettingsNarrationLabel => 'NARRAÇÃO';

  @override
  String get playSettingsModeLabel => 'MODO';

  @override
  String get playSettingsArdentBlurb =>
      'Ardente aumenta a paixão. Cenas adultas só aparecem em mundos adultos e se você tiver permitido conteúdo adulto nos ajustes.';

  @override
  String get playSettingsVoiceLabel => 'VOZ NARRATIVA';

  @override
  String playSettingsWorldDefaultVoice(String voice) {
    return 'Do mundo — $voice';
  }

  @override
  String get playSettingsNeutralVoice => 'Neutro / sem voz predefinida';

  @override
  String get playSettingsWorldDefaultBlurb =>
      'Usa a voz criada para este mundo. Sua escolha vale apenas para esta história.';

  @override
  String get playSettingsToneLabel => 'TOM DA NARRAÇÃO';

  @override
  String get playSettingsPersonaLabel => 'SUA PERSONA';

  @override
  String get playSettingsManage => 'Gerenciar';

  @override
  String get playSettingsPersonaNone => 'Nenhuma';

  @override
  String get playSettingsPersonaBlurb =>
      'É quem você é ao entrar. Mudar depois não reescreve o que já foi contado.';

  @override
  String get playSettingsReplyLengthLabel => 'TAMANHO DA RESPOSTA';

  @override
  String get playSettingsStoryLanguageLabel => 'IDIOMA DA HISTÓRIA';

  @override
  String get playSettingsStoryLanguageBlurb =>
      'As respostas a partir da sua próxima mensagem virão neste idioma.';

  @override
  String get playSettingsSaving => 'Salvando ajustes…';

  @override
  String get playSettingsApplyChanges => 'Aplicar alterações';

  @override
  String get playSettingsNoChanges => 'Sem alterações';

  @override
  String get playManagePlaythroughTitle => 'Gerenciar esta história';

  @override
  String get playManagePlaythroughSubtitle =>
      'Reiniciar ou remover por completo';

  @override
  String get playManageResetSubtitle => 'Começar de novo pela linha inicial.';

  @override
  String get playManageDeleteSubtitle => 'Remover esta história para sempre.';

  @override
  String get playThoughtsTitle => 'Você e o elenco';

  @override
  String get playThoughtsSentientSubtitle =>
      'Atitudes e pensamentos íntimos percebidos na história. Não são falas em voz alta.';

  @override
  String get playThoughtsGmSubtitle =>
      'Seu protagonista fica separado das pessoas que você conhece. Edite seu cartão pelo ícone de lápis. Pensamentos íntimos são percebidos na história, não falados.';

  @override
  String get playThoughtsClearFocus => 'Limpar foco';

  @override
  String get playThoughtsEmpty =>
      'Ainda não há perfis de personagens secundários. Continue jogando e o registro se monta sozinho.';

  @override
  String get playThoughtsMainCharacter => 'Personagem principal';

  @override
  String get playThoughtsYourProtagonist => 'Seu protagonista';

  @override
  String get playThoughtsPeople => 'Pessoas';

  @override
  String get playPresenceHereNow => 'Aqui agora';

  @override
  String get playPresenceElsewhere => 'Em outro lugar';

  @override
  String get playThoughtsMainCharacterBadge => 'PERSONAGEM PRINCIPAL';

  @override
  String get playThoughtsYouBadge => 'VOCÊ';

  @override
  String playThoughtsTowardYou(String disposition) {
    return 'Em relação a você: $disposition';
  }

  @override
  String get playThoughtsActTooltip => 'Agir';

  @override
  String get playThoughtsEditTooltip => 'Editar';

  @override
  String get playThoughtsFocused => 'Em foco';

  @override
  String get playThoughtsFocus => 'Focar';

  @override
  String get playRetry => 'Tentar de novo';

  @override
  String get playProtagonistTitle => 'Quem é você neste mundo?';

  @override
  String get playProtagonistSubtitle =>
      'Dê um nome ao seu personagem — o mundo vai lembrar de você e a história vai girar em torno da sua jornada.';

  @override
  String get playProtagonistReturnAs => 'VOLTAR COMO';

  @override
  String get playProtagonistReturnAsSubtitle =>
      'Copia um protagonista de outra história deste mundo. As jornadas continuam separadas.';

  @override
  String get playProtagonistBringingForward => 'Trazendo de volta…';

  @override
  String get playProtagonistOrCreateNew => 'OU CRIE ALGUÉM NOVO';

  @override
  String get playProtagonistNameHint => 'Seu nome (ex.: Kael, Aria…)';

  @override
  String get playProtagonistIdentityHint =>
      'Opcional: quem é você? (um cavaleiro errante…)';

  @override
  String get playProtagonistSkip => 'Pular';

  @override
  String get playProtagonistBegin => 'Começar';

  @override
  String get playEditProtagonistTitle => 'Editar protagonista';

  @override
  String get playEditCharacterTitle => 'Editar personagem';

  @override
  String get playEditCharacterSubtitle =>
      'Suas edições viram cânone — a história segue a mudança no próximo turno. Remover um fato também solta ecos que só existiam por causa dele.';

  @override
  String get playEditFieldName => 'Nome';

  @override
  String get playEditFieldRole => 'Papel';

  @override
  String get playEditFieldAppearance => 'Aparência';

  @override
  String get playEditFieldPersona => 'Personalidade';

  @override
  String get playEditFieldFacts => 'Fatos (um por linha)';

  @override
  String get playEditFieldCurrentState => 'Estado atual (um por linha)';

  @override
  String get playEditFieldTowardYou => 'Como reage a você';

  @override
  String get playEditFieldHiddenThought => 'O que não diz';

  @override
  String get playSave => 'Salvar';

  @override
  String get relativeTimeYesterday => 'ontem';

  @override
  String relativeTimeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count meses',
      one: 'há $count mês',
      zero: 'há $count meses',
    );
    return '$_temp0';
  }

  @override
  String get tomeTitle => 'Tomo do Saber';

  @override
  String get tomeTabOverview => 'Visão geral';

  @override
  String get tomeTabStory => 'História';

  @override
  String get tomeTabArchive => 'Arquivo';

  @override
  String get tomeSwitchBonds => 'Laços';

  @override
  String get tomeSwitchThreads => 'Fios';

  @override
  String get tomeSwitchPlaces => 'Lugares';

  @override
  String get tomeSwitchAlmanac => 'Almanaque';

  @override
  String get tomeEmptyEyebrow => 'CRÔNICA';

  @override
  String get tomeTimelineEmptyTitle => 'Ainda sem história';

  @override
  String get tomeTimelineEmptySubtitle =>
      'Suas aventuras ficarão registradas aqui.';

  @override
  String get tomeAlmanacEmptyTitle => 'Ainda sem almanaque';

  @override
  String get tomeAlmanacEmptySubtitle =>
      'Os dias da sua história serão marcados aqui.';

  @override
  String get tomePlacesEmptyTitle => 'Ainda sem lugares';

  @override
  String get tomePlacesEmptySubtitle =>
      'Os lugares por onde sua história passar ficarão guardados aqui.';

  @override
  String get tomeBondsEmptyTitle => 'Ainda sem laços';

  @override
  String get tomeBondsEmptySubtitle =>
      'Como os outros se sentem em relação a você aparecerá aqui.';

  @override
  String get tomeRecapEmptyTitle => 'Ainda sem resumo';

  @override
  String get tomeRecapEmptySubtitle =>
      'Sua história até aqui será reunida neste lugar.';

  @override
  String get tomeThreadsEmptyTitle => 'Ainda sem fios';

  @override
  String get tomeThreadsEmptySubtitle =>
      'Promessas, dívidas e perguntas em aberto vão se reunir aqui.';

  @override
  String get tomeCharacterMemorySubtitle => 'O que lembra de você';

  @override
  String get tomeCharacterMemoryEyebrow => 'LEMBRANÇA';

  @override
  String get tomeCharacterMemoryEmptyTitle =>
      'As memórias ainda estão em silêncio';

  @override
  String get tomeCharacterMemoryError =>
      'Essas memórias ficam em segredo por enquanto.';

  @override
  String tomeCharacterMemoryEmpty(String name) {
    return '$name ainda não guarda nada de você.';
  }

  @override
  String get tomeMemoryUnresolvedChip => 'em aberto';

  @override
  String get tomeLocationJournalSubtitle => 'O que aconteceu aqui antes';

  @override
  String get tomeLocationJournalEyebrow => 'MEMÓRIA DO LUGAR';

  @override
  String get tomeLocationJournalEmptyTitle => 'Este lugar guarda silêncio';

  @override
  String get tomeLocationJournalError =>
      'O lugar guarda silêncio por enquanto.';

  @override
  String get tomeLocationJournalEmpty => 'Nada foi registrado aqui ainda.';

  @override
  String get tomeLocationFactsHeading => 'O QUE É VERDADE SOBRE ESTE LUGAR';

  @override
  String get tomeLocationCurrentStateHeading => 'COMO ESTÁ AGORA';

  @override
  String get tomeLocationMemoriesHeading => 'O QUE ESTE LUGAR GUARDA';

  @override
  String get tomeLocationMomentsHeading => 'MOMENTOS AQUI';

  @override
  String get tomeAlmanacEyebrow => 'ALMANAQUE';

  @override
  String get tomeAlmanacNoDaysTitle => 'Nenhum dia marcado ainda';

  @override
  String get tomeAlmanacNoDaysMessage =>
      'Conforme sua história avança, seus dias e viradas serão registrados aqui.';

  @override
  String get tomeAlmanacUnrecordedTime => 'Tempo sem registro';

  @override
  String get tomeAlmanacPresentMoment => 'MOMENTO ATUAL';

  @override
  String get tomeAlmanacRealities => 'REALIDADES';

  @override
  String get tomeAlmanacSwitchTitle => 'Entrar nesta realidade?';

  @override
  String tomeAlmanacSwitchBody(String branchName) {
    return 'Sua história continuará por \"$branchName\". O caminho em que você está agora continua preservado, intacto.';
  }

  @override
  String get tomeAlmanacSwitchStay => 'Ficar';

  @override
  String get tomeAlmanacSwitchConfirm => 'Atravessar';

  @override
  String tomeAlmanacTimePasses(String label) {
    return 'o tempo passa — $label';
  }

  @override
  String get tomeBondsEyebrow => 'LAÇOS';

  @override
  String get tomeBondsFormingTitle => 'Os laços ainda estão se formando';

  @override
  String get tomeBondsFormingMessage =>
      'Conforme você conhece pessoas e suas escolhas importam para elas, os sentimentos delas por você serão marcados aqui.';

  @override
  String get tomeBondsRepaint => 'Repintar';

  @override
  String get tomeBondsPassedBetween => 'O QUE ACONTECEU ENTRE VOCÊS';

  @override
  String get tomePlacesEyebrow => 'ATLAS DE LUGARES';

  @override
  String get tomePlacesEmptyAtlasTitle => 'Nenhum lugar registrado ainda';

  @override
  String get tomePlacesEmptyAtlasMessage =>
      'Quando sua jornada levar você a um lugar novo, cada lugar lembrará o que aconteceu ali.';

  @override
  String get tomePlacesYouAreHere => 'VOCÊ ESTÁ AQUI';

  @override
  String get tomePlacesNotVisited => 'Ainda não visitado';

  @override
  String tomePlacesMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count momentos',
      one: '$count momento',
      zero: '$count momentos',
    );
    return '$_temp0';
  }

  @override
  String get tomePlaceKindRegion => 'Região';

  @override
  String get tomePlaceKindSettlement => 'Povoado';

  @override
  String get tomePlaceKindBuilding => 'Construção';

  @override
  String get tomePlaceKindArea => 'Área';

  @override
  String get tomePlaceKindRoom => 'Cômodo';

  @override
  String get tomeRecapEyebrow => 'ATÉ AQUI';

  @override
  String get tomeRecapBeginningTitle => 'A história está só começando';

  @override
  String get tomeRecapBeginningMessage =>
      'Depois de algumas cenas, um resumo vivo estará esperando por você sempre que voltar.';

  @override
  String get tomeRecapCardHeading => 'A HISTÓRIA ATÉ AQUI';

  @override
  String get tomeRecapStillHanging => 'AINDA EM ABERTO';

  @override
  String get tomeRecapWhereYouStand => 'COMO ESTÃO OS LAÇOS';

  @override
  String get tomeRecapTrustLabel => 'confiança';

  @override
  String get tomeRecapWarmthLabel => 'calor';

  @override
  String get tomeThreadsEyebrow => 'FIOS EM ABERTO';

  @override
  String get tomeThreadsEmptyListTitle => 'Nada em aberto ainda';

  @override
  String get tomeThreadsEmptyListMessage =>
      'Promessas feitas, dívidas e perguntas sem resposta vão se reunir aqui quando ganharem peso na história.';

  @override
  String get tomeThreadsUnresolvedHeading => 'AINDA EM ABERTO';

  @override
  String get tomeThreadsResolvedHeading => 'ENCERRADOS';

  @override
  String get echoesEmptySearchTitle => 'Nenhum eco encontrado';

  @override
  String get echoesEmptyTitle => 'Ainda sem ecos';

  @override
  String get echoesEmptySearchSubtitle =>
      'Tente outra busca ou limpe os filtros.';

  @override
  String get echoesEmptySubtitle =>
      'As memórias da sua jornada aparecerão aqui.';

  @override
  String get echoesDeleteDialogTitle => 'Apagar este eco?';

  @override
  String get echoesDeleteDialogBody =>
      'Esta memória será esquecida para sempre e perdida do mundo.';

  @override
  String get echoesDeleteKeep => 'Manter';

  @override
  String get echoesDeleteConfirm => 'Apagar';

  @override
  String get echoesSearchHint => 'Buscar ecos…';

  @override
  String get echoesFilterUnresolved => 'Em aberto';

  @override
  String get echoesFilterImportant => 'Importante';

  @override
  String get echoesFilterRelationship => 'Vínculo';

  @override
  String get echoesFilterPromise => 'Promessa';

  @override
  String get echoesFilterObservation => 'Observação';

  @override
  String get echoesFilterEmotion => 'Emoção';

  @override
  String get echoesTypeBond => 'Laço';

  @override
  String get echoesTypeOath => 'Juramento';

  @override
  String get echoesTypeLore => 'Saber';

  @override
  String get echoesTypeSight => 'Visão';

  @override
  String get echoesTypeFeeling => 'Sentimento';

  @override
  String get echoesTypeSecret => 'Segredo';

  @override
  String get echoesEditTitle => 'Editar eco';

  @override
  String get echoesEditMemoryLabel => 'Memória';

  @override
  String get echoesEditMemoryHint => 'O que foi lembrado...';

  @override
  String get echoesEditTypeLabel => 'Tipo';

  @override
  String get echoesEditImportanceLabel => 'Importância';

  @override
  String get echoesEditSave => 'Salvar eco';

  @override
  String get echoesCardFaded => 'Esmaecido — não está mais ativo';

  @override
  String get keepsakesTitle => 'Lembranças';

  @override
  String get keepsakesEndOfList => 'Isso é tudo o que você guardou.';

  @override
  String get keepsakesPictureAnother => 'Criar outra imagem';

  @override
  String get keepsakesPagingError => 'Não foi possível carregar o resto.';

  @override
  String get keepsakesTryAgain => 'Tentar de novo';

  @override
  String get keepsakesEmptyPicturesTitle => 'Ainda sem imagens';

  @override
  String get keepsakesEmptyPicturesBody =>
      'Ainda sem imagens. Pressione e segure um momento e escolha Criar imagem.';

  @override
  String get keepsakesEmptyFilmsTitle => 'Ainda sem vídeos';

  @override
  String get keepsakesEmptyFilmsBody =>
      'Ainda sem vídeos. Pressione e segure um momento e escolha Criar vídeo, ou segure uma fala.';

  @override
  String get keepsakesEmptyFacesTitle => 'Ainda sem rostos';

  @override
  String get keepsakesEmptyFacesBody =>
      'Ainda sem rostos. Eles aparecem quando você cria imagens ou vídeos das pessoas nas suas histórias.';

  @override
  String get keepsakesEmptyAllTitle => 'Nada guardado ainda';

  @override
  String get keepsakesShowAll => 'Mostrar tudo';

  @override
  String get keepsakesEmptyWithSavesBody =>
      'Pressione e segure qualquer momento de uma história para criar imagem ou vídeo. O que você criar fica aqui.';

  @override
  String get keepsakesOpenRealms => 'Abrir seus reinos';

  @override
  String get keepsakesEmptyNoSavesBody =>
      'Comece uma história e crie imagens ou vídeos dos momentos que valem a pena guardar.';

  @override
  String get keepsakesFindWorld => 'Encontrar um mundo';

  @override
  String get keepsakesErrorTitle => 'Fora de alcance';

  @override
  String get keepsakesErrorBody =>
      'Suas Lembranças estão fora de alcance. Verifique sua conexão e tente de novo.';

  @override
  String get keepsakesFadedTile => 'Esta lembrança esmaeceu';

  @override
  String get keepsakesRemoveTitle => 'Remover das Lembranças';

  @override
  String get keepsakesRemoveBody =>
      'Isso oculta esta peça das suas Lembranças. Ela continua na sua história.';

  @override
  String get keepsakesRemoveConfirm => 'Remover';

  @override
  String get keepsakesCaptionMore => 'mais';

  @override
  String get keepsakesReturnToMoment => 'Voltar a este momento';

  @override
  String get keepsakesOpenTheirCard => 'Abrir ficha';

  @override
  String get keepsakesStoryNoLongerHere =>
      'Uma história que não está mais aqui';

  @override
  String get keepsakesStoryFallback => 'Uma história';

  @override
  String get keepsakesFilterPictures => 'Imagens';

  @override
  String get keepsakesFilterFilms => 'Vídeos';

  @override
  String get keepsakesFilterFaces => 'Rostos';

  @override
  String get keepsakesFeedViewTooltip => 'Ver em feed';

  @override
  String get keepsakesGridViewTooltip => 'Ver em grade';

  @override
  String get personasTitle => 'Personas';

  @override
  String get personasSubtitleEmpty => 'Identidades salvas';

  @override
  String personasSavedIdentitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count identidades salvas',
      one: '$count identidade salva',
      zero: '$count identidades salvas',
    );
    return '$_temp0';
  }

  @override
  String get personasSearchLabel => 'Buscar personas';

  @override
  String get personasNewButton => 'Nova persona';

  @override
  String get personasLoadError => 'Não foi possível carregar as personas.';

  @override
  String get personasEmptySearch => 'Nenhuma persona combina com essa busca.';

  @override
  String get personasEmpty => 'Ainda sem personas.';

  @override
  String get personasCreateButton => 'Criar persona';

  @override
  String get personasGiveFace => 'Criar seu rosto';

  @override
  String get personasEmptyEyebrow => 'COFRE DE PERSONAS';

  @override
  String get personasErrorEyebrow => 'CONEXÃO PERDIDA';

  @override
  String get personasEmptyTitle => 'Quem você vai se tornar?';

  @override
  String get personasErrorTitle => 'Suas personas estão fora de alcance';

  @override
  String get personasEmptyMessage =>
      'Crie uma identidade reutilizável para suas jornadas. Seu nome, sua voz e sua história começam aqui.';

  @override
  String get personasEditorNewTitle => 'Nova persona';

  @override
  String get personasEditorEditTitle => 'Editar persona';

  @override
  String get personasEditorNewSubtitle =>
      'Uma identidade reutilizável para suas jornadas.';

  @override
  String get personasEditorEditSubtitle =>
      'Refine a identidade levada para suas jornadas.';

  @override
  String get personasFieldNameHint => 'O nome pelo qual vão chamar você';

  @override
  String get personasFieldIdentityLabel => 'IDENTIDADE';

  @override
  String get personasFieldAgeLabel => 'Idade';

  @override
  String get personasFieldAgeHint => 'Opcional · 13–120';

  @override
  String get personasFieldEssenceLabel => 'Essência da persona';

  @override
  String get personasFieldEssenceHint =>
      'Alguns traços, uma voz ou um passado marcante.';

  @override
  String get personasFieldEssenceHelper =>
      'Isso ajuda um mundo a reconhecer quem você é.';

  @override
  String get personasFieldNotesLabel => 'Notas privadas';

  @override
  String get personasFieldNotesHint => 'Qualquer outro detalhe para lembrar.';

  @override
  String get personasFieldNotesHelper =>
      'Detalhes opcionais para jornadas futuras.';

  @override
  String get personasEditorSaving => 'Salvando persona…';

  @override
  String get personasEditorSave => 'Salvar persona';

  @override
  String get personasFieldRequired => 'OBRIGATÓRIO';

  @override
  String get personasFieldOptional => 'OPCIONAL';

  @override
  String get mediaSpeaking => 'Falando';

  @override
  String get mediaTakingShape => 'Tomando forma…';

  @override
  String get mediaTapToTryAgain => 'Toque para tentar de novo';

  @override
  String get mediaViewerBarrierLabel => 'Visualizador de mídia';

  @override
  String get mediaSpokenHearIt => 'Ouvir';

  @override
  String get mediaSpokenSeeThemSayIt => 'Ver a fala em vídeo';

  @override
  String get groupChatJoinGroupTitle => 'Entrar em um grupo';

  @override
  String get groupChatNoGroupsToJoin => 'Nenhum grupo disponível no momento.';

  @override
  String get groupChatTitle => 'Chats';

  @override
  String get groupChatMakeYourOwn => 'Crie seu próprio grupo';

  @override
  String get groupChatYourPeople => 'Suas pessoas, suas palavras.';

  @override
  String get groupChatYourGroups => 'Seus grupos';

  @override
  String get groupChatEmptyPrompt =>
      'Os chats em grupo estão sempre acontecendo. Entre e diga algo.';

  @override
  String get groupChatJoinGroupHeading => 'ENTRE EM UM GRUPO';

  @override
  String get groupChatSeeAll => 'Ver tudo';

  @override
  String groupChatPreviewYou(String text) {
    return 'Você: $text';
  }

  @override
  String groupChatTimeMinutes(int count) {
    return '${count}m';
  }

  @override
  String groupChatTimeHours(int count) {
    return '${count}h';
  }

  @override
  String groupChatTimeDays(int count) {
    return '${count}d';
  }

  @override
  String groupChatTimeDate(int month, int day) {
    return '$day/$month';
  }

  @override
  String get groupChatCreateGroup => 'Criar um grupo';

  @override
  String get groupChatNoCreatedGroupsTitle =>
      'Você ainda não criou nenhum grupo.';

  @override
  String get groupChatNoCreatedGroupsMessage =>
      'Crie algumas pessoas e elas começam a conversar.';

  @override
  String get groupChatEnteringGroup => 'Entrando no grupo';

  @override
  String get groupChatJoinError => 'Não foi possível entrar nesse grupo.';

  @override
  String get groupChatFallbackTitle => 'Chat em grupo';

  @override
  String get groupChatShowLess => 'Menos';

  @override
  String get groupChatShowMore => 'Mais';

  @override
  String get groupChatWhosInIt => 'QUEM ESTÁ NO GRUPO';

  @override
  String get groupChatBackLabel => 'Voltar';

  @override
  String get groupChatOpenButton => 'Abrir';

  @override
  String get groupChatJoinButton => 'Entrar';

  @override
  String get groupRoomErrorInsufficientInk =>
      'A tinta da história está acabando. Recarregue sua reserva para continuar.';

  @override
  String get groupRoomErrorOffline => 'Você está sem conexão. Reconectando…';

  @override
  String get groupRoomErrorBusy => 'Alguém já está respondendo. Um momento…';

  @override
  String get groupRoomErrorRateLimited =>
      'Espere um instante antes de enviar de novo.';

  @override
  String get groupRoomErrorSignInRequired =>
      'Entre na sua conta para enviar mensagens.';

  @override
  String get groupRoomErrorResting =>
      'A tinta está descansando. Ela voltará em breve.';

  @override
  String get groupRoomErrorNotFound =>
      'Não foi possível encontrar essa conversa.';

  @override
  String get groupRoomErrorRejected => 'Não foi possível enviar essa mensagem.';

  @override
  String get groupRoomErrorFailed => 'Não foi possível concluir o pedido.';

  @override
  String get groupRoomInkDryBody =>
      'Sua reserva de tinta acabou. Recarregue sua Tinta para manter as palavras fluindo.';

  @override
  String get groupRoomEnteringChat => 'Entrando no chat';

  @override
  String get groupRoomOpenErrorTitle => 'Não foi possível abrir o chat';

  @override
  String get groupRoomOpenErrorBody =>
      'Não foi possível estabelecer a conexão. Verifique sua rede e tente de novo.';

  @override
  String get groupRoomAboutTooltip => 'Sobre este grupo';

  @override
  String get groupRoomTabChat => 'Chat';

  @override
  String get groupRoomTabActions => 'Ações';

  @override
  String get groupRoomNoActionsTitle => 'Nenhuma ação ainda';

  @override
  String get groupRoomNoActionsBody =>
      'Diga o que você faz no chat e o grupo vai reagir.';

  @override
  String get groupRoomActionBadge => 'AÇÃO';

  @override
  String get groupRoomBondHeading => 'LAÇO';

  @override
  String get groupRoomSetBondYourself => 'Ajustar por conta própria';

  @override
  String get groupRoomRecentMomentsHeading => 'MOMENTOS RECENTES';

  @override
  String get groupRoomMessageButton => 'Mensagem';

  @override
  String get groupRoomComposerActionHint =>
      'Diga o que você faz. O grupo vai reagir.';

  @override
  String get groupRoomComposerMessageHint => 'Digite uma mensagem…';

  @override
  String get groupRoomActionModeOnTooltip => 'Modo ação ativado';

  @override
  String get groupRoomWriteActionTooltip => 'Escrever uma ação';

  @override
  String groupRoomTypingIndicator(String name) {
    return '$name está digitando…';
  }

  @override
  String get groupRoomIntroJoinCta => 'Entrar no chat';

  @override
  String get groupRoomIntroBackCta => 'Voltar ao chat';

  @override
  String get groupRoomIntroWhosHere => 'Quem está aqui';

  @override
  String get groupRoomChatLanguage => 'Idioma do chat';

  @override
  String get groupRoomChatLanguageHeading => 'IDIOMA DO CHAT';

  @override
  String get groupRoomRewindDialogTitle => 'Voltar o chat?';

  @override
  String get groupRoomRewindDialogBody =>
      'Este turno e tudo o que veio depois serão removidos, incluindo mensagens posteriores no grupo e nos chats diretos. Isso não pode ser desfeito.';

  @override
  String get groupRoomSomeoneFallback => 'Alguém';

  @override
  String get groupRoomAskForSelfie => 'Pedir uma selfie';

  @override
  String get groupRoomStatusQueued => 'Na fila';

  @override
  String get groupRoomStatusSending => 'Enviando…';

  @override
  String get groupRoomEmptyList => 'A conversa começa com você.';

  @override
  String get groupRoomRewinding => 'Voltando o chat';

  @override
  String get groupRoomRewindErrorBusy =>
      'Espere a resposta terminar e tente de novo.';

  @override
  String get groupRoomRewindErrorOffline =>
      'Você está sem conexão. Tente de novo quando voltar.';

  @override
  String get groupRoomRewindErrorSignIn =>
      'Entre na sua conta para voltar este chat.';

  @override
  String get groupRoomRewindErrorFailed =>
      'Não foi possível voltar o chat. Tente de novo.';

  @override
  String get groupRoomSelfieFailed => 'Esta foto não chegou.';

  @override
  String groupRoomSelfieRestingTomorrow(String time) {
    return 'Mais fotos amanhã às $time';
  }

  @override
  String groupRoomSelfieRestingToday(String time) {
    return 'Mais fotos às $time';
  }

  @override
  String get groupRoomSelfieTapForPicture => 'Toque para ver a foto';

  @override
  String get groupRoomNoDirectMessagesYet => 'Sem mensagens diretas ainda';

  @override
  String get groupRoomMembersHeading => 'MEMBROS';

  @override
  String get groupRoomNoMembersFound => 'Nenhum membro encontrado';

  @override
  String get groupRoomMemberWaiting => 'Aguardando';

  @override
  String get groupRoomPushAskTitle => 'Quer saber quando responderem?';

  @override
  String get groupRoomPushAskBody =>
      'Avisaremos quando alguém dos seus chats escrever para você. Nunca à noite.';

  @override
  String get groupRoomPushAskConfirm => 'Sim, me avise';

  @override
  String get groupCreateTitleNew => 'Novo grupo';

  @override
  String get groupCreateTitleLoading => 'Grupo';

  @override
  String get groupCreateTitleEditing => 'Seu grupo';

  @override
  String get groupCreateSaved => 'Salvo';

  @override
  String get groupCreateStartOver => 'Recomeçar';

  @override
  String get groupCreateDeleteGroup => 'Excluir grupo';

  @override
  String get groupCreateClosenessJustMet => 'Mal se conhecem';

  @override
  String get groupCreateClosenessFriend => 'Amizade';

  @override
  String get groupCreateClosenessCrush => 'Tem uma queda por você';

  @override
  String get groupCreateClosenessRival => 'Rival';

  @override
  String get groupCreateDeleteTitle => 'Excluir este grupo?';

  @override
  String get groupCreateDeleteBody =>
      'Os chats já iniciados com ele continuam normalmente.';

  @override
  String get groupCreateLeaveTitle => 'Sair sem salvar?';

  @override
  String get groupCreateLeaveBody =>
      'Suas alterações não salvas serão perdidas.';

  @override
  String get groupCreateLeaveConfirm => 'Sair';

  @override
  String get groupCreateLeaveCancel => 'Continuar editando';

  @override
  String get groupCreateStartOverTitle => 'Recomeçar?';

  @override
  String get groupCreateStartOverBody =>
      'Isso volta para o que você digitou. O que foi escrito aqui será perdido.';

  @override
  String get groupCreateStartOverCancel => 'Manter assim';

  @override
  String get groupCreateStopDraftingTitle => 'Parar de criar este grupo?';

  @override
  String get groupCreateStopDraftingBody =>
      'Você sempre pode escrever de novo a partir do formulário.';

  @override
  String get groupCreateStopDraftingConfirm => 'Parar';

  @override
  String get groupCreateStopDraftingCancel => 'Continuar esperando';

  @override
  String get groupCreateDraftingGenericWants => 'Descobrindo o que querem';

  @override
  String get groupCreateDraftingGenericTalks => 'Definindo como conversam';

  @override
  String get groupCreateDraftingGenericLooks =>
      'Decidindo para quem olham primeiro';

  @override
  String get groupCreateDraftingArgue => 'Dando ao grupo algo para discutir';

  @override
  String groupCreateDraftingPersonWants(String name) {
    return 'Descobrindo o que $name quer';
  }

  @override
  String groupCreateDraftingPersonTalks(String name) {
    return 'Definindo como $name fala';
  }

  @override
  String groupCreateDraftingPersonLooks(String name) {
    return 'Decidindo para quem $name olha primeiro';
  }

  @override
  String get groupCreateDraftingTitle => 'Escrevendo seu grupo';

  @override
  String get groupCreateDraftingEta => 'Geralmente leva menos de um minuto.';

  @override
  String groupCreatePersonNumber(int index) {
    return 'Pessoa $index';
  }

  @override
  String get groupCreatePersonNameHint => 'Nome…';

  @override
  String get groupCreateClosenessLabel => 'Relação com você';

  @override
  String get groupCreateLookLabel => 'Aparência';

  @override
  String get groupCreateLookHint =>
      'Cachos escuros, óculos de armação fina, olhar marcante…';

  @override
  String get groupCreatePersonalityLabel => 'Personalidade';

  @override
  String get groupCreatePersonalityHint =>
      'Humor seco, coração quente, lealdade inabalável…';

  @override
  String get groupCreateKnowsYouLabel => 'Como conhece você';

  @override
  String get groupCreateKnowsYouHint =>
      'Vocês se conheceram por uma amizade em comum há dois verões…';

  @override
  String get groupCreateRemovePerson => 'Remover esta pessoa';

  @override
  String get groupCreateDone => 'Pronto';

  @override
  String get groupCreateFormTitleHint => 'Dê um nome ao grupo';

  @override
  String get groupCreateFormSettingLabel => 'De onde todo mundo se conhece?';

  @override
  String get groupCreateFormSettingHint =>
      'Uma academia de escalada em Lisboa, velhas amizades…';

  @override
  String get groupCreateMatureTitle => 'Conversas adultas';

  @override
  String get groupCreateMatureSubtitle =>
      'Todas as pessoas do grupo são maiores de idade.';

  @override
  String get groupCreateWriteMyGroup => 'Escrever meu grupo';

  @override
  String get groupCreateNeedsNameAndLook => 'Falta nome e aparência';

  @override
  String get groupCreateNeedsName => 'Falta um nome';

  @override
  String get groupCreateNeedsLook => 'Falta a aparência';

  @override
  String get groupCreateNeedsAge => 'Falta a idade';

  @override
  String get groupCreateNeedsMoreDetail => 'Faltam mais detalhes';

  @override
  String get groupCreateEditorNeedsLook => 'Falta a aparência';

  @override
  String get groupCreateNewFaceAfterSave => 'Novo rosto ao salvar';

  @override
  String get groupCreateAddPerson => 'Adicionar pessoa';

  @override
  String get groupCreateSomeoneNew => 'Nova pessoa';

  @override
  String get groupCreateTapToDescribe => 'Toque para descrever';

  @override
  String get groupCreatePainting => 'Pintando…';

  @override
  String get groupCreatePaintAgain => 'Pintar de novo';

  @override
  String get groupCreatePaintFace => 'Pintar um rosto';

  @override
  String get groupCreateRefusedLine =>
      'Esta linha não pode ser salva. Altere-a.';

  @override
  String groupCreateMissingFaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas ainda precisam de um rosto.',
      one: '1 pessoa ainda precisa de um rosto.',
      zero: '0 pessoas ainda precisam de um rosto.',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateWhoIsSpeaking => 'Quem está falando?';

  @override
  String get groupCreateEditorTitleHint => 'Título do grupo…';

  @override
  String get groupCreateEditorDescriptionHint => 'Sobre este grupo…';

  @override
  String get groupCreatePaintEveryone => 'Pintar todos';

  @override
  String get groupCreateTapAnyoneHint =>
      'Toque em qualquer pessoa para ler ou editar.';

  @override
  String get groupCreateTheStoryHeading => 'A HISTÓRIA';

  @override
  String get groupCreateFoldHowItBegins => 'Como começa';

  @override
  String get groupCreateSeedPromptHint =>
      'Direção de como o grupo se comporta…';

  @override
  String get groupCreateFoldSetting => 'O cenário';

  @override
  String get groupCreateGlobalLoreHint =>
      'Onde este grupo está e a história de fundo…';

  @override
  String get groupCreateFoldTopics => 'Sobre o que conversam';

  @override
  String groupCreateTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assuntos',
      one: '1 assunto',
      zero: '0 assuntos',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldOpening => 'A primeira conversa';

  @override
  String groupCreateLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count falas',
      one: '1 fala',
      zero: '0 falas',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateTopicHint => 'Um assunto sobre o qual conversam…';

  @override
  String get groupCreateAddTopic => 'Adicionar assunto';

  @override
  String get groupCreateAddLine => 'Adicionar fala';

  @override
  String get groupCreateSelectSpeaker => 'Escolher quem fala';

  @override
  String get groupCreateOpeningLineHint => 'Fala de abertura…';

  @override
  String get groupCreateShareButton => 'Compartilhar';

  @override
  String get groupCreateStartChatting => 'Começar a conversar';

  @override
  String get groupCreateRoleLabel => 'Quem é';

  @override
  String get groupCreateRoleHint => 'Ex.: Cliente fiel, barista, principiante…';

  @override
  String get groupCreatePaintedFromLook => 'Pintado a partir da aparência.';

  @override
  String get groupCreateFaceWillReset =>
      'Este rosto será pintado de novo depois que você salvar.';

  @override
  String get groupCreateFoldTalkAndWants => 'Como fala e o que quer';

  @override
  String get groupCreateSpeechLabel => 'Como fala';

  @override
  String get groupCreateSpeechHint =>
      'Frases curtas e diretas. Costuma omitir pronomes.';

  @override
  String get groupCreateWantsLabel => 'O que quer';

  @override
  String get groupCreateWantsHint =>
      'Incentivar todo mundo a superar seus melhores tempos.';

  @override
  String get groupCreateTalkativenessLabel => 'Quanto fala';

  @override
  String get groupCreateTalkativenessQuiet => 'Mais ouve';

  @override
  String get groupCreateTalkativenessBalanced => 'Participa';

  @override
  String get groupCreateTalkativenessChatty => 'Fala bastante';

  @override
  String get groupCreateIntimacyLabel => 'Quando fica íntimo';

  @override
  String get groupCreateIntimacyHint =>
      'Vai direto ao ponto, presta atenção e esquece a competição.';

  @override
  String get groupCreateFoldVoice => 'Coisas que diz';

  @override
  String get groupCreateFoldFirstTexts => 'Primeiras mensagens para você';

  @override
  String groupCreateMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens',
      one: '1 mensagem',
      zero: '0 mensagens',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldDay => 'O dia a dia';

  @override
  String get groupCreateDaySummary => 'Da manhã à noite';

  @override
  String get groupCreateSampleLines => 'Falas de exemplo';

  @override
  String get groupCreateAddButton => 'Adicionar';

  @override
  String get groupCreateVoiceLineHint => 'Algo que diria…';

  @override
  String groupCreateMessageNumber(int index) {
    return 'Mensagem $index';
  }

  @override
  String get groupCreateFirstTextHint => 'Primeira mensagem que envia…';

  @override
  String get groupCreateStatusMorning => 'Manhã';

  @override
  String get groupCreateStatusAfternoon => 'Tarde';

  @override
  String get groupCreateStatusEvening => 'Entardecer';

  @override
  String get groupCreateStatusNight => 'Noite';

  @override
  String get groupCreateStatusMorningHint => 'O que faz pela manhã…';

  @override
  String get groupCreateStatusAfternoonHint => 'O que faz à tarde…';

  @override
  String get groupCreateStatusEveningHint => 'O que faz ao entardecer…';

  @override
  String get groupCreateStatusNightHint => 'O que faz à noite…';

  @override
  String groupCreateCharsLeft(int count) {
    return '$count restantes';
  }

  @override
  String get forgeRouteSignInTitle => 'Entre para forjar';

  @override
  String get forgeRouteSignInBody =>
      'Você precisa de uma conta para usar a forja arcana.';

  @override
  String get forgeRouteUpgradeTitle => 'Ascenda para forjar';

  @override
  String get forgeRouteUpgradeBody =>
      'A criação de mundos é reservada a quem tem o plano Premium ou Criador. Você pode fazer upgrade no seu perfil.';

  @override
  String get forgeRouteLoadingWorld => 'Carregando mundo…';

  @override
  String get forgeRouteLoadErrorTitle => 'Não foi possível carregar o mundo';

  @override
  String get forgeRouteLoadErrorFallback =>
      'Não foi possível abrir este mundo na forja.';

  @override
  String get myWorldsSubtitle => 'Suas criações';

  @override
  String get myWorldsNoMatching => 'Nenhum mundo encontrado';

  @override
  String get myWorldsNoWorldsYet => 'Nenhum mundo ainda';

  @override
  String myWorldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mundos',
      one: '1 mundo',
      zero: '0 mundos',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsSearchTooltip => 'Buscar mundos';

  @override
  String myWorldsDraftsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count RASCUNHOS',
      one: '1 RASCUNHO',
      zero: '0 RASCUNHOS',
    );
    return '$_temp0';
  }

  @override
  String myWorldsPublishedSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PUBLICADOS',
      one: '1 PUBLICADO',
      zero: '0 PUBLICADOS',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsUnauthTitle => 'Entre para forjar mundos';

  @override
  String get myWorldsUnauthBody =>
      'Só quem entrou na conta pode usar a forja arcana e dar vida a novos reinos.';

  @override
  String get myWorldsUpgradeTitle => 'ASCENDA PARA FORJAR';

  @override
  String get myWorldsUpgradeBody =>
      'A criação de mundos é reservada a quem tem o plano Premium ou Criador. Melhore seu pacto para liberar a forja arcana.';

  @override
  String get myWorldsUpgradeFeaturePublishTitle => 'Criar e publicar mundos';

  @override
  String get myWorldsUpgradeFeaturePublishSubtitle =>
      'Compartilhe seus reinos com quem explora o Everlore';

  @override
  String get myWorldsUpgradeFeatureVoicesTitle => 'Vozes personalizadas';

  @override
  String get myWorldsUpgradeFeatureVoicesSubtitle =>
      'Defina a voz e a alma do Oráculo';

  @override
  String get myWorldsUpgradeFeatureStatsTitle => 'Defina o que o mundo mede';

  @override
  String get myWorldsUpgradeFeatureStatsSubtitle =>
      'Saúde, mana, honra — suas regras';

  @override
  String get myWorldsUpgradeFeatureThreadsTitle => 'Forjar tramas de cena';

  @override
  String get myWorldsUpgradeFeatureThreadsSubtitle =>
      'Molde combate, diálogo, exploração';

  @override
  String get myWorldsUpgradeFooter => 'Upgrade disponível pelo seu perfil';

  @override
  String get myWorldsEmptyEyebrow => 'A FORJA';

  @override
  String get myWorldsEmptySearchTitle => 'Nenhum mundo encontrado';

  @override
  String get myWorldsEmptyTitle => 'Sua forja espera';

  @override
  String get myWorldsEmptySearchMessage =>
      'Tente outro título ou limpe a busca para ver todas as suas criações.';

  @override
  String get myWorldsEmptyMessage =>
      'Molde a história, defina as regras e libere um mundo para que outras pessoas o descubram.';

  @override
  String get myWorldsEmptyAction => 'Forjar seu primeiro mundo';

  @override
  String get myWorldsSearchHint => 'Buscar seus mundos';

  @override
  String get myWorldsStatusPublishing => 'Publicando…';

  @override
  String get myWorldsStatusDraft => 'Rascunho';

  @override
  String get myWorldsStatusPrivate => 'Só para você';

  @override
  String get myWorldsStatusPending => 'Aguardando o selo';

  @override
  String get myWorldsStatusApproved => 'Compartilhado';

  @override
  String get myWorldsStatusChangesRequested => 'Precisa de ajustes';

  @override
  String myWorldsReviewNeedsChanges(String title) {
    return '$title precisa de ajustes';
  }

  @override
  String myWorldsReviewApproved(String title) {
    return '$title agora está disponível para todo mundo';
  }

  @override
  String get myWorldsReviewEditWorld => 'Editar mundo';

  @override
  String get forgeWorldTypeSentient => 'Alma consciente';

  @override
  String get forgeWorldTypeGameMaster => 'Mestre do jogo';

  @override
  String myWorldsStatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atributos',
      one: '1 atributo',
      zero: '0 atributos',
    );
    return '$_temp0';
  }

  @override
  String myWorldsForgedAgo(String timeAgo) {
    return 'Forjado $timeAgo';
  }

  @override
  String myWorldsTimeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count meses',
      one: 'há 1 mês',
      zero: 'há 0 meses',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsActionReleasing => 'Publicando…';

  @override
  String get myWorldsActionPublish => 'Publicar';

  @override
  String get myWorldsActionPreview => 'Prévia';

  @override
  String get myWorldsOptionsTooltip => 'Opções do mundo';

  @override
  String get myWorldsOptionMakePrivate => 'Deixar só para você';

  @override
  String get myWorldsOptionShareWithAll => 'Compartilhar com todo mundo';

  @override
  String get myWorldsDeleteDraftTitle => 'Desfazer este mundo?';

  @override
  String get myWorldsDeletePublishedTitle => 'Destruir este mundo?';

  @override
  String get myWorldsDeleteDraftBody =>
      'Este rascunho será excluído permanentemente. Essa ação não pode ser desfeita.';

  @override
  String get myWorldsDeletePublishedBody =>
      'Isso excluirá permanentemente o seu mundo e todos os reinos criados a partir dele. Essa ação não pode ser desfeita.';

  @override
  String get myWorldsDeleteKeepButton => 'Manter mundo';

  @override
  String get myWorldsDeleteError =>
      'Não foi possível concluir a exclusão. Este mundo continua aqui — tente de novo.';

  @override
  String get myWorldsDeleting => 'Destruindo…';

  @override
  String get forgePublishError =>
      'Não foi possível publicar agora. Tente de novo.';

  @override
  String get forgePublishGroupTitle => 'Quem pode entrar neste grupo?';

  @override
  String get forgePublishWorldTitle => 'Quem pode entrar neste mundo?';

  @override
  String get forgePublishGroupPrivateDesc =>
      'Pronto para conversar agora. Só você vai ver.';

  @override
  String get forgePublishWorldPrivateDesc =>
      'Pronto para jogar agora. Só você vai ver.';

  @override
  String get forgePublishGroupPublicTitle => 'Para todo mundo';

  @override
  String get forgePublishWorldPublicTitle => 'Para todo mundo';

  @override
  String get forgePublishGroupPublicDesc =>
      'Lemos todo grupo compartilhado antes, geralmente em até um dia. Você pode conversar nele enquanto espera.';

  @override
  String get forgePublishWorldPublicDesc =>
      'Lemos todo mundo compartilhado antes, geralmente em até um dia. Você pode jogar nele enquanto espera.';

  @override
  String get forgePublishActionShareEveryone => 'Compartilhar com todo mundo';

  @override
  String get forgePublishActionKeepPrivate => 'Deixar só para mim';

  @override
  String get forgePublishChangeLater => 'Você pode mudar isso depois.';

  @override
  String get forgePublishNeedsFacesFallback =>
      'Cada pessoa precisa de um rosto primeiro.';

  @override
  String get forgeAutofillDrafting => 'Criando rascunho…';

  @override
  String get forgeAutofillSummon => 'Invocar um rascunho';

  @override
  String forgeAutofillConjuring(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character': 'Conjurando seu personagem — um momento.',
      'other': 'Conjurando seu mundo — um momento.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillSubtitle =>
      'Descreva sua ideia e defina o tom — tudo fica rascunhado para você editar.';

  @override
  String get forgeAutofillCharacterHint =>
      'ex.: uma amizade de infância ranzinza que esconde uma vida de estrela';

  @override
  String get forgeAutofillWorldHint =>
      'ex.: uma cafeteria mágica e acolhedora em uma cidade flutuante nos céus';

  @override
  String get forgeAutofillSheetEyebrow => 'CONJURAR RASCUNHO';

  @override
  String forgeAutofillSheetPrompt(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character':
          'Como esse personagem deve ser? Descreva como quiser — poucas palavras já bastam. O rascunho preenche cada detalhe (incluindo a descrição da imagem), e você pode editar tudo depois.',
      'other':
          'Como esse mundo deve ser? Descreva como quiser — poucas palavras já bastam. O rascunho preenche cada detalhe (incluindo a descrição da imagem), e você pode editar tudo depois.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillDraftButton => 'Criar rascunho';

  @override
  String get forgeAutofillSteersHeading => 'GUIA ESTE RASCUNHO';

  @override
  String get forgeAutofillWorldTypeLabel => 'Tipo de mundo';

  @override
  String get forgeMatureLabel => 'Adulto';

  @override
  String forgeAutofillMatureOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character':
          'O rascunho pode explorar temas adultos para este personagem.',
      'other': 'O rascunho pode explorar temas adultos para este mundo.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillMatureOff =>
      'O rascunho mantém temas adequados para todo mundo.';

  @override
  String get forgeVoicePickerDefaultLabel => 'VOZ E ESTILO';

  @override
  String get forgeVoicePickerSubtitle =>
      'Como a história deve soar — dicção, energia e ritmo. Fica fixado no seu mundo; quem joga não pode alterar.';

  @override
  String get forgeVoicePickerNotesLabel => 'NOTAS PERSONALIZADAS (OPCIONAL)';

  @override
  String get forgeVoicePickerNotesHint =>
      'Refine a voz — ex.: \"ela solta palavrões quando fica sem graça; humor seco e contido\".';

  @override
  String get forgeImageHeading => 'AVATAR E FUNDO';

  @override
  String get forgeImageSubtitle =>
      'Invoque um retrato ou envie o seu. A mesma imagem aparece no cartão e como fundo da cena; arquivos enviados são preservados e otimizados para carregar rápido. PNG, JPEG, WebP e HEIC são aceitos.';

  @override
  String get forgeImageLoading => 'Carregando…';

  @override
  String get forgeImageLoadFailed => 'Não foi possível carregar a imagem';

  @override
  String get forgeImageSemanticLabel => 'Arte do mundo';

  @override
  String get forgeImageConjuringNew => 'Conjurando uma nova versão…';

  @override
  String get forgeImageConjuring => 'Conjurando sua imagem…';

  @override
  String get forgeImageEmpty => 'Nenhuma imagem ainda';

  @override
  String get forgeImagePromptLabel => 'Como deve parecer';

  @override
  String get forgeImagePromptHint =>
      'Descreva a aparência ou use “Invocar um rascunho” para preencher.';

  @override
  String get forgeImageRegenerate => 'Conjurar de novo';

  @override
  String get forgeImageGenerate => 'Conjurar imagem';

  @override
  String get forgeImageReplaceUpload => 'Trocar pela sua imagem';

  @override
  String get forgeImageUploadOwn => 'Enviar imagem';

  @override
  String get forgeStepPortrait => 'RETRATO';

  @override
  String get forgeDiscardBody =>
      'Nada do que você escreveu aqui foi salvo ainda. Sair agora descarta tudo.';

  @override
  String get forgeDiscardKeepButton => 'Continuar forjando';

  @override
  String get forgeDiscardConfirmButton => 'Descartar';

  @override
  String get createCharacterStepWho => 'QUEM É';

  @override
  String get createCharacterStepVoice => 'VOZ E HISTÓRIA';

  @override
  String get createCharacterDiscardTitle => 'Deixar este personagem inacabado?';

  @override
  String get createCharacterWhoIntro =>
      'Crie alguém para conversar. Essa pessoa vai lembrar das conversas e evoluir com elas. A história de fundo pode trazer outros personagens à cena — sem precisar de sistemas de mundo.';

  @override
  String get createCharacterNameHint => 'ex.: Mira, Capitão Vale, Aria…';

  @override
  String get createCharacterTaglineLabel => 'Frase curta';

  @override
  String get createCharacterTaglineHint =>
      'Uma linha curta — quem é essa pessoa à primeira vista?';

  @override
  String get createCharacterPersonalityLabel => 'Personalidade';

  @override
  String get createCharacterPersonalityHint =>
      'Como pensa, fala e trata você? Humor, manias e relação com você.';

  @override
  String get createCharacterVoiceIntro =>
      'Como soa e o que sempre sabe. Tudo é opcional — pode pular que ainda assim ganha vida.';

  @override
  String get createCharacterGreetingLabel => 'Saudação';

  @override
  String get createCharacterGreetingHint =>
      'A primeira coisa que diz quando a história começa.';

  @override
  String get createCharacterBackstoryLabel => 'Passado e mundo';

  @override
  String get createCharacterBackstoryHint =>
      'Tudo o que deve sempre saber — passado, cenário, relações.';

  @override
  String get createCharacterPortraitIntro =>
      'Um retrato opcional — aparece no cartão e como fundo da cena. Use “Invocar um rascunho” ou descreva do seu jeito.';

  @override
  String get createCharacterHeaderTitle => 'NOVO PERSONAGEM';

  @override
  String get createCharacterMatureTitle => 'Personagem adulto';

  @override
  String get createCharacterMatureSubtitle =>
      'Permite temas adultos se você ativá-los nas preferências. Também guia “Invocar um rascunho”.';

  @override
  String get createCharacterSubmitButton => 'Criar e conversar';

  @override
  String get forgeResubmitTitle => 'Enviar para leitura novamente?';

  @override
  String get forgeResubmitBody =>
      'Mudanças em um mundo compartilhado passam por uma nova leitura antes de voltar ao Explorar. Você pode continuar jogando enquanto isso.';

  @override
  String get forgeResubmitConfirm => 'Salvar e reenviar';

  @override
  String get forgeDiscardWorldTitle => 'Deixar este mundo inacabado?';

  @override
  String get forgeStepEssence => 'A ESSÊNCIA';

  @override
  String get forgeStepVoice => 'VOZ DO ORÁCULO';

  @override
  String get forgeStepLore => 'LENDAS ANTIGAS';

  @override
  String get forgeStepForces => 'FORÇAS VITAIS';

  @override
  String get forgeHeaderEditWorld => 'EDITAR MUNDO';

  @override
  String get forgeHeaderForgeWorld => 'FORJAR MUNDO';

  @override
  String get forgeSubmitButton => 'FORJAR ESTE MUNDO';

  @override
  String get forgeEssenceIntro =>
      'Defina um cenário completo de RPG. Você vai moldar a história, as tramas de cena, o elenco e os sistemas nos próximos passos.';

  @override
  String get forgeWorldNameLabel => 'Nome do mundo';

  @override
  String get forgeWorldNameHint =>
      'O nome pelo qual será conhecido nas aventuras';

  @override
  String get forgeWorldNamePlaceholder =>
      'ex.: Os Reinos Partidos, Nascidos do Véu...';

  @override
  String get forgeWorldDescLabel => 'Descrição do mundo';

  @override
  String get forgeWorldDescHint =>
      'Um resumo envolvente exibido na lista de mundos';

  @override
  String get forgeWorldDescPlaceholder =>
      'Descreva o mundo, o tom e que tipo de aventura espera...';

  @override
  String get forgeWorldTypeHeading => 'TIPO DE MUNDO';

  @override
  String get forgeWorldTypeSentientSubtitle =>
      'Um personagem principal com vontade própria — as lendas, cenas, elenco e sistemas continuam pertencendo ao cenário';

  @override
  String get forgeWorldTypeGameMasterSubtitle =>
      'Uma narração neutra que conduz o mundo e responde às escolhas de quem joga';

  @override
  String get forgeContentHeading => 'CONTEÚDO';

  @override
  String get forgeMatureRealmTitle => 'Reino adulto';

  @override
  String get forgeMatureRealmSubtitle =>
      'Ativa temas e conteúdo adulto para quem habilitou isso nas preferências';

  @override
  String get forgePortraitIntro =>
      'Um retrato opcional para o seu mundo — aparece no cartão e como fundo da cena. Use “Invocar um rascunho” ou descreva do seu jeito.';

  @override
  String get forgeVoiceIntro =>
      'A Voz do Oráculo é como o seu mundo fala — a personalidade, o tom, as regras da narração e a alma do lugar.';

  @override
  String get forgeVoiceTipsTitle => 'Dicas para uma voz marcante';

  @override
  String get forgeVoiceTipTone =>
      'Descreva o tom da narração (sombrio, lúdico, épico...)';

  @override
  String get forgeVoiceTipGenre => 'Deixe claros o gênero e o cenário';

  @override
  String get forgeVoiceTipFocus =>
      'Diga no que essa voz se demora e o que ela recusa';

  @override
  String get forgeVoiceTipLaw =>
      'Cite qualquer lei do mundo que a voz precise respeitar';

  @override
  String get forgeOracleVoiceLabel => 'Voz do Oráculo';

  @override
  String get forgeOracleVoiceHint =>
      'A voz que se mantém da primeira à última linha';

  @override
  String get forgeOracleVoicePlaceholder =>
      'Sombrio, contido e nunca cruel por prazer. A terra é antiga e as fogueiras estão baixas.';

  @override
  String get forgeOpeningLineLabel => 'Linha de abertura';

  @override
  String get forgeOpeningLineHint =>
      'Opcional — a primeira fala quando alguém entra no mundo. Uma saudação ou uma cena inicial. Deixe em branco para começar do zero.';

  @override
  String get forgeOpeningLinePlaceholder =>
      'ex.: \"Você está diante dos portões de Eldrath quando a chuva começa a cair...\"';

  @override
  String get forgeLoreIntro =>
      'As Lendas Antigas são a base do seu mundo — história, geografia, facções, mitologia. A narração consulta esse saber como uma enciclopédia.';

  @override
  String get forgeLoreLabel => 'Lendas Antigas';

  @override
  String get forgeLoreHint =>
      'História do mundo, lendas, geografia, facções, regras da magia...';

  @override
  String get forgeLorePlaceholder =>
      'Na era anterior à Ruptura, o reino de Eldrath vivia unido sob...\n\nAs cinco grandes facções são...\n\nA magia neste mundo funciona assim...';

  @override
  String get forgeStoryThreadsHeading => 'TRAMAS DE CENA';

  @override
  String get forgeStoryThreadsSubtitle =>
      'Rótulos que descrevem os tipos de cena que vão surgir na aventura';

  @override
  String get forgeAddThreadPlaceholder => 'Adicionar trama (ex.: combate)';

  @override
  String get forgeTagCombat => 'combate';

  @override
  String get forgeTagDialogue => 'diálogo';

  @override
  String get forgeTagExploration => 'exploração';

  @override
  String get forgeTagMystery => 'mistério';

  @override
  String get forgeTagRomance => 'romance';

  @override
  String get forgeTagHorror => 'terror';

  @override
  String get forgeTagPolitics => 'política';

  @override
  String get forgeTagMagic => 'magia';

  @override
  String get forgeTagSurvival => 'sobrevivência';

  @override
  String get forgeTagStealth => 'furtividade';

  @override
  String get forgeForcesIntro =>
      'Forças Vitais são os atributos medidos ao longo da jornada. Saúde, mana, honra — defina o que o seu mundo acompanha.';

  @override
  String get forgeForcesRequiredNotice =>
      'É preciso pelo menos uma Força Vital — defina saúde, mana ou qualquer atributo antes de continuar.';

  @override
  String get forgeQuickAddHeading => 'ADIÇÃO RÁPIDA';

  @override
  String get forgePresetHealth => 'Saúde';

  @override
  String get forgePresetMana => 'Mana';

  @override
  String get forgePresetSanity => 'Sanidade';

  @override
  String get forgePresetHonour => 'Honra';

  @override
  String get forgePresetGold => 'Ouro';

  @override
  String get forgePresetStrength => 'Força';

  @override
  String forgeVitalForcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count FORÇAS VITAIS',
      one: '1 FORÇA VITAL',
      zero: '0 FORÇAS VITAIS',
    );
    return '$_temp0';
  }

  @override
  String get forgeAddCustomForce => 'Adicionar força personalizada';

  @override
  String get forgeFlagsHeading => 'COISAS LEMBRADAS';

  @override
  String get forgeFlagsSubtitle =>
      'Marcas opcionais que a história pode guardar e lembrar depois — uma porta aberta, uma dívida, um nome descoberto.';

  @override
  String get forgeAddFlagButton => 'Adicionar algo para lembrar';

  @override
  String get forgeFlagKindBoolShort => 'sim/não';

  @override
  String get forgeFlagKindIntShort => 'núm';

  @override
  String get forgeFlagKindTextShort => 'texto';

  @override
  String get forgeFlagYes => 'sim';

  @override
  String get forgeFlagNo => 'não';

  @override
  String forgeFlagMeta(String type, String value) {
    return '$type · padrão: $value';
  }

  @override
  String get forgeFlagSheetTitle => 'Algo para lembrar';

  @override
  String get forgeFlagNameLabel => 'Nome (uma frase curta basta)';

  @override
  String get forgeFlagTypeBool => 'Sim ou não';

  @override
  String get forgeFlagTypeInt => 'Um número';

  @override
  String get forgeFlagTypeString => 'Palavras';

  @override
  String get forgeFlagDefaultBoolLabel => 'Começa como sim ou não';

  @override
  String get forgeFlagDefaultLabel => 'Valor padrão';

  @override
  String get forgeFieldDescriptionLabel => 'Descrição';

  @override
  String get forgeFlagKeepButton => 'Guardar';

  @override
  String forgeStatRangeMeta(String min, String max, String value) {
    return '$min – $max  ·  padrão: $value';
  }

  @override
  String get forgeStatAddDescription => 'Adicione uma descrição';

  @override
  String get forgeStatNameRequired => 'O nome é obrigatório';

  @override
  String get forgeStatSheetEditTitle => 'Editar Força Vital';

  @override
  String get forgeStatSheetNewTitle => 'Nova Força Vital';

  @override
  String get forgeStatNamePlaceholder => 'saúde, mana, honra...';

  @override
  String get forgeStatMinLabel => 'Mín';

  @override
  String get forgeStatMaxLabel => 'Máx';

  @override
  String get forgeStatDefaultLabel => 'Padrão';

  @override
  String get forgeStatDescPlaceholder =>
      'ex.: A energia vital de quem se aventura';

  @override
  String get forgeStatUpdateButton => 'Atualizar força';

  @override
  String get forgeStatAddButton => 'Adicionar força';

  @override
  String get forgeSummaryHeading => 'TUDO PRONTO PARA FORJAR';

  @override
  String get forgeSummaryStatusLabel => 'Status';

  @override
  String get forgeSummaryContentLabel => 'Conteúdo';

  @override
  String get forgeSummaryContentStandard => 'Padrão';

  @override
  String get forgeSummaryStatsLabel => 'Atributos';

  @override
  String get forgeSummaryStatsNone => 'Nenhum (apenas narrativa)';

  @override
  String forgeSummaryStatsDefined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count definidos',
      one: '1 definido',
      zero: '0 definidos',
    );
    return '$_temp0';
  }

  @override
  String get forgeSummaryThreadsLabel => 'Tramas de cena';

  @override
  String get forgeSummaryNone => 'Nenhum';

  @override
  String get forgeSummaryFooterNew =>
      'Seu mundo será salvo como rascunho. Você pode revisar e publicar em Meus mundos.';

  @override
  String get forgeSummaryFooterEdit =>
      'Suas alterações serão salvas no seu mundo.';

  @override
  String get guideNext => 'Avançar';

  @override
  String get guideSkipAllTitle => 'POSSO ME RETIRAR?';

  @override
  String get guideSkipAllBody =>
      'Você parece conhecer o caminho. Se me silenciar, não direi mais nada em lugar nenhum — nem nas suas histórias, nem nos tomos. Você pode restaurar minha voz no seu perfil quando quiser.';

  @override
  String get guideSkipAllSilence => 'Ficar em silêncio';

  @override
  String get guideSkipAllKeep => 'Continue falando';

  @override
  String get whatsNewEyebrow => 'NOVIDADES';

  @override
  String whatsNewVersionLine(String version, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Versão $version · $dateString';
  }

  @override
  String get whatsNewGoneBody => 'Esta nota de atualização não está mais aqui.';

  @override
  String get whatsNewUpdateToGet => 'Atualizar para receber';

  @override
  String get whatsNewSeeEverything => 'Ver tudo';

  @override
  String get whatsNewGotIt => 'Entendi';

  @override
  String get updateOpening => 'Abrindo…';

  @override
  String get updateFallbackNote =>
      'Novas histórias e correções estão esperando.';

  @override
  String get updateMustTitle => 'Esta versão do Everlore saiu de cena';

  @override
  String get updateAction => 'Atualizar';

  @override
  String get updatePlayStoreFallback =>
      'Abra o Google Play e atualize o Everlore para continuar jogando.';

  @override
  String get updateSheetTitle => 'Um novo Everlore chegou';

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get updateLater => 'Depois';

  @override
  String get updateReadyLabel => 'Atualização pronta';

  @override
  String get updateRestart => 'Reiniciar';

  @override
  String get keepStoryTitle => 'Guarde sua história';

  @override
  String get keepStoryBodyJoin =>
      'Entre para participar. Seu nome e tudo o que você fizer daqui em diante ficam com você.';

  @override
  String get keepStoryBodyPlayed =>
      'Você jogou a primeira parte como visitante. Entre e tudo o que fez fica com você: esta história, seu nome e suas escolhas.';

  @override
  String get keepStorySignIn => 'Entrar para guardar';

  @override
  String get guideArrivalChroniclerTitle => 'O Cronista';

  @override
  String get guideArrivalChroniclerBody =>
      'Boas-vindas a estas páginas. Everlore guarda um registro vivo de cada mundo em que você entra — o que você diz, quem encontra e o que isso custa a essas pessoas. Vou apontar algumas coisas pelo caminho e me afastar sempre que você quiser.';

  @override
  String get guideBeatShelvesTitle => 'Prateleiras do arquivo';

  @override
  String get guideArrivalShelvesBody =>
      'Para você reúne um pouco de tudo. Cada prateleira depois dela guarda um tipo de história.';

  @override
  String get guideArrivalFilterTitle => 'Refinando a busca';

  @override
  String get guideArrivalFilterBody =>
      'Busque apenas mundos, apenas almas ou apenas as vozes de que você mais gosta.';

  @override
  String get guideArrivalCrossingTitle => 'Atravessando';

  @override
  String get guideArrivalCrossingBody =>
      'Abra qualquer um deles e o mundo começa de onde você está. Nada aqui é ensaio — a primeira coisa que você disser fica valendo.';

  @override
  String get guideWorldDetailWaitsTitle => 'O que espera aqui';

  @override
  String get guideWorldDetailWaitsBody =>
      'Como este mundo começa e quem o conduz — uma narração à frente de todo o reino, ou uma única alma no centro dele.';

  @override
  String get guideWorldDetailEnterTitle => 'Cruzando o limiar';

  @override
  String get guideWorldDetailEnterBody =>
      'Entre e o mundo cria uma história só sua. Você pode manter mais de uma por aqui, e nenhuma interfere na outra.';

  @override
  String get guidePlayFirstNarratorTitle => 'O narrador';

  @override
  String get guidePlayFirstNarratorBody =>
      'É o mundo falando. Cada passagem é escrita apenas para você — e, uma vez escrita, fica na memória.';

  @override
  String get guidePlayFirstChoicesTitle => 'Caminhos oferecidos';

  @override
  String get guidePlayFirstChoicesBody =>
      'Rumos que o momento pode tomar. Escolher um deles coloca as palavras nas suas mãos — ajuste como quiser antes de seguir, ou descarte tudo.';

  @override
  String get guidePlayFirstComposerTitle => 'Suas próprias palavras';

  @override
  String get guidePlayFirstComposerBody =>
      'Você não precisa se limitar ao que é oferecido. Fale com clareza, e o mundo responde à altura.';

  @override
  String get guidePlayFirstMarkerTitle => 'Fale ou aja';

  @override
  String get guidePlayFirstMarkerBody =>
      'Envolva uma frase entre asteriscos e ela vira gesto em vez de fala — *você leva a mão à lâmina* em vez de dizer que o faz.';

  @override
  String get guidePlayToolsBendingTitle => 'Moldando o relato';

  @override
  String get guidePlayToolsBendingBody =>
      'Deixe o momento se desenrolar por conta própria, avance por horas calmas, viaje para outro lugar ou corrija quem alguém realmente é para você.';

  @override
  String get guidePlayToolsUnwritingTitle => 'Desescrever';

  @override
  String get guidePlayToolsUnwritingBody =>
      'Demore-se em qualquer passagem para contá-la de novo, refazer suas palavras ou voltar a história até aquele momento.';

  @override
  String get guidePlayToolsBondsTitle => 'Quem está ao seu lado';

  @override
  String get guidePlayToolsBondsBody =>
      'As almas presentes nesta cena e o quanto mantêm você por perto. Abra uma para se aproximar, procurá-la ou saber o que lembra de você.';

  @override
  String get guidePlayToolsStateTitle => 'O estado das coisas';

  @override
  String get guidePlayToolsStateBody =>
      'O que este mundo mede em você. Isso muda conforme você age, e a história lê tudo antes de responder.';

  @override
  String get guidePlayToolsRealmTitle => 'O reino';

  @override
  String get guidePlayToolsRealmBody =>
      'O próprio nome do mundo abre seus registros — tudo o que esta história reuniu sobre suas pessoas, lugares e dias.';

  @override
  String get guideBeatTheTellingTitle => 'A narrativa';

  @override
  String get guidePlayToolsTellingBody =>
      'E, por trás desta marca, a voz em que a história é contada. Mude no meio da cena e a próxima passagem obedece.';

  @override
  String get guideRealmTomesTitle => 'Os tomos';

  @override
  String get guideRealmTomesBody =>
      'Quatro registros, todos mantidos sem você precisar pedir: a história até aqui, cada turno em ordem, as pessoas e como se sentem em relação a você, e o chão que você já percorreu.';

  @override
  String get guideRealmPlaythroughTitle => 'Como é contada';

  @override
  String get guideRealmPlaythroughBody =>
      'A voz com que esta história fala — pelos olhos de quem você vê, o tamanho de cada passagem e o modo como ela corre.';

  @override
  String get guideRealmManageTitle => 'Começando de novo';

  @override
  String get guideRealmManageBody =>
      'Reiniciar leva você de volta à primeira linha enquanto o mundo continua inteiro. Excluir encerra esta jornada de vez.';

  @override
  String get guideSceneEyesTitle => 'Pelos olhos de quem';

  @override
  String get guideSceneEyesBody =>
      'Contada como \"eu\", ou narrada sobre você de fora. Mude e a próxima passagem obedece.';

  @override
  String get guideSceneModeTitle => 'O modo';

  @override
  String get guideSceneModeBody =>
      'Que tipo de história é esta e com quanta liberdade ela corre.';

  @override
  String get guideSceneVoiceTitle => 'A voz';

  @override
  String get guideSceneVoiceBody =>
      'A mão com que o narrador escreve — seca e direta, densa e romântica, ou algo completamente diferente.';

  @override
  String get guideSceneTemperTitle => 'O tom';

  @override
  String get guideSceneTemperBody =>
      'Quão sombria, acolhedora ou cruel a narrativa está disposta a ser.';

  @override
  String get guideSceneMaskTitle => 'Sua máscara';

  @override
  String get guideSceneMaskBody =>
      'Qual das suas personas entra nesta história — um nome, um passado, um jeito de ser.';

  @override
  String get guideSceneMeasureTitle => 'A medida';

  @override
  String get guideSceneMeasureBody =>
      'Quanta prosa cada turno devolve. Turnos mais curtos avançam mais depressa.';

  @override
  String get guideChronicleOverviewTitle => 'Onde você está';

  @override
  String get guideChronicleOverviewBody =>
      'A história até aqui reunida — turnos recentes, fios em aberto e o contorno do momento em que você está.';

  @override
  String get guideChronicleStoryBody =>
      'Cada turno em ordem, da primeira linha até a última.';

  @override
  String get guideChroniclePeopleBody =>
      'Todo mundo que a história já encontrou, como estão com você e as promessas e dívidas que ainda pendem entre vocês.';

  @override
  String get guideChronicleWorldBody =>
      'Os lugares por onde você passou e os dias vividos. O mundo mantém o próprio calendário, e o tempo corre quer você se mova ou não.';

  @override
  String get guideChronicleArchiveTitle => 'O arquivo';

  @override
  String get guideChronicleArchiveBody =>
      'Cada eco que o mundo guardou — a memória bruta por trás de tudo o mais aqui.';

  @override
  String get guideChronicleBondsThreadsTitle => 'Laços e fios';

  @override
  String get guideChronicleBondsThreadsBody =>
      'Laços mostram como as pessoas estão com você. Fios são o que segue em aberto entre vocês — uma promessa feita, uma dívida não paga, uma pergunta sem resposta.';

  @override
  String get guideChroniclePlacesDaysTitle => 'Lugares e dias';

  @override
  String get guideChroniclePlacesDaysBody =>
      'Lugares guarda o terreno que você já percorreu. O almanaque guarda o tempo — aqui as estações mudam mesmo quando você para.';

  @override
  String get guideInkTitle => 'Tinta da história';

  @override
  String get guideInkBody =>
      'Cada turno que o mundo narra consome uma medida de Tinta. Uma narrativa que falha nunca cobra nada. Sua reserva se renova com sua assinatura — e você pode ver quanto resta a qualquer momento.';

  @override
  String get guideHomeProgressTitle => 'Histórias em andamento';

  @override
  String get guideHomeProgressBody =>
      'Cada mundo em que você entrou espera aqui exatamente como você o deixou — a mesma hora, a mesma companhia, a mesma frase inacabada.';

  @override
  String get guideHomeEmptyTitle => 'Nada ainda';

  @override
  String get guideHomeEmptyBody =>
      'Suas histórias vão se reunir aqui — cada uma guardando sua própria hora, sua companhia, sua frase inacabada. Você ainda não começou nenhuma. As prateleiras ficam em Explorar.';

  @override
  String get guideMyWorldsTitle => 'A Forja';

  @override
  String get guideMyWorldsBody =>
      'Crie um mundo só seu — suas regras, seu elenco, seu tom. Mantenha-o privado ou solte-o para que outras pessoas vivam nele.';

  @override
  String get guidePersonasTitle => 'Máscaras';

  @override
  String get guidePersonasBody =>
      'Uma persona é quem você é ao atravessar — um nome, um passado, um jeito de ser. Guarde várias e escolha uma para cada história.';

  @override
  String get guideChatsTitle => 'Vozes no salão';

  @override
  String get guideChatsBody =>
      'Estas salas nunca ficam em silêncio. As pessoas aqui falam entre si, com você e com quem quer que passe pela porta.';

  @override
  String get guideSpokenLineTitle => 'Palavras faladas';

  @override
  String get guideSpokenLineBody =>
      'As falas ditas em voz alta vêm marcadas abaixo. Escolha uma para ouvi-la na voz de quem fala — demore-se nela para vê-la ser dita.';

  @override
  String get guidePlayMediaTitle => 'Imagem e vídeo';

  @override
  String get guidePlayMediaBody =>
      'Pinte qualquer momento da história ou filme-o como uma cena curta. Cada criação fica guardada entre suas Lembranças.';

  @override
  String get guideKeepsakesBody =>
      'Cada imagem, vídeo e rosto que suas histórias criaram, reunidos em um só lugar. Abra um e você volta ao momento de onde ele veio.';

  @override
  String get guideKeepsakesShelvesTitle => 'Prateleiras';

  @override
  String get guideKeepsakesShelvesBody =>
      'Imagens, vídeos e rostos, cada um na sua prateleira.';

  @override
  String get guideExploreGenresBody =>
      'Cada prateleira guarda um tipo de história. Busque apenas mundos, apenas almas ou apenas as vozes de que você mais gosta.';

  @override
  String get guideNavChatsTitle => 'Salas que respondem';

  @override
  String get guideNavChatsBody =>
      'Além dos seus mundos há salas cheias de pessoas que conversam entre si — e com você.';

  @override
  String get guideGroupPreviewTitle => 'Quem você vai encontrar';

  @override
  String get guideGroupPreviewBody =>
      'Cada pessoa tem seu próprio gênio e seus motivos para falar. Nem todas vão responder de uma vez.';

  @override
  String get guideGroupRoomSpeakTitle => 'Fale com a sala';

  @override
  String get guideGroupRoomSpeakBody =>
      'Diga algo e alguém vai responder. Chame alguém com @ e essa pessoa responderá.';

  @override
  String get guideGroupRoomFacesTitle => 'Rostos à mesa';

  @override
  String get guideGroupRoomFacesBody =>
      'Abra qualquer rosto para ver o que sente por você ou para conversar a sós.';

  @override
  String get guideGroupIdeasTitle => 'Uma palavra à mão';

  @override
  String get guideGroupIdeasBody =>
      'Quando nada vier à mente, algumas aberturas esperam logo acima da sua linha.';

  @override
  String get guideGroupHoldTitle => 'Guardando o momento';

  @override
  String get guideGroupHoldBody =>
      'Segure qualquer fala para guardar suas palavras, denunciá-la ou devolver a sala àquele momento.';

  @override
  String get guideGroupDirectTitle => 'Entre vocês';

  @override
  String get guideGroupDirectBody =>
      'O que é dito aqui fica aqui. As outras pessoas não vão ouvir.';

  @override
  String get guideGroupActionsTitle => 'Agir, não dizer';

  @override
  String get guideGroupActionsBody =>
      'Alguns momentos pedem algo feito em vez de dito.';

  @override
  String get guideNotificationsTitle => 'Notícias de longe';

  @override
  String get guideNotificationsBody =>
      'Quando alguém escreve enquanto você está fora, o recado espera aqui.';

  @override
  String get styleFamilyModernEveryday => 'Moderno e cotidiano';

  @override
  String get styleFamilyEpicAdventure => 'Épico e aventura';

  @override
  String get styleFamilyAtmosphericDark => 'Atmosférico e sombrio';

  @override
  String get styleFamilyRomanceCharged => 'Romance e tensão';

  @override
  String get styleFamilyCozyPlayful => 'Aconchegante e leve';

  @override
  String get styleDefaultLabel => 'Padrão';

  @override
  String get styleDefaultBlurb =>
      'Neutro — deixe o mundo escolher a própria voz.';

  @override
  String get styleModernCasualLabel => 'Moderno casual';

  @override
  String get styleModernCasualBlurb =>
      'Atual e espontâneo — do jeito que as pessoas falam de verdade.';

  @override
  String get styleAnimeLabel => 'Anime / Expressivo';

  @override
  String get styleAnimeBlurb =>
      'Vibrante, intenso nas emoções e guiado pelos personagens.';

  @override
  String get styleTsundereLabel => 'Tsundere';

  @override
  String get styleTsundereBlurb =>
      'Morde e assopra: espinhos por fora, carinho escondido por dentro.';

  @override
  String get styleRomcomLabel => 'Comédia romântica';

  @override
  String get styleRomcomBlurb =>
      'Diálogos calorosos, espirituosos e cheios de flerte.';

  @override
  String get styleFlirtyLabel => 'Flerte / Sensual';

  @override
  String get styleFlirtyBlurb => 'Tensão sensual, clima carregado e desejo.';

  @override
  String get styleNoirLabel => 'Noir';

  @override
  String get styleNoirBlurb => 'Sombrio, seco e cínico — sombras e arestas.';

  @override
  String get styleSliceOfLifeLabel => 'Cotidiano';

  @override
  String get styleSliceOfLifeBlurb =>
      'Aconchegante, pé no chão e cheio de momentos simples.';

  @override
  String get styleWhimsicalLabel => 'Lúdico';

  @override
  String get styleWhimsicalBlurb =>
      'Divertido, imaginativo e com um toque de magia.';

  @override
  String get styleEpicFantasyLabel => 'Fantasia épica';

  @override
  String get styleEpicFantasyBlurb => 'Grandioso, mítico e de alta fantasia.';

  @override
  String get styleGrimdarkLabel => 'Grimdark';

  @override
  String get styleGrimdarkBlurb =>
      'Áspero, brutal, moralmente cinzento e sem piedade.';

  @override
  String get styleYandereLabel => 'Yandere';

  @override
  String get styleYandereBlurb =>
      'Docemente obsessivo — devoção terna com um fio perigoso.';

  @override
  String get styleDarkRomanceLabel => 'Romance sombrio';

  @override
  String get styleDarkRomanceBlurb =>
      'Perigoso, magnético e moralmente cinzento — o amor que você não deveria querer.';

  @override
  String get styleShonenLabel => 'Shōnen / Ação';

  @override
  String get styleShonenBlurb =>
      'Energia explosiva de anime de batalha — garra, rivalidade e nunca desistir.';

  @override
  String get styleCyberpunkLabel => 'Cyberpunk';

  @override
  String get styleCyberpunkBlurb =>
      'Encharcado de neon, alta tecnologia e submundo — chuva no cromo e megacorporações.';

  @override
  String get styleKdramaLabel => 'K-Drama';

  @override
  String get styleKdramaBlurb =>
      'Romance lento e delicado — saudade apertada e sentimentos grandes demais para dizer.';

  @override
  String get styleCozyComfortLabel => 'Aconchego';

  @override
  String get styleCozyComfortBlurb =>
      'Caloroso, gentil e seguro — um refúgio tranquilo para descansar.';

  @override
  String get styleDarkAcademiaLabel => 'Dark academia';

  @override
  String get styleDarkAcademiaBlurb =>
      'Gótico e intelectual — bibliotecas à luz de velas e segredos antigos.';

  @override
  String get styleRegencyLabel => 'Romance de época';

  @override
  String get styleRegencyBlurb =>
      'Cortês e arrebatador — salões de baile, sagacidade e desejo sob as boas maneiras.';

  @override
  String get styleHorrorLabel => 'Terror / Suspense';

  @override
  String get styleHorrorBlurb =>
      'Sinistro e sufocante — algo errado no comum, pavor no escuro.';

  @override
  String get styleLitrpgLabel => 'LitRPG / Sistema';

  @override
  String get styleLitrpgBlurb =>
      'Progressão em estilo jogo — atributos, habilidades, níveis e missões.';

  @override
  String get styleChaoticComedyLabel => 'Comédia caótica';

  @override
  String get styleChaoticComedyBlurb =>
      'Sem freio, rápida e absurda — energia travessa que ainda faz a trama andar.';

  @override
  String get toneModernLabel => 'Moderno natural';

  @override
  String get toneModernBlurb => 'Atual, direto e emocionalmente verdadeiro.';

  @override
  String get toneCinematicLabel => 'Cinematográfico';

  @override
  String get toneCinematicBlurb =>
      'Visual, vívido e preciso — como uma grande cena na tela.';

  @override
  String get toneLiteraryLabel => 'Literário';

  @override
  String get toneLiteraryBlurb => 'Evocativo e lapidado, sem exageros.';

  @override
  String get toneTenseLabel => 'Tenso';

  @override
  String get toneTenseBlurb => 'Enxuto, afiado e cheio de suspense.';

  @override
  String get toneWarmLabel => 'Caloroso';

  @override
  String get toneWarmBlurb => 'Humano, íntimo e delicadamente terno.';

  @override
  String get toneWryLabel => 'Irônico';

  @override
  String get toneWryBlurb => 'Humor seco e atual, com uma pitada de acidez.';

  @override
  String get toneFormalPeriodLabel => 'Formal e de época';

  @override
  String get toneFormalPeriodBlurb => 'Pausado, elegante e mais cerimonioso.';

  @override
  String get chatModeFreePlayLabel => 'Jogo livre';

  @override
  String get chatModeFreePlayBlurb => 'Versátil — segue o seu ritmo.';

  @override
  String get chatModeSagaLabel => 'Saga';

  @override
  String get chatModeSagaBlurb =>
      'Ritmo de trama — eventos, riscos e reviravoltas.';

  @override
  String get chatModeSlowBurnLabel => 'Fogo lento';

  @override
  String get chatModeSlowBurnBlurb => 'A proximidade cresce aos poucos.';

  @override
  String get chatModeGroundedLabel => 'Pé no chão';

  @override
  String get chatModeGroundedBlurb => 'Natural e presente — sem exageros.';

  @override
  String get chatModeComposedLabel => 'Sereno';

  @override
  String get chatModeComposedBlurb => 'Calmo, comedido e contido.';

  @override
  String get chatModeArdentLabel => 'Ardente';

  @override
  String get chatModeArdentBlurb =>
      'Apaixonado e intenso — o clima esquenta rápido.';

  @override
  String get chatModeLengthShort => 'Curta';

  @override
  String get chatModeLengthMedium => 'Média';

  @override
  String get chatModeLengthLong => 'Longa';

  @override
  String get sceneMomentDialogue => 'Palavras trocadas';

  @override
  String get sceneMomentCombat => 'Golpes trocados';

  @override
  String get sceneMomentRomantic => 'Um momento terno';

  @override
  String get sceneMomentIntimate => 'Uma hora a sós';

  @override
  String get sceneMomentExploration => 'Caminho percorrido';

  @override
  String get sceneMomentExistential => 'Um acerto de contas difícil';

  @override
  String get sceneMomentCosmic => 'Algo imenso';

  @override
  String get sceneMomentMundane => 'Uma hora comum';

  @override
  String get sceneMomentFallback => 'Um momento';

  @override
  String get sharedNavRealms => 'Reinos';

  @override
  String get sharedCreateForgeWorldTitle => 'Forjar um mundo';

  @override
  String get sharedCreateForgeWorldSubtitle =>
      'Um cenário completo de RPG — história, cenas, elenco e uma narração ou personagem principal.';

  @override
  String get sharedCreateCharacterTitle => 'Criar um personagem';

  @override
  String get sharedCreateCharacterSubtitle =>
      'Uma história centrada em um personagem — uma companhia principal; o resto do elenco surge com o tempo.';

  @override
  String get sharedCreatePersonaTitle => 'Criar uma persona';

  @override
  String get sharedCreatePersonaSubtitle =>
      'Uma identidade salva — quem você é ao entrar em uma história.';

  @override
  String get sharedAgeConfirmTitle => 'Antes de continuar';

  @override
  String get sharedAgeConfirmBody =>
      'Temas adultos são apenas para maiores de 18 anos.';

  @override
  String get sharedAgeConfirmButton => 'Tenho 18 anos ou mais';

  @override
  String get sharedTopBarProfileTooltip => 'Perfil';

  @override
  String get sharedInkUnlimitedSemantic => 'Tinta da história ilimitada';

  @override
  String get sharedInkBalanceSemantic => 'Saldo de Tinta da história';

  @override
  String sharedInkCountSemantic(int balance) {
    return '$balance de Tinta da história';
  }

  @override
  String get sharedInkMembershipTooltip =>
      'Tinta da história · abrir assinatura';

  @override
  String get sharedDialCodeTitle => 'Escolha seu reino';

  @override
  String get sharedDialCodeSearchHint => 'Buscar país ou código';

  @override
  String get sharedReadMore => 'Ler mais';

  @override
  String get sharedShowLess => 'Mostrar menos';

  @override
  String get sharedOpeningStageGate => 'Abrindo o portal…';

  @override
  String get sharedOpeningStageStirs => 'O mundo desperta…';

  @override
  String get sharedOpeningStageWaiting => 'Sua história está esperando…';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String settingsAppVersion(String version) {
    return 'Everlore v$version';
  }

  @override
  String get settingsSectionReminders => 'Lembretes';

  @override
  String get settingsSectionPrivacy => 'Privacidade';

  @override
  String get settingsSectionAccount => 'Conta';

  @override
  String get settingsBlockedContentRow => 'Conteúdo bloqueado';

  @override
  String get settingsDeleteAccountRow => 'Excluir conta';

  @override
  String get settingsDeletingAccountRow => 'Excluindo sua conta…';

  @override
  String get settingsMatureEnabledNotice =>
      'Conteúdo adulto ativado para mundos compatíveis.';

  @override
  String get settingsMatureDisabledNotice => 'Conteúdo adulto desativado.';

  @override
  String get settingsPreferenceUpdateError =>
      'Não foi possível atualizar essa preferência. Tente novamente.';

  @override
  String get settingsDeleteAccountDialogTitle => 'Excluir sua conta?';

  @override
  String get settingsDeleteAccountDialogBody =>
      'Isso exclui permanentemente seu perfil, todos os seus reinos e conversas, e qualquer mundo que você criou. Essa ação não pode ser desfeita.';

  @override
  String get settingsAccountDeletedNotice => 'Sua conta foi excluída.';

  @override
  String get settingsDeleteAccountError =>
      'Sua conta não foi excluída. Tente novamente.';

  @override
  String get settingsAllowNotificationsNotice =>
      'Permita notificações para o Everlore e depois ative esta opção.';

  @override
  String get settingsStoryRemindersTitle => 'Lembretes de história';

  @override
  String get settingsStoryRemindersSubtitle =>
      'Um aviso suave quando uma história estiver esperando.';

  @override
  String get settingsMessagesTitle => 'Mensagens das suas histórias';

  @override
  String get settingsMessagesSubtitle =>
      'Quando alguém escreve para você ou uma história avança enquanto você está fora.';

  @override
  String get settingsShareUsageTitle =>
      'Compartilhar relatórios de uso e falhas';

  @override
  String get settingsShareUsageSubtitle =>
      'Ajuda a encontrar e corrigir problemas. Nunca inclui o que você escreve.';

  @override
  String get profileOpeningLoader => 'Abrindo seu perfil';

  @override
  String get profileOneMomentLoader => 'Um momento';

  @override
  String get profileDefaultName => 'Viajante';

  @override
  String get profileNameUpdatedNotice => 'Nome atualizado.';

  @override
  String get profileSaveNameError =>
      'Não foi possível salvar esse nome. Tente novamente.';

  @override
  String get profileInterestsUpdatedNotice => 'Interesses atualizados.';

  @override
  String get profileSaveInterestsError =>
      'Não foi possível salvar seus interesses. Tente novamente.';

  @override
  String get profileYourPersonasRow => 'Suas personas';

  @override
  String get profileYourWorldsRow => 'Seus mundos';

  @override
  String get profileGuestKeepStoryBody =>
      'Entre para salvar tudo o que você fez e jogar em qualquer dispositivo.';

  @override
  String get profileSignInButton => 'Entrar';

  @override
  String get profileSignOutButton => 'Sair';

  @override
  String get profileOrDivider => 'ou';

  @override
  String get profileContinueWithGoogle => 'Continuar com o Google';

  @override
  String get profileSigningIn => 'Entrando…';

  @override
  String get profileGoogleUnavailable =>
      'O login com o Google não está disponível no momento.';

  @override
  String get profileGoogleSignInError =>
      'Não foi possível entrar com o Google. Tente novamente.';

  @override
  String get profileSignInGuestTitle => 'Guarde sua história';

  @override
  String get profileSignInTitle => 'Cruze o limiar';

  @override
  String get profileSignInGuestSubtitle =>
      'Entre para salvar tudo o que você fez e continuar jogando de qualquer dispositivo.';

  @override
  String get profileSignInSubtitle =>
      'Entre para voltar aos seus reinos e continuar sua história.';

  @override
  String profileCodeSentNotice(String phone) {
    return 'Um código de verificação foi enviado para $phone';
  }

  @override
  String get profileSendCodeError =>
      'Não foi possível enviar o código. Tente novamente.';

  @override
  String get profileVerifyCodeError =>
      'Não foi possível verificar o código. Tente novamente.';

  @override
  String profileTryAgainIn(String time) {
    return 'Tente novamente em $time';
  }

  @override
  String get profileSendCodeButton => 'Enviar código';

  @override
  String get profileSendingCode => 'Enviando código…';

  @override
  String get profileEnterCodePrompt => 'Digite o código que enviamos.';

  @override
  String get profileChangeAction => 'Alterar';

  @override
  String get profileSendNewCodeButton => 'Enviar novo código';

  @override
  String get profileEnterRealmButton => 'Entrar no reino';

  @override
  String get profileCheckingCode => 'Verificando…';

  @override
  String profileResendCodeIn(String time) {
    return 'Reenviar código em $time';
  }

  @override
  String get profileResendCode => 'Reenviar código';

  @override
  String get profileInterestsTitle => 'Seus interesses';

  @override
  String get profileInterestsEmptySubtitle =>
      'Escolha os tipos de história que você ama e mostraremos esses reinos primeiro.';

  @override
  String get profileInterestsFilledSubtitle =>
      'Reinos nesses estilos aparecem primeiro.';

  @override
  String get profileSaveInterestsButton => 'Salvar interesses';

  @override
  String get profileChooseAtLeastOne => 'Escolha pelo menos um';

  @override
  String get profileInterestsSheetTitle => 'Que mundos chamam por você?';

  @override
  String get profileInterestsSheetSubtitle =>
      'Toque para adicionar ou remover. Vamos mostrar os reinos correspondentes primeiro.';

  @override
  String get membershipTitle => 'Assinatura e Tinta';

  @override
  String get membershipLoadError =>
      'Não foi possível abrir as assinaturas agora.';

  @override
  String get membershipTierFree => 'GRATUITO';

  @override
  String get membershipTierPremium => 'PREMIUM';

  @override
  String get membershipTierCreator => 'CRIADOR';

  @override
  String get membershipPromoHeader => 'ENQUANTO A TINTA FLUI LIVRE';

  @override
  String get membershipPromoStoriesTitle => 'Cada história, sem contar';

  @override
  String get membershipPromoStoriesDesc => 'Escreva quantos turnos quiser.';

  @override
  String get membershipPromoForgeTitle => 'Forje seus próprios mundos';

  @override
  String get membershipPromoForgeDesc =>
      'Crie mundos e personagens, qualquer que seja sua assinatura.';

  @override
  String get membershipPromoArtTitle => 'Retratos e rascunhos, grátis';

  @override
  String get membershipPromoArtDesc =>
      'Capas e rascunhos de história não gastam Tinta.';

  @override
  String get membershipPromoFootnote =>
      'As assinaturas voltam quando a promoção terminar. Tudo o que você escrever agora continua sendo seu.';

  @override
  String get membershipSectionPlans => 'ASSINATURAS';

  @override
  String get membershipPlanPremiumTitle => 'Premium';

  @override
  String get membershipPlanPremiumDesc =>
      '3.000 de Tinta por mês · jogo diário generoso · acesso à forja';

  @override
  String get membershipPlanCreatorTitle => 'Criador';

  @override
  String get membershipPlanCreatorDesc =>
      '6.000 de Tinta por mês · limite maior na forja · publique mundos';

  @override
  String get membershipSectionAddInk => 'ADICIONAR TINTA';

  @override
  String get membershipPackSmallTitle => 'Recarga pequena';

  @override
  String get membershipPackPopularTitle => 'Mais popular';

  @override
  String get membershipPackDeepTitle => 'Reservas profundas';

  @override
  String get membershipPackDescription =>
      'Uma recarga avulsa de Tinta da história.';

  @override
  String get membershipRefillsUnavailable =>
      'As recargas de Tinta ainda não estão disponíveis. Seu saldo e tudo o que você escreveu continuam exatamente como estão.';

  @override
  String get membershipYourStoryInkHeader => 'SUA TINTA DA HISTÓRIA';

  @override
  String get membershipUnlimitedInk => 'Tinta ilimitada';

  @override
  String membershipInkBalance(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted de Tinta',
      one: '$formatted de Tinta',
    );
    return '$_temp0';
  }

  @override
  String get membershipUnlimitedSubtitle =>
      'Escreva o quanto quiser — por tempo limitado.';

  @override
  String membershipBalanceSubtitle(String tier) {
    return '$tier · Turnos comuns custam 1 de Tinta. Um turno que falha nunca consome Tinta.';
  }

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get notificationsMarkAllRead => 'Marcar lidas';

  @override
  String get notificationsLoadError =>
      'Não foi possível carregar as notificações.';

  @override
  String get notificationsEmpty => 'Nada aconteceu enquanto você esteve fora.';

  @override
  String get notificationsSectionToday => 'Hoje';

  @override
  String get notificationsSectionEarlier => 'Anteriores';

  @override
  String notificationsTimeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
      zero: '0 min',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h',
      one: '1h',
      zero: '0h',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTimeYesterday => 'Ontem';

  @override
  String notificationsTimeMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String notificationsTimeShortDate(int month, int day, int year) {
    return '$day/$month/$year';
  }

  @override
  String get moderationLoadBlocksError =>
      'Não foi possível carregar seu conteúdo bloqueado.';

  @override
  String moderationCreatorUnblockedNotice(String name) {
    return 'Você desbloqueou $name. Os mundos dessa pessoa voltaram.';
  }

  @override
  String moderationWorldUnblockedNotice(String title) {
    return '$title está visível novamente.';
  }

  @override
  String get moderationUndoError =>
      'Não foi possível desfazer. Tente novamente.';

  @override
  String get moderationLoadingBlocks => 'Carregando seus bloqueios';

  @override
  String get moderationOfflineEyebrow => 'SEM CONEXÃO';

  @override
  String get moderationLoadBlocksTitle =>
      'Não foi possível carregar seus bloqueios';

  @override
  String get moderationEmptyEyebrow => 'TUDO EM ORDEM';

  @override
  String get moderationEmptyTitle => 'Nada está bloqueado';

  @override
  String get moderationEmptyMessage =>
      'Mundos e criadores que você ocultar aparecerão aqui, para que você possa trazê-los de volta quando quiser.';

  @override
  String get moderationBlocksPrivacyNote =>
      'Isso afeta apenas o que você vê. Ninguém recebe aviso de bloqueio.';

  @override
  String get moderationBlockedCreatorsHeader => 'CRIADORES BLOQUEADOS';

  @override
  String get moderationBlockedCreatorSubtitle =>
      'Todos os mundos publicados por esta conta ficam ocultos';

  @override
  String get moderationHiddenWorldsHeader => 'MUNDOS OCULTOS';

  @override
  String get moderationHiddenWorldSubtitle => 'Oculto do Explorar e da busca';

  @override
  String get moderationUndoAction => 'Desfazer';

  @override
  String get moderationGenericError => 'Algo deu errado. Tente novamente.';

  @override
  String get moderationReportWorldTitle => 'Denunciar este mundo';

  @override
  String get moderationReportWorldSubtitle =>
      'Avise-nos se ele viola as regras. Privado e anônimo.';

  @override
  String get moderationHideWorldTitle => 'Ocultar este mundo';

  @override
  String get moderationHideWorldSubtitle =>
      'Remova-o do Explorar e dos seus resultados de busca.';

  @override
  String get moderationWorldHiddenNotice =>
      'Oculto. Você não verá mais este mundo.';

  @override
  String get moderationBlockCreatorTitle => 'Bloquear esta conta';

  @override
  String get moderationBlockCreatorSubtitle =>
      'Oculte todos os mundos desta conta, agora e no futuro.';

  @override
  String get moderationCreatorBlockedNotice =>
      'Conta bloqueada. Os mundos dessa pessoa estão ocultos.';

  @override
  String get moderationActionsFootnote =>
      'Ocultar e bloquear afetam apenas o que você vê. Gerencie quando quiser em Perfil → Conteúdo bloqueado.';

  @override
  String get moderationReportSentNotice =>
      'Denúncia enviada. Nossa equipe vai analisar.';

  @override
  String get moderationReportSendError =>
      'Não foi possível enviar a denúncia. Verifique sua conexão e tente novamente.';

  @override
  String get moderationReportMessageTitle => 'Denunciar esta mensagem';

  @override
  String get moderationReportPictureTitle => 'Denunciar esta imagem';

  @override
  String get moderationReportCreatorTitle => 'Denunciar esta conta';

  @override
  String get moderationReportMessageBlurb =>
      'As denúncias são privadas, e nós lemos todas.';

  @override
  String get moderationReportWorldBlurb =>
      'As denúncias são privadas — quem criou nunca fica sabendo quem denunciou. Tudo o que infringir nossas regras é removido.';

  @override
  String get moderationReportDetailsRequiredHeader => 'QUAL É O PROBLEMA?';

  @override
  String get moderationReportDetailsOptionalHeader =>
      'ALGO A ACRESCENTAR? (OPCIONAL)';

  @override
  String get moderationReportDetailsRequiredHint =>
      'Descreva o problema para podermos agir.';

  @override
  String get moderationReportDetailsOptionalHint =>
      'Adicione detalhes que ajudem nossa análise.';

  @override
  String get moderationSendReportButton => 'ENVIAR DENÚNCIA';

  @override
  String get moderationReasonMinorSafetyLabel =>
      'Conteúdo sexual envolvendo menores';

  @override
  String get moderationReasonMinorSafetyBlurb =>
      'Qualquer pessoa descrita ou retratada como menor de 18 anos em situação sexual.';

  @override
  String get moderationReasonNonConsensualLabel =>
      'Conteúdo sexual não consensual';

  @override
  String get moderationReasonNonConsensualBlurb =>
      'Conteúdo sexual que ignora ou viola o consentimento.';

  @override
  String get moderationReasonHarassmentLabel => 'Assédio ou discurso de ódio';

  @override
  String get moderationReasonHarassmentBlurb =>
      'Ataques a uma pessoa ou grupo, ofensas ou abuso direcionado.';

  @override
  String get moderationReasonViolenceLabel => 'Violência ou ameaças';

  @override
  String get moderationReasonViolenceBlurb =>
      'Ameaças a pessoas reais ou conteúdo que exalta violência real.';

  @override
  String get moderationReasonSelfHarmLabel => 'Automutilação ou suicídio';

  @override
  String get moderationReasonSelfHarmBlurb =>
      'Conteúdo que incentiva alguém a se machucar.';

  @override
  String get moderationReasonIllegalLabel => 'Conteúdo ilegal';

  @override
  String get moderationReasonIllegalBlurb =>
      'Conteúdo que viola a lei onde você ou outras pessoas vivem.';

  @override
  String get moderationReasonSpamLabel => 'Spam ou enganoso';

  @override
  String get moderationReasonSpamBlurb =>
      'Anúncios, golpes ou um mundo que não é o que diz ser.';

  @override
  String get moderationReasonOtherLabel => 'Outro motivo';

  @override
  String get moderationReasonOtherBlurb =>
      'Conte o que há de errado com suas próprias palavras.';

  @override
  String get homeLoadRealmsError => 'Não foi possível carregar seus reinos.';

  @override
  String get homeLoadMoreRealmsError =>
      'Não foi possível carregar mais reinos.';

  @override
  String get homeOpenRealmError => 'Não foi possível abrir esse reino.';

  @override
  String get homeArchiveRealmError => 'Não foi possível arquivar esse reino.';

  @override
  String get homeDeleteRealmError => 'Não foi possível excluir esse reino.';

  @override
  String get playQueuedRewindSettling =>
      'A história ainda está voltando — sua mensagem está na fila.';

  @override
  String get playQueuedPreviousTurn =>
      'Terminando o turno anterior — sua mensagem está na fila.';

  @override
  String get playGatheringScene => 'Reunindo a cena…';

  @override
  String get playWorldStumbled => 'O mundo tropeçou — tentando de novo…';

  @override
  String get playReconnectingScene => 'Reconectando esta cena…';

  @override
  String get playReplayFailed => 'Não foi possível repetir esta resposta.';

  @override
  String get playSceneNotSaved =>
      'Não foi possível salvar esta cena. Tente novamente.';

  @override
  String get playSceneNotStarted =>
      'Não foi possível iniciar a cena. Tente novamente.';

  @override
  String get playMomentUnseen => 'Este momento fica sem imagem.';

  @override
  String get playMediaPictureFailed => 'Não foi possível criar esta imagem.';

  @override
  String get playMediaFilmFailed => 'Não foi possível criar este filme.';

  @override
  String get playMediaVoiceFailed => 'Não foi possível reproduzir esta voz.';

  @override
  String get playSignInToLoad => 'Entre na sua conta para carregar este mundo.';

  @override
  String get playSaveRelationshipError =>
      'Não foi possível salvar o relacionamento.';

  @override
  String get playSaveCharacterError =>
      'Não foi possível salvar as mudanças do personagem.';

  @override
  String get playUpdateDetailError =>
      'Não foi possível atualizar o detalhe da história.';

  @override
  String get playReuseProtagonistError =>
      'Não foi possível reutilizar esse protagonista.';

  @override
  String get playTrackCharacterError =>
      'Não foi possível acompanhar este personagem. Tente novamente.';

  @override
  String get playUpdateSettingsError =>
      'Não foi possível atualizar os ajustes. Tente novamente.';

  @override
  String get playResetError =>
      'Não foi possível reiniciar esta história. Tente novamente.';

  @override
  String get playRewindConfirmError =>
      'Não foi possível confirmar a volta da história. Reconectando à sua história…';

  @override
  String get playSaveEditError =>
      'Não foi possível salvar a edição. Tente novamente.';

  @override
  String get playReplayTimedOut =>
      'A repetição demorou demais. Tente novamente.';

  @override
  String get playLostConnectionUnsaved =>
      'A conexão caiu antes de a cena ser salva. Tente novamente.';

  @override
  String get playQueuedUntilReconnect =>
      'Sua mensagem está na fila até a história reconectar.';

  @override
  String get playSendingWhenSettles => 'Enviando quando esta cena terminar…';

  @override
  String get forgeRestMessage =>
      'A forja precisa descansar — só 5 mundos podem ser criados por dia.';

  @override
  String get forgeMembershipMessage =>
      'Só quem tem o plano Premium ou Criador pode forjar mundos.';

  @override
  String get forgeSessionFadedContinue =>
      'Sua sessão expirou. Entre para continuar.';

  @override
  String get forgeSessionFadedAgain =>
      'Sua sessão expirou. Entre de novo para continuar.';

  @override
  String get forgeAlreadyReleased => 'Este mundo já foi liberado para o reino.';

  @override
  String get forgeFlickered =>
      'A forja arcana falhou por um instante. Tente novamente.';

  @override
  String get forgeDraftNeedsPremium =>
      'Criar um rascunho de mundo para você exige o plano Premium ou Criador.';

  @override
  String get creatorTooManyDrafts =>
      'Rascunhos demais — tente de novo em instantes.';

  @override
  String get forgeDraftFailed =>
      'Não foi possível criar o rascunho do mundo. Tente novamente.';

  @override
  String get creatorImageNeedsPremium =>
      'Enviar e gerar imagens exige o plano Premium ou Criador.';

  @override
  String get creatorTooManyImages =>
      'Pedidos de imagem demais — tente de novo em instantes.';

  @override
  String get creatorImageFailed =>
      'Não foi possível processar a imagem. Tente novamente.';

  @override
  String get forgeNeedsVitalForce =>
      'Defina pelo menos uma Força Vital — quem aventura precisa de atributos mensuráveis.';

  @override
  String get forgeVitalForceNeedsDescription =>
      'Cada Força Vital precisa de uma descrição.';

  @override
  String get characterDraftNeedsPremium =>
      'Criar um rascunho de personagem para você exige o plano Premium ou Criador.';

  @override
  String get characterDraftFailed =>
      'Não foi possível criar o rascunho do personagem. Tente novamente.';

  @override
  String get characterNeedsBasics =>
      'Dê ao seu personagem um nome, uma frase de apresentação e uma personalidade.';

  @override
  String get characterCreateNeedsPremium =>
      'Criar personagens exige uma conta Premium ou Criador.';

  @override
  String get characterCreateTooMany =>
      'Criações demais por enquanto — tente de novo mais tarde.';

  @override
  String get characterCreateFailed =>
      'Algo deu errado ao criar seu personagem. Tente novamente.';

  @override
  String get forgePresetHealthDescription =>
      'Quanto dano você aguenta antes de cair.';

  @override
  String get forgePresetManaDescription => 'A magia que ainda resta para usar.';

  @override
  String get forgePresetSanityDescription =>
      'O quanto sua mente se mantém firme.';

  @override
  String get forgePresetHonourDescription =>
      'Como os outros julgam sua palavra e seus atos.';

  @override
  String get forgePresetGoldDescription => 'As moedas que você carrega.';

  @override
  String get forgePresetStrengthDescription => 'Sua força física bruta.';

  @override
  String get errorConnectivity =>
      'Não foi possível conectar ao Everlore. Verifique sua conexão e tente novamente.';

  @override
  String get pushChannelName => 'Mensagens';

  @override
  String get pushChannelDescription => 'Mensagens das pessoas dos seus chats.';

  @override
  String get reminderChannelDescription =>
      'Um aviso suave quando sua história estiver esperando.';

  @override
  String get notificationFilmGone => 'Esse filme não está mais lá.';

  @override
  String get notificationStoryGone => 'Essa história não está mais lá.';

  @override
  String playTravelFromTo(String origin, String destination) {
    return 'Viajou de $origin para $destination';
  }

  @override
  String playTravelTo(String destination) {
    return 'Viajou para $destination';
  }

  @override
  String playTravelDeparted(String origin) {
    return 'Partiu de $origin';
  }

  @override
  String get reminderBody1 => 'Sua história está esperando onde você parou.';

  @override
  String get reminderBody2 => 'A história não seguiu em frente sem você.';

  @override
  String get reminderBody3 => 'Seu lugar na história continua guardado.';

  @override
  String get membershipStoreUnreachable =>
      'Não foi possível conectar à loja. Tente de novo em instantes.';

  @override
  String get membershipStoreCouldNotFinish =>
      'A loja não conseguiu concluir esta compra.';

  @override
  String get membershipStoreCouldNotConfirm =>
      'Ainda não conseguimos confirmar esta compra. Ela será restaurada com segurança quando você reabrir o Everlore.';

  @override
  String get membershipStoreCouldNotStart =>
      'A loja não conseguiu iniciar esta compra.';

  @override
  String get moderationUnknownCreator => 'Conta desconhecida';

  @override
  String get moderationUntitledWorld => 'Mundo sem título';

  @override
  String get sceneTagDialogue => 'Diálogo';

  @override
  String get sceneTagCombat => 'Combate';

  @override
  String get sceneTagRomantic => 'Romântico';

  @override
  String get sceneTagIntimate => 'Íntimo';

  @override
  String get sceneTagExploration => 'Exploração';

  @override
  String get sceneTagExistential => 'Existencial';

  @override
  String get sceneTagCosmic => 'Cósmico';

  @override
  String get sceneTagMundane => 'Cotidiano';

  @override
  String get timeAdvanceHours => 'algumas horas';

  @override
  String get timeAdvanceDay => 'um dia';

  @override
  String get timeAdvanceDays => 'alguns dias';

  @override
  String get timeAdvanceSeason => 'uma estação';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreEpic => 'Épico';

  @override
  String get genreDark => 'Sombrio';

  @override
  String get genreHorror => 'Terror';

  @override
  String get genreModern => 'Moderno';

  @override
  String get genreCozy => 'Aconchegante';

  @override
  String get notificationsBodyFilmReady => 'Seu vídeo está pronto';

  @override
  String notificationsBodyReplied(String name) {
    return '$name respondeu';
  }

  @override
  String get notificationsBodyStoryMovedOn => 'Sua história seguiu em frente';

  @override
  String notificationsBodyMessage(String name) {
    return '$name te mandou uma mensagem';
  }

  @override
  String notificationsBodyPicture(String name) {
    return '$name te mandou uma foto';
  }

  @override
  String get errorStoryBusy =>
      'Sua história está ocupada agora. Tente de novo em instantes.';

  @override
  String get errorTryShortly =>
      'Isso precisa de um momento. Tente de novo em instantes.';

  @override
  String get errorVoicesResting => 'As vozes descansam até amanhã.';

  @override
  String get errorPainterResting => 'O pintor descansa até amanhã.';

  @override
  String get errorWorldLimit =>
      'Você já guarda o máximo de mundos que sua assinatura permite.';

  @override
  String get errorGroupNeedsFaces =>
      'Cada pessoa precisa de um rosto antes de compartilhar este grupo.';

  @override
  String get errorGroupLinesRefused =>
      'Algumas falas deste grupo não podem ser salvas. Mude-as e tente de novo.';

  @override
  String get errorNamesMustDiffer =>
      'Cada pessoa precisa de um nome diferente.';

  @override
  String get errorWorldChanged =>
      'Este mundo mudou enquanto você editava. Abra-o de novo.';

  @override
  String get errorImageInvalid =>
      'Escolha uma imagem PNG, JPEG, WebP ou HEIC de até 15 MB.';

  @override
  String get errorReportNeedsDetail =>
      'Conte o que está errado para podermos agir sobre esta denúncia.';

  @override
  String get errorReportTooLong =>
      'Os detalhes da denúncia podem ter no máximo 1000 caracteres.';

  @override
  String get errorActionLength => 'Escreva uma ação entre 1 e 4000 caracteres.';

  @override
  String get errorLineQuiet => 'Esta fala fica em silêncio.';

  @override
  String get errorMomentUnseen => 'Este momento não será mostrado.';

  @override
  String get errorLineMinor =>
      'O Everlore nunca escreve conteúdo sexual envolvendo menores de idade. Reescreva essa fala e a cena continua de onde parou.';

  @override
  String get errorLineFamily =>
      'O Everlore não escreve conteúdo sexual entre familiares. Reescreva essa fala e a cena continua de onde parou.';

  @override
  String get errorPictureMinor =>
      'O Everlore não cria imagens que sexualizem menores de idade. Mude a descrição e tente de novo.';

  @override
  String get errorPictureFamily =>
      'O Everlore não cria imagens sexuais com familiares. Mude a descrição e tente de novo.';

  @override
  String get errorPurchaseOtherAccount =>
      'Esta compra do Google Play pertence a outra conta Everlore.';

  @override
  String get errorSessionExpired =>
      'Sua sessão expirou. Entre de novo para continuar.';

  @override
  String get errorAccountBlocked => 'Esta conta está bloqueada.';

  @override
  String get errorSignInToContinue => 'Entre para continuar.';

  @override
  String get errorConfirmAge =>
      'Confirme que você tem 18 anos ou mais para permitir temas adultos.';

  @override
  String get errorCodeInvalid =>
      'Esse código não está certo. Confira e tente de novo.';

  @override
  String get errorCodeLocked => 'Tentativas demais. Envie um novo código.';

  @override
  String get errorCodeExpired => 'Esse código expirou. Envie um novo código.';

  @override
  String get errorVerifyLimited =>
      'Tentativas demais. Espere alguns minutos e envie um novo código.';

  @override
  String get errorSendLimited =>
      'Você pediu muitos códigos. Espere 10 minutos e tente de novo.';

  @override
  String get errorPhoneInvalid =>
      'Esse número não parece certo. Confira e tente de novo.';

  @override
  String get errorVerifyUnavailable =>
      'Não conseguimos enviar nem verificar códigos agora. Tente de novo em instantes.';

  @override
  String get groupErrorAddTitle => 'Adicione um título.';

  @override
  String get groupErrorAddSetting => 'Diga onde estão.';

  @override
  String get groupErrorAddName => 'Adicione um nome.';

  @override
  String get groupErrorAddLook => 'Descreva a aparência.';

  @override
  String get groupErrorAddPersonality => 'Adicione uma personalidade.';

  @override
  String get groupErrorAddKnowsYou => 'Diga como vocês se conhecem.';

  @override
  String groupErrorTooLong(int count) {
    return 'Use menos de $count caracteres.';
  }

  @override
  String groupErrorPeopleCount(int min, int max) {
    return 'Um grupo precisa de $min a $max pessoas.';
  }

  @override
  String get groupErrorAgeRange =>
      'A idade deve ser um número inteiro de 18 a 99.';

  @override
  String get groupErrorAgeMinimum => 'A idade mínima é 18 anos.';

  @override
  String get groupErrorAddText => 'Escreva algo aqui.';

  @override
  String get groupErrorOneShortLine =>
      'Use uma única linha de até 120 caracteres.';

  @override
  String get groupErrorOneLine => 'Use uma única linha.';

  @override
  String get groupErrorNameCharacters =>
      'Nomes não podem ter : * ou @, nem começar ou terminar com espaço.';

  @override
  String get groupErrorAddVoiceLine => 'Adicione pelo menos uma fala.';

  @override
  String get groupErrorVoiceLinesMax => 'Use no máximo 8 falas.';

  @override
  String get groupErrorFirstMessages =>
      'Cada pessoa precisa de exatamente 3 primeiras mensagens.';

  @override
  String get groupErrorAddTopic => 'Adicione pelo menos um assunto.';

  @override
  String get groupErrorAddOpening =>
      'Adicione pelo menos uma fala de abertura.';

  @override
  String get groupErrorOpeningName =>
      'Esta fala precisa ser de alguém do grupo.';

  @override
  String get groupErrorCheckLines =>
      'Algumas falas deste grupo não podem ser salvas. Revise cada parte e tente de novo.';

  @override
  String get groupFaceSlow =>
      'Está demorando mais que o normal. Tente de novo daqui a pouco.';

  @override
  String get errorTryInAMoment => 'Tente de novo em instantes.';

  @override
  String get mediaVideoResting => 'As visões descansam até amanhã.';

  @override
  String get mediaRequestResting => 'Seu pedido espera até amanhã.';

  @override
  String storyDateDay(int day) {
    return 'Dia $day';
  }

  @override
  String storyDateDayOfMonth(int day, String month) {
    return 'Dia $day de $month';
  }

  @override
  String storyDateMonth(String month) {
    return '$month';
  }

  @override
  String storyDateYear(int year) {
    return 'Ano $year';
  }

  @override
  String get tomeCalendarFallback => 'Calendário';

  @override
  String get tomeTimelineFallback => 'Linha do tempo';

  @override
  String get tomePlaceUnnamedFallback => 'Um lugar sem nome';

  @override
  String get tomePlaceFallback => 'Este lugar';

  @override
  String get chronicleErrorLoad => 'Não foi possível carregar esta crônica.';

  @override
  String get chronicleErrorLoadMemories =>
      'Não foi possível carregar estas memórias.';

  @override
  String get chronicleErrorSaveMemory =>
      'Não foi possível salvar essa memória.';

  @override
  String get chronicleErrorDeleteMemory =>
      'Não foi possível apagar essa memória.';

  @override
  String get chronicleErrorSaveChange =>
      'Não foi possível salvar essa mudança.';

  @override
  String get chronicleErrorLoadCalendar =>
      'Não foi possível carregar o calendário.';

  @override
  String get chronicleErrorSwitchTimeline =>
      'Não foi possível trocar de linha do tempo.';

  @override
  String get chronicleErrorLoadPlaces =>
      'Não foi possível carregar os lugares.';

  @override
  String get chronicleErrorLoadBonds => 'Não foi possível carregar os laços.';

  @override
  String get chronicleErrorLoadThreads => 'Não foi possível carregar os fios.';

  @override
  String get chronicleErrorLoadRecap => 'Não foi possível carregar o resumo.';

  @override
  String countryName(String iso) {
    String _temp0 = intl.Intl.selectLogic(iso, {
      'AF': 'Afeganistão',
      'AL': 'Albânia',
      'DZ': 'Argélia',
      'AD': 'Andorra',
      'AO': 'Angola',
      'AR': 'Argentina',
      'AM': 'Armênia',
      'AU': 'Austrália',
      'AT': 'Áustria',
      'AZ': 'Azerbaijão',
      'BS': 'Bahamas',
      'BH': 'Barein',
      'BD': 'Bangladesh',
      'BB': 'Barbados',
      'BY': 'Bielorrússia',
      'BE': 'Bélgica',
      'BZ': 'Belize',
      'BJ': 'Benin',
      'BT': 'Butão',
      'BO': 'Bolívia',
      'BA': 'Bósnia e Herzegovina',
      'BW': 'Botsuana',
      'BR': 'Brasil',
      'BN': 'Brunei',
      'BG': 'Bulgária',
      'BF': 'Burquina Faso',
      'BI': 'Burundi',
      'KH': 'Camboja',
      'CM': 'Camarões',
      'CA': 'Canadá',
      'CV': 'Cabo Verde',
      'CF': 'República Centro-Africana',
      'TD': 'Chade',
      'CL': 'Chile',
      'CN': 'China',
      'CO': 'Colômbia',
      'KM': 'Comores',
      'CD': 'República Democrática do Congo',
      'CG': 'República do Congo',
      'CR': 'Costa Rica',
      'CI': 'Costa do Marfim',
      'HR': 'Croácia',
      'CU': 'Cuba',
      'CY': 'Chipre',
      'CZ': 'Tchéquia',
      'DK': 'Dinamarca',
      'DJ': 'Djibuti',
      'DO': 'República Dominicana',
      'EC': 'Equador',
      'EG': 'Egito',
      'SV': 'El Salvador',
      'EE': 'Estônia',
      'SZ': 'Essuatíni',
      'ET': 'Etiópia',
      'FJ': 'Fiji',
      'FI': 'Finlândia',
      'FR': 'França',
      'GA': 'Gabão',
      'GM': 'Gâmbia',
      'GE': 'Geórgia',
      'DE': 'Alemanha',
      'GH': 'Gana',
      'GR': 'Grécia',
      'GT': 'Guatemala',
      'GN': 'Guiné',
      'GY': 'Guiana',
      'HT': 'Haiti',
      'HN': 'Honduras',
      'HK': 'Hong Kong',
      'HU': 'Hungria',
      'IS': 'Islândia',
      'IN': 'Índia',
      'ID': 'Indonésia',
      'IR': 'Irã',
      'IQ': 'Iraque',
      'IE': 'Irlanda',
      'IL': 'Israel',
      'IT': 'Itália',
      'JM': 'Jamaica',
      'JP': 'Japão',
      'JO': 'Jordânia',
      'KZ': 'Cazaquistão',
      'KE': 'Quênia',
      'XK': 'Kosovo',
      'KW': 'Kuwait',
      'KG': 'Quirguistão',
      'LA': 'Laos',
      'LV': 'Letônia',
      'LB': 'Líbano',
      'LS': 'Lesoto',
      'LR': 'Libéria',
      'LY': 'Líbia',
      'LI': 'Liechtenstein',
      'LT': 'Lituânia',
      'LU': 'Luxemburgo',
      'MO': 'Macau',
      'MG': 'Madagascar',
      'MW': 'Malaui',
      'MY': 'Malásia',
      'MV': 'Maldivas',
      'ML': 'Mali',
      'MT': 'Malta',
      'MR': 'Mauritânia',
      'MU': 'Maurício',
      'MX': 'México',
      'MD': 'Moldávia',
      'MC': 'Mônaco',
      'MN': 'Mongólia',
      'ME': 'Montenegro',
      'MA': 'Marrocos',
      'MZ': 'Moçambique',
      'MM': 'Mianmar (Birmânia)',
      'NA': 'Namíbia',
      'NP': 'Nepal',
      'NL': 'Países Baixos',
      'NZ': 'Nova Zelândia',
      'NI': 'Nicarágua',
      'NE': 'Níger',
      'NG': 'Nigéria',
      'MK': 'Macedônia do Norte',
      'NO': 'Noruega',
      'OM': 'Omã',
      'PK': 'Paquistão',
      'PS': 'Territórios palestinos',
      'PA': 'Panamá',
      'PG': 'Papua-Nova Guiné',
      'PY': 'Paraguai',
      'PE': 'Peru',
      'PH': 'Filipinas',
      'PL': 'Polônia',
      'PT': 'Portugal',
      'PR': 'Porto Rico',
      'QA': 'Catar',
      'RO': 'Romênia',
      'RU': 'Rússia',
      'RW': 'Ruanda',
      'SA': 'Arábia Saudita',
      'SN': 'Senegal',
      'RS': 'Sérvia',
      'SG': 'Singapura',
      'SK': 'Eslováquia',
      'SI': 'Eslovênia',
      'SO': 'Somália',
      'ZA': 'África do Sul',
      'KR': 'Coreia do Sul',
      'SS': 'Sudão do Sul',
      'ES': 'Espanha',
      'LK': 'Sri Lanka',
      'SD': 'Sudão',
      'SE': 'Suécia',
      'CH': 'Suíça',
      'SY': 'Síria',
      'TW': 'Taiwan',
      'TJ': 'Tadjiquistão',
      'TZ': 'Tanzânia',
      'TH': 'Tailândia',
      'TG': 'Togo',
      'TT': 'Trinidad e Tobago',
      'TN': 'Tunísia',
      'TR': 'Turquia',
      'TM': 'Turcomenistão',
      'UG': 'Uganda',
      'UA': 'Ucrânia',
      'AE': 'Emirados Árabes Unidos',
      'GB': 'Reino Unido',
      'US': 'Estados Unidos',
      'UY': 'Uruguai',
      'UZ': 'Uzbequistão',
      'VE': 'Venezuela',
      'VN': 'Vietnã',
      'YE': 'Iêmen',
      'ZM': 'Zâmbia',
      'ZW': 'Zimbábue',
      'other': '',
    });
    return '$_temp0';
  }
}
