import 'guide_beat.dart';
import 'guide_ids.dart';

/// Every guide arc in the app, declared as data.
///
/// Copy stays in Everlore's register (DESIGN_PHILOSOPHY §1): the Chronicler
/// explains the world, never the interface. No "tap", no "button", no "screen".
///
/// Arcs are deliberately short and staggered. Five surfaces each opening a
/// four-step carousel is what makes an app feel like a help system; one arrival
/// line plus a couple of pointed beats, arriving when the surface is first
/// touched, does not.
abstract final class GuideFlows {
  /// Fired once on the first Explore visit — the "where am I" beat.
  static const arrival = GuideFlow(
    id: 'arrival',
    label: 'First Threshold',
    route: '/discover',
    beats: [
      GuideBeat.card(copy: GuideBeatKey.arrivalChronicler),
      GuideBeat(
        anchor: GuideIds.discoverTabs,
        copy: GuideBeatKey.arrivalShelves,
      ),
      GuideBeat(
        anchor: GuideIds.discoverFilter,
        copy: GuideBeatKey.arrivalFilter,
      ),
      GuideBeat(
        anchor: GuideIds.discoverCard,
        copy: GuideBeatKey.arrivalCrossing,
      ),
      // There was a fourth beat here, pointing at the search icon. It went,
      // and the arc is better for it. This is the first thing a new player
      // ever sees, before they have done anything at all, and a magnifying
      // glass is the one control on the surface that needs no introduction —
      // so it was pure length on the beat where length costs the most.
    ],
  );

  /// The threshold itself. Opening a world is the one step between browsing
  /// and playing, and it was the only step on that path with no guidance at
  /// all — the arrival arc says "open any of these", and then the surface it
  /// opens says nothing.
  static const worldDetail = GuideFlow(
    id: 'world_detail',
    label: 'The Threshold',
    route: '/templates',
    beats: [
      GuideBeat(
        anchor: GuideIds.worldInvitation,
        copy: GuideBeatKey.worldDetailWaits,
        requiresAnchor: true,
      ),
      GuideBeat(
        anchor: GuideIds.worldEnter,
        copy: GuideBeatKey.worldDetailEnter,
      ),
    ],
  );

  /// The essentials, at the first told turn. Four beats, nothing more — this
  /// arc stands between the player and their story.
  static const playFirst = GuideFlow(
    id: 'play.first',
    label: 'First Words',
    route: '/play',
    beats: [
      GuideBeat(
        anchor: GuideIds.playNarrative,
        fallbackAnchor: GuideIds.playNarrativeArea,
        copy: GuideBeatKey.playFirstNarrator,
      ),
      GuideBeat(
        anchor: GuideIds.playChoices,
        copy: GuideBeatKey.playFirstChoices,
        requiresAnchor: true,
      ),
      GuideBeat(
        anchor: GuideIds.playComposer,
        copy: GuideBeatKey.playFirstComposer,
      ),
      GuideBeat(
        anchor: GuideIds.playNarrationMarker,
        copy: GuideBeatKey.playFirstMarker,
      ),
    ],
  );

  /// The rest of the play surface, held back until the player has settled in.
  static const playTools = GuideFlow(
    id: 'play.tools',
    label: 'The Storyteller’s Tools',
    route: '/play',
    beats: [
      GuideBeat(
        anchor: GuideIds.playWorldActions,
        copy: GuideBeatKey.playToolsBending,
      ),
      GuideBeat(
        anchor: GuideIds.playNarrative,
        fallbackAnchor: GuideIds.playNarrativeArea,
        copy: GuideBeatKey.playToolsUnwriting,
      ),
      GuideBeat(
        anchor: GuideIds.playBondRail,
        copy: GuideBeatKey.playToolsBonds,
        requiresAnchor: true,
      ),
      GuideBeat(
        anchor: GuideIds.playWorldState,
        copy: GuideBeatKey.playToolsState,
        requiresAnchor: true,
      ),
      GuideBeat(
        anchor: GuideIds.playRealm,
        copy: GuideBeatKey.playToolsRealm,
      ),
      GuideBeat(
        anchor: GuideIds.playMenu,
        copy: GuideBeatKey.playToolsTelling,
      ),
    ],
  );

  /// Runs when the player first opens their realm — the story's own menu.
  static const realm = GuideFlow(
    id: 'realm',
    label: 'The Realm',
    route: '/realm',
    beats: [
      GuideBeat(
        anchor: GuideIds.realmTomes,
        copy: GuideBeatKey.realmTomes,
      ),
      GuideBeat(
        anchor: GuideIds.realmPlaythrough,
        copy: GuideBeatKey.realmPlaythrough,
      ),
      GuideBeat(
        anchor: GuideIds.realmManage,
        copy: GuideBeatKey.realmManage,
        requiresAnchor: true,
      ),
    ],
  );

