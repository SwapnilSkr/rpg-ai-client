import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// How a single beat presents itself.
///
/// [spotlight] dims the screen and cuts a hole around the anchored widget —
/// used when the beat points at one control the player must be able to see in
/// isolation. [card] leaves the screen untouched and floats the Chronicler's
/// card alone; it is the ambient, friction-free default for arrival beats.
enum GuideStyle { spotlight, card }

/// Silhouette of the spotlight cut-out.
///
/// [auto] — the default, and right almost every time — reads the target's own
/// corner radius so the opening is the control's shape to the pixel. The rest
/// are overrides for the cases where a widget declares no outline of its own
/// and a bare rectangle would read wrong.
enum GuideShape { auto, rrect, circle, pill }

/// Which side of the anchor the speech card prefers. [auto] picks whichever
/// half of the screen has more room, which is right almost every time.
enum GuidePlacement { auto, above, below }

/// Stable key for each Chronicler guide beat so `GuideFlows` stays `const`
/// data while English and localized copy live in one place (the ARB files).
enum GuideBeatKey {
  arrivalChronicler,
  arrivalShelves,
  arrivalFilter,
  arrivalCrossing,
  worldDetailWaits,
  worldDetailEnter,
  playFirstNarrator,
  playFirstChoices,
  playFirstComposer,
  playFirstMarker,
  playToolsBending,
  playToolsUnwriting,
  playToolsBonds,
  playToolsState,
  playToolsRealm,
  playToolsTelling,
  realmTomes,
  realmPlaythrough,
  realmManage,
  sceneEyes,
  sceneMode,
  sceneVoice,
  sceneTemper,
  sceneMask,
  sceneMeasure,
  chronicleOverview,
  chronicleStory,
  chroniclePeople,
  chronicleWorld,
  chronicleArchive,
  chronicleBondsThreads,
  chroniclePlacesDays,
  ink,
  homeProgress,
  homeEmpty,
  myWorlds,
  personas,
  chats,
  spokenLine,
  playMedia,
  keepsakes,
  keepsakesShelves,
  exploreGenres,
  navChats,
  groupPreview,
  groupRoomSpeak,
  groupRoomFaces,
  groupIdeas,
  groupHold,
  groupDirect,
  groupActions,
  notifications;

  String titleIn(AppLocalizations l10n) => switch (this) {
    arrivalChronicler => l10n.guideArrivalChroniclerTitle,
    arrivalShelves => l10n.guideBeatShelvesTitle,
    arrivalFilter => l10n.guideArrivalFilterTitle,
    arrivalCrossing => l10n.guideArrivalCrossingTitle,
    worldDetailWaits => l10n.guideWorldDetailWaitsTitle,
    worldDetailEnter => l10n.guideWorldDetailEnterTitle,
    playFirstNarrator => l10n.guidePlayFirstNarratorTitle,
    playFirstChoices => l10n.guidePlayFirstChoicesTitle,
    playFirstComposer => l10n.guidePlayFirstComposerTitle,
    playFirstMarker => l10n.guidePlayFirstMarkerTitle,
    playToolsBending => l10n.guidePlayToolsBendingTitle,
    playToolsUnwriting => l10n.guidePlayToolsUnwritingTitle,
    playToolsBonds => l10n.guidePlayToolsBondsTitle,
    playToolsState => l10n.guidePlayToolsStateTitle,
    playToolsRealm => l10n.guidePlayToolsRealmTitle,
    playToolsTelling => l10n.guideBeatTheTellingTitle,
    realmTomes => l10n.guideRealmTomesTitle,
    realmPlaythrough => l10n.guideRealmPlaythroughTitle,
    realmManage => l10n.guideRealmManageTitle,
    sceneEyes => l10n.guideSceneEyesTitle,
    sceneMode => l10n.guideSceneModeTitle,
    sceneVoice => l10n.guideSceneVoiceTitle,
    sceneTemper => l10n.guideSceneTemperTitle,
    sceneMask => l10n.guideSceneMaskTitle,
    sceneMeasure => l10n.guideSceneMeasureTitle,
    chronicleOverview => l10n.guideChronicleOverviewTitle,
    chronicleStory => l10n.guideBeatTheTellingTitle,
    chroniclePeople => l10n.playThoughtsPeople,
    chronicleWorld => l10n.exploreKindWorld,
    chronicleArchive => l10n.guideChronicleArchiveTitle,
    chronicleBondsThreads => l10n.guideChronicleBondsThreadsTitle,
    chroniclePlacesDays => l10n.guideChroniclePlacesDaysTitle,
    ink => l10n.guideInkTitle,
    homeProgress => l10n.guideHomeProgressTitle,
    homeEmpty => l10n.guideHomeEmptyTitle,
    myWorlds => l10n.guideMyWorldsTitle,
    personas => l10n.guidePersonasTitle,
    chats => l10n.guideChatsTitle,
    spokenLine => l10n.guideSpokenLineTitle,
    playMedia => l10n.guidePlayMediaTitle,
    keepsakes => l10n.keepsakesTitle,
    keepsakesShelves => l10n.guideKeepsakesShelvesTitle,
    exploreGenres => l10n.guideBeatShelvesTitle,
    navChats => l10n.guideNavChatsTitle,
    groupPreview => l10n.guideGroupPreviewTitle,
    groupRoomSpeak => l10n.guideGroupRoomSpeakTitle,
    groupRoomFaces => l10n.guideGroupRoomFacesTitle,
    groupIdeas => l10n.guideGroupIdeasTitle,
    groupHold => l10n.guideGroupHoldTitle,
    groupDirect => l10n.guideGroupDirectTitle,
    groupActions => l10n.guideGroupActionsTitle,
    notifications => l10n.guideNotificationsTitle,
  };

