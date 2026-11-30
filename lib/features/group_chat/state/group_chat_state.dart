import 'package:equatable/equatable.dart';

import '../../../shared/story_language.dart';
import '../models/group_chat_models.dart';
import '../models/group_language_offer.dart';

/// Why something failed, in terms a screen can phrase for itself. No wording
/// lives here: the screen owns every word a player reads.
enum GroupChatError {
  offline,
  busy,
  rateLimited,
  insufficientInk,
  signInRequired,
  resting,
  notFound,
  rejected,
  failed,
}

enum GroupChatLoad { loading, ready, failed }

/// Whether the group's context card is showing, and why. `first` opened on its
/// own on the player's first visit; `reopened` was asked for.
enum GroupIntro { none, first, reopened }

/// What is on screen for one thread.
class GroupThreadView extends Equatable {
  /// Lines already revealed, oldest first.
  final List<GroupLine> lines;

  /// Who is typing next, or null.
  final String? typingId;

  /// Whether this thread's history has been read at least once.
  final bool loaded;

  const GroupThreadView({
    this.lines = const [],
    this.typingId,
    this.loaded = false,
  });

  GroupThreadView copyWith({
    List<GroupLine>? lines,
    Object? typingId = _keep,
    bool? loaded,
  }) => GroupThreadView(
    lines: lines ?? this.lines,
    typingId: identical(typingId, _keep) ? this.typingId : typingId as String?,
    loaded: loaded ?? this.loaded,
  );

  @override
  List<Object?> get props => [lines, typingId, loaded];
}

const Object _keep = Object();

/// A send that did not go through. The text is kept so the player can edit it
/// back into the composer or send it again.
class FailedSend extends Equatable {
  final String id;
  final String text;
  final String? directWith;
  final bool isAction;

  /// The line was an idea the player tapped, so a retry says so again.
  final bool fromIdea;
  final GroupChatError error;

  const FailedSend({
    required this.id,
    required this.text,
    this.directWith,
    this.isAction = false,
    this.fromIdea = false,
    required this.error,
  });

  @override
  List<Object?> get props => [id, text, directWith, isAction, fromIdea, error];
}

/// What the player could say next in one thread, and the event it belongs to.
class ReplyIdeas extends Equatable {
  final String eventId;
  final List<String> ideas;

  const ReplyIdeas({required this.eventId, required this.ideas});

  @override
  List<Object?> get props => [eventId, ideas];
}

class GroupChatState extends Equatable {
  final String instanceId;
  final GroupChatLoad load;
  final bool connected;

  final List<GroupMember> members;
  final bool matureCapable;

  /// The group's name, from the template in the room's frames.
  final String title;

  /// The group's cover, from the same frames.
  final String imageUrl;

  /// The group's premise, from the same frames; empty when none was sent.
  final String description;

  /// The context card: [GroupIntro.none] when it is closed.
  final GroupIntro intro;

  /// Members with a message waiting for the player.
  final List<String> pendingFrom;

  /// Thread keys are [kGroupThreadKey] or a member id.
  final Map<String, GroupThreadView> threads;
  final List<GroupThreadSummary> threadSummaries;

  /// Reply ideas by thread key; a thread with none has no entry.
  final Map<String, ReplyIdeas> replyIdeas;

  /// Direct threads the player has sent to since this chat opened.
  final Set<String> sentTo;

  /// The thread on screen, as last told by `selectThread`.
  final String selectedThread;

  /// A reply is being written. One at a time for the whole chat.
  final bool turnInFlight;

  /// Sends waiting behind it.
  final int queuedSends;
  final List<FailedSend> failedSends;

  /// A rewind is running, from the request until every thread shows the
  /// server's truth again. Sends are refused meanwhile.
  final bool rewinding;

  /// Why the last rewind did not go through; null when it did or none ran.
  /// Cleared when the next rewind starts, so the same failure twice still
  /// changes the state.
  final GroupChatError? rewindError;

  /// A load that failed; sends report their own errors.
  final GroupChatError? error;

  final List<GroupBond> bonds;
  final bool bondsLoading;
  final GroupChatError? bondsError;

  final List<GroupAction> actions;
  final int? actionsNext;
  final bool actionsLoading;
  final GroupChatError? actionsError;

  /// The language the chat is written in (a code), `en` when the server named
  /// none.
  final String replyLanguage;

  /// The languages on offer for this chat. Empty means the switch is off for
  /// groups: no "Chat language" row and no offer.
  final List<StoryLanguage> replyLanguages;

  /// A language change is on its way to the server. [replyLanguage] already
  /// shows the new choice and goes back if the save fails.
  final bool changingLanguage;

  /// Why the last language change did not go through; null when it did or none
  /// ran. Cleared when the next change starts.
  final GroupChatError? languageError;

  /// The quiet line to show above the composer: the phone's language, offered
  /// in a new chat that is in another one. Null when nothing is offered. It
  /// stays set while the accepted choice is being saved.
  final StoryLanguage? languageOffer;

  const GroupChatState({
    required this.instanceId,
    this.load = GroupChatLoad.loading,
    this.connected = false,
    this.members = const [],
    this.matureCapable = false,
    this.title = '',
    this.imageUrl = '',
    this.description = '',
    this.intro = GroupIntro.none,
    this.pendingFrom = const [],
    this.threads = const {},
    this.threadSummaries = const [],
    this.replyIdeas = const {},
    this.sentTo = const {},
    this.selectedThread = kGroupThreadKey,
    this.turnInFlight = false,
    this.queuedSends = 0,
    this.failedSends = const [],
    this.rewinding = false,
    this.rewindError,
    this.error,
    this.bonds = const [],
    this.bondsLoading = false,
    this.bondsError,
    this.actions = const [],
    this.actionsNext,
    this.actionsLoading = false,
    this.actionsError,
    this.replyLanguage = 'en',
    this.replyLanguages = const [],
    this.changingLanguage = false,
    this.languageError,
    this.languageOffer,
  });