  /// Runs the first time Scene Settings is opened — an explicit act of
  /// curiosity, so every knob gets named, one short line each.
  static const sceneSettings = GuideFlow(
    id: 'scene_settings',
    label: 'Scene Settings',
    beats: [
      GuideBeat(
        anchor: GuideIds.settingsNarration,
        anchorEnd: GuideIds.settingsNarrationControl,
        copy: GuideBeatKey.sceneEyes,
      ),
      GuideBeat(
        anchor: GuideIds.settingsMode,
        anchorEnd: GuideIds.settingsModeControl,
        copy: GuideBeatKey.sceneMode,
      ),
      GuideBeat(
        anchor: GuideIds.settingsVoice,
        anchorEnd: GuideIds.settingsVoiceControl,
        copy: GuideBeatKey.sceneVoice,
      ),
      GuideBeat(
        anchor: GuideIds.settingsTone,
        anchorEnd: GuideIds.settingsToneControl,
        copy: GuideBeatKey.sceneTemper,
      ),
      GuideBeat(
        anchor: GuideIds.settingsPersona,
        anchorEnd: GuideIds.settingsPersonaControl,
        copy: GuideBeatKey.sceneMask,
        requiresAnchor: true,
      ),
      GuideBeat(
        anchor: GuideIds.settingsLength,
        anchorEnd: GuideIds.settingsLengthControl,
        copy: GuideBeatKey.sceneMeasure,
      ),
    ],
  );

  /// Held until the story has a memory worth showing (see `GuideTriggers`).
  static const chronicle = GuideFlow(
    id: 'chronicle',
    label: 'The Chronicle',
    route: '/chronicle',
    beats: [
      GuideBeat(
        anchor: GuideIds.chronicleOverview,
        copy: GuideBeatKey.chronicleOverview,
      ),
      GuideBeat(
        anchor: GuideIds.chronicleStory,
        copy: GuideBeatKey.chronicleStory,
      ),
      GuideBeat(
        anchor: GuideIds.chroniclePeople,
        copy: GuideBeatKey.chroniclePeople,
      ),
      GuideBeat(
        anchor: GuideIds.chronicleWorld,
        copy: GuideBeatKey.chronicleWorld,
      ),
      GuideBeat(
        anchor: GuideIds.chronicleArchive,
        copy: GuideBeatKey.chronicleArchive,
      ),
    ],
  );

  /// Just-in-time: fires the first time People is actually opened, pointing at
  /// the split that is only visible from inside that tab.
  static const chroniclePeople = GuideFlow(
    id: 'chronicle.people',
    label: 'Bonds and Threads',
    route: '/chronicle',
    beats: [
      GuideBeat(
        anchor: GuideIds.chroniclePeopleToggle,
        copy: GuideBeatKey.chronicleBondsThreads,
        requiresAnchor: true,
      ),
    ],
  );

  /// Same, for the Places / Almanac split under World.
  static const chronicleWorld = GuideFlow(
    id: 'chronicle.world',
    label: 'Places and Days',
    route: '/chronicle',
    beats: [
      GuideBeat(
        anchor: GuideIds.chronicleWorldToggle,
        copy: GuideBeatKey.chroniclePlacesDays,
        requiresAnchor: true,
      ),
    ],
  );

  /// Fires the first time Ink is actually spent, when the cost is legible.
  /// Explained before it matters, it is forgotten before it matters.
  static const ink = GuideFlow(
    id: 'ink',
    label: 'Story Ink',
    beats: [
      GuideBeat.card(copy: GuideBeatKey.ink),
    ],
  );

  static const home = GuideFlow(
    id: 'home',
    label: 'Your Stories',
    route: '/',
    beats: [
      GuideBeat(
        anchor: GuideIds.homeCard,
        copy: GuideBeatKey.homeProgress,
        requiresAnchor: true,
      ),
    ],
  );

  /// The same shelf before anything stands on it.
  ///
  /// Every arc but this one was written for an app with content in it, which
  /// is not the app anybody meets first. A player who has signed up and gone
  /// looking for their stories finds an empty shelf, and the arc that explains
  /// the shelf is waiting for a card that cannot exist until they have played.
  /// This is what that surface has to say on the day it is empty.
  static const homeEmpty = GuideFlow(
    id: 'home.empty',
    label: 'An Empty Shelf',
    route: '/',
    beats: [
      GuideBeat(
        anchor: GuideIds.homeEmpty,
        copy: GuideBeatKey.homeEmpty,
        requiresAnchor: true,
      ),
    ],
  );

  static const myWorlds = GuideFlow(
    id: 'my_worlds',
    label: 'The Forge',
    route: '/my-worlds',
    beats: [
      GuideBeat.card(copy: GuideBeatKey.myWorlds),
    ],
  );

  static const personas = GuideFlow(
    id: 'personas',
    version: 2,
    label: 'Masks',
    beats: [
      GuideBeat(
        anchor: GuideIds.personasCreate,
        copy: GuideBeatKey.personas,
      ),
    ],
  );

  /// Fired on the first visit to the Chats tab.
  static const chats = GuideFlow(
    id: 'chats',
    label: 'The Gathering',
    route: '/chats',
    beats: [
      GuideBeat(
        anchor: GuideIds.chatsFirst,
        copy: GuideBeatKey.chats,
      ),
    ],
  );