  String bodyIn(AppLocalizations l10n) => switch (this) {
    arrivalChronicler => l10n.guideArrivalChroniclerBody,
    arrivalShelves => l10n.guideArrivalShelvesBody,
    arrivalFilter => l10n.guideArrivalFilterBody,
    arrivalCrossing => l10n.guideArrivalCrossingBody,
    worldDetailWaits => l10n.guideWorldDetailWaitsBody,
    worldDetailEnter => l10n.guideWorldDetailEnterBody,
    playFirstNarrator => l10n.guidePlayFirstNarratorBody,
    playFirstChoices => l10n.guidePlayFirstChoicesBody,
    playFirstComposer => l10n.guidePlayFirstComposerBody,
    playFirstMarker => l10n.guidePlayFirstMarkerBody,
    playToolsBending => l10n.guidePlayToolsBendingBody,
    playToolsUnwriting => l10n.guidePlayToolsUnwritingBody,
    playToolsBonds => l10n.guidePlayToolsBondsBody,
    playToolsState => l10n.guidePlayToolsStateBody,
    playToolsRealm => l10n.guidePlayToolsRealmBody,
    playToolsTelling => l10n.guidePlayToolsTellingBody,
    realmTomes => l10n.guideRealmTomesBody,
    realmPlaythrough => l10n.guideRealmPlaythroughBody,
    realmManage => l10n.guideRealmManageBody,
    sceneEyes => l10n.guideSceneEyesBody,
    sceneMode => l10n.guideSceneModeBody,
    sceneVoice => l10n.guideSceneVoiceBody,
    sceneTemper => l10n.guideSceneTemperBody,
    sceneMask => l10n.guideSceneMaskBody,
    sceneMeasure => l10n.guideSceneMeasureBody,
    chronicleOverview => l10n.guideChronicleOverviewBody,
    chronicleStory => l10n.guideChronicleStoryBody,
    chroniclePeople => l10n.guideChroniclePeopleBody,
    chronicleWorld => l10n.guideChronicleWorldBody,
    chronicleArchive => l10n.guideChronicleArchiveBody,
    chronicleBondsThreads => l10n.guideChronicleBondsThreadsBody,
    chroniclePlacesDays => l10n.guideChroniclePlacesDaysBody,
    ink => l10n.guideInkBody,
    homeProgress => l10n.guideHomeProgressBody,
    homeEmpty => l10n.guideHomeEmptyBody,
    myWorlds => l10n.guideMyWorldsBody,
    personas => l10n.guidePersonasBody,
    chats => l10n.guideChatsBody,
    spokenLine => l10n.guideSpokenLineBody,
    playMedia => l10n.guidePlayMediaBody,
    keepsakes => l10n.guideKeepsakesBody,
    keepsakesShelves => l10n.guideKeepsakesShelvesBody,
    exploreGenres => l10n.guideExploreGenresBody,
    navChats => l10n.guideNavChatsBody,
    groupPreview => l10n.guideGroupPreviewBody,
    groupRoomSpeak => l10n.guideGroupRoomSpeakBody,
    groupRoomFaces => l10n.guideGroupRoomFacesBody,
    groupIdeas => l10n.guideGroupIdeasBody,
    groupHold => l10n.guideGroupHoldBody,
    groupDirect => l10n.guideGroupDirectBody,
    groupActions => l10n.guideGroupActionsBody,
    notifications => l10n.guideNotificationsBody,
  };
}

/// One line of the Chronicler's guidance, optionally bound to a widget.
///
/// Beats are pure data — they never reach into the widget tree themselves.
/// [anchor] is a stable id registered by a `GuideAnchor`; when it is null (or
/// cannot be resolved on screen) the beat renders as an unanchored card, and
/// when [requiresAnchor] is set it is skipped entirely instead.
@immutable
class GuideBeat {
  /// Stable anchor id from `GuideIds`. Null renders an unanchored card.
  final String? anchor;

