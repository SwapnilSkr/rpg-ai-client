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
      'Una persona es quien eres al cruzar — un nombre, una historia, una forma de ser.';

  @override
  String get realmPersonaSheetHeading => 'TUS PERSONAS';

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
  String get worldFactFullWorldNarrator => 'Mundo completo · narrador neutral';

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
  String get storyLanguageOfferQuestion => '¿Prefieres jugar en español?';

  @override
  String get storyLanguageOfferAccept => 'Sí';

  @override
  String get storyLanguageOfferDecline => 'Ahora no';

  @override
  String get groupLanguageOfferQuestion => '¿Prefieres chatear en español?';
}