  /// Fired the first time a turn with spoken lines appears.
  static const spokenLine = GuideFlow(
    id: 'play.spoken_line',
    version: 2,
    label: 'Spoken Words',
    route: '/play',
    beats: [
      GuideBeat(
        anchor: GuideIds.playSpokenLine,
        fallbackAnchor: GuideIds.playNarrative,
        copy: GuideBeatKey.spokenLine,
      ),
    ],
  );

  /// Fired the first time the media affordance appears on a turn.
  static const playMedia = GuideFlow(
    id: 'play.media',
    version: 2,
    label: 'Picture and Film',
    route: '/play',
    beats: [
      GuideBeat(
        anchor: GuideIds.playMedia,
        fallbackAnchor: GuideIds.playNarrative,
        copy: GuideBeatKey.playMedia,
      ),
    ],
  );

  /// Fired the first time Keepsakes holds something to show; an empty archive
  /// already explains itself.
  static const keepsakes = GuideFlow(
    id: 'keepsakes',
    label: 'Keepsakes',
    route: '/keepsakes',
    beats: [
      GuideBeat.card(copy: GuideBeatKey.keepsakes),
      GuideBeat(
        anchor: GuideIds.keepsakesFilters,
        copy: GuideBeatKey.keepsakesShelves,
        requiresAnchor: true,
      ),
    ],
  );

  /// One-beat arc explaining shelves and filters together for players who
  /// finished arrival before genres landed.
  static const exploreGenres = GuideFlow(
    id: 'explore_genres',
    label: 'Shelves and Filters',
    route: '/discover',
    beats: [
      GuideBeat(
        anchor: GuideIds.discoverFilter,
        copy: GuideBeatKey.exploreGenres,
      ),
    ],
  );

  /// Fired on the Realms tab once the player holds at least one realm and
  /// `playFirst` is already finished.
  static const navChats = GuideFlow(
    id: 'nav.chats',
    label: 'Rooms That Talk Back',
    route: '/',
    beats: [
      GuideBeat(
        anchor: GuideIds.navChats,
        copy: GuideBeatKey.navChats,
      ),
    ],
  );

  /// Fired on the first group preview.
  static const groupPreview = GuideFlow(
    id: 'group.preview',
    label: "Who You'll Find",
    route: '/group-preview',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupPreviewFaces,
        copy: GuideBeatKey.groupPreview,
      ),
    ],
  );

  /// Fired on the first entry to a room, once the room has loaded.
  static const groupRoom = GuideFlow(
    id: 'group.room',
    label: 'Speak to the Room',
    route: '/group',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupRoomComposer,
        copy: GuideBeatKey.groupRoomSpeak,
      ),
      GuideBeat(
        anchor: GuideIds.groupRoomFaces,
        copy: GuideBeatKey.groupRoomFaces,
      ),
    ],
  );

  /// Fired the first time reply ideas are on screen (room or direct thread).
  static const groupIdeas = GuideFlow(
    id: 'group.ideas',
    label: 'A Word Ready',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupIdeas,
        copy: GuideBeatKey.groupIdeas,
      ),
    ],
  );

  /// Fired once the room shows its third character line or more.
  static const groupHold = GuideFlow(
    id: 'group.hold',
    label: 'Keeping the Moment',
    route: '/group',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupHoldLine,
        fallbackAnchor: GuideIds.groupHoldList,
        copy: GuideBeatKey.groupHold,
      ),
    ],
  );

  /// Fired on the first direct thread.
  static const groupDirect = GuideFlow(
    id: 'group.direct',
    label: 'Between the Two of You',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupDirectHeader,
        copy: GuideBeatKey.groupDirect,
      ),
    ],
  );

  /// Fired on the first visit to the room's actions tab.
  static const groupActions = GuideFlow(
    id: 'group.actions',
    label: 'Doing, Not Saying',
    route: '/group',
    beats: [
      GuideBeat(
        anchor: GuideIds.groupFirstAction,
        requiresAnchor: true,
        copy: GuideBeatKey.groupActions,
      ),
    ],
  );

  /// Fired the first time the bell shows an unread mark, on whichever tab is showing.
  static const notifications = GuideFlow(
    id: 'notifications',
    label: 'Word From Elsewhere',
    beats: [
      GuideBeat(
        anchor: GuideIds.notificationsBell,
        copy: GuideBeatKey.notifications,
      ),
    ],
  );

  /// Registry for lookup, replay, and the settings list. Order is the order
  /// a player would meet them.
  static const all = <GuideFlow>[
    arrival,
    exploreGenres,
    worldDetail,
    playFirst,
    playTools,
    spokenLine,
    playMedia,
    keepsakes,
    realm,
    sceneSettings,
    chronicle,
    chroniclePeople,
    chronicleWorld,
    ink,
    home,
    homeEmpty,
    myWorlds,
    personas,
    chats,
    navChats,
    groupPreview,
    groupRoom,
    groupIdeas,
    groupHold,
    groupDirect,
    groupActions,
    notifications,
  ];

  static GuideFlow? byId(String id) {
    for (final flow in all) {
      if (flow.id == id) return flow;
    }
    return null;
  }
}