  /// Anchor to fall back to when [anchor] is not in the tree at all.
  ///
  /// For beats whose ideal target is only conditionally built — the newest
  /// passage lives inside a lazy list and does not exist until the reader has
  /// scrolled to it — while the surface that contains it always does. Better a
  /// wider opening on the right region than no opening at all.
  final String? fallbackAnchor;

  /// Extends the opening down to a second anchor, so a section heading and
  /// the control it names are lit as one shape.
  ///
  /// Without it the card, placed in whichever band has room, lands on top of
  /// the very control the beat is describing. Ignored when it cannot be
  /// resolved, which keeps the beat working while the pair is mid-scroll.
  final String? anchorEnd;

  /// ARB-backed copy key for app flows. When null, [_title] and [_body] hold
  /// literal test copy.
  final GuideBeatKey? copy;

  final String? _title;
  final String? _body;

  /// Ceremonial one-liner, set in Cinzel. Always returns English (from the ARB
  /// when [copy] is set, or the literal passed by a test).
  String get title => _title ?? copy!.titleIn(_en);

  /// The guidance itself, in narrator prose. Fantasy register — never
  /// "tap the button"; the world explains itself. Always returns English.
  String get body => _body ?? copy!.bodyIn(_en);

  /// Ceremonial one-liner in [l10n]'s language.
  String titleIn(AppLocalizations l10n) => copy?.titleIn(l10n) ?? _title!;

  /// Guidance body in [l10n]'s language.
  String bodyIn(AppLocalizations l10n) => copy?.bodyIn(l10n) ?? _body!;

  final GuideStyle style;
  final GuideShape shape;
  final GuidePlacement placement;

  /// Breathing room between the target's outline and the cut, in logical
  /// pixels. The corner radius grows with it, so the gap stays even the whole
  /// way round.
  ///
  /// Deliberately tiny. The opening is meant to read as the control itself lit
  /// up, and anything more than a hairline starts reading as a box drawn
  /// around it instead.
  final double inflate;

  /// Drop the beat when its anchor is absent rather than degrading to a
  /// floating card — for beats that are meaningless without their target
  /// (an empty bond rail, a world with no stats).
  final bool requiresAnchor;

  /// Whether a tap inside the opening reaches the control underneath.
  ///
  /// On by default, and the default is the point. Lighting a control and then
  /// swallowing the tap it invites is the walkthrough working against itself:
  /// the player aims at the thing being explained, the scrim eats the touch,
  /// the guide vanishes, and the control only responds to a second tap they
  /// have to work out for themselves.
  ///
  /// Nothing is forced by this — the card's own Skip and Next still dismiss,
  /// and a tap anywhere outside the opening still advances — so the only
  /// change is that the lit control behaves like a lit control. The opening
  /// stays sealed until the overlay has finished arriving (see `GuideCutout`),
  /// so a control cannot be fired before it has been shown.
  final bool tapThrough;

  /// Anchors to try in order: the precise target, then the surface it sits on.
  List<String> get anchors => [
    if (anchor != null) anchor!,
    if (fallbackAnchor != null) fallbackAnchor!,
  ];

  const GuideBeat({
    this.anchor,
    this.fallbackAnchor,
    this.anchorEnd,
    this.copy,
    String? title,
    String? body,
    this.style = GuideStyle.spotlight,
    this.shape = GuideShape.auto,
    this.placement = GuidePlacement.auto,
    this.inflate = 3,
    this.requiresAnchor = false,
    this.tapThrough = true,
  }) : assert(copy != null || (title != null && body != null)),
       _title = title,
       _body = body;

  /// Convenience for an unanchored, scrim-free arrival beat.
  const GuideBeat.card({this.copy, String? title, String? body})
    : assert(copy != null || (title != null && body != null)),
      _title = title,
      _body = body,
      anchor = null,
      fallbackAnchor = null,
      anchorEnd = null,
      style = GuideStyle.card,
      shape = GuideShape.auto,
      placement = GuidePlacement.auto,
      inflate = 0,
      requiresAnchor = false,
      // Nothing is lit, so there is no opening to tap through.
      tapThrough = false;
}

/// An ordered arc of beats for one surface.
///
/// [version] is the server-side replay lever: bump it after a surface changes
/// materially and only that arc runs again, for everyone, exactly once.
@immutable
class GuideFlow {
  final String id;
  final int version;

  /// Human label for this arc. Not shown to players — arcs are never listed,
  /// only met — but it is what names a flow in logs and in the funnel.
  final String label;

  /// Router location this flow belongs to. The controller ends the flow when
  /// the app navigates away, so a tip can never trail onto another screen.
  /// Null pins the flow to whatever route was active when it started.
  final String? route;

  final List<GuideBeat> beats;

  /// Every anchor this arc might point at, in beat order.
  List<String> get anchorIds => [for (final beat in beats) ...beat.anchors];

  const GuideFlow({
    required this.id,
    required this.label,
    required this.beats,
    this.version = 1,
    this.route,
  });
}
