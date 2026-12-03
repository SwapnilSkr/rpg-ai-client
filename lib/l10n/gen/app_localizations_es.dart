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
      'Por cierto, la app y las historias están disponibles en varios idiomas. Puedes cambiarlo en Perfil → Idioma.';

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

  @override
  String relativeTimeWeeksAgo(int count) {
    return 'hace $count sem';
  }

  @override
  String relativeTimeDaysAgo(int count) {
    return 'hace $count d';
  }

  @override
  String relativeTimeHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String relativeTimeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String get relativeTimeJustNow => 'ahora mismo';

  @override
  String get relativeTimeNow => 'ahora';

  @override
  String get homeTitle => 'Tus Reinos';

  @override
  String get homeNoMatchingRealms => 'Ningún reino coincide';

  @override
  String get homeNoRealmsYet => 'Aún no hay reinos';

  @override
  String homeRealmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reinos',
      one: '$count reino',
    );
    return '$_temp0';
  }

  @override
  String get homeCloseSearchTooltip => 'Cerrar búsqueda';

  @override
  String get homeSearchRealmsTooltip => 'Buscar reinos';

  @override
  String get homeSearchHint => 'Buscar tus reinos';

  @override
  String get homeUnauthTitle => 'Tus reinos te esperan';

  @override
  String get homeUnauthMessage =>
      'Inicia sesión para acceder a tus aventuras y continuar tu historia.';

  @override
  String get homeSignIn => 'Iniciar sesión';

  @override
  String get homeBrowseWorldsFirst => 'Explorar mundos primero';

  @override
  String get homeEmptySearchEyebrow => 'SIN RESULTADOS';

  @override
  String get homeEmptyEyebrow => 'TUS REINOS';

  @override
  String get homeEmptySearchTitle => 'No se encontraron reinos';

  @override
  String get homeEmptyTitle => 'Tu primer reino te espera';

  @override
  String get homeEmptySearchMessage =>
      'Prueba con otro título o borra la búsqueda para ver todos tus reinos.';

  @override
  String get homeEmptyMessage =>
      'Elige un mundo, cruza su umbral y deja que tu historia cobre vida.';

  @override
  String get homeClearSearch => 'Borrar búsqueda';

  @override
  String get homeExploreWorlds => 'Explorar mundos';

  @override
  String get homeErrorTitle => 'No se pudieron cargar los reinos';

  @override
  String get homeTryAgain => 'Intentar de nuevo';

  @override
  String get homeUntitledStory => 'Historia sin título';

  @override
  String get homeContinueYourStory => 'Continúa tu historia';

  @override
  String get homeContinue => 'Continuar';

  @override
  String get homeSignUpToUseApp => 'Regístrate para usar la app';

  @override
  String get realmUntitled => 'Reino sin título';

  @override
  String get realmKindSentient => 'Mundo consciente';

  @override
  String get realmKindGameMaster => 'Mundo con narrador';

  @override
  String realmEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '$count evento',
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
    );
    return '$_temp0';
  }

  @override
  String realmStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count historias',
      one: '$count historia',
    );
    return '$_temp0';
  }

  @override
  String get realmContinueTheStory => 'Continuar la historia';

  @override
  String get realmEventsTooltip => 'Eventos';

  @override
  String get realmEchoesTooltip => 'Ecos';

  @override
  String get realmSealOptionTitle => 'Sellar reino (Archivar)';

  @override
  String get realmSealOptionSubtitle =>
      'Conserva tu historia, pero la oculta de los reinos activos';

  @override
  String get realmDestroyOptionTitle => 'Destruir reino (Eliminar)';

  @override
  String get realmDestroyOptionSubtitle =>
      'Borra permanentemente este reino y todos sus ecos';

  @override
  String get realmDestroyDialogTitle => '¿Destruir este reino?';

  @override
  String get realmDestroyDialogBody =>
      'Esto eliminará permanentemente tu reino y toda su historia, recuerdos y ecos. Esta acción no se puede deshacer.';

  @override
  String get realmDestroyDialogKeep => 'Conservar reino';

  @override
  String get realmDestroyDialogConfirm => 'Destruir para siempre';

  @override
  String get realmPlaythroughsLoadError =>
      'No se pudieron cargar estas historias.';

  @override
  String get realmPlaythroughsDefaultTitle => 'Tus historias';

  @override
  String get realmBeginNewStory => 'Empezar una nueva historia';

  @override
  String get realmPlaythroughsErrorTitle =>
      'No se pudieron cargar tus historias';

  @override
  String get realmPlaythroughsEmptyEyebrow => 'CAPÍTULO SIN ESCRIBIR';

  @override
  String get realmPlaythroughsEmptyTitle =>
      'Aún no hay historias en este reino';

  @override
  String get realmPlaythroughsEmptyMessage =>
      'Empieza una nueva historia y este reino guardará cada capítulo aquí.';

  @override
  String get realmBeginAStory => 'Empezar una historia';

  @override
  String get realmPickUpWhereLeftOff => 'Retoma donde lo dejaste';

  @override
  String realmStoriesInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count historias en curso',
      one: '$count historia en curso',
    );
    return '$_temp0';
  }

  @override
  String get realmArchiveError => 'No se pudo archivar esa historia.';

  @override
  String get realmDeleteError => 'No se pudo eliminar esa historia.';

  @override
  String realmStoryNumber(int index) {
    return 'Historia $index';
  }

  @override
  String realmTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turnos',
      one: '$count turno',
    );
    return '$_temp0';
  }

  @override
  String get realmSealStoryTitle => 'Sellar esta historia';

  @override
  String get realmSealStorySubtitle => 'Ocultarla de tus reinos activos';

  @override
  String get realmDestroyStoryTitle => 'Destruir esta historia';

  @override
  String get realmDestroyStorySubtitle =>
      'Borrarla junto con todos sus ecos para siempre';

  @override
  String get realmDestroyStoryDialogTitle => '¿Destruir esta historia?';

  @override
  String get realmDestroyStoryDialogBody =>
      'Esto borrará permanentemente esta historia y todo lo que ocurrió en ella.';

  @override
  String get realmKeepIt => 'Conservarla';

  @override
  String get realmDestroyForever => 'Destruir para siempre';

  @override
  String get realmEnterError => 'No se pudo entrar en ese reino.';

  @override
  String get realmPersonaSheetTitle => '¿Quién entra en esta historia?';

  @override
  String get realmPersonaSheetSubtitle =>
      'Una identidad es quien eres al cruzar — un nombre, una historia, una forma de ser.';

  @override
  String get realmPersonaSheetHeading => 'TUS IDENTIDADES';

  @override
  String get realmContinueWithoutPersona => 'Seguir sin una';

  @override
  String get realmCreatePersona => 'Crear una';

  @override
  String get realmContinueSheetTitle => 'Ya has estado aquí antes';

  @override
  String realmContinueSheetMultiple(String worldTitle) {
    return 'Tus historias en $worldTitle te esperan. Retoma una o empieza de nuevo.';
  }

  @override
  String realmContinueSheetSingle(String worldTitle) {
    return 'Tu historia en $worldTitle te espera. Continúa donde lo dejaste o empieza un nuevo viaje.';
  }

  @override
  String get realmBeginAnew => 'Empezar de nuevo';

  @override
  String realmLastVisited(String time) {
    return 'Última visita $time';
  }

  @override
  String get realmReadyToContinue => 'Puedes continuar';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get exploreSubtitle => 'Encuentra mundos y personajes';

  @override
  String get exploreSearchTooltip => 'Buscar en Explorar';

  @override
  String get exploreSearchHint => 'Buscar mundos y personajes';

  @override
  String get exploreLoadError => 'No se pudieron cargar los mundos.';

  @override
  String get exploreClear => 'Limpiar';

  @override
  String get exploreTabForYou => 'Para ti';

  @override
  String get exploreTabGroupChats => 'Chats grupales';

  @override
  String get exploreFilterTooltip => 'Filtrar Explorar';

  @override
  String get exploreGroupEmptyEyebrow => 'ENCUENTRO';

  @override
  String get exploreNoMatchesTitle => 'Sin coincidencias';

  @override
  String get exploreNoGroupsTitle => 'No hay chats grupales aquí';

  @override
  String get exploreNoGroupsSearchMessage =>
      'Intenta ajustar tu búsqueda para descubrir más chats grupales.';

  @override
  String get exploreNoGroupsMessage =>
      'Siempre se están forjando nuevos chats grupales. Vuelve pronto.';

  @override
  String get exploreErrorTitle => 'No se pudo llegar al reino';

  @override
  String get exploreEmptyEyebrow => 'ARCHIVO';

  @override
  String get exploreNoWorldsTitle => 'No hay mundos aquí';

  @override
  String get exploreNoWorldsSearchMessage =>
      'Intenta ajustar tus filtros o tu búsqueda para descubrir más reinos.';

  @override
  String get exploreNoWorldsMessage =>
      'Prueba otra sección o vuelve pronto — siempre se están forjando nuevos reinos.';

  @override
  String get exploreClearFilters => 'Limpiar filtros';

  @override
  String get exploreShowEverything => 'Mostrar todo';

  @override
  String get exploreKindCharacter => 'Personaje';

  @override
  String get exploreKindSentient => 'Guiado por un alma';

  @override
  String get exploreKindWorld => 'Mundo';

  @override
  String get exploreFiltersTitle => 'Filtros';

  @override
  String get exploreFilterCloseTooltip => 'Cerrar';

  @override
  String get exploreFilterShowHeading => 'MOSTRAR';

  @override
  String get exploreFilterAll => 'Todos';

  @override
  String get exploreFilterWorlds => 'Mundos';

  @override
  String get exploreFilterCharacters => 'Personajes';

  @override
  String get exploreFilterInterestsHeading => 'INTERESES';

  @override
  String exploreFilterInterestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intereses',
      one: '$count interés',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilterSortHeading => 'ORDENAR';

  @override
  String get exploreFilterNewest => 'Más nuevos';

  @override
  String get exploreFilterApply => 'Aplicar';

  @override
  String get exploreBrowseTitle => 'Explorar mundos';

  @override
  String get exploreBrowseSubtitle => 'Elige tu próxima aventura';

  @override
  String get exploreBrowseSearchHint => 'Buscar un mundo...';

  @override
  String get exploreBrowseErrorTitle => 'No se pudo conectar con Everlore';

  @override
  String get exploreBrowseEmptyCharEyebrow => 'FORJA DE PERSONAJES';

  @override
  String get exploreBrowseEmptyEyebrow => 'EXPLORAR';

  @override
  String get exploreBrowseEmptyCharTitle => 'Aún no hay personajes aquí';

  @override
  String get exploreBrowseEmptySearchTitle => 'No hay nada para esa búsqueda';

  @override
  String get exploreBrowseEmptyCharMessage =>
      'Crea un personaje para darle a esta sección su primera voz.';

  @override
  String get exploreBrowseEmptySearchMessage =>
      'Prueba con otra frase o borra la búsqueda para ver todos los reinos.';

  @override
  String get exploreBrowseCreateCharacter => 'Crear personaje';

  @override
  String exploreBrowseCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PERSONAJES',
      one: '$count PERSONAJE',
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
    );
    return '$_temp0';
  }

  @override
  String get worldFallbackTitle => 'este mundo';

  @override
  String get worldNotFoundAppBar => 'Mundo no encontrado';

  @override
  String get worldNotFoundEyebrow => 'REINO PERDIDO';

  @override
  String get worldNotFoundTitle => 'Este mundo está más allá del velo';

  @override
  String get worldNotFoundMessage =>
      'Puede que haya sido movido o retirado. Vuelve para encontrar otra historia.';

  @override
  String get worldReportOrHideTooltip => 'Denunciar u ocultar este mundo';

  @override
  String get worldBadgeCharacterStory => 'Historia de personaje';

  @override
  String get worldBadgeLedByOneSoul => 'Guiado por un alma';

  @override
  String get worldBadgeToldByNarrator => 'Contado por un narrador';

  @override
  String get worldWhatAwaits => 'LO QUE TE ESPERA';

  @override
  String get worldAtAGlance => 'RESUMEN DEL MUNDO';

  @override
  String get worldFactCharacterFirst => 'Historia centrada en un personaje';

  @override
  String get worldFactFullWorldLead => 'Mundo completo · personaje guía';

  @override
  String get worldFactFullWorldNarrator => 'Mundo completo · narrador';

  @override
  String get worldFactOpenEnded => 'Historia abierta';

  @override
  String get worldFactChoicesShapePath => 'Tus elecciones marcan el camino';

  @override
  String worldStoryThreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hilos narrativos',
      one: '$count hilo narrativo',
    );
    return '$_temp0';
  }

  @override
  String get worldFromGuide => 'DE LA GUÍA DEL MUNDO';

  @override
  String get worldWhereYouBegin => 'DÓNDE EMPIEZAS';

  @override
  String get worldKindsOfScenes => 'TIPOS DE ESCENAS';

  @override
  String get worldEnterCta => 'ENTRAR EN ESTE MUNDO';

  @override
  String get worldDefaultInvitation =>
      'Inicia un reino y deja que tus elecciones revelen lo que este mundo guarda.';

  @override
  String get worldScopeCharacter =>
      'Una historia centrada en un personaje. Su trasfondo puede traer de forma natural a personajes secundarios y escenas.';

  @override
  String get worldScopeSentient =>
      'Un mundo entero, guiado por un personaje, con espacio para leyendas, compañía y las escenas que recorres.';

  @override
  String get worldScopeGameMaster =>
      'Un mundo entero, contado por un narrador que no es uno de sus habitantes.';

  @override
  String get appLanguageOfferTitle => 'Everlore habla más idiomas';

  @override
  String get appLanguageOfferBody =>
      'La app está disponible en estos idiomas. Elige el que prefieras; puedes cambiarlo cuando quieras en Perfil → Idioma. Tus historias siguen como están.';

  @override
  String get storyLanguageOfferQuestion => '¿Prefieres jugar en español?';

  @override
  String get storyLanguageOfferAccept => 'Sí';

  @override
  String get storyLanguageOfferDecline => 'Ahora no';

  @override
  String get groupLanguageOfferQuestion => '¿Prefieres chatear en español?';

  @override
  String get playAdvanceTimeTooltip => 'Dejar pasar el tiempo';

  @override
  String get playAdvanceTimeTitle => 'DEJAR PASAR EL TIEMPO';

  @override
  String get playAdvanceTimeSubtitle =>
      'El mundo sigue vivo mientras guardas silencio.';

  @override
  String get playAdvanceTimeQuietMoment => 'Pasa un breve momento';

  @override
  String get playAdvanceTimeHours => 'Pasan unas horas';

  @override
  String get playAdvanceTimeDay => 'Pasa un día';

  @override
  String get playAdvanceTimeDays => 'Pasan unos días';

  @override
  String get playAdvanceTimeSeason => 'Cambia la estación';

  @override
  String get playMediaMenuPictureThis => 'Crear imagen';

  @override
  String get playMediaMenuFilmThis => 'Crear video';

  @override
  String get playMenuDismissLabel => 'Cerrar';

  @override
  String get playBondTrust => 'Confianza';

  @override
  String get playBondAffection => 'Afecto';

  @override
  String get playBondFear => 'Miedo';

  @override
  String get playBondRivalry => 'Rivalidad';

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
  String get playBondStageUnafraid => 'sin miedo';

  @override
  String get playBondStageUneasy => 'inquietud';

  @override
  String get playBondStageWary => 'cautela';

  @override
  String get playBondStageAfraid => 'temor';

  @override
  String get playBondStageTerrified => 'pavor';

  @override
  String get playBondStageUncompetitive => 'sin disputa';

  @override
  String get playBondStageWatchful => 'en alerta';

  @override
  String get playBondStageCompetitive => 'en disputa';

  @override
  String get playBondStageHostile => 'hostil';

  @override
  String get playBondStageConsumedByRivalry => 'en rivalidad intensa';

  @override
  String get playBondStageClosedOff => 'distancia';

  @override
  String get playBondStageGuarded => 'a la defensiva';

  @override
  String get playBondStageReserved => 'reserva';

  @override
  String get playBondStageTentative => 'duda';

  @override
  String get playBondStageTrusting => 'firme';

  @override
  String get playBondStageWarm => 'calidez';

  @override
  String get playBondStageDeeplyLoyal => 'lealtad profunda';

  @override
  String get playBondStageDeeplyAttached => 'apego profundo';

  @override
  String get playLanguageOfferSemantics =>
      'Sugerencia de idioma de la historia';

  @override
  String get playMilestoneEyebrow => 'PASA UNA PÁGINA';

  @override
  String get playReweavingTurn => 'Reescribiendo este turno';

  @override
  String get playWorldIsWeaving => 'El mundo está tejiendo';

  @override
  String get playTimePasses => 'PASA EL TIEMPO';

  @override
  String playTimePassesWithLabel(String label) {
    return 'PASA EL TIEMPO — $label';
  }

  @override
  String get playFateStirs => '✦ el destino se mueve ✦';

  @override
  String get playTraveledFallback => 'Viaje';

  @override
  String get playContinueTurnTooltip => 'Dejar que la historia continúe sola';

  @override
  String get playReplayButton => 'Rehacer';

  @override
  String get playCopiedNotice => 'Copiado';

  @override
  String get playCopyButton => 'Copiar';

  @override
  String get playMediaTooltip => 'Crear imagen o video de este momento';

  @override
  String get playMediaButton => 'Multimedia';

  @override
  String get playAiDisclaimer =>
      'Everlore usa I.A. — las historias son imaginadas, no reales.';

  @override
  String get playReconnecting => 'Reconectando…';

  @override
  String get playHintStoryUnfolds => 'La historia se despliega…';

  @override
  String get playHintSendingWhenSettled =>
      'Enviando cuando la escena se asiente…';

  @override
  String get playHintSceneSettling =>
      'Puedes responder — la escena aún se está asentando.';

  @override
  String get playHintWhatNow => '¿Y ahora?';

  @override
  String get playHintWhatDoYouDo => '¿Qué haces?';

  @override
  String get playNarrationMarkerTooltip => 'Envolver selección con *acción*';

  @override
  String get playReminderTitle =>
      '¿Quieres un aviso cuando tu historia espere?';

  @override
  String get playReminderBody =>
      'Te avisaremos de vez en cuando, nunca de noche.';

  @override
  String get playReminderAccept => 'Sí, avísame';

  @override
  String get playReminderDecline => 'Ahora no';

  @override
  String get playStarterPickDifferent => 'Elegir otra historia';

  @override
  String get timelineTitle => 'Línea de tiempo';

  @override
  String get timelineSubtitle => 'Los hitos que ha cruzado tu historia.';

  @override
  String get timelineEmpty =>
      'Aún no hay hitos — promesas, primeros besos, victorias y traiciones quedarán sellados aquí a medida que avance tu historia.';

  @override
  String get timelineOpenChronicle => 'Abrir Crónica completa';

  @override
  String timelineTurnLabel(int sequence) {
    return 'Turno $sequence';
  }

  @override
  String get inkRestsTitle => 'La tinta descansa';

  @override
  String get inkRestsBody =>
      'Tu historia ha sido larga hoy y la pluma necesita un respiro. Todo lo que escribiste sigue justo donde lo dejaste.';

  @override
  String inkRestsContinuesAt(String time) {
    return 'Tu historia continúa a las $time';
  }

  @override
  String get inkRestsBackToWorlds => 'Volver a mis mundos';

  @override
  String get inkReserveBarrierLabel => 'Reserva de Tinta';

  @override
  String get inkReserveEmpty => 'Tu reserva está vacía';

  @override
  String get inkReserveTitle => 'La tinta se agota';

  @override
  String get inkReserveBody =>
      'Todo reino hace una pausa entre capítulos. Recarga tu Tinta cuando quieras, y este momento seguirá esperando.';

  @override
  String get inkReserveRestoreCta => 'RECARGAR TINTA';

  @override
  String get inkReserveReturnCta => 'Volver a la escena';

  @override
  String get playRealmStatus => 'ESTADO DEL REINO';

  @override
  String playStatRange(int min, int max) {
    return 'Rango: $min–$max';
  }

  @override
  String get worldActionsTooltip => 'Acciones del mundo';

  @override
  String get worldActionsTitle => 'ACCIONES DEL MUNDO';

  @override
  String get worldActionsSubtitle => 'Haz el cambio. La historia sigue.';

  @override
  String get worldActionsContinueTitle => 'Continuar historia';

  @override
  String get worldActionsContinueSubtitle =>
      'Dejar que el momento actual se desarrolle';

  @override
  String get worldActionsLetTimePass => 'DEJAR PASAR EL TIEMPO';

  @override
  String get worldActionsTimeLaterToday => 'Más tarde hoy';

  @override
  String get worldActionsTimeTomorrow => 'Mañana';

  @override
  String get worldActionsTimeFewDays => 'Unos días';

  @override
  String get worldActionsTimeNextSeason => 'Próxima estación';

  @override
  String get worldActionsReviewDetailsHeading =>
      'REVISAR DETALLES DE LA HISTORIA';

  @override
  String worldActionsReviewDetailsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar detalles de la historia',
      one: 'Revisar detalle de la historia',
    );
    return '$_temp0';
  }

  @override
  String worldActionsDetailsAwait(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count detalles esperan tu decisión',
      one: '$count detalle espera tu decisión',
    );
    return '$_temp0';
  }

  @override
  String get worldActionsMakeChangeHeading => 'HACER UN CAMBIO DIRECTO';

  @override
  String get worldActionsTravelTitle => 'Viajar a…';

  @override
  String get worldActionsTravelSubtitle => 'Elige un destino y quién viene';

  @override
  String get worldActionsRelationshipTitle => 'Definir un vínculo';

  @override
  String get worldActionsRelationshipSubtitle =>
      'Confirmar o corregir el canon de la historia';

  @override
  String get worldActionsReviewSubtitle =>
      'Nada se vuelve canon hasta que lo confirmes.';

  @override
  String get worldActionsPossibleRelationshipTitle => 'POSIBLE VÍNCULO';

  @override
  String worldActionsMayBeRelationSentence(String name, String relation) {
    return '$name podría tener vínculo de $relation contigo.';
  }

  @override
  String get worldActionsStoryEvidence => 'INDICIO EN LA HISTORIA';

  @override
  String get worldActionsRelationToYou => 'VÍNCULO CONTIGO';

  @override
  String get worldActionsChooseRelationshipHint => 'Elige un vínculo';

  @override
  String get worldActionsConfirmRelationship => 'Confirmar vínculo';

  @override
  String get worldActionsNotRelated => 'Sin vínculo';

  @override
  String get worldActionsNotNow => 'Ahora no';

  @override
  String get worldActionsThisIdentityFallback => 'esta identidad';

  @override
  String get worldActionsPossibleSamePersonTitle => 'POSIBLE MISMA PERSONA';

  @override
  String get worldActionsPossibleNameRevealTitle => 'POSIBLE NOMBRE REVELADO';

  @override
  String get worldActionsPossibleSamePersonSubtitle =>
      'Nada se fusiona hasta que lo confirmes.';

  @override
  String get worldActionsPossibleNameRevealSubtitle =>
      'El nombre anterior queda como alias si lo confirmas.';

  @override
  String worldActionsSamePersonSentence(String character, String other) {
    return '$character y $other podrían ser la misma persona.';
  }

  @override
  String worldActionsNameRevealSentence(String character, String revealed) {
    return '$character podría ser en realidad $revealed.';
  }

  @override
  String get worldActionsMergeIdentities => 'Fusionar identidades';

  @override
  String get worldActionsConfirmNameReveal => 'Confirmar nombre revelado';

  @override
  String worldActionsIdentityMergedNotice(String character, String revealed) {
    return 'Identidades fusionadas — $character es $revealed.';
  }

  @override
  String worldActionsNameRevealedNotice(String character, String revealed) {
    return 'Nombre revelado — $character es $revealed.';
  }

  @override
  String get worldActionsKeepSeparate => 'Mantener aparte';

  @override
  String get worldActionsPossibleRetconTitle => 'POSIBLE AJUSTE FAMILIAR';

  @override
  String get worldActionsPossibleRetconSubtitle =>
      'Esto solo cambia el canon si lo confirmas.';

  @override
  String worldActionsRetconQuestion(String character, String relation) {
    return '¿Marcar que $character no tiene vínculo de $relation contigo?';
  }

  @override
  String get worldActionsConfirmRetcon => 'Confirmar ajuste';

  @override
  String worldActionsRetconNotice(String character, String relation) {
    return 'Canon actualizado — $character ya no tiene vínculo de $relation contigo.';
  }

  @override
  String get worldActionsKeepCanon => 'Mantener canon';

  @override
  String get worldActionsPlanJourneyTitle => 'PLANEAR UN VIAJE';

  @override
  String get worldActionsPlanJourneySubtitle =>
      'Tu elección pasa a ser el estado del mundo.';

  @override
  String get worldActionsWhereGoing => '¿A DÓNDE VAS?';

  @override
  String get worldActionsDestinationHint =>
      'Nombra un destino conocido o nuevo';

  @override
  String get worldActionsKnownDestinations => 'DESTINOS CONOCIDOS';

  @override
  String get worldActionsKnownDestinationsHint =>
      'Elige un lugar que ya exista en este mundo o nombra uno nuevo.';

  @override
  String get worldActionsWhoTravels => '¿QUIÉN VIAJA CONTIGO?';

  @override
  String get worldActionsTravelSolo =>
      'Solo tú — todos los demás se quedan atrás.';

  @override
  String worldActionsTravelCompanions(String names) {
    return 'Compañía de viaje: $names.';
  }

  @override
  String get worldActionsNoOneInScene =>
      'No hay nadie más en esta escena para viajar contigo.';

  @override
  String get worldActionsHowMuchTime => '¿CUÁNTO TIEMPO PASA?';

  @override
  String get worldActionsNoStatedSkip => 'Sin salto de tiempo';

  @override
  String get worldActionsChooseDestinationCta => 'Elige un destino';

  @override
  String get worldActionsBeginJourneyCta => 'Iniciar viaje';

  @override
  String get worldActionsSetRelationshipHeading => 'DEFINIR UN VÍNCULO';

  @override
  String get worldActionsSetRelationshipSubtitle =>
      'Esto guarda un vínculo confirmado en el canon.';

  @override
  String get worldActionsNoCharactersForRelation =>
      'Conoce o establece un personaje antes de definir un vínculo.';

  @override
  String get worldActionsCharacterLabel => 'PERSONAJE';

  @override
  String get worldActionsNameCharacterHint => 'Nombre de este personaje';

  @override
  String get worldActionsChooseCharacterTooltip => 'Elegir personaje conocido';

  @override
  String get worldActionsRenameCharacterHint =>
      'Escribe para renombrar o usa la flecha para elegir otro.';

  @override
  String worldActionsRenameCharacterNotice(String name) {
    return 'Al guardar se renombra a $name manteniendo sus lazos en la historia.';
  }

  @override
  String get worldActionsReplaceRelationTitle =>
      'Reemplazar un vínculo existente';

  @override
  String get worldActionsReplaceRelationSubtitle =>
      'Elige el vínculo anterior que quitarás antes de guardar este.';

  @override
  String get worldActionsReplaceLabel => 'REEMPLAZAR';

  @override
  String get worldActionsChooseEarlierRelationHint =>
      'Elige el vínculo anterior';

  @override
  String get worldActionsCorrectRelationship => 'Corregir vínculo';

  @override
  String get worldActionsSomeoneElseFallback => 'otra persona';

  @override
  String get worldActionsAnotherCharacterFallback => 'otro personaje';

  @override
  String worldActionsCandidateRenameTitle(String character, String proposed) {
    return '$character podría ser en realidad $proposed';
  }

  @override
  String worldActionsCandidateMergeTitle(String character, String other) {
    return '$character y $other podrían ser la misma persona';
  }

  @override
  String worldActionsCandidateRetconTitle(String character, String relation) {
    return '$character podría no tener vínculo de $relation';
  }

  @override
  String worldActionsCandidateRelationTitle(String character, String relation) {
    return '$character podría tener vínculo de $relation';
  }

  @override
  String worldActionsRelationUpdatedNotice(String character, String relation) {
    return 'Vínculo actualizado — $character: $relation.';
  }

  @override
  String worldActionsRelationConfirmedNotice(
    String character,
    String relation,
  ) {
    return 'Vínculo confirmado — $character: $relation.';
  }

  @override
  String get worldActionsBackTooltip => 'Volver a acciones del mundo';

  @override
  String get realmScreenEmptyEyebrow => 'MAPA DEL REINO';

  @override
  String get realmScreenEmptyTitle => 'Este reino espera';

  @override
  String get realmScreenEmptyMessage =>
      'Abre un reino desde su historia para ver sus detalles vivos.';

  @override
  String realmScreenYourRealmScene(String scene) {
    return 'TU REINO · $scene';
  }

  @override
  String get realmScreenEnterTheTomes => 'ENTRAR EN LOS TOMOS';

  @override
  String get realmScreenChronicleOverviewTitle => 'Resumen de la Crónica';

  @override
  String get realmScreenChronicleOverviewSubtitle =>
      'Tu historia hasta ahora, el lugar actual y lo que importa ahora.';

  @override
  String get realmScreenStoryTimelineTitle => 'Línea de tiempo';

  @override
  String get realmScreenStoryTimelineSubtitle =>
      'Lee, revisita y gestiona los turnos que llevaron hasta aquí.';

  @override
  String get realmScreenPeopleBondsTitle => 'Personas y lazos';

  @override
  String get realmScreenPeopleBondsEmpty =>
      'El elenco se reunirá aquí a medida que avance la historia.';

  @override
  String realmScreenPeopleBondsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personajes conocidos y sus lazos en evolución.',
      one: '$count personaje conocido y sus lazos en evolución.',
    );
    return '$_temp0';
  }

  @override
  String get realmScreenWorldAtlasTitle => 'Atlas del mundo';

  @override
  String get realmScreenWorldAtlasSubtitle =>
      'Lugares, tiempo y la forma del mundo que has descubierto.';

  @override
  String get realmScreenEchoArchiveTitle => 'Archivo de Ecos';

  @override
  String get realmScreenEchoArchiveEmpty =>
      'Los momentos guardados se reunirán aquí.';

  @override
  String get realmScreenEchoArchiveSubtitle =>
      'Busca, revisita y cuida los momentos que vale guardar.';

  @override
  String get realmScreenThisPlaythrough => 'ESTA PARTIDA';

  @override
  String get realmScreenNarrationLabel => 'Narración';

  @override
  String get realmScreenReplyLengthLabel => 'Extensión de respuesta';

  @override
  String get realmScreenModeLabel => 'Modo';

  @override
  String get realmScreenManagePlaythrough => 'GESTIONAR ESTA PARTIDA';

  @override
  String get realmScreenResetTitle => 'Reiniciar esta partida';

  @override
  String get realmScreenResetSubtitle =>
      'Volver a la primera línea manteniendo el mundo.';

  @override
  String get realmScreenDeleteTitle => 'Eliminar esta partida';

  @override
  String realmScreenStatTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TURNOS',
      one: 'TURNO',
    );
    return '$_temp0';
  }

  @override
  String realmScreenStatPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PERSONAS',
      one: 'PERSONA',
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
    );
    return '$_temp0';
  }

  @override
  String get playTurnMenuReplay => 'Rehacer respuesta';

  @override
  String get playTurnMenuCopy => 'Copiar respuesta';

  @override
  String get playTurnMenuEdit => 'Editar respuesta';

  @override
  String get playTurnMenuReport => 'Denunciar';

  @override
  String get playTurnMenuRewind => 'Volver hasta aquí';

  @override
  String get playMomentRewrittenNotice =>
      'Ese momento se reescribió. Aquí es donde va la historia.';

  @override
  String get playBondChoicePlaysOut =>
      'Tu elección se desarrolla en la historia.';

  @override
  String playBondApproach(String name) {
    return 'Acercarse a $name';
  }

  @override
  String playBondCheckIn(String name) {
    return 'Hablar con $name';
  }

  @override
  String playBondSeekOut(String name) {
    return 'Buscar a $name';
  }

  @override
  String playBondWhatRemembersOfYou(String name) {
    return 'Lo que $name recuerda de ti';
  }

  @override
  String playBondWhatRemembersTitle(String name) {
    return 'Lo que $name recuerda';
  }

  @override
  String get playBondMemoriesEmpty =>
      'Nada aún — la historia entre ustedes sigue sin escribirse.';

  @override
  String playEntityMemoriesEmpty(String name) {
    return 'La historia aún no ha marcado a $name.';
  }

  @override
  String get playCloseSceneSettingsLabel => 'Cerrar ajustes de escena';

  @override
  String get playPovFirstPerson => 'Primera persona';

  @override
  String get playPovThirdPerson => 'Tercera persona';

  @override
  String playSettingsAppliedNotice(String summary) {
    return '$summary — se aplica desde tu próximo mensaje.';
  }

  @override
  String playFocusOnNotice(String name) {
    return 'Ahora con foco en $name — se aplica desde tu próximo mensaje.';
  }

  @override
  String get playFocusUpdatedNotice =>
      'Foco actualizado — se aplica desde tu próximo mensaje.';

  @override
  String get playFocusClearedNotice =>
      'Foco borrado — se aplica desde tu próximo mensaje.';

  @override
  String get playCancel => 'Cancelar';

  @override
  String get playResetDialogTitle => '¿Reiniciar esta partida?';

  @override
  String get playResetDialogBody =>
      'Toda la historia, sus recuerdos y todo lo ocurrido se borrarán, y volverá a empezar desde la primera línea. El mundo y el personaje se conservan. Esto no se puede deshacer.';

  @override
  String get playResetConfirm => 'Reiniciar';

  @override
  String get playResetSuccessNotice =>
      'Historia reiniciada — empezando desde el principio.';

  @override
  String get playDeleteDialogTitle => '¿Eliminar esta partida?';

  @override
  String get playDeleteDialogBody =>
      'Esta partida, toda su historia y todos sus recuerdos se eliminarán para siempre. Esto no se puede deshacer.';

  @override
  String get playDeleteConfirm => 'Eliminar';

  @override
  String get playDeleteErrorNotice =>
      'No se pudo eliminar esta partida. Intenta de nuevo.';

  @override
  String get playEditTurnTitle => 'Editar este turno';

  @override
  String get playEditTurnHint => 'Reescribe este pasaje...';

  @override
  String get playEditTurnSave => 'Guardar edición';

  @override
  String get playRewindDialogTitle => '¿Retroceder la historia?';

  @override
  String get playRewindDialogBody =>
      'Este turno y todo lo que ocurrió después se eliminarán para siempre, y el mundo volverá a este punto. Esto no se puede deshacer.';

  @override
  String get playRewindConfirm => 'Retroceder';

  @override
  String get playSceneSettingsTooltip => 'Ajustes de escena';

  @override
  String get playWeavingOptions => 'Tejiendo tus opciones…';

  @override
  String get playUnfurlingChapters => 'Desplegando capítulos anteriores…';

  @override
  String playLoadEarlierChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cargar capítulos anteriores ($count turnos)',
      one: 'Cargar capítulos anteriores ($count turno)',
    );
    return '$_temp0';
  }

  @override
  String get playLoadEarlierChapters => 'Cargar capítulos anteriores';

  @override
  String get playRealmMenuTitle => 'Menú del Reino';

  @override
  String get playRealmMenuSubtitle =>
      'Crónica, elenco y cómo fluye esta historia.';

  @override
  String get playRealmMenuChronicleTitle => 'Crónica';

  @override
  String get playRealmMenuChronicleSubtitle =>
      'Lee cada turno de esta historia.';

  @override
  String get playRealmMenuCastTitle => 'Personajes y tú';

  @override
  String get playRealmMenuCastSubtitle =>
      'Mira el elenco y edita a tu protagonista.';

  @override
  String get playSceneSettingsTitle => 'Ajustes de escena';

  @override
  String get playRealmMenuSettingsSubtitle =>
      'Voz, extensión y estilo de narración.';

  @override
  String get playConnected => 'Conectado';

  @override
  String get playOpeningTome => 'Abriendo el tomo…';

  @override
  String get playRewindingToTurn => 'Volviendo a este turno…';

  @override
  String get playEmptyTitle => 'Tu historia espera';

  @override
  String get playEmptySubtitle =>
      'La historia comienza con tus primeras palabras.';

  @override
  String get playSceneSettingsEyebrow => 'TU NARRATIVA';

  @override
  String get playSettingsNarrationLabel => 'NARRACIÓN';

  @override
  String get playSettingsModeLabel => 'MODO';

  @override
  String get playSettingsArdentBlurb =>
      'Ardiente sube la pasión. Las escenas para adultos solo aparecen en mundos para adultos y si permitiste contenido para adultos en tus ajustes.';

  @override
  String get playSettingsVoiceLabel => 'VOZ NARRATIVA';

  @override
  String playSettingsWorldDefaultVoice(String voice) {
    return 'Del mundo — $voice';
  }

  @override
  String get playSettingsNeutralVoice => 'Neutra / sin voz predefinida';

  @override
  String get playSettingsWorldDefaultBlurb =>
      'Usa la voz original de este mundo. Tu elección solo afecta esta partida.';

  @override
  String get playSettingsToneLabel => 'TONO DE NARRACIÓN';

  @override
  String get playSettingsPersonaLabel => 'TU IDENTIDAD';

  @override
  String get playSettingsManage => 'Gestionar';

  @override
  String get playSettingsPersonaNone => 'Ninguna';

  @override
  String get playSettingsPersonaBlurb =>
      'Es quien eres al entrar. Cambiarlo después no reescribe lo ya contado.';

  @override
  String get playSettingsReplyLengthLabel => 'EXTENSIÓN DE RESPUESTA';

  @override
  String get playSettingsStoryLanguageLabel => 'IDIOMA DE LA HISTORIA';

  @override
  String get playSettingsStoryLanguageBlurb =>
      'Las respuestas a partir de tu próximo mensaje serán en este idioma.';

  @override
  String get playSettingsSaving => 'Guardando ajustes…';

  @override
  String get playSettingsApplyChanges => 'Aplicar cambios';

  @override
  String get playSettingsNoChanges => 'Sin cambios';

  @override
  String get playManagePlaythroughTitle => 'Gestionar esta partida';

  @override
  String get playManagePlaythroughSubtitle =>
      'Reiniciarla o eliminarla por completo';

  @override
  String get playManageResetSubtitle =>
      'Empezar de nuevo desde la primera línea.';

  @override
  String get playManageDeleteSubtitle => 'Eliminar esta partida para siempre.';

  @override
  String get playThoughtsTitle => 'Tú y el elenco';

  @override
  String get playThoughtsSentientSubtitle =>
      'Actitudes y pensamientos internos percibidos en la historia. No son diálogo hablado.';

  @override
  String get playThoughtsGmSubtitle =>
      'Tu protagonista se mantiene aparte de las personas que conoces. Edita tu ficha con el ícono de lápiz. Los pensamientos internos se perciben en la historia, no son diálogo.';

  @override
  String get playThoughtsClearFocus => 'Quitar foco';

  @override
  String get playThoughtsEmpty =>
      'Aún no hay perfiles de personajes secundarios. Sigue jugando y el códice se irá llenando.';

  @override
  String get playThoughtsMainCharacter => 'Personaje principal';

  @override
  String get playThoughtsYourProtagonist => 'Tu protagonista';

  @override
  String get playThoughtsPeople => 'Personas';

  @override
  String get playPresenceHereNow => 'Aquí ahora';

  @override
  String get playPresenceElsewhere => 'En otro lugar';

  @override
  String get playThoughtsMainCharacterBadge => 'PERSONAJE PRINCIPAL';

  @override
  String get playThoughtsYouBadge => 'TÚ';

  @override
  String playThoughtsTowardYou(String disposition) {
    return 'Hacia ti: $disposition';
  }

  @override
  String get playThoughtsActTooltip => 'Actuar';

  @override
  String get playThoughtsEditTooltip => 'Editar';

  @override
  String get playThoughtsFocused => 'En foco';

  @override
  String get playThoughtsFocus => 'Enfocar';

  @override
  String get playRetry => 'Reintentar';

  @override
  String get playProtagonistTitle => '¿Quién eres en este mundo?';

  @override
  String get playProtagonistSubtitle =>
      'Ponle nombre a tu personaje — el mundo te recordará y la historia girará en torno a tu viaje.';

  @override
  String get playProtagonistReturnAs => 'VOLVER COMO';

  @override
  String get playProtagonistReturnAsSubtitle =>
      'Copia a un protagonista de otra partida de este mundo. Sus historias siguen separadas.';

  @override
  String get playProtagonistBringingForward => 'Volviendo con tu protagonista…';

  @override
  String get playProtagonistOrCreateNew => 'O CREA A ALGUIEN NUEVO';

  @override
  String get playProtagonistNameHint => 'Tu nombre (ej.: Kael, Aria…)';

  @override
  String get playProtagonistIdentityHint =>
      'Opcional: ¿quién eres? (un caballero errante…)';

  @override
  String get playProtagonistSkip => 'Omitir';

  @override
  String get playProtagonistBegin => 'Comenzar';

  @override
  String get playEditProtagonistTitle => 'Editar protagonista';

  @override
  String get playEditCharacterTitle => 'Editar personaje';

  @override
  String get playEditCharacterSubtitle =>
      'Tus ediciones son canon — la historia las sigue en el próximo turno. Quitar un dato también suelta ecos que solo existían por él.';

  @override
  String get playEditFieldName => 'Nombre';

  @override
  String get playEditFieldRole => 'Rol';

  @override
  String get playEditFieldAppearance => 'Apariencia';

  @override
  String get playEditFieldPersona => 'Personalidad';

  @override
  String get playEditFieldFacts => 'Datos (uno por línea)';

  @override
  String get playEditFieldCurrentState => 'Estado actual (uno por línea)';

  @override
  String get playEditFieldTowardYou => 'Cómo se siente contigo';

  @override
  String get playEditFieldHiddenThought => 'Lo que no dice';

  @override
  String get playSave => 'Guardar';

  @override
  String get relativeTimeYesterday => 'ayer';

  @override
  String relativeTimeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count meses',
      one: 'hace $count mes',
    );
    return '$_temp0';
  }

  @override
  String get tomeTitle => 'Tomo del Saber';

  @override
  String get tomeTabOverview => 'Resumen';

  @override
  String get tomeTabStory => 'Historia';

  @override
  String get tomeTabArchive => 'Archivo';

  @override
  String get tomeSwitchBonds => 'Lazos';

  @override
  String get tomeSwitchThreads => 'Hilos';

  @override
  String get tomeSwitchPlaces => 'Lugares';

  @override
  String get tomeSwitchAlmanac => 'Almanaque';

  @override
  String get tomeEmptyEyebrow => 'CRÓNICA';

  @override
  String get tomeTimelineEmptyTitle => 'Aún no hay historia';

  @override
  String get tomeTimelineEmptySubtitle =>
      'Tus aventuras quedarán registradas aquí.';

  @override
  String get tomeAlmanacEmptyTitle => 'Aún no hay almanaque';

  @override
  String get tomeAlmanacEmptySubtitle =>
      'Los días de tu historia se registrarán aquí.';

  @override
  String get tomePlacesEmptyTitle => 'Aún no hay lugares';

  @override
  String get tomePlacesEmptySubtitle =>
      'Los lugares que visite tu historia quedarán guardados aquí.';

  @override
  String get tomeBondsEmptyTitle => 'Aún no hay lazos';

  @override
  String get tomeBondsEmptySubtitle =>
      'Cómo se sienten los demás contigo aparecerá aquí.';

  @override
  String get tomeRecapEmptyTitle => 'Aún no hay resumen';

  @override
  String get tomeRecapEmptySubtitle =>
      'Tu historia hasta ahora se reunirá aquí.';

  @override
  String get tomeThreadsEmptyTitle => 'Aún no hay hilos';

  @override
  String get tomeThreadsEmptySubtitle =>
      'Promesas, deudas y preguntas abiertas se reunirán aquí.';

  @override
  String get tomeCharacterMemorySubtitle => 'Lo que recuerda de ti';

  @override
  String get tomeCharacterMemoryEyebrow => 'RECUERDO';

  @override
  String get tomeCharacterMemoryEmptyTitle =>
      'Sus recuerdos aún guardan silencio';

  @override
  String get tomeCharacterMemoryError =>
      'Esos recuerdos siguen siendo suyos por ahora.';

  @override
  String tomeCharacterMemoryEmpty(String name) {
    return '$name aún no guarda nada de ti.';
  }

  @override
  String get tomeMemoryUnresolvedChip => 'sin resolver';

  @override
  String get tomeLocationJournalSubtitle => 'Lo que ocurrió aquí antes';

  @override
  String get tomeLocationJournalEyebrow => 'MEMORIA DEL LUGAR';

  @override
  String get tomeLocationJournalEmptyTitle => 'Este lugar guarda silencio';

  @override
  String get tomeLocationJournalError => 'El lugar guarda silencio por ahora.';

  @override
  String get tomeLocationJournalEmpty => 'Aún no se ha registrado nada aquí.';

  @override
  String get tomeLocationFactsHeading => 'LO QUE ES CIERTO DE ESTE LUGAR';

  @override
  String get tomeLocationCurrentStateHeading => 'CÓMO ESTÁ AHORA';

  @override
  String get tomeLocationMemoriesHeading => 'LO QUE GUARDA ESTE LUGAR';

  @override
  String get tomeLocationMomentsHeading => 'MOMENTOS AQUÍ';

  @override
  String get tomeAlmanacEyebrow => 'ALMANAQUE';

  @override
  String get tomeAlmanacNoDaysTitle => 'Aún no hay días marcados';

  @override
  String get tomeAlmanacNoDaysMessage =>
      'A medida que avanza tu historia, sus días y giros quedarán registrados aquí.';

  @override
  String get tomeAlmanacUnrecordedTime => 'Tiempo sin registro';

  @override
  String get tomeAlmanacPresentMoment => 'MOMENTO ACTUAL';

  @override
  String get tomeAlmanacRealities => 'REALIDADES';

  @override
  String get tomeAlmanacSwitchTitle => '¿Entrar en esta realidad?';

  @override
  String tomeAlmanacSwitchBody(String branchName) {
    return 'Tu historia continuará por \"$branchName\". El camino en el que estás ahora queda preservado, intacto.';
  }

  @override
  String get tomeAlmanacSwitchStay => 'Quedarse';

  @override
  String get tomeAlmanacSwitchConfirm => 'Cruzar';

  @override
  String tomeAlmanacTimePasses(String label) {
    return 'pasa el tiempo — $label';
  }

  @override
  String get tomeBondsEyebrow => 'LAZOS';

  @override
  String get tomeBondsFormingTitle => 'Los lazos aún se están formando';

  @override
  String get tomeBondsFormingMessage =>
      'A medida que conoces personas y tus decisiones les importan, lo que sienten por ti quedará registrado aquí.';

  @override
  String get tomeBondsRepaint => 'Repintar';

  @override
  String get tomeBondsPassedBetween => 'LO QUE PASÓ ENTRE USTEDES';

  @override
  String get tomePlacesEyebrow => 'ATLAS DE LUGARES';

  @override
  String get tomePlacesEmptyAtlasTitle => 'Aún no hay lugares registrados';

  @override
  String get tomePlacesEmptyAtlasMessage =>
      'Cuando tu viaje te lleve a un sitio nuevo, cada lugar recordará lo que pasó allí.';

  @override
  String get tomePlacesYouAreHere => 'ESTÁS AQUÍ';

  @override
  String get tomePlacesNotVisited => 'Aún sin visitar';

  @override
  String tomePlacesMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count momentos',
      one: '$count momento',
    );
    return '$_temp0';
  }

  @override
  String get tomePlaceKindRegion => 'Región';

  @override
  String get tomePlaceKindSettlement => 'Asentamiento';

  @override
  String get tomePlaceKindBuilding => 'Edificio';

  @override
  String get tomePlaceKindArea => 'Zona';

  @override
  String get tomePlaceKindRoom => 'Habitación';

  @override
  String get tomeRecapEyebrow => 'HASTA AHORA';

  @override
  String get tomeRecapBeginningTitle => 'La historia apenas comienza';

  @override
  String get tomeRecapBeginningMessage =>
      'Cuando pasen algunas escenas, un resumen vivo te esperará aquí cada vez que vuelvas.';

  @override
  String get tomeRecapCardHeading => 'LA HISTORIA HASTA AHORA';

  @override
  String get tomeRecapStillHanging => 'AÚN PENDIENTE';

  @override
  String get tomeRecapWhereYouStand => 'CÓMO ESTÁN LOS LAZOS';

  @override
  String get tomeRecapTrustLabel => 'confianza';

  @override
  String get tomeRecapWarmthLabel => 'calidez';

  @override
  String get tomeThreadsEyebrow => 'HILOS ABIERTOS';

  @override
  String get tomeThreadsEmptyListTitle => 'Nada pendiente aún';

  @override
  String get tomeThreadsEmptyListMessage =>
      'Promesas hechas, deudas y preguntas sin respuesta se reunirán aquí cuando cobren peso en la historia.';

  @override
  String get tomeThreadsUnresolvedHeading => 'AÚN SIN RESOLVER';

  @override
  String get tomeThreadsResolvedHeading => 'RESUELTOS';

  @override
  String get echoesEmptySearchTitle => 'No hay ecos que coincidan';

  @override
  String get echoesEmptyTitle => 'Aún no hay ecos';

  @override
  String get echoesEmptySearchSubtitle =>
      'Prueba otra búsqueda o borra los filtros.';

  @override
  String get echoesEmptySubtitle =>
      'Los recuerdos de tu viaje aparecerán aquí.';

  @override
  String get echoesDeleteDialogTitle => '¿Borrar este eco?';

  @override
  String get echoesDeleteDialogBody =>
      'Este recuerdo se olvidará para siempre y se perderá del mundo.';

  @override
  String get echoesDeleteKeep => 'Conservar';

  @override
  String get echoesDeleteConfirm => 'Borrar';

  @override
  String get echoesSearchHint => 'Buscar ecos…';

  @override
  String get echoesFilterUnresolved => 'Sin resolver';

  @override
  String get echoesFilterImportant => 'Importante';

  @override
  String get echoesFilterRelationship => 'Vínculo';

  @override
  String get echoesFilterPromise => 'Promesa';

  @override
  String get echoesFilterObservation => 'Observación';

  @override
  String get echoesFilterEmotion => 'Emoción';

  @override
  String get echoesTypeBond => 'Lazo';

  @override
  String get echoesTypeOath => 'Juramento';

  @override
  String get echoesTypeLore => 'Saber';

  @override
  String get echoesTypeSight => 'Visión';

  @override
  String get echoesTypeFeeling => 'Sentimiento';

  @override
  String get echoesTypeSecret => 'Secreto';

  @override
  String get echoesEditTitle => 'Editar eco';

  @override
  String get echoesEditMemoryLabel => 'Recuerdo';

  @override
  String get echoesEditMemoryHint => 'Qué se recordó...';

  @override
  String get echoesEditTypeLabel => 'Tipo';

  @override
  String get echoesEditImportanceLabel => 'Importancia';

  @override
  String get echoesEditSave => 'Guardar eco';

  @override
  String get echoesCardFaded => 'Desvanecido — ya no está activo';

  @override
  String get keepsakesTitle => 'Recuerdos';

  @override
  String get keepsakesEndOfList => 'Eso es todo lo que has guardado.';

  @override
  String get keepsakesPictureAnother => 'Crear otra imagen';

  @override
  String get keepsakesPagingError => 'No se pudo cargar el resto.';

  @override
  String get keepsakesTryAgain => 'Reintentar';

  @override
  String get keepsakesEmptyPicturesTitle => 'Aún no hay imágenes';

  @override
  String get keepsakesEmptyPicturesBody =>
      'Aún no hay imágenes. Mantén presionado un momento y elige Crear imagen.';

  @override
  String get keepsakesEmptyFilmsTitle => 'Aún no hay videos';

  @override
  String get keepsakesEmptyFilmsBody =>
      'Aún no hay videos. Mantén presionado un momento y elige Crear video, o mantén presionada una línea hablada.';

  @override
  String get keepsakesEmptyFacesTitle => 'Aún no hay rostros';

  @override
  String get keepsakesEmptyFacesBody =>
      'Aún no hay rostros. Aparecen cuando creas imágenes o videos de las personas en tus historias.';

  @override
  String get keepsakesEmptyAllTitle => 'Nada guardado aún';

  @override
  String get keepsakesShowAll => 'Mostrar todo';

  @override
  String get keepsakesEmptyWithSavesBody =>
      'Mantén presionado cualquier momento de una historia para crear una imagen o video. Lo que crees se reúne aquí.';

  @override
  String get keepsakesOpenRealms => 'Abrir tus reinos';

  @override
  String get keepsakesEmptyNoSavesBody =>
      'Comienza una historia y crea imágenes o videos de los momentos que vale la pena guardar.';

  @override
  String get keepsakesFindWorld => 'Buscar un mundo';

  @override
  String get keepsakesErrorTitle => 'Fuera de alcance';

  @override
  String get keepsakesErrorBody =>
      'Tus Recuerdos están fuera de alcance. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get keepsakesFadedTile => 'Este recuerdo se ha desvanecido';

  @override
  String get keepsakesRemoveTitle => 'Quitar de Recuerdos';

  @override
  String get keepsakesRemoveBody =>
      'Esto oculta esta pieza de tus Recuerdos. Sigue estando en tu historia.';

  @override
  String get keepsakesRemoveConfirm => 'Quitar';

  @override
  String get keepsakesCaptionMore => 'más';

  @override
  String get keepsakesReturnToMoment => 'Volver a este momento';

  @override
  String get keepsakesOpenTheirCard => 'Abrir ficha';

  @override
  String get keepsakesStoryNoLongerHere => 'Una historia que ya no está aquí';

  @override
  String get keepsakesStoryFallback => 'Una historia';

  @override
  String get keepsakesFilterPictures => 'Imágenes';

  @override
  String get keepsakesFilterFilms => 'Videos';

  @override
  String get keepsakesFilterFaces => 'Rostros';

  @override
  String get keepsakesFeedViewTooltip => 'Vista de feed';

  @override
  String get keepsakesGridViewTooltip => 'Vista de cuadrícula';

  @override
  String get personasTitle => 'Identidades';

  @override
  String get personasSubtitleEmpty => 'Quién eres en cada historia';

  @override
  String personasSavedIdentitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count identidades guardadas',
      one: '$count identidad guardada',
    );
    return '$_temp0';
  }

  @override
  String get personasSearchLabel => 'Buscar identidades';

  @override
  String get personasNewButton => 'Nueva identidad';

  @override
  String get personasLoadError => 'No se pudieron cargar tus identidades.';

  @override
  String get personasEmptySearch =>
      'Ninguna identidad coincide con esa búsqueda.';

  @override
  String get personasEmpty => 'Aún no hay identidades.';

  @override
  String get personasCreateButton => 'Crear identidad';

  @override
  String get personasGiveFace => 'Crear tu rostro';

  @override
  String get personasEmptyEyebrow => 'BÓVEDA DE IDENTIDADES';

  @override
  String get personasErrorEyebrow => 'CONEXIÓN PERDIDA';

  @override
  String get personasEmptyTitle => '¿En quién te convertirás?';

  @override
  String get personasErrorTitle => 'Tus identidades están fuera de alcance';

  @override
  String get personasEmptyMessage =>
      'Crea una identidad reutilizable para tus viajes. Tu nombre, tu voz y tu historia comienzan aquí.';

  @override
  String get personasEditorNewTitle => 'Nueva identidad';

  @override
  String get personasEditorEditTitle => 'Editar identidad';

  @override
  String get personasEditorNewSubtitle =>
      'Una identidad reutilizable para tus viajes.';

  @override
  String get personasEditorEditSubtitle =>
      'Refina la identidad que llevas a tus viajes.';

  @override
  String get personasFieldNameHint =>
      'El nombre con el que quieres que te conozcan';

  @override
  String get personasFieldIdentityLabel => 'IDENTIDAD';

  @override
  String get personasFieldAgeLabel => 'Edad';

  @override
  String get personasFieldAgeHint => 'Opcional · 13–120';

  @override
  String get personasFieldEssenceLabel => 'Esencia';

  @override
  String get personasFieldEssenceHint => 'Algunos rasgos, una voz o un pasado.';

  @override
  String get personasFieldEssenceHelper =>
      'Esto ayuda a un mundo a reconocer quién eres.';

  @override
  String get personasFieldNotesLabel => 'Notas privadas';

  @override
  String get personasFieldNotesHint =>
      'Cualquier otro detalle que quieras recordar.';

  @override
  String get personasFieldNotesHelper =>
      'Detalles opcionales para futuros viajes.';

  @override
  String get personasEditorSaving => 'Guardando identidad…';

  @override
  String get personasEditorSave => 'Guardar identidad';

  @override
  String get personasFieldRequired => 'OBLIGATORIO';

  @override
  String get personasFieldOptional => 'OPCIONAL';

  @override
  String get mediaSpeaking => 'Hablando';

  @override
  String get mediaTakingShape => 'Tomando forma…';

  @override
  String get mediaTapToTryAgain => 'Toca para reintentar';

  @override
  String get mediaViewerBarrierLabel => 'Visor multimedia';

  @override
  String get mediaSpokenHearIt => 'Escuchar';

  @override
  String get mediaSpokenSeeThemSayIt => 'Ver la línea en video';

  @override
  String get groupChatJoinGroupTitle => 'Unirse a un grupo';

  @override
  String get groupChatNoGroupsToJoin => 'No hay grupos disponibles por ahora.';

  @override
  String get groupChatTitle => 'Chats';

  @override
  String get groupChatMakeYourOwn => 'Crea tu propio grupo';

  @override
  String get groupChatYourPeople => 'Tu gente, tus palabras.';

  @override
  String get groupChatYourGroups => 'Tus grupos';

  @override
  String get groupChatEmptyPrompt =>
      'Los chats grupales siempre están activos. Entra y di algo.';

  @override
  String get groupChatJoinGroupHeading => 'ÚNETE A UN GRUPO';

  @override
  String get groupChatSeeAll => 'Ver todo';

  @override
  String groupChatPreviewYou(String text) {
    return 'Tú: $text';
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
  String get groupChatCreateGroup => 'Crear un grupo';

  @override
  String get groupChatNoCreatedGroupsTitle =>
      'Todavía no has creado ningún grupo.';

  @override
  String get groupChatNoCreatedGroupsMessage =>
      'Crea a algunas personas y empezarán a hablar.';

  @override
  String get groupChatEnteringGroup => 'Entrando al grupo';

  @override
  String get groupChatJoinError => 'No se pudo entrar a ese grupo.';

  @override
  String get groupChatFallbackTitle => 'Chat grupal';

  @override
  String get groupChatShowLess => 'Menos';

  @override
  String get groupChatShowMore => 'Más';

  @override
  String get groupChatWhosInIt => 'QUIÉNES ESTÁN';

  @override
  String get groupChatBackLabel => 'Volver';

  @override
  String get groupChatOpenButton => 'Abrir';

  @override
  String get groupChatJoinButton => 'Unirse';

  @override
  String get groupRoomErrorInsufficientInk =>
      'La tinta de la historia se está agotando. Recarga tu reserva para continuar.';

  @override
  String get groupRoomErrorOffline => 'Estás sin conexión. Reconectando…';

  @override
  String get groupRoomErrorBusy => 'Alguien ya está respondiendo. Un momento…';

  @override
  String get groupRoomErrorRateLimited =>
      'Espera un momento antes de enviar de nuevo.';

  @override
  String get groupRoomErrorSignInRequired =>
      'Inicia sesión para enviar mensajes.';

  @override
  String get groupRoomErrorResting =>
      'La tinta está descansando. Volverá pronto.';

  @override
  String get groupRoomErrorNotFound => 'No se pudo encontrar esa conversación.';

  @override
  String get groupRoomErrorRejected => 'No se pudo enviar ese mensaje.';

  @override
  String get groupRoomErrorFailed => 'No se pudo completar la solicitud.';

  @override
  String get groupRoomInkDryBody =>
      'Tu reserva de tinta se ha agotado. Recarga tu Tinta para que las palabras sigan fluyendo.';

  @override
  String get groupRoomEnteringChat => 'Entrando al chat';

  @override
  String get groupRoomOpenErrorTitle => 'No se pudo abrir el chat';

  @override
  String get groupRoomOpenErrorBody =>
      'No se pudo establecer la conexión. Revisa tu red e intenta de nuevo.';

  @override
  String get groupRoomAboutTooltip => 'Sobre este grupo';

  @override
  String get groupRoomTabChat => 'Chat';

  @override
  String get groupRoomTabActions => 'Acciones';

  @override
  String get groupRoomNoActionsTitle => 'Sin acciones todavía';

  @override
  String get groupRoomNoActionsBody =>
      'Di lo que haces en el chat y reaccionarán.';

  @override
  String get groupRoomActionBadge => 'ACCIÓN';

  @override
  String get groupRoomBondHeading => 'LAZO';

  @override
  String get groupRoomSetBondYourself => 'Ajustarlo por tu cuenta';

  @override
  String get groupRoomRecentMomentsHeading => 'MOMENTOS RECIENTES';

  @override
  String get groupRoomMessageButton => 'Mensaje';

  @override
  String get groupRoomComposerActionHint => 'Di lo que haces. Reaccionarán.';

  @override
  String get groupRoomComposerMessageHint => 'Escribe un mensaje…';

  @override
  String get groupRoomActionModeOnTooltip => 'Modo acción activado';

  @override
  String get groupRoomWriteActionTooltip => 'Escribir una acción';

  @override
  String groupRoomTypingIndicator(String name) {
    return '$name está escribiendo…';
  }

  @override
  String get groupRoomIntroJoinCta => 'Entrar al chat';

  @override
  String get groupRoomIntroBackCta => 'Volver al chat';

  @override
  String get groupRoomIntroWhosHere => 'Quién está aquí';

  @override
  String get groupRoomChatLanguage => 'Idioma del chat';

  @override
  String get groupRoomChatLanguageHeading => 'IDIOMA DEL CHAT';

  @override
  String get groupRoomRewindDialogTitle => '¿Retroceder el chat?';

  @override
  String get groupRoomRewindDialogBody =>
      'Este turno y todo lo que vino después se eliminarán, incluidos los mensajes posteriores en el grupo y en los chats directos. Esto no se puede deshacer.';

  @override
  String get groupRoomSomeoneFallback => 'Alguien';

  @override
  String get groupRoomAskForSelfie => 'Pedir una selfie';

  @override
  String get groupRoomStatusQueued => 'En cola';

  @override
  String get groupRoomStatusSending => 'Enviando…';

  @override
  String get groupRoomEmptyList => 'La conversación comienza contigo.';

  @override
  String get groupRoomRewinding => 'Retrocediendo el chat';

  @override
  String get groupRoomRewindErrorBusy =>
      'Espera a que termine la respuesta e intenta de nuevo.';

  @override
  String get groupRoomRewindErrorOffline =>
      'Estás sin conexión. Intenta de nuevo cuando vuelvas.';

  @override
  String get groupRoomRewindErrorSignIn =>
      'Inicia sesión para retroceder este chat.';

  @override
  String get groupRoomRewindErrorFailed =>
      'No se pudo retroceder el chat. Intenta de nuevo.';

  @override
  String get groupRoomSelfieFailed => 'Esta foto no llegó.';

  @override
  String groupRoomSelfieRestingTomorrow(String time) {
    return 'Más fotos mañana a las $time';
  }

  @override
  String groupRoomSelfieRestingToday(String time) {
    return 'Más fotos a las $time';
  }

  @override
  String get groupRoomSelfieTapForPicture => 'Toca para ver la foto';

  @override
  String get groupRoomNoDirectMessagesYet => 'Sin mensajes directos aún';

  @override
  String get groupRoomMembersHeading => 'MIEMBROS';

  @override
  String get groupRoomNoMembersFound => 'No se encontraron miembros';

  @override
  String get groupRoomMemberWaiting => 'Esperando';

  @override
  String get groupRoomPushAskTitle => '¿Quieres saber cuando te respondan?';

  @override
  String get groupRoomPushAskBody =>
      'Te avisaremos cuando alguien de tus chats te escriba. Nunca de noche.';

  @override
  String get groupRoomPushAskConfirm => 'Sí, avísame';

  @override
  String get groupCreateTitleNew => 'Nuevo grupo';

  @override
  String get groupCreateTitleLoading => 'Grupo';

  @override
  String get groupCreateTitleEditing => 'Tu grupo';

  @override
  String get groupCreateSaved => 'Guardado';

  @override
  String get groupCreateStartOver => 'Empezar de nuevo';

  @override
  String get groupCreateDeleteGroup => 'Eliminar grupo';

  @override
  String get groupCreateClosenessJustMet => 'Apenas se conocen';

  @override
  String get groupCreateClosenessFriend => 'Amistad';

  @override
  String get groupCreateClosenessCrush => 'Siente algo por ti';

  @override
  String get groupCreateClosenessRival => 'Rival';

  @override
  String get groupCreateDeleteTitle => '¿Eliminar este grupo?';

  @override
  String get groupCreateDeleteBody =>
      'Los chats que ya empezaron con él siguen activos.';

  @override
  String get groupCreateLeaveTitle => '¿Salir sin guardar?';

  @override
  String get groupCreateLeaveBody => 'Se perderán los cambios sin guardar.';

  @override
  String get groupCreateLeaveConfirm => 'Salir';

  @override
  String get groupCreateLeaveCancel => 'Seguir editando';

  @override
  String get groupCreateStartOverTitle => '¿Empezar de nuevo?';

  @override
  String get groupCreateStartOverBody =>
      'Esto vuelve a lo que escribiste. Lo escrito aquí se perderá.';

  @override
  String get groupCreateStartOverCancel => 'Conservar esto';

  @override
  String get groupCreateStopDraftingTitle => '¿Dejar de crear este grupo?';

  @override
  String get groupCreateStopDraftingBody =>
      'Siempre puedes volver a escribirlo desde el formulario.';

  @override
  String get groupCreateStopDraftingConfirm => 'Detener';

  @override
  String get groupCreateStopDraftingCancel => 'Seguir esperando';

  @override
  String get groupCreateDraftingGenericWants => 'Descubriendo lo que quieren';

  @override
  String get groupCreateDraftingGenericTalks => 'Definiendo cómo hablan';

  @override
  String get groupCreateDraftingGenericLooks =>
      'Decidiendo a quién miran primero';

  @override
  String get groupCreateDraftingArgue => 'Dándoles algo por lo que discutir';

  @override
  String groupCreateDraftingPersonWants(String name) {
    return 'Descubriendo qué quiere $name';
  }

  @override
  String groupCreateDraftingPersonTalks(String name) {
    return 'Definiendo cómo habla $name';
  }

  @override
  String groupCreateDraftingPersonLooks(String name) {
    return 'Decidiendo a quién mira primero $name';
  }

  @override
  String get groupCreateDraftingTitle => 'Escribiendo tu grupo';

  @override
  String get groupCreateDraftingEta => 'Suele tardar menos de un minuto.';

  @override
  String groupCreatePersonNumber(int index) {
    return 'Persona $index';
  }

  @override
  String get groupCreatePersonNameHint => 'Nombre…';

  @override
  String get groupCreateClosenessLabel => 'Relación contigo';

  @override
  String get groupCreateLookLabel => 'Apariencia';

  @override
  String get groupCreateLookHint =>
      'Rizos oscuros, gafas de montura fina, mirada intensa…';

  @override
  String get groupCreatePersonalityLabel => 'Personalidad';

  @override
  String get groupCreatePersonalityHint =>
      'Humor seco, calidez por dentro, lealtad a prueba de todo…';

  @override
  String get groupCreateKnowsYouLabel => 'Cómo te conoce';

  @override
  String get groupCreateKnowsYouHint =>
      'Se conocieron por una amistad en común hace dos veranos…';

  @override
  String get groupCreateRemovePerson => 'Quitar a esta persona';

  @override
  String get groupCreateDone => 'Listo';

  @override
  String get groupCreateFormTitleHint => 'Ponle nombre a tu grupo';

  @override
  String get groupCreateFormSettingLabel => '¿De dónde se conocen entre sí?';

  @override
  String get groupCreateFormSettingHint =>
      'Un muro de escalada en Lisboa, viejas amistades…';

  @override
  String get groupCreateMatureTitle => 'Conversaciones para adultos';

  @override
  String get groupCreateMatureSubtitle =>
      'Todas las personas del grupo son mayores de edad.';

  @override
  String get groupCreateWriteMyGroup => 'Escribir mi grupo';

  @override
  String get groupCreateNeedsNameAndLook => 'Falta nombre y apariencia';

  @override
  String get groupCreateNeedsName => 'Falta un nombre';

  @override
  String get groupCreateNeedsLook => 'Falta la apariencia';

  @override
  String get groupCreateNeedsAge => 'Falta la edad';

  @override
  String get groupCreateNeedsMoreDetail => 'Faltan más detalles';

  @override
  String get groupCreateEditorNeedsLook => 'Falta la apariencia';

  @override
  String get groupCreateNewFaceAfterSave => 'Nuevo rostro al guardar';

  @override
  String get groupCreateAddPerson => 'Añadir persona';

  @override
  String get groupCreateSomeoneNew => 'Nueva persona';

  @override
  String get groupCreateTapToDescribe => 'Toca para describir';

  @override
  String get groupCreatePainting => 'Pintando…';

  @override
  String get groupCreatePaintAgain => 'Pintar de nuevo';

  @override
  String get groupCreatePaintFace => 'Pintar un rostro';

  @override
  String get groupCreateRefusedLine =>
      'Esta línea no se puede guardar. Cámbiala.';

  @override
  String groupCreateMissingFaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas aún necesitan un rostro.',
      one: '1 persona aún necesita un rostro.',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateWhoIsSpeaking => '¿Quién está hablando?';

  @override
  String get groupCreateEditorTitleHint => 'Título del grupo…';

  @override
  String get groupCreateEditorDescriptionHint => 'Sobre este grupo…';

  @override
  String get groupCreatePaintEveryone => 'Pintar a todos';

  @override
  String get groupCreateTapAnyoneHint =>
      'Toca a cualquier persona para leer o editar.';

  @override
  String get groupCreateTheStoryHeading => 'LA HISTORIA';

  @override
  String get groupCreateFoldHowItBegins => 'Cómo empieza';

  @override
  String get groupCreateSeedPromptHint => 'Guía de cómo se comporta el grupo…';

  @override
  String get groupCreateFoldSetting => 'El escenario';

  @override
  String get groupCreateGlobalLoreHint =>
      'Dónde está este grupo y su trasfondo…';

  @override
  String get groupCreateFoldTopics => 'De qué hablan';

  @override
  String groupCreateTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temas',
      one: '1 tema',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldOpening => 'La primera conversación';

  @override
  String groupCreateLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas',
      one: '1 línea',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateTopicHint => 'Un tema del que hablan…';

  @override
  String get groupCreateAddTopic => 'Añadir tema';

  @override
  String get groupCreateAddLine => 'Añadir línea';

  @override
  String get groupCreateSelectSpeaker => 'Elegir quién habla';

  @override
  String get groupCreateOpeningLineHint => 'Línea inicial…';

  @override
  String get groupCreateShareButton => 'Compartir';

  @override
  String get groupCreateStartChatting => 'Empezar a chatear';

  @override
  String get groupCreateRoleLabel => 'Quién es';

  @override
  String get groupCreateRoleHint =>
      'Ej.: Cliente habitual, barista, principiante…';

  @override
  String get groupCreatePaintedFromLook => 'Pintado según su apariencia.';

  @override
  String get groupCreateFaceWillReset =>
      'Este rostro se volverá a pintar cuando guardes.';

  @override
  String get groupCreateFoldTalkAndWants => 'Cómo habla y qué quiere';

  @override
  String get groupCreateSpeechLabel => 'Cómo habla';

  @override
  String get groupCreateSpeechHint =>
      'Frases cortas y directas. Suele omitir pronombres.';

  @override
  String get groupCreateWantsLabel => 'Qué quiere';

  @override
  String get groupCreateWantsHint =>
      'Motivar a todos a superar sus mejores marcas.';

  @override
  String get groupCreateTalkativenessLabel => 'Cuánto habla';

  @override
  String get groupCreateTalkativenessQuiet => 'Más escucha';

  @override
  String get groupCreateTalkativenessBalanced => 'Participa';

  @override
  String get groupCreateTalkativenessChatty => 'Habla mucho';

  @override
  String get groupCreateIntimacyLabel => 'Cuando se vuelve íntimo';

  @override
  String get groupCreateIntimacyHint =>
      'Va al grano, presta atención y olvida la competencia.';

  @override
  String get groupCreateFoldVoice => 'Cosas que dice';

  @override
  String get groupCreateFoldFirstTexts => 'Primeros mensajes para ti';

  @override
  String groupCreateMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes',
      one: '1 mensaje',
    );
    return '$_temp0';
  }

  @override
  String get groupCreateFoldDay => 'Su día';

  @override
  String get groupCreateDaySummary => 'De la mañana a la noche';

  @override
  String get groupCreateSampleLines => 'Líneas de ejemplo';

  @override
  String get groupCreateAddButton => 'Añadir';

  @override
  String get groupCreateVoiceLineHint => 'Algo que diría…';

  @override
  String groupCreateMessageNumber(int index) {
    return 'Mensaje $index';
  }

  @override
  String get groupCreateFirstTextHint => 'Primer mensaje que envía…';

  @override
  String get groupCreateStatusMorning => 'Mañana';

  @override
  String get groupCreateStatusAfternoon => 'Tarde';

  @override
  String get groupCreateStatusEvening => 'Atardecer';

  @override
  String get groupCreateStatusNight => 'Noche';

  @override
  String get groupCreateStatusMorningHint => 'Qué hace por la mañana…';

  @override
  String get groupCreateStatusAfternoonHint => 'Qué hace por la tarde…';

  @override
  String get groupCreateStatusEveningHint => 'Qué hace al atardecer…';

  @override
  String get groupCreateStatusNightHint => 'Qué hace por la noche…';

  @override
  String groupCreateCharsLeft(int count) {
    return '$count restantes';
  }

  @override
  String get forgeRouteSignInTitle => 'Inicia sesión para forjar';

  @override
  String get forgeRouteSignInBody =>
      'Necesitas una cuenta para usar la forja arcana.';

  @override
  String get forgeRouteUpgradeTitle => 'Asciende para forjar';

  @override
  String get forgeRouteUpgradeBody =>
      'La creación de mundos está reservada para quienes tienen el plan Premium o Creador. Puedes mejorar tu plan desde tu perfil.';

  @override
  String get forgeRouteLoadingWorld => 'Cargando mundo…';

  @override
  String get forgeRouteLoadErrorTitle => 'No se pudo cargar el mundo';

  @override
  String get forgeRouteLoadErrorFallback =>
      'No se pudo abrir este mundo en la forja.';

  @override
  String get myWorldsSubtitle => 'Tus creaciones';

  @override
  String get myWorldsNoMatching => 'Ningún mundo coincide';

  @override
  String get myWorldsNoWorldsYet => 'Aún no hay mundos';

  @override
  String myWorldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mundos',
      one: '1 mundo',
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
      other: '$count BORRADORES',
      one: '1 BORRADOR',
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
    );
    return '$_temp0';
  }

  @override
  String get myWorldsUnauthTitle => 'Inicia sesión para forjar mundos';

  @override
  String get myWorldsUnauthBody =>
      'Solo quienes han iniciado sesión pueden usar la forja arcana y dar vida a nuevos reinos.';

  @override
  String get myWorldsUpgradeTitle => 'ASCIENDE PARA FORJAR';

  @override
  String get myWorldsUpgradeBody =>
      'La creación de mundos está reservada para quienes tienen el plan Premium o Creador. Mejora tu pacto para desbloquear la forja arcana.';

  @override
  String get myWorldsUpgradeFeaturePublishTitle => 'Crear y publicar mundos';

  @override
  String get myWorldsUpgradeFeaturePublishSubtitle =>
      'Comparte tus reinos con quienes exploran Everlore';

  @override
  String get myWorldsUpgradeFeatureVoicesTitle => 'Voces personalizadas';

  @override
  String get myWorldsUpgradeFeatureVoicesSubtitle =>
      'Define la voz y el alma del Oráculo';

  @override
  String get myWorldsUpgradeFeatureStatsTitle => 'Define lo que mide el mundo';

  @override
  String get myWorldsUpgradeFeatureStatsSubtitle =>
      'Salud, maná, honor — tus reglas';

  @override
  String get myWorldsUpgradeFeatureThreadsTitle => 'Forjar hilos de escena';

  @override
  String get myWorldsUpgradeFeatureThreadsSubtitle =>
      'Da forma al combate, el diálogo y la exploración';

  @override
  String get myWorldsUpgradeFooter => 'Mejora de plan disponible en tu perfil';

  @override
  String get myWorldsEmptyEyebrow => 'LA FORJA';

  @override
  String get myWorldsEmptySearchTitle => 'No se encontraron mundos';

  @override
  String get myWorldsEmptyTitle => 'Tu forja te espera';

  @override
  String get myWorldsEmptySearchMessage =>
      'Prueba otro título o borra la búsqueda para ver todas tus creaciones.';

  @override
  String get myWorldsEmptyMessage =>
      'Da forma a la historia, fija las reglas y publica un mundo para que otras personas lo descubran.';

  @override
  String get myWorldsEmptyAction => 'Forjar tu primer mundo';

  @override
  String get myWorldsSearchHint => 'Buscar tus mundos';

  @override
  String get myWorldsStatusPublishing => 'Publicando…';

  @override
  String get myWorldsStatusDraft => 'Borrador';

  @override
  String get myWorldsStatusPrivate => 'Solo para ti';

  @override
  String get myWorldsStatusPending => 'Esperando el sello';

  @override
  String get myWorldsStatusApproved => 'Compartido';

  @override
  String get myWorldsStatusChangesRequested => 'Necesita cambios';

  @override
  String myWorldsReviewNeedsChanges(String title) {
    return '$title necesita cambios';
  }

  @override
  String myWorldsReviewApproved(String title) {
    return '$title ahora está compartido con todos';
  }

  @override
  String get myWorldsReviewEditWorld => 'Editar mundo';

  @override
  String get forgeWorldTypeSentient => 'Alma consciente';

  @override
  String get forgeWorldTypeGameMaster => 'Director de juego';

  @override
  String myWorldsStatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atributos',
      one: '1 atributo',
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
      other: 'hace $count meses',
      one: 'hace 1 mes',
    );
    return '$_temp0';
  }

  @override
  String get myWorldsActionReleasing => 'Publicando…';

  @override
  String get myWorldsActionPublish => 'Publicar';

  @override
  String get myWorldsActionPreview => 'Vista previa';

  @override
  String get myWorldsOptionsTooltip => 'Opciones del mundo';

  @override
  String get myWorldsOptionMakePrivate => 'Dejarlo solo para ti';

  @override
  String get myWorldsOptionShareWithAll => 'Compartir con todos';

  @override
  String get myWorldsDeleteDraftTitle => '¿Deshacer este mundo?';

  @override
  String get myWorldsDeletePublishedTitle => '¿Destruir este mundo?';

  @override
  String get myWorldsDeleteDraftBody =>
      'Este borrador se eliminará de forma permanente. Esta acción no se puede deshacer.';

  @override
  String get myWorldsDeletePublishedBody =>
      'Esto eliminará de forma permanente tu mundo y todos los reinos creados a partir de él. Esta acción no se puede deshacer.';

  @override
  String get myWorldsDeleteKeepButton => 'Conservar mundo';

  @override
  String get myWorldsDeleteError =>
      'No se pudo completar la eliminación. Este mundo sigue aquí — inténtalo de nuevo.';

  @override
  String get myWorldsDeleting => 'Destruyendo…';

  @override
  String get forgePublishError =>
      'No se pudo publicar en este momento. Inténtalo de nuevo.';

  @override
  String get forgePublishGroupTitle => '¿Quién puede unirse a este grupo?';

  @override
  String get forgePublishWorldTitle => '¿Quién puede entrar en este mundo?';

  @override
  String get forgePublishGroupPrivateDesc =>
      'Listo para chatear ahora. Solo tú lo verás.';

  @override
  String get forgePublishWorldPrivateDesc =>
      'Listo para jugar ahora. Solo tú lo verás.';

  @override
  String get forgePublishGroupPublicTitle => 'Para todos';

  @override
  String get forgePublishWorldPublicTitle => 'Para todos';

  @override
  String get forgePublishGroupPublicDesc =>
      'Revisamos cada grupo compartido primero, normalmente en un día. Puedes chatear en él mientras esperas.';

  @override
  String get forgePublishWorldPublicDesc =>
      'Revisamos cada mundo compartido primero, normalmente en un día. Puedes jugarlo mientras esperas.';

  @override
  String get forgePublishActionShareEveryone => 'Compartir con todos';

  @override
  String get forgePublishActionKeepPrivate => 'Dejarlo solo para mí';

  @override
  String get forgePublishChangeLater => 'Puedes cambiar esto después.';

  @override
  String get forgePublishNeedsFacesFallback =>
      'Cada persona necesita un rostro primero.';

  @override
  String get forgeAutofillDrafting => 'Esbozando…';

  @override
  String get forgeAutofillSummon => 'Invocar un borrador';

  @override
  String forgeAutofillConjuring(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character': 'Conjurando tu personaje — un momento.',
      'other': 'Conjurando tu mundo — un momento.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillSubtitle =>
      'Describe tu idea y fija el tono — todo queda esbozado para que lo edites.';

  @override
  String get forgeAutofillCharacterHint =>
      'ej.: una amistad de la infancia testaruda que en secreto es una estrella';

  @override
  String get forgeAutofillWorldHint =>
      'ej.: una cafetería mágica y acogedora en una ciudad flotante en las nubes';

  @override
  String get forgeAutofillSheetEyebrow => 'CONJURAR BORRADOR';

  @override
  String forgeAutofillSheetPrompt(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character':
          '¿Cómo debería ser este personaje? Descríbelo como quieras — con unas pocas palabras basta. El borrador llena cada detalle (incluida la descripción de la imagen), y puedes editarlo todo después.',
      'other':
          '¿Cómo debería ser este mundo? Descríbelo como quieras — con unas pocas palabras basta. El borrador llena cada detalle (incluida la descripción de la imagen), y puedes editarlo todo después.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillDraftButton => 'Crear borrador';

  @override
  String get forgeAutofillSteersHeading => 'GUÍA ESTE BORRADOR';

  @override
  String get forgeAutofillWorldTypeLabel => 'Tipo de mundo';

  @override
  String get forgeMatureLabel => 'Adulto';

  @override
  String forgeAutofillMatureOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'character':
          'El borrador de este personaje puede explorar temas para adultos.',
      'other': 'El borrador de este mundo puede explorar temas para adultos.',
    });
    return '$_temp0';
  }

  @override
  String get forgeAutofillMatureOff =>
      'El borrador se mantiene en temas aptos para todos.';

  @override
  String get forgeVoicePickerDefaultLabel => 'VOZ Y ESTILO';

  @override
  String get forgeVoicePickerSubtitle =>
      'Cómo debería leerse — dicción, energía y ritmo. Queda fijado en tu mundo; quienes juegan no pueden cambiarlo.';

  @override
  String get forgeVoicePickerNotesLabel => 'NOTAS PERSONALIZADAS (OPCIONAL)';

  @override
  String get forgeVoicePickerNotesHint =>
      'Afina la voz — ej.: \"suelta palabrotas cuando se pone nerviosa; humor seco e impasible\".';

  @override
  String get forgeImageHeading => 'AVATAR Y FONDO';

  @override
  String get forgeImageSubtitle =>
      'Invoca un retrato o sube el tuyo. La misma imagen aparece en la tarjeta y como fondo de la escena; las imágenes subidas se conservan y optimizan para cargar rápido. Se admiten PNG, JPEG, WebP y HEIC.';

  @override
  String get forgeImageLoading => 'Cargando…';

  @override
  String get forgeImageLoadFailed => 'No se pudo cargar la imagen';

  @override
  String get forgeImageSemanticLabel => 'Arte del mundo';

  @override
  String get forgeImageConjuringNew => 'Conjurando una nueva versión…';

  @override
  String get forgeImageConjuring => 'Conjurando tu imagen…';

  @override
  String get forgeImageEmpty => 'Aún no hay imagen';

  @override
  String get forgeImagePromptLabel => 'Cómo debería verse';

  @override
  String get forgeImagePromptHint =>
      'Describe el aspecto o usa “Invocar un borrador” para llenarlo.';

  @override
  String get forgeImageRegenerate => 'Conjurar de nuevo';

  @override
  String get forgeImageGenerate => 'Conjurar imagen';

  @override
  String get forgeImageReplaceUpload => 'Cambiar por tu imagen';

  @override
  String get forgeImageUploadOwn => 'Subir tu imagen';

  @override
  String get forgeStepPortrait => 'RETRATO';

  @override
  String get forgeDiscardBody =>
      'Nada de lo que escribiste aquí se ha guardado todavía. Si sales ahora, se perderá.';

  @override
  String get forgeDiscardKeepButton => 'Seguir forjando';

  @override
  String get forgeDiscardConfirmButton => 'Descartar';

  @override
  String get createCharacterStepWho => 'QUIÉN ES';

  @override
  String get createCharacterStepVoice => 'VOZ E HISTORIA';

  @override
  String get createCharacterDiscardTitle =>
      '¿Dejar este personaje sin terminar?';

  @override
  String get createCharacterWhoIntro =>
      'Crea a alguien con quien hablar. Recordará tus conversaciones y crecerá con ellas. Su historia de fondo puede traer personajes secundarios a escena — sin necesidad de sistemas de mundo.';

  @override
  String get createCharacterNameHint => 'ej.: Mira, Capitán Vale, Aria…';

  @override
  String get createCharacterTaglineLabel => 'Frase breve';

  @override
  String get createCharacterTaglineHint =>
      'Una línea corta — ¿quién es a primera vista?';

  @override
  String get createCharacterPersonalityLabel => 'Personalidad';

  @override
  String get createCharacterPersonalityHint =>
      '¿Cómo piensa, habla y te trata? Su humor, manías y relación contigo.';

  @override
  String get createCharacterVoiceIntro =>
      'Cómo suena y qué sabe siempre. Todo es opcional — si lo saltas, igual cobrará vida.';

  @override
  String get createCharacterGreetingLabel => 'Saludo';

  @override
  String get createCharacterGreetingHint =>
      'Lo primero que dice cuando comienza la historia.';

  @override
  String get createCharacterBackstoryLabel => 'Pasado y mundo';

  @override
  String get createCharacterBackstoryHint =>
      'Todo lo que debería saber siempre — su pasado, escenario, relaciones.';

  @override
  String get createCharacterPortraitIntro =>
      'Un retrato opcional — aparece en su tarjeta y como fondo de la escena. Usa “Invocar un borrador” o descríbelo a tu manera.';

  @override
  String get createCharacterHeaderTitle => 'NUEVO PERSONAJE';

  @override
  String get createCharacterMatureTitle => 'Personaje adulto';

  @override
  String get createCharacterMatureSubtitle =>
      'Permite temas para adultos si los activas en tus preferencias. También guía “Invocar un borrador”.';

  @override
  String get createCharacterSubmitButton => 'Crear y chatear';

  @override
  String get forgeResubmitTitle => '¿Enviarlo a revisión de nuevo?';

  @override
  String get forgeResubmitBody =>
      'Los cambios en un mundo compartido se revisan de nuevo antes de volver a Explorar. Puedes seguir jugándolo mientras tanto.';

  @override
  String get forgeResubmitConfirm => 'Guardar y reenviar';

  @override
  String get forgeDiscardWorldTitle => '¿Dejar este mundo sin terminar?';

  @override
  String get forgeStepEssence => 'LA ESENCIA';

  @override
  String get forgeStepVoice => 'VOZ DEL ORÁCULO';

  @override
  String get forgeStepLore => 'SABER ANTIGUO';

  @override
  String get forgeStepForces => 'FUERZAS VITALES';

  @override
  String get forgeHeaderEditWorld => 'EDITAR MUNDO';

  @override
  String get forgeHeaderForgeWorld => 'FORJAR MUNDO';

  @override
  String get forgeSubmitButton => 'FORJAR ESTE MUNDO';

  @override
  String get forgeEssenceIntro =>
      'Define un escenario completo de rol. Darás forma a su historia, hilos de escena, elenco y sistemas en los próximos pasos.';

  @override
  String get forgeWorldNameLabel => 'Nombre del mundo';

  @override
  String get forgeWorldNameHint =>
      'El nombre por el que lo conocerán en sus aventuras';

  @override
  String get forgeWorldNamePlaceholder =>
      'ej.: Los Reinos Quebrados, Nacidos del Velo...';

  @override
  String get forgeWorldDescLabel => 'Descripción del mundo';

  @override
  String get forgeWorldDescHint =>
      'Un resumen atractivo que se muestra al explorar mundos';

  @override
  String get forgeWorldDescPlaceholder =>
      'Describe el mundo, su tono y qué tipo de aventura aguarda...';

  @override
  String get forgeWorldTypeHeading => 'TIPO DE MUNDO';

  @override
  String get forgeWorldTypeSentientSubtitle =>
      'Un personaje principal con mente propia — la historia, escenas, elenco y sistemas siguen perteneciendo al escenario';

  @override
  String get forgeWorldTypeGameMasterSubtitle =>
      'Una narración neutral que dirige el mundo y responde a lo que elige quien juega';

  @override
  String get forgeContentHeading => 'CONTENIDO';

  @override
  String get forgeMatureRealmTitle => 'Reino adulto';

  @override
  String get forgeMatureRealmSubtitle =>
      'Activa temas y contenido adulto para quienes lo hayan habilitado en sus preferencias';

  @override
  String get forgePortraitIntro =>
      'Un retrato opcional para tu mundo — aparece en su tarjeta y como fondo de la escena. Usa “Invocar un borrador” o descríbelo a tu manera.';

  @override
  String get forgeVoiceIntro =>
      'La Voz del Oráculo es cómo habla tu mundo — la personalidad, el tono, las reglas de la narración y el alma del lugar.';

  @override
  String get forgeVoiceTipsTitle => 'Consejos para una voz potente';

  @override
  String get forgeVoiceTipTone =>
      'Describe el tono de la narración (sombrío, caprichoso, épico...)';

  @override
  String get forgeVoiceTipGenre => 'Indica claramente el género y el escenario';

  @override
  String get forgeVoiceTipFocus =>
      'Di en qué se detiene esta voz y qué rechaza';

  @override
  String get forgeVoiceTipLaw =>
      'Nombra cualquier ley del lugar que la voz deba respetar';

  @override
  String get forgeOracleVoiceLabel => 'Voz del Oráculo';

  @override
  String get forgeOracleVoiceHint =>
      'La voz que mantiene de la primera a la última línea';

  @override
  String get forgeOracleVoicePlaceholder =>
      'Sombrío, sobrio y nunca cruel por placer. La tierra es vieja y los fuegos arden bajos.';

  @override
  String get forgeOpeningLineLabel => 'Línea de apertura';

  @override
  String get forgeOpeningLineHint =>
      'Opcional — lo primero que se dice al entrar. Un saludo o una escena que marque el inicio. Déjalo vacío para empezar de cero.';

  @override
  String get forgeOpeningLinePlaceholder =>
      'ej.: \"Te detienes ante las puertas de Eldrath mientras empieza a caer la lluvia...\"';

  @override
  String get forgeLoreIntro =>
      'El Saber Antiguo es el conocimiento base de tu mundo — historia, geografía, facciones, mitología. La narración lo consulta como una enciclopedia.';

  @override
  String get forgeLoreLabel => 'Saber Antiguo';

  @override
  String get forgeLoreHint =>
      'Historia del mundo, leyendas, geografía, facciones, reglas de la magia...';

  @override
  String get forgeLorePlaceholder =>
      'En la era anterior a la Fractura, el reino de Eldrath estaba unido bajo...\n\nLas cinco grandes facciones son...\n\nLa magia en este mundo funciona mediante...';

  @override
  String get forgeStoryThreadsHeading => 'HILOS DE ESCENA';

  @override
  String get forgeStoryThreadsSubtitle =>
      'Etiquetas que describen los tipos de escenas que aparecerán en la aventura';

  @override
  String get forgeAddThreadPlaceholder => 'Añadir hilo (ej.: combate)';

  @override
  String get forgeTagCombat => 'combate';

  @override
  String get forgeTagDialogue => 'diálogo';

  @override
  String get forgeTagExploration => 'exploración';

  @override
  String get forgeTagMystery => 'misterio';

  @override
  String get forgeTagRomance => 'romance';

  @override
  String get forgeTagHorror => 'terror';

  @override
  String get forgeTagPolitics => 'política';

  @override
  String get forgeTagMagic => 'magia';

  @override
  String get forgeTagSurvival => 'supervivencia';

  @override
  String get forgeTagStealth => 'sigilo';

  @override
  String get forgeForcesIntro =>
      'Las Fuerzas Vitales son los atributos que miden el progreso en la aventura. Salud, maná, honor — define lo que tu mundo registra.';

  @override
  String get forgeForcesRequiredNotice =>
      'Se necesita al menos una Fuerza Vital — define salud, maná o cualquier atributo antes de continuar.';

  @override
  String get forgeQuickAddHeading => 'AÑADIR RÁPIDO';

  @override
  String get forgePresetHealth => 'Salud';

  @override
  String get forgePresetMana => 'Maná';

  @override
  String get forgePresetSanity => 'Cordura';

  @override
  String get forgePresetHonour => 'Honor';

  @override
  String get forgePresetGold => 'Oro';

  @override
  String get forgePresetStrength => 'Fuerza';

  @override
  String forgeVitalForcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count FUERZAS VITALES',
      one: '1 FUERZA VITAL',
    );
    return '$_temp0';
  }

  @override
  String get forgeAddCustomForce => 'Añadir fuerza personalizada';

  @override
  String get forgeFlagsHeading => 'COSAS RECORDADAS';

  @override
  String get forgeFlagsSubtitle =>
      'Marcas opcionales que la historia puede guardar y recordar después — una puerta abierta, una deuda, un nombre aprendido.';

  @override
  String get forgeAddFlagButton => 'Añadir algo para recordar';

  @override
  String get forgeFlagKindBoolShort => 'sí/no';

  @override
  String get forgeFlagKindIntShort => 'núm';

  @override
  String get forgeFlagKindTextShort => 'texto';

  @override
  String get forgeFlagYes => 'sí';

  @override
  String get forgeFlagNo => 'no';

  @override
  String forgeFlagMeta(String type, String value) {
    return '$type · por defecto: $value';
  }

  @override
  String get forgeFlagSheetTitle => 'Algo para recordar';

  @override
  String get forgeFlagNameLabel => 'Nombre (basta una frase corta)';

  @override
  String get forgeFlagTypeBool => 'Sí o no';

  @override
  String get forgeFlagTypeInt => 'Un número';

  @override
  String get forgeFlagTypeString => 'Palabras';

  @override
  String get forgeFlagDefaultBoolLabel => 'Empieza como sí o no';

  @override
  String get forgeFlagDefaultLabel => 'Valor por defecto';

  @override
  String get forgeFieldDescriptionLabel => 'Descripción';

  @override
  String get forgeFlagKeepButton => 'Guardar';

  @override
  String forgeStatRangeMeta(String min, String max, String value) {
    return '$min – $max  ·  por defecto: $value';
  }

  @override
  String get forgeStatAddDescription => 'Añade una descripción';

  @override
  String get forgeStatNameRequired => 'El nombre es obligatorio';

  @override
  String get forgeStatSheetEditTitle => 'Editar Fuerza Vital';

  @override
  String get forgeStatSheetNewTitle => 'Nueva Fuerza Vital';

  @override
  String get forgeStatNamePlaceholder => 'salud, maná, honor...';

  @override
  String get forgeStatMinLabel => 'Mín';

  @override
  String get forgeStatMaxLabel => 'Máx';

  @override
  String get forgeStatDefaultLabel => 'Inicial';

  @override
  String get forgeStatDescPlaceholder =>
      'ej.: La energía vital de quien se aventura';

  @override
  String get forgeStatUpdateButton => 'Actualizar fuerza';

  @override
  String get forgeStatAddButton => 'Añadir fuerza';

  @override
  String get forgeSummaryHeading => 'TODO LISTO PARA FORJAR';

  @override
  String get forgeSummaryStatusLabel => 'Estado';

  @override
  String get forgeSummaryContentLabel => 'Contenido';

  @override
  String get forgeSummaryContentStandard => 'Estándar';

  @override
  String get forgeSummaryStatsLabel => 'Atributos';

  @override
  String get forgeSummaryStatsNone => 'Ninguno (solo narrativa)';

  @override
  String forgeSummaryStatsDefined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count definidos',
      one: '1 definido',
    );
    return '$_temp0';
  }

  @override
  String get forgeSummaryThreadsLabel => 'Hilos de escena';

  @override
  String get forgeSummaryNone => 'Ninguno';

  @override
  String get forgeSummaryFooterNew =>
      'Tu mundo se guardará como borrador. Puedes revisarlo y publicarlo desde Mis mundos.';

  @override
  String get forgeSummaryFooterEdit => 'Tus cambios se guardarán en tu mundo.';

  @override
  String get guideNext => 'Siguiente';

  @override
  String get guideSkipAllTitle => '¿PUEDO RETIRARME?';

  @override
  String get guideSkipAllBody =>
      'Parece que ya conoces el camino. Si me silencias, no volveré a hablar en ningún lugar — ni en tus historias ni en los tomos. Puedes restaurar mi voz desde tu perfil en cualquier momento.';

  @override
  String get guideSkipAllSilence => 'Guardar silencio';

  @override
  String get guideSkipAllKeep => 'Sigue hablando';

  @override
  String get whatsNewEyebrow => 'NOVEDADES';

  @override
  String whatsNewVersionLine(String version, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Versión $version · $dateString';
  }

  @override
  String get whatsNewGoneBody => 'Esta nota de actualización ya no está aquí.';

  @override
  String get whatsNewUpdateToGet => 'Actualizar para obtenerlo';

  @override
  String get whatsNewSeeEverything => 'Ver todo';

  @override
  String get whatsNewGotIt => 'Entendido';

  @override
  String get updateOpening => 'Abriendo…';

  @override
  String get updateFallbackNote =>
      'Nuevas historias y correcciones te esperan.';

  @override
  String get updateMustTitle => 'Esta versión de Everlore se ha retirado';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get updatePlayStoreFallback =>
      'Abre Google Play y actualiza Everlore para seguir jugando.';

  @override
  String get updateSheetTitle => 'Llegó un nuevo Everlore';

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateReadyLabel => 'Actualización lista';

  @override
  String get updateRestart => 'Reiniciar';

  @override
  String get keepStoryTitle => 'Guarda tu historia';

  @override
  String get keepStoryBodyJoin =>
      'Inicia sesión para unirte. Tu nombre y todo lo que hagas a partir de aquí serán tuyos.';

  @override
  String get keepStoryBodyPlayed =>
      'Jugaste la primera parte como visitante. Inicia sesión y todo lo que hiciste seguirá siendo tuyo: esta historia, tu nombre y tus elecciones.';

  @override
  String get keepStorySignIn => 'Iniciar sesión para guardarla';

  @override
  String get guideArrivalChroniclerTitle => 'El Cronista';

  @override
  String get guideArrivalChroniclerBody =>
      'Te doy la bienvenida. Everlore guarda un registro vivo de cada mundo en el que entras: lo que dices, a quién conoces y lo que les cuesta. Te señalaré algunas cosas por el camino y me apartaré cuando quieras.';

  @override
  String get guideBeatShelvesTitle => 'Estantes del archivo';

  @override
  String get guideArrivalShelvesBody =>
      'Para ti reúne un poco de todo. Cada estante después guarda un tipo de relato.';

  @override
  String get guideArrivalFilterTitle => 'Afinando la búsqueda';

  @override
  String get guideArrivalFilterBody =>
      'Busca solo mundos, solo almas o solo las voces que prefieres.';

  @override
  String get guideArrivalCrossingTitle => 'Cruzar el umbral';

  @override
  String get guideArrivalCrossingBody =>
      'Abre cualquiera de estos y el mundo empieza donde te encuentras. Aquí nada es un ensayo: lo primero que digas se vuelve canon.';

  @override
  String get guideWorldDetailWaitsTitle => 'Lo que aguarda aquí';

  @override
  String get guideWorldDetailWaitsBody =>
      'Cómo empieza este mundo y quién lo cuenta: una narración que sostiene todo el reino, o un alma en el centro de todo.';

  @override
  String get guideWorldDetailEnterTitle => 'Atravesar la puerta';

  @override
  String get guideWorldDetailEnterBody =>
      'Da el paso y el mundo creará una historia solo tuya. Puedes guardar más de una aquí, y ninguna se cruza con las demás.';

  @override
  String get guidePlayFirstNarratorTitle => 'El narrador';

  @override
  String get guidePlayFirstNarratorBody =>
      'Es el mundo quien habla. Cada pasaje se escribe solo para ti — y una vez escrito, se recuerda.';

  @override
  String get guidePlayFirstChoicesTitle => 'Caminos ofrecidos';

  @override
  String get guidePlayFirstChoicesBody =>
      'Formas en que puede girar el momento. Elegir una la pone en tus manos: cambia las palabras antes de decidirte o descártala por completo.';

  @override
  String get guidePlayFirstComposerTitle => 'Tus propias palabras';

  @override
  String get guidePlayFirstComposerBody =>
      'Nunca tienes que limitarte a lo que se ofrece. Habla con franqueza, y el mundo responderá en consecuencia.';

  @override
  String get guidePlayFirstMarkerTitle => 'Habla o actúa';

  @override
  String get guidePlayFirstMarkerBody =>
      'Envuelve una línea entre asteriscos y se vuelve acción en lugar de habla: *llevas la mano a la hoja* en vez de decir que lo haces.';

  @override
  String get guidePlayToolsBendingTitle => 'Torcer el relato';

  @override
  String get guidePlayToolsBendingBody =>
      'Deja que el momento avance por sí solo, salta horas tranquilas, viaja a otro lugar o corrige quién es alguien realmente para ti.';

  @override
  String get guidePlayToolsUnwritingTitle => 'Desescribir';

  @override
  String get guidePlayToolsUnwritingBody =>
      'Detente en cualquier pasaje para volver a contarlo, cambiar sus palabras o devolver la historia a ese instante.';

  @override
  String get guidePlayToolsBondsTitle => 'Quienes están contigo';

  @override
  String get guidePlayToolsBondsBody =>
      'Las almas presentes en esta escena y cuán cerca te tienen. Abre una para acercarte, buscarla o saber qué recuerda de ti.';

  @override
  String get guidePlayToolsStateTitle => 'El estado de las cosas';

  @override
  String get guidePlayToolsStateBody =>
      'Lo que este mundo mide en ti. Cambia según tus actos, y la historia lo lee antes de responder.';

  @override
  String get guidePlayToolsRealmTitle => 'El reino';

  @override
  String get guidePlayToolsRealmBody =>
      'El propio nombre del mundo abre sus registros: todo lo que esta historia ha reunido sobre su gente, sus lugares y sus días.';

  @override
  String get guideBeatTheTellingTitle => 'El relato';

  @override
  String get guidePlayToolsTellingBody =>
      'Y detrás de esta marca, la voz con la que se cuenta la historia. Cámbiala a mitad de escena y el siguiente pasaje obedecerá.';

  @override
  String get guideRealmTomesTitle => 'Los tomos';

  @override
  String get guideRealmTomesBody =>
      'Cuatro registros, todos guardados sin que tengas que pedirlo: la historia hasta ahora, cada turno en orden, las personas y su postura hacia ti, y el terreno que has recorrido.';

  @override
  String get guideRealmPlaythroughTitle => 'Cómo se cuenta';

  @override
  String get guideRealmPlaythroughBody =>
      'La voz con la que habla esta historia en particular: a través de qué ojos miras, cuánto se extiende cada pasaje y el modo en que se juega.';

  @override
  String get guideRealmManageTitle => 'Empezar de nuevo';

  @override
  String get guideRealmManageBody =>
      'Reiniciar te devuelve a la primera línea mientras el mundo sigue en pie. Eliminar termina esta partida para siempre.';

  @override
  String get guideSceneEyesTitle => 'Con qué ojos';

  @override
  String get guideSceneEyesBody =>
      'Contada en primera persona, o narrada sobre ti desde fuera. Cámbialo y el siguiente pasaje obedecerá.';

  @override
  String get guideSceneModeTitle => 'El modo';

  @override
  String get guideSceneModeBody =>
      'Qué clase de historia es esta y con cuánta libertad se juega.';

  @override
  String get guideSceneVoiceTitle => 'La voz';

  @override
  String get guideSceneVoiceBody =>
      'La mano con la que escribe el narrador: sobria y seca, exuberante y romántica, o algo completamente distinto.';

  @override
  String get guideSceneTemperTitle => 'El temple';

  @override
  String get guideSceneTemperBody =>
      'Cuán oscuro, cálido o cruel está dispuesto a ser el relato.';

  @override
  String get guideSceneMaskTitle => 'Tu máscara';

  @override
  String get guideSceneMaskBody =>
      'Cuál de tus identidades entra en esta historia: un nombre, un pasado, una manera de ser.';

  @override
  String get guideSceneMeasureTitle => 'La medida';

  @override
  String get guideSceneMeasureBody =>
      'Cuánta prosa devuelve cada turno. Los turnos más breves avanzan más rápido.';

  @override
  String get guideChronicleOverviewTitle => 'Dónde te encuentras';

  @override
  String get guideChronicleOverviewBody =>
      'La historia hasta ahora reunida: turnos recientes, hilos abiertos y la forma del momento en que te encuentras.';

  @override
  String get guideChronicleStoryBody =>
      'Cada turno en orden, desde la primera línea hasta la última.';

  @override
  String get guideChroniclePeopleBody =>
      'Todas las personas que la historia ha encontrado, su postura hacia ti y las promesas y deudas que aún quedan pendientes.';

  @override
  String get guideChronicleWorldBody =>
      'Los lugares que has pisado y los días que has vivido. El mundo lleva su propio calendario y avanza tanto si te mueves como si no.';

  @override
  String get guideChronicleArchiveTitle => 'El archivo';

  @override
  String get guideChronicleArchiveBody =>
      'Cada eco que el mundo ha guardado: la memoria en bruto detrás de todo lo demás aquí.';

  @override
  String get guideChronicleBondsThreadsTitle => 'Lazos e hilos';

  @override
  String get guideChronicleBondsThreadsBody =>
      'Los lazos muestran cómo están las personas contigo. Los hilos son lo que sigue pendiente entre ustedes: una promesa hecha, una deuda sin saldar, una pregunta sin respuesta.';

  @override
  String get guideChroniclePlacesDaysTitle => 'Lugares y días';

  @override
  String get guideChroniclePlacesDaysBody =>
      'Lugares guarda el terreno que has recorrido. El almanaque guarda el tiempo: aquí las estaciones giran incluso cuando te detienes.';

  @override
  String get guideInkTitle => 'Tinta de historia';

  @override
  String get guideInkBody =>
      'Cada turno que el mundo narra cuesta una medida de Tinta. Un relato fallido nunca te cuesta nada. Tu reserva se renueva con tu membresía — y puedes ver cuánto queda en cualquier momento.';

  @override
  String get guideHomeProgressTitle => 'Historias en curso';

  @override
  String get guideHomeProgressBody =>
      'Cada mundo en el que has entrado espera aquí tal como lo dejaste: la misma hora, la misma compañía, la misma frase sin terminar.';

  @override
  String get guideHomeEmptyTitle => 'Nada aún';

  @override
  String get guideHomeEmptyBody =>
      'Tus historias se reunirán aquí, cada una guardando su propia hora, su compañía y su frase sin terminar. Aún no has empezado ninguna. Los estantes están en Explorar.';

  @override
  String get guideMyWorldsTitle => 'La Forja';

  @override
  String get guideMyWorldsBody =>
      'Construye un mundo propio: sus reglas, su elenco, su temple. Guárdalo en privado o suéltalo para que otras personas vivan en él.';

  @override
  String get guidePersonasTitle => 'Máscaras';

  @override
  String get guidePersonasBody =>
      'Una identidad es quien eres al cruzar el umbral: un nombre, un pasado, una manera de ser. Guarda varias y elige una para cada historia.';

  @override
  String get guideChatsTitle => 'Voces en el salón';

  @override
  String get guideChatsBody =>
      'Estas salas nunca guardan silencio. Quienes están aquí hablan entre sí, contigo y con cualquiera que cruce la puerta.';

  @override
  String get guideSpokenLineTitle => 'Palabras en voz alta';

  @override
  String get guideSpokenLineBody =>
      'Las palabras dichas en voz alta llevan marca debajo. Elige una para oírla con su voz; detente en ella para ver cómo la pronuncia.';

  @override
  String get guidePlayMediaTitle => 'Imagen y video';

  @override
  String get guidePlayMediaBody =>
      'Pinta cualquier momento de la historia o fílmalo como una escena breve. Cada uno se guarda entre tus Recuerdos.';

  @override
  String get guideKeepsakesBody =>
      'Cada imagen, video y rostro que han creado tus historias, reunidos en un solo lugar. Abre uno y volverás al instante del que nació.';

  @override
  String get guideKeepsakesShelvesTitle => 'Estantes';

  @override
  String get guideKeepsakesShelvesBody =>
      'Imágenes, videos y rostros, cada uno en su propio estante.';

  @override
  String get guideExploreGenresBody =>
      'Cada estante guarda un tipo de relato. Busca solo mundos, solo almas o solo las voces que prefieres.';

  @override
  String get guideNavChatsTitle => 'Salas que responden';

  @override
  String get guideNavChatsBody =>
      'Más allá de tus mundos hay salas llenas de personas que conversan entre sí, y contigo.';

  @override
  String get guideGroupPreviewTitle => 'A quién encontrarás';

  @override
  String get guideGroupPreviewBody =>
      'Cada quien tiene su propio carácter y sus motivos para hablar. No todas las voces responderán a la vez.';

  @override
  String get guideGroupRoomSpeakTitle => 'Habla con la sala';

  @override
  String get guideGroupRoomSpeakBody =>
      'Di algo y alguien responderá. Nombra a alguien con @ y esa persona contestará.';

  @override
  String get guideGroupRoomFacesTitle => 'Rostros en la mesa';

  @override
  String get guideGroupRoomFacesBody =>
      'Abre cualquier rostro para ver qué siente por ti o para hablar a solas.';

  @override
  String get guideGroupIdeasTitle => 'Una palabra a mano';

  @override
  String get guideGroupIdeasBody =>
      'Cuando no se te ocurra nada, unas cuantas aperturas esperan sobre tu línea.';

  @override
  String get guideGroupHoldTitle => 'Guardar el momento';

  @override
  String get guideGroupHoldBody =>
      'Sostén cualquier línea para guardar sus palabras, denunciarla o devolver la sala a ese instante.';

  @override
  String get guideGroupDirectTitle => 'Solo entre ustedes';

  @override
  String get guideGroupDirectBody =>
      'Lo que se dice aquí se queda aquí. Nadie más lo oirá.';

  @override
  String get guideGroupActionsTitle => 'Hacer, no decir';

  @override
  String get guideGroupActionsBody =>
      'Algunos momentos piden algo hecho en lugar de dicho.';

  @override
  String get guideNotificationsTitle => 'Noticias de otra parte';

  @override
  String get guideNotificationsBody =>
      'Cuando alguien escribe mientras no estás, el mensaje espera aquí.';

  @override
  String get styleFamilyModernEveryday => 'Moderno y cotidiano';

  @override
  String get styleFamilyEpicAdventure => 'Épico y aventura';

  @override
  String get styleFamilyAtmosphericDark => 'Atmosférico y oscuro';

  @override
  String get styleFamilyRomanceCharged => 'Romance y tensión';

  @override
  String get styleFamilyCozyPlayful => 'Acogedor y ligero';

  @override
  String get styleDefaultLabel => 'Predeterminado';

  @override
  String get styleDefaultBlurb =>
      'Neutro — deja que el mundo marque su propia voz.';

  @override
  String get styleModernCasualLabel => 'Moderno casual';

  @override
  String get styleModernCasualBlurb =>
      'Actual y conversacional — como habla la gente de verdad.';

  @override
  String get styleAnimeLabel => 'Anime / Expresivo';

  @override
  String get styleAnimeBlurb =>
      'Vibrante, emotivo y centrado en los personajes.';

  @override
  String get styleTsundereLabel => 'Tsundere';

  @override
  String get styleTsundereBlurb =>
      'De cal y arena: coraza fría por fuera, ternura en secreto.';

  @override
  String get styleRomcomLabel => 'Comedia romántica';

  @override
  String get styleRomcomBlurb =>
      'Diálogos cálidos, ocurrentes y llenos de coqueteo.';

  @override
  String get styleFlirtyLabel => 'Coqueteo / Sensual';

  @override
  String get styleFlirtyBlurb => 'Tensión cargada, sensualidad y deseo.';

  @override
  String get styleNoirLabel => 'Noir';

  @override
  String get styleNoirBlurb => 'Sombrío, seco y cínico — sombras y aristas.';

  @override
  String get styleSliceOfLifeLabel => 'Vida cotidiana';

  @override
  String get styleSliceOfLifeBlurb =>
      'Acogedor, cercano y lleno de momentos sencillos.';

  @override
  String get styleWhimsicalLabel => 'Fantasioso';

  @override
  String get styleWhimsicalBlurb =>
      'Divertido, imaginativo y con un toque de magia.';

  @override
  String get styleEpicFantasyLabel => 'Fantasía épica';

  @override
  String get styleEpicFantasyBlurb => 'Grandioso, mítico y de alta fantasía.';

  @override
  String get styleGrimdarkLabel => 'Grimdark';

  @override
  String get styleGrimdarkBlurb =>
      'Crudo, brutal, moralmente gris y sin concesiones.';

  @override
  String get styleYandereLabel => 'Yandere';

  @override
  String get styleYandereBlurb =>
      'Dulcemente obsesivo — devoción tierna con un filo peligroso.';

  @override
  String get styleDarkRomanceLabel => 'Romance oscuro';

  @override
  String get styleDarkRomanceBlurb =>
      'Peligroso, magnético y moralmente gris — el amor que no deberías desear.';

  @override
  String get styleShonenLabel => 'Shōnen / Batalla';

  @override
  String get styleShonenBlurb =>
      'Energía explosiva de anime de batalla — coraje, rivalidad y nunca rendirse.';

  @override
  String get styleCyberpunkLabel => 'Cyberpunk';

  @override
  String get styleCyberpunkBlurb =>
      'Bañado en neón, alta tecnología y bajos fondos — lluvia sobre cromo y megacorporaciones.';

  @override
  String get styleKdramaLabel => 'K-Drama';

  @override
  String get styleKdramaBlurb =>
      'Fuego lento y tierno — anhelo profundo y sentimientos demasiado grandes para decirlos.';

  @override
  String get styleCozyComfortLabel => 'Calidez';

  @override
  String get styleCozyComfortBlurb =>
      'Cálido, tierno y seguro — un refugio tranquilo donde descansar.';

  @override
  String get styleDarkAcademiaLabel => 'Dark academia';

  @override
  String get styleDarkAcademiaBlurb =>
      'Gótico e intelectual — bibliotecas a la luz de las velas y viejos secretos.';

  @override
  String get styleRegencyLabel => 'Romance de época';

  @override
  String get styleRegencyBlurb =>
      'Cortés y arrebatador — salones de baile, ingenio y anhelo tras los modales.';

  @override
  String get styleHorrorLabel => 'Terror / Pavor';

  @override
  String get styleHorrorBlurb =>
      'Inquietante y sigiloso — algo fuera de lugar en lo cotidiano, pavor en la oscuridad.';

  @override
  String get styleLitrpgLabel => 'LitRPG / Sistema';

  @override
  String get styleLitrpgBlurb =>
      'Progresión estilo juego — atributos, habilidades, niveles y misiones.';

  @override
  String get styleChaoticComedyLabel => 'Comedia caótica';

  @override
  String get styleChaoticComedyBlurb =>
      'Desatada, veloz y absurda — energía traviesa que igual hace avanzar la trama.';

  @override
  String get toneModernLabel => 'Moderno natural';

  @override
  String get toneModernBlurb => 'Actual, claro y emocionalmente real.';

  @override
  String get toneCinematicLabel => 'Cinematográfico';

  @override
  String get toneCinematicBlurb =>
      'Visual, vívido y medido — como una gran escena en pantalla.';

  @override
  String get toneLiteraryLabel => 'Literario';

  @override
  String get toneLiteraryBlurb => 'Evocador y cuidado, sin recargar la prosa.';

  @override
  String get toneTenseLabel => 'Tenso';

  @override
  String get toneTenseBlurb => 'Sobrio, afilado y lleno de suspenso.';

  @override
  String get toneWarmLabel => 'Cálido';

  @override
  String get toneWarmBlurb => 'Humano, íntimo y sutilmente tierno.';

  @override
  String get toneWryLabel => 'Irónico';

  @override
  String get toneWryBlurb => 'Ingenio seco y actual, con un toque mordaz.';

  @override
  String get toneFormalPeriodLabel => 'Formal y de época';

  @override
  String get toneFormalPeriodBlurb => 'Pausado, elegante y más ceremonioso.';

  @override
  String get chatModeFreePlayLabel => 'Juego libre';

  @override
  String get chatModeFreePlayBlurb => 'Versátil — sigue tu ritmo.';

  @override
  String get chatModeSagaLabel => 'Saga';

  @override
  String get chatModeSagaBlurb =>
      'Impulso de trama — sucesos, riesgos y giros.';

  @override
  String get chatModeSlowBurnLabel => 'Fuego lento';

  @override
  String get chatModeSlowBurnBlurb => 'La cercanía crece poco a poco.';

  @override
  String get chatModeGroundedLabel => 'Realista';

  @override
  String get chatModeGroundedBlurb =>
      'Natural y presente — sobrio y contenido.';

  @override
  String get chatModeComposedLabel => 'Sereno';

  @override
  String get chatModeComposedBlurb => 'Tranquilo, medido y contenido.';

  @override
  String get chatModeArdentLabel => 'Ardiente';

  @override
  String get chatModeArdentBlurb =>
      'Apasionado y veloz — el calor sube rápido.';

  @override
  String get chatModeLengthShort => 'Corta';

  @override
  String get chatModeLengthMedium => 'Media';

  @override
  String get chatModeLengthLong => 'Larga';

  @override
  String get sceneMomentDialogue => 'Un intercambio de palabras';

  @override
  String get sceneMomentCombat => 'Un intercambio de golpes';

  @override
  String get sceneMomentRomantic => 'Un momento tierno';

  @override
  String get sceneMomentIntimate => 'Una hora a solas';

  @override
  String get sceneMomentExploration => 'Terreno recorrido';

  @override
  String get sceneMomentExistential => 'Un duro ajuste de cuentas';

  @override
  String get sceneMomentCosmic => 'Algo inmenso';

  @override
  String get sceneMomentMundane => 'Una hora común';

  @override
  String get sceneMomentFallback => 'Un momento';

  @override
  String get sharedNavRealms => 'Reinos';

  @override
  String get sharedCreateForgeWorldTitle => 'Forjar un mundo';

  @override
  String get sharedCreateForgeWorldSubtitle =>
      'Un escenario completo de RPG — trasfondo, escenas, reparto y una narración o personaje principal.';

  @override
  String get sharedCreateCharacterTitle => 'Crear un personaje';

  @override
  String get sharedCreateCharacterSubtitle =>
      'Una historia centrada en un personaje — una compañía principal; el resto del reparto puede surgir con el tiempo.';

  @override
  String get sharedCreatePersonaTitle => 'Crear una identidad';

  @override
  String get sharedCreatePersonaSubtitle =>
      'Guarda quién eres cuando entras en una historia.';

  @override
  String get sharedAgeConfirmTitle => 'Antes de continuar';

  @override
  String get sharedAgeConfirmBody =>
      'Los temas para adultos son solo para mayores de 18 años.';

  @override
  String get sharedAgeConfirmButton => 'Tengo 18 años o más';

  @override
  String get sharedTopBarProfileTooltip => 'Perfil';

  @override
  String get sharedInkUnlimitedSemantic => 'Tinta de historia ilimitada';

  @override
  String get sharedInkBalanceSemantic => 'Saldo de Tinta de historia';

  @override
  String sharedInkCountSemantic(int balance) {
    return '$balance de Tinta de historia';
  }

  @override
  String get sharedInkMembershipTooltip =>
      'Tinta de historia · abrir membresía';

  @override
  String get sharedDialCodeTitle => 'Elige tu reino';

  @override
  String get sharedDialCodeSearchHint => 'Buscar país o código';

  @override
  String get sharedReadMore => 'Leer más';

  @override
  String get sharedShowLess => 'Mostrar menos';

  @override
  String get sharedOpeningStageGate => 'Abriendo el portal…';

  @override
  String get sharedOpeningStageStirs => 'El mundo despierta…';

  @override
  String get sharedOpeningStageWaiting => 'Tu historia está esperando…';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String settingsAppVersion(String version) {
    return 'Everlore v$version';
  }

  @override
  String get settingsSectionReminders => 'Recordatorios';

  @override
  String get settingsSectionPrivacy => 'Privacidad';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsBlockedContentRow => 'Contenido bloqueado';

  @override
  String get settingsDeleteAccountRow => 'Eliminar cuenta';

  @override
  String get settingsDeletingAccountRow => 'Eliminando tu cuenta…';

  @override
  String get settingsMatureEnabledNotice =>
      'Contenido para adultos activado en mundos compatibles.';

  @override
  String get settingsMatureDisabledNotice =>
      'Contenido para adultos desactivado.';

  @override
  String get settingsPreferenceUpdateError =>
      'No se pudo actualizar esa preferencia. Inténtalo de nuevo.';

  @override
  String get settingsDeleteAccountDialogTitle => '¿Eliminar tu cuenta?';

  @override
  String get settingsDeleteAccountDialogBody =>
      'Esto elimina de forma permanente tu perfil, todos tus reinos y chats, y cualquier mundo que hayas creado. Esta acción no se puede deshacer.';

  @override
  String get settingsAccountDeletedNotice => 'Tu cuenta fue eliminada.';

  @override
  String get settingsDeleteAccountError =>
      'No se pudo eliminar tu cuenta. Inténtalo de nuevo.';

  @override
  String get settingsAllowNotificationsNotice =>
      'Permite las notificaciones de Everlore y luego activa esta opción.';

  @override
  String get settingsStoryRemindersTitle => 'Recordatorios de historia';

  @override
  String get settingsStoryRemindersSubtitle =>
      'Un aviso suave cuando una historia te esté esperando.';

  @override
  String get settingsMessagesTitle => 'Mensajes de tus historias';

  @override
  String get settingsMessagesSubtitle =>
      'Cuando alguien te escribe o una historia avanza mientras no estás.';

  @override
  String get settingsShareUsageTitle => 'Compartir informes de uso y fallos';

  @override
  String get settingsShareUsageSubtitle =>
      'Nos ayuda a encontrar y corregir problemas. Nunca incluye lo que escribes.';

  @override
  String get profileOpeningLoader => 'Abriendo tu perfil';

  @override
  String get profileOneMomentLoader => 'Un momento';

  @override
  String get profileDefaultName => 'Caminante';

  @override
  String get profileNameUpdatedNotice => 'Nombre actualizado.';

  @override
  String get profileSaveNameError =>
      'No se pudo guardar ese nombre. Inténtalo de nuevo.';

  @override
  String get profileInterestsUpdatedNotice => 'Intereses actualizados.';

  @override
  String get profileSaveInterestsError =>
      'No se pudieron guardar tus intereses. Inténtalo de nuevo.';

  @override
  String get profileYourPersonasRow => 'Tus identidades';

  @override
  String get profileYourWorldsRow => 'Tus mundos';

  @override
  String get profileGuestKeepStoryBody =>
      'Inicia sesión para guardar todo lo que hiciste y jugar en cualquier dispositivo.';

  @override
  String get profileSignInButton => 'Iniciar sesión';

  @override
  String get profileSignOutButton => 'Cerrar sesión';

  @override
  String get profileOrDivider => 'o';

  @override
  String get profileContinueWithGoogle => 'Continuar con Google';

  @override
  String get profileSigningIn => 'Iniciando sesión…';

  @override
  String get profileGoogleUnavailable =>
      'El inicio de sesión con Google no está disponible en este momento.';

  @override
  String get profileGoogleSignInError =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get profileSignInGuestTitle => 'Guarda tu historia';

  @override
  String get profileSignInTitle => 'Cruza el umbral';

  @override
  String get profileSignInGuestSubtitle =>
      'Inicia sesión para guardar todo lo que has hecho y seguir jugando desde cualquier dispositivo.';

  @override
  String get profileSignInSubtitle =>
      'Inicia sesión para volver a tus reinos y continuar tu historia.';

  @override
  String profileCodeSentNotice(String phone) {
    return 'Se envió un código de verificación a $phone';
  }

  @override
  String get profileSendCodeError =>
      'No se pudo enviar el código. Inténtalo de nuevo.';

  @override
  String get profileVerifyCodeError =>
      'No se pudo verificar el código. Inténtalo de nuevo.';

  @override
  String profileTryAgainIn(String time) {
    return 'Inténtalo de nuevo en $time';
  }

  @override
  String get profileSendCodeButton => 'Enviar código';

  @override
  String get profileSendingCode => 'Enviando código…';

  @override
  String get profileEnterCodePrompt => 'Ingresa el código que enviamos.';

  @override
  String get profileChangeAction => 'Cambiar';

  @override
  String get profileSendNewCodeButton => 'Enviar nuevo código';

  @override
  String get profileEnterRealmButton => 'Entrar al reino';

  @override
  String get profileCheckingCode => 'Comprobando…';

  @override
  String profileResendCodeIn(String time) {
    return 'Reenviar código en $time';
  }

  @override
  String get profileResendCode => 'Reenviar código';

  @override
  String get profileInterestsTitle => 'Tus intereses';

  @override
  String get profileInterestsEmptySubtitle =>
      'Elige los tipos de historias que te encantan y te mostraremos esos reinos primero.';

  @override
  String get profileInterestsFilledSubtitle =>
      'Los reinos de estos estilos aparecen primero.';

  @override
  String get profileSaveInterestsButton => 'Guardar intereses';

  @override
  String get profileChooseAtLeastOne => 'Elige al menos uno';

  @override
  String get profileInterestsSheetTitle => '¿Qué mundos te llaman?';

  @override
  String get profileInterestsSheetSubtitle =>
      'Toca para añadir o quitar. Mostraremos primero los reinos afines.';

  @override
  String get membershipTitle => 'Membresía y Tinta';

  @override
  String get membershipLoadError =>
      'No se pudieron abrir las membresías en este momento.';

  @override
  String get membershipTierFree => 'GRATIS';

  @override
  String get membershipTierPremium => 'PREMIUM';

  @override
  String get membershipTierCreator => 'CREADOR';

  @override
  String get membershipPromoHeader => 'MIENTRAS LA TINTA FLUYE GRATIS';

  @override
  String get membershipPromoStoriesTitle =>
      'Cada historia, sin llevar la cuenta';

  @override
  String get membershipPromoStoriesDesc =>
      'Escribe tantos turnos como quieras.';

  @override
  String get membershipPromoForgeTitle => 'Forja tus propios mundos';

  @override
  String get membershipPromoForgeDesc =>
      'Crea mundos y personajes, sea cual sea tu membresía.';

  @override
  String get membershipPromoArtTitle => 'Retratos y borradores, gratis';

  @override
  String get membershipPromoArtDesc =>
      'Las portadas y borradores de historia no cuestan Tinta.';

  @override
  String get membershipPromoFootnote =>
      'Las membresías volverán cuando termine la promoción. Todo lo que escribas ahora sigue siendo tuyo.';

  @override
  String get membershipSectionPlans => 'MEMBRESÍAS';

  @override
  String get membershipPlanPremiumTitle => 'Premium';

  @override
  String get membershipPlanPremiumDesc =>
      '3000 de Tinta al mes · juego diario generoso · acceso a la forja';

  @override
  String get membershipPlanCreatorTitle => 'Creador';

  @override
  String get membershipPlanCreatorDesc =>
      '6000 de Tinta al mes · mayor cupo en la forja · publica mundos';

  @override
  String get membershipSectionAddInk => 'AÑADIR TINTA';

  @override
  String get membershipPackSmallTitle => 'Recarga pequeña';

  @override
  String get membershipPackPopularTitle => 'Más popular';

  @override
  String get membershipPackDeepTitle => 'Reservas profundas';

  @override
  String get membershipPackDescription =>
      'Una recarga única de Tinta de historia.';

  @override
  String get membershipRefillsUnavailable =>
      'Las recargas de Tinta aún no están disponibles. Tu saldo y todo lo que has escrito siguen exactamente igual.';

  @override
  String get membershipYourStoryInkHeader => 'TU TINTA DE HISTORIA';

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
      'Escribe tanto como quieras — por tiempo limitado.';

  @override
  String membershipBalanceSubtitle(String tier) {
    return '$tier · Los turnos normales cuestan 1 de Tinta. Un turno fallido nunca la gasta.';
  }

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsMarkAllRead => 'Marcar leídas';

  @override
  String get notificationsLoadError =>
      'No se pudieron cargar las notificaciones.';

  @override
  String get notificationsEmpty => 'No ha pasado nada mientras no estabas.';

  @override
  String get notificationsSectionToday => 'Hoy';

  @override
  String get notificationsSectionEarlier => 'Anteriores';

  @override
  String notificationsTimeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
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
    );
    return '$_temp0';
  }

  @override
  String get notificationsTimeYesterday => 'Ayer';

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
      'No se pudo cargar tu contenido bloqueado.';

  @override
  String moderationCreatorUnblockedNotice(String name) {
    return 'Desbloqueaste a $name. Sus mundos volvieron.';
  }

  @override
  String moderationWorldUnblockedNotice(String title) {
    return '$title vuelve a estar visible.';
  }

  @override
  String get moderationUndoError => 'No se pudo deshacer. Inténtalo de nuevo.';

  @override
  String get moderationLoadingBlocks => 'Cargando tus bloqueos';

  @override
  String get moderationOfflineEyebrow => 'SIN CONEXIÓN';

  @override
  String get moderationLoadBlocksTitle => 'No se pudieron cargar tus bloqueos';

  @override
  String get moderationEmptyEyebrow => 'TODO EN ORDEN';

  @override
  String get moderationEmptyTitle => 'No hay nada bloqueado';

  @override
  String get moderationEmptyMessage =>
      'Los mundos y creadores que ocultes aparecerán aquí, para que puedas volver a mostrarlos cuando quieras.';

  @override
  String get moderationBlocksPrivacyNote =>
      'Esto solo afecta a lo que ves. Nadie recibe aviso de bloqueo.';

  @override
  String get moderationBlockedCreatorsHeader => 'CREADORES BLOQUEADOS';

  @override
  String get moderationBlockedCreatorSubtitle =>
      'Todos los mundos que publique están ocultos';

  @override
  String get moderationHiddenWorldsHeader => 'MUNDOS OCULTOS';

  @override
  String get moderationHiddenWorldSubtitle =>
      'Oculto de Explorar y la búsqueda';

  @override
  String get moderationUndoAction => 'Deshacer';

  @override
  String get moderationGenericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get moderationReportWorldTitle => 'Reportar este mundo';

  @override
  String get moderationReportWorldSubtitle =>
      'Avísanos si incumple las reglas. Privado y anónimo.';

  @override
  String get moderationHideWorldTitle => 'Ocultar este mundo';

  @override
  String get moderationHideWorldSubtitle =>
      'Quítalo de Explorar y de tus resultados de búsqueda.';

  @override
  String get moderationWorldHiddenNotice =>
      'Oculto. No volverás a ver este mundo.';

  @override
  String get moderationBlockCreatorTitle => 'Bloquear esta cuenta';

  @override
  String get moderationBlockCreatorSubtitle =>
      'Oculta todos los mundos que publique, ahora y en el futuro.';

  @override
  String get moderationCreatorBlockedNotice =>
      'Cuenta bloqueada. Sus mundos están ocultos.';

  @override
  String get moderationActionsFootnote =>
      'Ocultar y bloquear solo afectan a lo que ves. Adminístralos cuando quieras en Perfil → Contenido bloqueado.';

  @override
  String get moderationReportSentNotice =>
      'Reporte enviado. Nuestro equipo lo revisará.';

  @override
  String get moderationReportSendError =>
      'No se pudo enviar el reporte. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get moderationReportMessageTitle => 'Reportar este mensaje';

  @override
  String get moderationReportPictureTitle => 'Reportar esta imagen';

  @override
  String get moderationReportCreatorTitle => 'Reportar esta cuenta';

  @override
  String get moderationReportMessageBlurb =>
      'Los reportes son privados y leemos cada uno.';

  @override
  String get moderationReportWorldBlurb =>
      'Los reportes son privados: nunca le decimos a quien lo creó quién lo reportó. Todo lo que incumpla nuestras reglas se elimina.';

  @override
  String get moderationReportDetailsRequiredHeader => '¿CUÁL ES EL PROBLEMA?';

  @override
  String get moderationReportDetailsOptionalHeader =>
      '¿ALGO QUE AÑADIR? (OPCIONAL)';

  @override
  String get moderationReportDetailsRequiredHint =>
      'Describe el problema para que podamos actuar.';

  @override
  String get moderationReportDetailsOptionalHint =>
      'Añade detalles que nos ayuden a revisarlo.';

  @override
  String get moderationSendReportButton => 'ENVIAR REPORTE';

  @override
  String get moderationReasonMinorSafetyLabel =>
      'Contenido sexual que involucra a menores';

  @override
  String get moderationReasonMinorSafetyBlurb =>
      'Cualquier persona descrita o representada como menor de 18 años en una situación sexual.';

  @override
  String get moderationReasonNonConsensualLabel =>
      'Contenido sexual no consensuado';

  @override
  String get moderationReasonNonConsensualBlurb =>
      'Contenido sexual que ignora o vulnera el consentimiento.';

  @override
  String get moderationReasonHarassmentLabel => 'Acoso o discurso de odio';

  @override
  String get moderationReasonHarassmentBlurb =>
      'Ataques a una persona o grupo, insultos o abuso dirigido.';

  @override
  String get moderationReasonViolenceLabel => 'Violencia o amenazas';

  @override
  String get moderationReasonViolenceBlurb =>
      'Amenazas contra personas reales o contenido que glorifica la violencia real.';

  @override
  String get moderationReasonSelfHarmLabel => 'Autolesión o suicidio';

  @override
  String get moderationReasonSelfHarmBlurb =>
      'Contenido que anima a alguien a hacerse daño.';

  @override
  String get moderationReasonIllegalLabel => 'Contenido ilegal';

  @override
  String get moderationReasonIllegalBlurb =>
      'Contenido que infringe la ley donde tú u otras personas viven.';

  @override
  String get moderationReasonSpamLabel => 'Spam o engañoso';

  @override
  String get moderationReasonSpamBlurb =>
      'Publicidad, estafas o un mundo que no es lo que dice ser.';

  @override
  String get moderationReasonOtherLabel => 'Otro motivo';

  @override
  String get moderationReasonOtherBlurb =>
      'Cuéntanos qué ocurre con tus propias palabras.';

  @override
  String get homeLoadRealmsError => 'No se pudieron cargar tus reinos.';

  @override
  String get homeLoadMoreRealmsError => 'No se pudieron cargar más reinos.';

  @override
  String get homeOpenRealmError => 'No se pudo abrir ese reino.';

  @override
  String get homeArchiveRealmError => 'No se pudo archivar ese reino.';

  @override
  String get homeDeleteRealmError => 'No se pudo eliminar ese reino.';

  @override
  String get playQueuedRewindSettling =>
      'La historia aún está retrocediendo — tu mensaje está en cola.';

  @override
  String get playQueuedPreviousTurn =>
      'Terminando el turno anterior — tu mensaje está en cola.';

  @override
  String get playGatheringScene => 'Reuniendo la escena…';

  @override
  String get playWorldStumbled => 'El mundo tropezó — intentándolo de nuevo…';

  @override
  String get playReconnectingScene => 'Reconectando esta escena…';

  @override
  String get playReplayFailed => 'No se pudo repetir esta respuesta.';

  @override
  String get playSceneNotSaved =>
      'No se pudo guardar esta escena. Inténtalo de nuevo.';

  @override
  String get playSceneNotStarted =>
      'No se pudo iniciar la escena. Inténtalo de nuevo.';

  @override
  String get playMomentUnseen => 'Este momento se queda sin imagen.';

  @override
  String get playMediaPictureFailed => 'No se pudo crear esta imagen.';

  @override
  String get playMediaFilmFailed => 'No se pudo crear esta película.';

  @override
  String get playMediaVoiceFailed => 'No se pudo reproducir esta voz.';

  @override
  String get playSignInToLoad => 'Inicia sesión para cargar este mundo.';

  @override
  String get playSaveRelationshipError => 'No se pudo guardar la relación.';

  @override
  String get playSaveCharacterError =>
      'No se pudieron guardar los cambios del personaje.';

  @override
  String get playUpdateDetailError =>
      'No se pudo actualizar el detalle de la historia.';

  @override
  String get playReuseProtagonistError =>
      'No se pudo reutilizar ese protagonista.';

  @override
  String get playTrackCharacterError =>
      'No se pudo seguir a este personaje. Inténtalo de nuevo.';

  @override
  String get playUpdateSettingsError =>
      'No se pudieron actualizar los ajustes. Inténtalo de nuevo.';

  @override
  String get playResetError =>
      'No se pudo reiniciar esta historia. Inténtalo de nuevo.';

  @override
  String get playRewindConfirmError =>
      'No se pudo confirmar el retroceso. Reconectando con tu historia…';

  @override
  String get playSaveEditError =>
      'No se pudo guardar la edición. Inténtalo de nuevo.';

  @override
  String get playReplayTimedOut =>
      'La repetición tardó demasiado. Inténtalo de nuevo.';

  @override
  String get playLostConnectionUnsaved =>
      'Se perdió la conexión antes de guardar esta escena. Inténtalo de nuevo.';

  @override
  String get playQueuedUntilReconnect =>
      'Tu mensaje está en cola hasta que la historia se reconecte.';

  @override
  String get playSendingWhenSettles => 'Enviando cuando esta escena termine…';

  @override
  String get forgeRestMessage =>
      'La forja necesita descansar — solo se pueden crear 5 mundos al día.';

  @override
  String get forgeMembershipMessage =>
      'Solo quienes tienen el plan Premium o Creador pueden forjar mundos.';

  @override
  String get forgeSessionFadedContinue =>
      'Tu sesión expiró. Inicia sesión para continuar.';

  @override
  String get forgeSessionFadedAgain =>
      'Tu sesión expiró. Inicia sesión de nuevo para continuar.';

  @override
  String get forgeAlreadyReleased => 'Este mundo ya fue liberado al reino.';

  @override
  String get forgeFlickered => 'La forja arcana titubeó. Inténtalo de nuevo.';

  @override
  String get forgeDraftNeedsPremium =>
      'Crear un borrador de mundo para ti requiere el plan Premium o Creador.';

  @override
  String get creatorTooManyDrafts =>
      'Demasiados borradores — inténtalo de nuevo en un momento.';

  @override
  String get forgeDraftFailed =>
      'No se pudo crear el borrador del mundo. Inténtalo de nuevo.';

  @override
  String get creatorImageNeedsPremium =>
      'Subir y generar imágenes requiere el plan Premium o Creador.';

  @override
  String get creatorTooManyImages =>
      'Demasiadas solicitudes de imagen — inténtalo de nuevo en un momento.';

  @override
  String get creatorImageFailed =>
      'No se pudo procesar la imagen. Inténtalo de nuevo.';

  @override
  String get forgeNeedsVitalForce =>
      'Define al menos una Fuerza Vital — quien aventura necesita atributos medibles.';

  @override
  String get forgeVitalForceNeedsDescription =>
      'Cada Fuerza Vital necesita una descripción.';

  @override
  String get characterDraftNeedsPremium =>
      'Crear un borrador de personaje para ti requiere el plan Premium o Creador.';

  @override
  String get characterDraftFailed =>
      'No se pudo crear el borrador del personaje. Inténtalo de nuevo.';

  @override
  String get characterNeedsBasics =>
      'Dale a tu personaje un nombre, una frase de presentación y una personalidad.';

  @override
  String get characterCreateNeedsPremium =>
      'Crear personajes requiere una cuenta Premium o Creador.';

  @override
  String get characterCreateTooMany =>
      'Demasiadas creaciones por ahora — inténtalo de nuevo más tarde.';

  @override
  String get characterCreateFailed =>
      'Algo salió mal al crear tu personaje. Inténtalo de nuevo.';

  @override
  String get forgePresetHealthDescription =>
      'Cuánto daño puedes aguantar antes de caer.';

  @override
  String get forgePresetManaDescription =>
      'La magia que aún te queda por usar.';

  @override
  String get forgePresetSanityDescription =>
      'Qué tan firme se mantiene tu mente.';

  @override
  String get forgePresetHonourDescription =>
      'Cómo juzgan los demás tu palabra y tus actos.';

  @override
  String get forgePresetGoldDescription => 'Las monedas que llevas.';

  @override
  String get forgePresetStrengthDescription => 'Tu fuerza física bruta.';

  @override
  String get errorConnectivity =>
      'No se pudo conectar con Everlore. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get pushChannelName => 'Mensajes';

  @override
  String get pushChannelDescription => 'Mensajes de las personas de tus chats.';

  @override
  String get reminderChannelDescription =>
      'Un recordatorio amable cuando tu historia te esté esperando.';

  @override
  String get notificationFilmGone => 'Esa película ya no está.';

  @override
  String get notificationStoryGone => 'Esa historia ya no está.';

  @override
  String playTravelFromTo(String origin, String destination) {
    return 'Viajó de $origin a $destination';
  }

  @override
  String playTravelTo(String destination) {
    return 'Viajó a $destination';
  }

  @override
  String playTravelDeparted(String origin) {
    return 'Partió de $origin';
  }

  @override
  String get reminderBody1 => 'Tu historia te espera donde la dejaste.';

  @override
  String get reminderBody2 => 'La historia no ha avanzado sin ti.';

  @override
  String get reminderBody3 => 'Tu lugar en la historia sigue guardado.';

  @override
  String get membershipStoreUnreachable =>
      'No se pudo conectar con la tienda. Inténtalo de nuevo en un momento.';

  @override
  String get membershipStoreCouldNotFinish =>
      'La tienda no pudo completar esta compra.';

  @override
  String get membershipStoreCouldNotConfirm =>
      'Aún no pudimos confirmar esta compra. Se restaurará de forma segura cuando vuelvas a abrir Everlore.';

  @override
  String get membershipStoreCouldNotStart =>
      'La tienda no pudo iniciar esta compra.';

  @override
  String get moderationUnknownCreator => 'Cuenta desconocida';

  @override
  String get moderationUntitledWorld => 'Mundo sin título';

  @override
  String get sceneTagDialogue => 'Diálogo';

  @override
  String get sceneTagCombat => 'Combate';

  @override
  String get sceneTagRomantic => 'Romántico';

  @override
  String get sceneTagIntimate => 'Íntimo';

  @override
  String get sceneTagExploration => 'Exploración';

  @override
  String get sceneTagExistential => 'Existencial';

  @override
  String get sceneTagCosmic => 'Cósmico';

  @override
  String get sceneTagMundane => 'Cotidiano';

  @override
  String get timeAdvanceHours => 'varias horas';

  @override
  String get timeAdvanceDay => 'un día';

  @override
  String get timeAdvanceDays => 'varios días';

  @override
  String get timeAdvanceSeason => 'una estación';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreEpic => 'Épico';

  @override
  String get genreDark => 'Oscuro';

  @override
  String get genreHorror => 'Terror';

  @override
  String get genreModern => 'Moderno';

  @override
  String get genreCozy => 'Acogedor';

  @override
  String get notificationsBodyFilmReady => 'Tu video está listo';

  @override
  String notificationsBodyReplied(String name) {
    return '$name respondió';
  }

  @override
  String get notificationsBodyStoryMovedOn => 'Tu historia siguió adelante';

  @override
  String notificationsBodyMessage(String name) {
    return '$name te envió un mensaje';
  }

  @override
  String notificationsBodyPicture(String name) {
    return '$name te envió una foto';
  }

  @override
  String get errorStoryBusy =>
      'Tu historia está ocupada ahora. Inténtalo de nuevo en un momento.';

  @override
  String get errorTryShortly =>
      'Eso necesita un momento. Inténtalo de nuevo en breve.';

  @override
  String get errorVoicesResting => 'Las voces descansan hasta mañana.';

  @override
  String get errorPainterResting => 'El pintor descansa hasta mañana.';

  @override
  String get errorWorldLimit =>
      'Ya guardas el máximo de mundos que permite tu membresía.';

  @override
  String get errorGroupNeedsFaces =>
      'Cada persona necesita un rostro antes de compartir este grupo.';

  @override
  String get errorGroupLinesRefused =>
      'Algunas líneas de este grupo no se pueden guardar. Cámbialas e inténtalo de nuevo.';

  @override
  String get errorNamesMustDiffer =>
      'Cada persona necesita un nombre distinto.';

  @override
  String get errorWorldChanged =>
      'Este mundo cambió mientras lo editabas. Vuelve a abrirlo.';

  @override
  String get errorImageInvalid =>
      'Elige una imagen PNG, JPEG, WebP o HEIC de hasta 15 MB.';

  @override
  String get errorReportNeedsDetail =>
      'Cuéntanos qué está mal para poder actuar sobre esta denuncia.';

  @override
  String get errorReportTooLong =>
      'Los detalles de la denuncia pueden tener como máximo 1000 caracteres.';

  @override
  String get errorActionLength =>
      'Escribe una acción de entre 1 y 4000 caracteres.';

  @override
  String get errorLineQuiet => 'Esta línea se queda en silencio.';

  @override
  String get errorMomentUnseen => 'Este momento no se mostrará.';

  @override
  String get errorLineMinor =>
      'Everlore nunca escribe contenido sexual con menores de edad. Reescribe esa línea y la escena sigue donde estaba.';

  @override
  String get errorLineFamily =>
      'Everlore no escribe contenido sexual entre familiares. Reescribe esa línea y la escena sigue donde estaba.';

  @override
  String get errorPictureMinor =>
      'Everlore no crea imágenes que sexualicen a menores de edad. Cambia la descripción e inténtalo de nuevo.';

  @override
  String get errorPictureFamily =>
      'Everlore no crea imágenes sexuales con familiares. Cambia la descripción e inténtalo de nuevo.';

  @override
  String get errorPurchaseOtherAccount =>
      'Esta compra de Google Play pertenece a otra cuenta de Everlore.';

  @override
  String get errorSessionExpired =>
      'Tu sesión expiró. Inicia sesión de nuevo para continuar.';

  @override
  String get errorAccountBlocked => 'Esta cuenta está bloqueada.';

  @override
  String get errorSignInToContinue => 'Inicia sesión para continuar.';

  @override
  String get errorConfirmAge =>
      'Confirma que tienes 18 años o más para permitir temas adultos.';

  @override
  String get errorCodeInvalid =>
      'Ese código no es correcto. Revísalo e inténtalo de nuevo.';

  @override
  String get errorCodeLocked => 'Demasiados intentos. Envía un código nuevo.';

  @override
  String get errorCodeExpired => 'Ese código expiró. Envía un código nuevo.';

  @override
  String get errorVerifyLimited =>
      'Demasiados intentos. Espera unos minutos y envía un código nuevo.';

  @override
  String get errorSendLimited =>
      'Pediste muchos códigos. Espera 10 minutos y vuelve a intentarlo.';

  @override
  String get errorPhoneInvalid =>
      'Ese número no parece correcto. Revísalo e inténtalo de nuevo.';

  @override
  String get errorVerifyUnavailable =>
      'No pudimos enviar ni verificar códigos ahora. Inténtalo de nuevo en un momento.';

  @override
  String get groupErrorAddTitle => 'Agrega un título.';

  @override
  String get groupErrorAddSetting => 'Indica dónde están.';

  @override
  String get groupErrorAddName => 'Agrega un nombre.';

  @override
  String get groupErrorAddLook => 'Describe su apariencia.';

  @override
  String get groupErrorAddPersonality => 'Agrega una personalidad.';

  @override
  String get groupErrorAddKnowsYou => 'Indica de dónde te conoce.';

  @override
  String groupErrorTooLong(int count) {
    return 'Usa menos de $count caracteres.';
  }

  @override
  String groupErrorPeopleCount(int min, int max) {
    return 'Un grupo necesita de $min a $max personas.';
  }

  @override
  String get groupErrorAgeRange =>
      'La edad debe ser un número entero de 18 a 99.';

  @override
  String get groupErrorAgeMinimum => 'La edad mínima es 18 años.';

  @override
  String get groupErrorAddText => 'Escribe algo aquí.';

  @override
  String get groupErrorOneShortLine =>
      'Usa una sola línea de hasta 120 caracteres.';

  @override
  String get groupErrorOneLine => 'Usa una sola línea.';

  @override
  String get groupErrorNameCharacters =>
      'Los nombres no pueden tener : * o @, ni empezar o terminar con un espacio.';

  @override
  String get groupErrorAddVoiceLine => 'Agrega al menos una frase.';

  @override
  String get groupErrorVoiceLinesMax => 'Usa 8 frases como máximo.';

  @override
  String get groupErrorFirstMessages =>
      'Cada persona necesita exactamente 3 primeros mensajes.';

  @override
  String get groupErrorAddTopic => 'Agrega al menos un tema.';

  @override
  String get groupErrorAddOpening => 'Agrega al menos una frase inicial.';

  @override
  String get groupErrorOpeningName =>
      'Esta frase tiene que ser de alguien del grupo.';

  @override
  String get groupErrorCheckLines =>
      'Algunas frases de este grupo no se pueden guardar. Revisa cada parte e inténtalo de nuevo.';

  @override
  String get groupFaceSlow =>
      'Está tardando más de lo normal. Inténtalo de nuevo en un rato.';

  @override
  String get errorTryInAMoment => 'Inténtalo de nuevo en un momento.';

  @override
  String get mediaVideoResting => 'Las visiones descansan hasta mañana.';

  @override
  String get mediaRequestResting => 'Tu pedido espera hasta mañana.';

  @override
  String storyDateDay(int day) {
    return 'Día $day';
  }

  @override
  String storyDateDayOfMonth(int day, String month) {
    return 'Día $day de $month';
  }

  @override
  String storyDateMonth(String month) {
    return '$month';
  }

  @override
  String storyDateYear(int year) {
    return 'Año $year';
  }

  @override
  String get tomeCalendarFallback => 'Calendario';

  @override
  String get tomeTimelineFallback => 'Línea temporal';

  @override
  String get tomePlaceUnnamedFallback => 'Un lugar sin nombre';

  @override
  String get tomePlaceFallback => 'Este lugar';

  @override
  String get chronicleErrorLoad => 'No se pudo cargar esta crónica.';

  @override
  String get chronicleErrorLoadMemories =>
      'No se pudieron cargar estos recuerdos.';

  @override
  String get chronicleErrorSaveMemory => 'No se pudo guardar ese recuerdo.';

  @override
  String get chronicleErrorDeleteMemory => 'No se pudo borrar ese recuerdo.';

  @override
  String get chronicleErrorSaveChange => 'No se pudo guardar ese cambio.';

  @override
  String get chronicleErrorLoadCalendar => 'No se pudo cargar el calendario.';

  @override
  String get chronicleErrorSwitchTimeline =>
      'No se pudo cambiar de línea temporal.';

  @override
  String get chronicleErrorLoadPlaces => 'No se pudieron cargar los lugares.';

  @override
  String get chronicleErrorLoadBonds => 'No se pudieron cargar los lazos.';

  @override
  String get chronicleErrorLoadThreads => 'No se pudieron cargar los hilos.';

  @override
  String get chronicleErrorLoadRecap => 'No se pudo cargar el resumen.';

  @override
  String countryName(String iso) {
    String _temp0 = intl.Intl.selectLogic(iso, {
      'AF': 'Afganistán',
      'AL': 'Albania',
      'DZ': 'Argelia',
      'AD': 'Andorra',
      'AO': 'Angola',
      'AR': 'Argentina',
      'AM': 'Armenia',
      'AU': 'Australia',
      'AT': 'Austria',
      'AZ': 'Azerbaiyán',
      'BS': 'Bahamas',
      'BH': 'Baréin',
      'BD': 'Bangladés',
      'BB': 'Barbados',
      'BY': 'Bielorrusia',
      'BE': 'Bélgica',
      'BZ': 'Belice',
      'BJ': 'Benín',
      'BT': 'Bután',
      'BO': 'Bolivia',
      'BA': 'Bosnia-Herzegovina',
      'BW': 'Botsuana',
      'BR': 'Brasil',
      'BN': 'Brunéi',
      'BG': 'Bulgaria',
      'BF': 'Burkina Faso',
      'BI': 'Burundi',
      'KH': 'Camboya',
      'CM': 'Camerún',
      'CA': 'Canadá',
      'CV': 'Cabo Verde',
      'CF': 'República Centroafricana',
      'TD': 'Chad',
      'CL': 'Chile',
      'CN': 'China',
      'CO': 'Colombia',
      'KM': 'Comoras',
      'CD': 'República Democrática del Congo',
      'CG': 'República del Congo',
      'CR': 'Costa Rica',
      'CI': 'Costa de Marfil',
      'HR': 'Croacia',
      'CU': 'Cuba',
      'CY': 'Chipre',
      'CZ': 'Chequia',
      'DK': 'Dinamarca',
      'DJ': 'Yibuti',
      'DO': 'República Dominicana',
      'EC': 'Ecuador',
      'EG': 'Egipto',
      'SV': 'El Salvador',
      'EE': 'Estonia',
      'SZ': 'Esuatini',
      'ET': 'Etiopía',
      'FJ': 'Fiyi',
      'FI': 'Finlandia',
      'FR': 'Francia',
      'GA': 'Gabón',
      'GM': 'Gambia',
      'GE': 'Georgia',
      'DE': 'Alemania',
      'GH': 'Ghana',
      'GR': 'Grecia',
      'GT': 'Guatemala',
      'GN': 'Guinea',
      'GY': 'Guyana',
      'HT': 'Haití',
      'HN': 'Honduras',
      'HK': 'Hong Kong',
      'HU': 'Hungría',
      'IS': 'Islandia',
      'IN': 'India',
      'ID': 'Indonesia',
      'IR': 'Irán',
      'IQ': 'Irak',
      'IE': 'Irlanda',
      'IL': 'Israel',
      'IT': 'Italia',
      'JM': 'Jamaica',
      'JP': 'Japón',
      'JO': 'Jordania',
      'KZ': 'Kazajistán',
      'KE': 'Kenia',
      'XK': 'Kosovo',
      'KW': 'Kuwait',
      'KG': 'Kirguistán',
      'LA': 'Laos',
      'LV': 'Letonia',
      'LB': 'Líbano',
      'LS': 'Lesoto',
      'LR': 'Liberia',
      'LY': 'Libia',
      'LI': 'Liechtenstein',
      'LT': 'Lituania',
      'LU': 'Luxemburgo',
      'MO': 'Macao',
      'MG': 'Madagascar',
      'MW': 'Malaui',
      'MY': 'Malasia',
      'MV': 'Maldivas',
      'ML': 'Mali',
      'MT': 'Malta',
      'MR': 'Mauritania',
      'MU': 'Mauricio',
      'MX': 'México',
      'MD': 'Moldavia',
      'MC': 'Mónaco',
      'MN': 'Mongolia',
      'ME': 'Montenegro',
      'MA': 'Marruecos',
      'MZ': 'Mozambique',
      'MM': 'Myanmar (Birmania)',
      'NA': 'Namibia',
      'NP': 'Nepal',
      'NL': 'Países Bajos',
      'NZ': 'Nueva Zelanda',
      'NI': 'Nicaragua',
      'NE': 'Níger',
      'NG': 'Nigeria',
      'MK': 'Macedonia del Norte',
      'NO': 'Noruega',
      'OM': 'Omán',
      'PK': 'Pakistán',
      'PS': 'Territorios Palestinos',
      'PA': 'Panamá',
      'PG': 'Papúa Nueva Guinea',
      'PY': 'Paraguay',
      'PE': 'Perú',
      'PH': 'Filipinas',
      'PL': 'Polonia',
      'PT': 'Portugal',
      'PR': 'Puerto Rico',
      'QA': 'Catar',
      'RO': 'Rumania',
      'RU': 'Rusia',
      'RW': 'Ruanda',
      'SA': 'Arabia Saudita',
      'SN': 'Senegal',
      'RS': 'Serbia',
      'SG': 'Singapur',
      'SK': 'Eslovaquia',
      'SI': 'Eslovenia',
      'SO': 'Somalia',
      'ZA': 'Sudáfrica',
      'KR': 'Corea del Sur',
      'SS': 'Sudán del Sur',
      'ES': 'España',
      'LK': 'Sri Lanka',
      'SD': 'Sudán',
      'SE': 'Suecia',
      'CH': 'Suiza',
      'SY': 'Siria',
      'TW': 'Taiwán',
      'TJ': 'Tayikistán',
      'TZ': 'Tanzania',
      'TH': 'Tailandia',
      'TG': 'Togo',
      'TT': 'Trinidad y Tobago',
      'TN': 'Túnez',
      'TR': 'Turquía',
      'TM': 'Turkmenistán',
      'UG': 'Uganda',
      'UA': 'Ucrania',
      'AE': 'Emiratos Árabes Unidos',
      'GB': 'Reino Unido',
      'US': 'Estados Unidos',
      'UY': 'Uruguay',
      'UZ': 'Uzbekistán',
      'VE': 'Venezuela',
      'VN': 'Vietnam',
      'YE': 'Yemen',
      'ZM': 'Zambia',
      'ZW': 'Zimbabue',
      'other': '',
    });
    return '$_temp0';
  }
}