  /// What the offer line says and its two answers, in the offered language;
  /// null when nothing is offered.
  StoryLanguageOfferText? get languageOfferText {
    final offer = languageOffer;
    return offer == null ? null : groupLanguageOfferText(offer.code);
  }

  /// The thread for [directWith], or the group thread when null.
  GroupThreadView thread([String? directWith]) =>
      threads[directWith ?? kGroupThreadKey] ?? const GroupThreadView();

  /// What the player could say next in the thread, or nothing.
  List<String> replyIdeasFor([String? directWith]) =>
      replyIdeas[directWith ?? kGroupThreadKey]?.ideas ?? const [];

  /// Three first messages for a direct thread that is read, empty, has nothing
  /// waiting and has not been sent to. Never for a room.
  List<String> firstTextIdeas(String memberId) {
    final m = member(memberId);
    if (m == null || m.firstTexts.isEmpty) return const [];
    final view = threads[memberId];
    if (view == null || !view.loaded || view.lines.isNotEmpty) return const [];
    if (pendingFrom.contains(memberId) || sentTo.contains(memberId)) {
      return const [];
    }
    if (failedSends.any((f) => f.directWith == memberId)) return const [];
    return m.firstTexts;
  }

  GroupMember? member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  GroupChatState copyWith({
    GroupChatLoad? load,
    bool? connected,
    List<GroupMember>? members,
    bool? matureCapable,
    String? title,
    String? imageUrl,
    String? description,
    GroupIntro? intro,
    List<String>? pendingFrom,
    Map<String, GroupThreadView>? threads,
    List<GroupThreadSummary>? threadSummaries,
    Map<String, ReplyIdeas>? replyIdeas,
    Set<String>? sentTo,
    String? selectedThread,
    bool? turnInFlight,
    int? queuedSends,
    List<FailedSend>? failedSends,
    bool? rewinding,
    Object? rewindError = _keep,
    Object? error = _keep,
    List<GroupBond>? bonds,
    bool? bondsLoading,
    Object? bondsError = _keep,
    List<GroupAction>? actions,
    Object? actionsNext = _keep,
    bool? actionsLoading,
    Object? actionsError = _keep,
    String? replyLanguage,
    List<StoryLanguage>? replyLanguages,
    bool? changingLanguage,
    Object? languageError = _keep,
    Object? languageOffer = _keep,
  }) => GroupChatState(
    instanceId: instanceId,
    load: load ?? this.load,
    connected: connected ?? this.connected,
    members: members ?? this.members,
    matureCapable: matureCapable ?? this.matureCapable,
    title: title ?? this.title,
    imageUrl: imageUrl ?? this.imageUrl,
    description: description ?? this.description,
    intro: intro ?? this.intro,
    pendingFrom: pendingFrom ?? this.pendingFrom,
    threads: threads ?? this.threads,
    threadSummaries: threadSummaries ?? this.threadSummaries,
    replyIdeas: replyIdeas ?? this.replyIdeas,
    sentTo: sentTo ?? this.sentTo,
    selectedThread: selectedThread ?? this.selectedThread,
    turnInFlight: turnInFlight ?? this.turnInFlight,
    queuedSends: queuedSends ?? this.queuedSends,
    failedSends: failedSends ?? this.failedSends,
    rewinding: rewinding ?? this.rewinding,
    rewindError: identical(rewindError, _keep)
        ? this.rewindError
        : rewindError as GroupChatError?,
    error: identical(error, _keep) ? this.error : error as GroupChatError?,
    bonds: bonds ?? this.bonds,
    bondsLoading: bondsLoading ?? this.bondsLoading,
    bondsError: identical(bondsError, _keep)
        ? this.bondsError
        : bondsError as GroupChatError?,
    actions: actions ?? this.actions,
    actionsNext: identical(actionsNext, _keep)
        ? this.actionsNext
        : actionsNext as int?,
    actionsLoading: actionsLoading ?? this.actionsLoading,
    actionsError: identical(actionsError, _keep)
        ? this.actionsError
        : actionsError as GroupChatError?,
    replyLanguage: replyLanguage ?? this.replyLanguage,
    replyLanguages: replyLanguages ?? this.replyLanguages,
    changingLanguage: changingLanguage ?? this.changingLanguage,
    languageError: identical(languageError, _keep)
        ? this.languageError
        : languageError as GroupChatError?,
    languageOffer: identical(languageOffer, _keep)
        ? this.languageOffer
        : languageOffer as StoryLanguage?,
  );

  @override
  List<Object?> get props => [
    instanceId,
    load,
    connected,
    members,
    matureCapable,
    title,
    imageUrl,
    description,
    intro,
    pendingFrom,
    threads,
    threadSummaries,
    replyIdeas,
    sentTo,
    selectedThread,
    turnInFlight,
    queuedSends,
    failedSends,
    rewinding,
    rewindError,
    error,
    bonds,
    bondsLoading,
    bondsError,
    actions,
    actionsNext,
    actionsLoading,
    actionsError,
    replyLanguage,
    replyLanguages,
    changingLanguage,
    languageError,
    languageOffer,
  ];
}
