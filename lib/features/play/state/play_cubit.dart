import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/errors/error_codes.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/guest/guest_limit.dart';
import '../../../core/guest/guest_session.dart';
import '../../../core/network/ws_manager.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/storage/local_db.dart';
import '../../../core/rating/rating_prompt.dart';
import '../../../core/reminders/reminder_service.dart';
import '../../chronicle/data/chronicle_repository.dart';
import '../../home/data/home_repository.dart';
import '../../../shared/models/event.dart';
import '../../../shared/models/world_instance.dart';
import '../../../shared/models/world_template.dart';
import '../../../shared/models/memory.dart';
import '../../../shared/story_language.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../shared/models/character_profile.dart';
import '../../../shared/models/relation_candidate.dart';
import '../../billing/data/billing_repository.dart';
import 'package:flutter/services.dart';
import '../../media/models/spoken_line.dart';
import '../../media/models/turn_media.dart';
import '../../media/data/media_repository.dart';
import '../../media/services/audio_playback_controller.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../../core/telemetry/reasons.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/telemetry/telemetry_vocabulary.dart';

/// Socket error codes whose `message` was written for a player to read.
///
/// The server replaces every other failure with a generic line (see
/// `toClientError` on the server), so anything outside this set must never be
/// rendered — it used to be whatever the driver or the model SDK produced, and
/// on the replay path it went straight into the story surface.
const _authoredErrorCodes = {
  'INSUFFICIENT_INK',
  'RATE_LIMITED',
  'ACCOUNT_BANNED',
  'BAD_REQUEST',
  'UNAUTHENTICATED',
  'FORBIDDEN',
  'NOT_FOUND',
  'CONFLICT',
};

@visibleForTesting
bool isAuthoredSocketError(Map<String, dynamic> msg) {
  final code = msg['code']?.toString();
  if (code != null && code.isNotEmpty) return _authoredErrorCodes.contains(code);
  // A server predating coded errors. The one message that was ever safe to
  // show is the spent reserve, matched the way it always was — an app update
  // and a deploy do not land together.
  final text = (msg['message']?.toString() ?? '').toLowerCase();
  return text.contains('story ink') || text.contains('not enough ink');
}

/// True when a failure is the spent Ink reserve: by the server's code first
/// (`INSUFFICIENT_INK` on the socket, `insufficient_ink` on the HTTP 402), by
/// the English text only as the fallback for a server that sent no code.
bool isInkLimitError(String? message, {String? code}) {
  if (code == 'INSUFFICIENT_INK' || code == 'insufficient_ink') return true;
  final text = message?.toLowerCase() ?? '';
  return text.contains('story ink') || text.contains('not enough ink');
}

/// The server's own words when they were written for the player, [fallback]
/// otherwise.
@visibleForTesting
String playerErrorMessage(Map<String, dynamic> msg, String fallback) {
  if (!appSpeaksEnglish) {
    final l10n = errorL10n();
    return playerErrorText(msg['reason']?.toString(), l10n) ??
        playerErrorText(msg['code']?.toString(), l10n) ??
        fallback;
  }
  final text = msg['message']?.toString().trim() ?? '';
  if (text.isEmpty || !isAuthoredSocketError(msg)) return fallback;
  return text;
}

String _devicePrimaryLanguage() {
  final locales = ui.PlatformDispatcher.instance.locales;
  return locales.isEmpty ? '' : locales.first.languageCode.toLowerCase();
}

const _offerDoneKey = 'story_language_offer_done';

Future<bool> _readStoredOfferDone() async =>
    (await const FlutterSecureStorage().read(key: _offerDoneKey)) == 'true';

Future<void> _writeStoredOfferDone() =>
    const FlutterSecureStorage().write(key: _offerDoneKey, value: 'true');

/// Sentinel so [PlayState.copyWith] can distinguish "leave unchanged" from
/// "set to null" for nullable fields like [replayingEventId].
const Object _kUnset = Object();
const int _activeEventLimit = 100;
const int _activeMemoryLimit = 50;
const int _olderEventsPageSize = 20;

/// A one-shot transient notice for media outcomes (unseen, resting, failed).
///
/// Kept separate from the composer's [PlayState.notice] so media outcomes
/// never stick in the composer's placeholder. Consumed by a `BlocListener`
/// on the play screen and keyed by [sequence] so repeated identical
/// notices still fire.
class MediaNotice extends Equatable {
  final String message;
  final NoticeTone tone;
  final int sequence;

  const MediaNotice({
    required this.message,
    this.tone = NoticeTone.info,
    required this.sequence,
  });

  @override
  List<Object?> get props => [message, tone, sequence];
}

class PlayState extends Equatable {
  final WorldInstance? instance;
  final WorldTemplate? template;
  final List<GameEvent> events;
  final List<Memory> memories;

  /// English tagged entity name -> the name a pt/es save's prose uses for it.
  /// Empty in English.
  final Map<String, String> entityShownNames;
  final List<CharacterProfile> characters;
  final bool isGenerating;

  /// A destructive rewind is rebuilding server projections. It is distinct from
  /// prose generation but must gate competing story mutations just as strictly.
  final bool isRewinding;

  /// True only while the NARRATIVE prose is still streaming/revealing into the
  /// bubble — drives the in-bubble "still writing" indicator and locks the
  /// composer. Distinct from [isGenerating], which stays true through post-prose
  /// server work (choices, codex, kinship, persist). The composer unlocks the
  /// instant this flips false; continue/travel stay gated on [isGenerating].
  final bool narrativeStreaming;

  /// True once the narrator's choices have arrived early (the `choices_ready`
  /// event), before generation_complete. Lets the chips render on the still-in-
  /// flight optimistic turn so options appear with the prose. Cleared when the
  /// turn finalizes or a new one starts.
  final bool choicesPreview;

  /// A player send is waiting for the in-flight turn to persist. Chips must
  /// not fire into that held line, and the composer hint should say so.
  final bool hasQueuedSend;

  /// The in-flight turn's prose has ended and the server names its turns, so
  /// the next send, continue or travel can go now instead of waiting for this
  /// turn's bookkeeping. The server holds the next turn until this one is saved.
  final bool nextTurnReady;

  /// One-shot composer restore when a held next line cannot be dispatched
  /// because the in-flight turn failed. The play screen copies this into the
  /// field and the next successful send clears it.
  final String? restoreComposerText;

  final bool isConnected;
  final bool isLoading;
  final String? error;

  /// The server's machine-readable code for [error] (`INSUFFICIENT_INK`), when
  /// it sent one. Reset whenever [error] is set without one.
  final String? errorCode;
  final int totalEvents;
  final bool hasOlderEvents;
  final bool isLoadingOlder;

  /// The language the story could be switched to, offered once in a new story
  /// whose first language the phone speaks. Decided by the cubit alone; null
  /// is no offer.
  final StoryLanguage? storyLanguageOffer;

  /// The offer was accepted and the story is being switched. The offer stays
  /// in place meanwhile: the opening may take a few seconds to come back.
  final bool isSwitchingLanguage;

  /// The player input of a turn that failed to send (lock held, error, or
  /// offline), preserved so it can be resent with one tap instead of being
  /// silently lost. Cleared on a successful send or when the error is dismissed.
  final String? lastFailedInput;

  /// Whether [error] is worth retrying verbatim.
  ///
  /// Only an internal or transport failure is — the same words may well succeed
  /// on a second attempt. An AUTHORED failure (a spent reserve, a rate limit, a
  /// blocked line) already told the player exactly what is wrong in its own
  /// words, and resending the identical turn would fail identically. Offering
  /// retry there reads as a broken button and hides the real remedy, so the
  /// error bar drops the action and the composer gets the draft back instead.
  final bool canRetry;

  /// Transient status shown while a turn is still in flight — e.g. the server
  /// hit a hiccup and is retrying. Distinct from [error]: the turn isn't dead,
  /// the loader stays up. Cleared once tokens resume or the turn ends/fails.
  final String? notice;

  /// Id of the event whose AI turn is currently being re-woven (streaming a
  /// replay variant). Drives the in-bubble weaving/streaming treatment and is
  /// independent of [isGenerating] (which gates continue/travel until persist).
  final String? replayingEventId;

  /// Stat changes from the most recent completed turn — drives the floating
  /// delta chips and bar pulses in the HUD. Cleared when the next turn starts.
  final Map<String, num>? lastStatDeltas;

  /// Milestone label crossed on the latest turn (brass-seal toast), one-shot.
  final String? lastMilestone;

  /// Bumped with every milestone so identical labels still retrigger the toast.
  final int milestoneStamp;

  /// Full story-landmark log (oldest first) for the timeline surface — seeded
  /// from instance meta on load, appended live as milestones unlock.
  final List<Milestone> milestones;

  final String? restingResetAt;

  /// Whether the media feature switch is enabled for this session (GET /media/usage returned 200).
  final bool isMediaAvailable;

  /// Set of "${eventId}:${lineId}" marked 422 unvoiceable this session.
  final Set<String> unvoiceableLines;

  final String? playingVoiceEventId;
  final String? playingVoiceLineId;
  final String? loadingVoiceEventId;
  final String? loadingVoiceLineId;
  final MediaNotice? mediaNotice;

  const PlayState({
    this.instance,
    this.template,
    this.events = const [],
    this.memories = const [],
    this.entityShownNames = const {},
    this.characters = const [],
    this.isGenerating = false,
    this.isRewinding = false,
    this.narrativeStreaming = false,
    this.choicesPreview = false,
    this.hasQueuedSend = false,
    this.nextTurnReady = false,
    this.restoreComposerText,
    this.isConnected = false,
    this.isLoading = true,
    this.error,
    this.errorCode,
    this.totalEvents = 0,
    this.hasOlderEvents = false,
    this.isLoadingOlder = false,
    this.storyLanguageOffer,
    this.isSwitchingLanguage = false,
    this.lastFailedInput,
    this.canRetry = false,
    this.notice,
    this.replayingEventId,
    this.lastStatDeltas,
    this.lastMilestone,
    this.milestoneStamp = 0,
    this.milestones = const [],
    this.restingResetAt,
    this.isMediaAvailable = false,
    this.unvoiceableLines = const {},
    this.playingVoiceEventId,
    this.playingVoiceLineId,
    this.loadingVoiceEventId,
    this.loadingVoiceLineId,
    this.mediaNotice,
  });

  PlayState copyWith({
    WorldInstance? instance,
    WorldTemplate? template,
    List<GameEvent>? events,
    List<Memory>? memories,
    Map<String, String>? entityShownNames,
    List<CharacterProfile>? characters,
    bool? isGenerating,
    bool? isRewinding,
    bool? narrativeStreaming,
    bool? choicesPreview,
    bool? hasQueuedSend,
    bool? nextTurnReady,
    Object? restoreComposerText = _kUnset,
    bool? isConnected,
    bool? isLoading,
    Object? error = _kUnset,
    Object? errorCode = _kUnset,
    int? totalEvents,
    bool? hasOlderEvents,
    bool? isLoadingOlder,
    Object? storyLanguageOffer = _kUnset,
    bool? isSwitchingLanguage,
    Object? lastFailedInput = _kUnset,
    bool? canRetry,
    Object? notice = _kUnset,
    Object? replayingEventId = _kUnset,
    Object? lastStatDeltas = _kUnset,
    Object? lastMilestone = _kUnset,
    int? milestoneStamp,
    List<Milestone>? milestones,
    Object? restingResetAt = _kUnset,
    bool? isMediaAvailable,
    Set<String>? unvoiceableLines,
    Object? playingVoiceEventId = _kUnset,
    Object? playingVoiceLineId = _kUnset,
    Object? loadingVoiceEventId = _kUnset,
    Object? loadingVoiceLineId = _kUnset,
    Object? mediaNotice = _kUnset,
  }) {
    return PlayState(
      instance: instance ?? this.instance,
      template: template ?? this.template,
      events: events ?? this.events,
      memories: memories ?? this.memories,
      entityShownNames: entityShownNames ?? this.entityShownNames,
      characters: characters ?? this.characters,
      isGenerating: isGenerating ?? this.isGenerating,
      isRewinding: isRewinding ?? this.isRewinding,
      narrativeStreaming: narrativeStreaming ?? this.narrativeStreaming,
      choicesPreview: choicesPreview ?? this.choicesPreview,
      hasQueuedSend: hasQueuedSend ?? this.hasQueuedSend,
      nextTurnReady: nextTurnReady ?? this.nextTurnReady,
      restoreComposerText: identical(restoreComposerText, _kUnset)
          ? this.restoreComposerText
          : restoreComposerText as String?,
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _kUnset) ? this.error : error as String?,
      errorCode: identical(errorCode, _kUnset)
          ? (identical(error, _kUnset) ? this.errorCode : null)
          : errorCode as String?,
      totalEvents: totalEvents ?? this.totalEvents,
      hasOlderEvents: hasOlderEvents ?? this.hasOlderEvents,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      storyLanguageOffer: identical(storyLanguageOffer, _kUnset)
          ? this.storyLanguageOffer
          : storyLanguageOffer as StoryLanguage?,
      isSwitchingLanguage: isSwitchingLanguage ?? this.isSwitchingLanguage,
      lastFailedInput: identical(lastFailedInput, _kUnset)
          ? this.lastFailedInput
          : lastFailedInput as String?,
      canRetry: canRetry ?? this.canRetry,
      notice: identical(notice, _kUnset) ? this.notice : notice as String?,
      replayingEventId: identical(replayingEventId, _kUnset)
          ? this.replayingEventId
          : replayingEventId as String?,
      lastStatDeltas: identical(lastStatDeltas, _kUnset)
          ? this.lastStatDeltas
          : lastStatDeltas as Map<String, num>?,
      lastMilestone: identical(lastMilestone, _kUnset)
          ? this.lastMilestone
          : lastMilestone as String?,
      milestoneStamp: milestoneStamp ?? this.milestoneStamp,
      milestones: milestones ?? this.milestones,
      restingResetAt: identical(restingResetAt, _kUnset)
          ? this.restingResetAt
          : restingResetAt as String?,
      isMediaAvailable: isMediaAvailable ?? this.isMediaAvailable,
      unvoiceableLines: unvoiceableLines ?? this.unvoiceableLines,
      playingVoiceEventId: identical(playingVoiceEventId, _kUnset)
          ? this.playingVoiceEventId
          : playingVoiceEventId as String?,
      playingVoiceLineId: identical(playingVoiceLineId, _kUnset)
          ? this.playingVoiceLineId
          : playingVoiceLineId as String?,
      loadingVoiceEventId: identical(loadingVoiceEventId, _kUnset)
          ? this.loadingVoiceEventId
          : loadingVoiceEventId as String?,
      loadingVoiceLineId: identical(loadingVoiceLineId, _kUnset)
          ? this.loadingVoiceLineId
          : loadingVoiceLineId as String?,
      mediaNotice: identical(mediaNotice, _kUnset)
          ? this.mediaNotice
          : mediaNotice as MediaNotice?,
    );
  }

  @override
  List<Object?> get props => [
    instance,
    template,
    events,
    memories,
    entityShownNames,
    characters,
    isGenerating,
    isRewinding,
    narrativeStreaming,
    choicesPreview,
    hasQueuedSend,
    nextTurnReady,
    restoreComposerText,
    isConnected,
    isLoading,
    error,
    errorCode,
    totalEvents,
    hasOlderEvents,
    isLoadingOlder,
    storyLanguageOffer,
    isSwitchingLanguage,
    lastFailedInput,
    canRetry,
    notice,
    replayingEventId,
    lastStatDeltas,
    lastMilestone,
    milestoneStamp,
    milestones,
    restingResetAt,
    isMediaAvailable,
    unvoiceableLines,
    playingVoiceEventId,
    playingVoiceLineId,
    loadingVoiceEventId,
    loadingVoiceLineId,
    mediaNotice,
  ];

  /// Composer is only locked while prose is still appearing, during rewind,
  /// or while a replay is weaving. Post-prose bookkeeping keeps [isGenerating]
  /// true but must not trap the player's next line.
  bool get composerLocked =>
      isRewinding || replayingEventId != null || narrativeStreaming;

  /// Continue, travel, and other world mutations wait until the in-flight
  /// turn is persisted, unless [nextTurnReady] lets them follow its prose.
  /// A queued chat send is not a world action.
  bool get worldActionsLocked =>
      isRewinding ||
      replayingEventId != null ||
      (isGenerating && !(nextTurnReady && !narrativeStreaming));
}

/// The player's last turn whose end this client did not see.
class _UnconfirmedTurn {
  final String input;
  final Set<String> priorIds;
  final GameEvent draft;
  const _UnconfirmedTurn({
    required this.input,
    required this.priorIds,
    required this.draft,
  });
}

class _CatchUp {
  final _UnconfirmedTurn turn;
  final bool saved;
  const _CatchUp(this.turn, this.saved);
}

class PlayCubit extends Cubit<PlayState> {
  final WsManager _ws;
  final String instanceId;
  late StreamSubscription _generationSub;
  late StreamSubscription _generationStartedSub;
  late StreamSubscription _deltaSub;
  late StreamSubscription _streamEndSub;
  late StreamSubscription _choicesReadySub;
  late StreamSubscription _ackSub;
  late StreamSubscription _retryingSub;
  late StreamSubscription _generationResetSub;
  late StreamSubscription _memorySub;
  late StreamSubscription _errorSub;
  late StreamSubscription _connectionSub;
  late StreamSubscription _instanceSub;
  late StreamSubscription _characterCodexSub;
  late StreamSubscription _replayDeltaSub;
  late StreamSubscription _replayCompleteSub;
  late StreamSubscription _milestoneSub;
  final MediaRepository _mediaRepo;
  final AudioPlaybackController audioController;
  late StreamSubscription _spokenLinesSub;
  late StreamSubscription _mediaReadySub;
  late StreamSubscription _mediaUnseenSub;
  late StreamSubscription _mediaFailedSub;
  int _mediaNoticeSeq = 0;

  /// Accumulates streamed narrative tokens for the in-progress turn.
  String _streamBuffer = '';
  String _streamTarget = '';
  // A stale instance_loaded frame can arrive while the rewind HTTP request is
  // still running. Only the load requested after that call resolves may unveil
  // the rebuilt history.
  bool _rewindRequestCompleted = false;
  bool _loadingOlderEvents = false;

  /// A failed provider attempt may have already painted a provisional fragment.
  /// Keep that fragment visible while the worker retries, then replace it
  /// atomically with the first token of the new attempt. This avoids the jarring
  /// empty-bubble flash that previously happened between attempts.
  bool _awaitingRetryReplacement = false;
  Timer? _streamRevealTimer;
  Timer? _generationWatchdog;
  Timer? _reconciliationTimer;

  /// A turn whose end this client never saw: the watchdog fired with prose on
  /// screen, so the reply may still have been saved by the server. Settled by
  /// the next snapshot — saved turn shown, or the retry error.
  _UnconfirmedTurn? _unconfirmed;

  /// A snapshot this cubit asked for to catch up (a reconnect, a watchdog).
  bool _catchUpPending = false;

  /// The player tapped Retry on an unconfirmed turn: send it only if the
  /// snapshot shows the server does not have it.
  bool _retryOnVerify = false;
  bool _wasDisconnected = false;
  Timer? _verifyTimer;
  static const _verifyTimeout = Duration(seconds: 20);

  /// A message waiting to dispatch. Two producers share the slot:
  ///
  /// - Reconnect / rewind / `GENERATION_IN_PROGRESS`: send after a load
  ///   confirms the prior turn settled ([_scheduleReconciliation]).
  /// - Post-prose hold: the player replied once the narrator's words were on
  ///   screen, but the in-flight turn has not persisted yet. Dispatch on
  ///   `generation_complete` without polling.
  ///
  /// Newest player intent wins. No invisible chain of actions.
  String? _queuedMessage;

  /// Turns the player sent that have not completed yet. Only a completion that
  /// pays one back anchors the story reminders, so the opening scene, replays
  /// and rewinds never move the anchor.
  int _playerTurnsInFlight = 0;
  static const _reconciliationInterval = Duration(seconds: 3);

  /// Set when the server signals the prose is complete (the choices/bookkeeping
  /// tail may still be generating). Lets the reveal loop know that once it
  /// catches up to the target it can clear [PlayState.narrativeStreaming] — the
  /// story is done even though [isGenerating] stays up for the rest of the turn.
  bool _proseStreamEnded = false;

  /// Turn ids from the server (`jobId`). [_activeJobId] names the turn the
  /// stream state above belongs to; it is null until that send's `ack` lands.
  String? _activeJobId;
  bool _awaitingAck = false;
  bool _abandonNextAck = false;

  /// The active turn's own frames carry its id, so a next turn may overlap it.
  /// An older server never sets this, which keeps the post-prose hold.
  bool _activeTurnTagged = false;

  /// The active turn's prose has ended (unlike [_proseStreamEnded], not reset
  /// when the reveal finishes painting).
  bool _activeProseEnded = false;

  /// Turn N after the player moved on: its prose is on screen, its bubble is
  /// no longer the optimistic one, and only its completion or failure is still
  /// to come. At most one turn settles behind the active one.
  String? _settlingJobId;
  String? _settlingEventId;
  Timer? _settlingWatchdog;
  static const _settlingTimeout = Duration(seconds: 90);

  /// Turns whose remaining frames no longer belong on screen.
  final Set<String> _abandonedJobIds = {};

  /// In-progress streaming replay of an existing turn.
  String? _replayEventId;
  String _replayBuffer = '';
  String? _replayOriginalResponse;

  /// Safety net: if no replay frames arrive within this window we reset the
  /// loader so the bubble can never spin forever (dropped frame, stale lock,
  /// dead worker, …). Re-armed on every delta as a liveness signal.
  Timer? _replayWatchdog;
  Timer? _replayRevealTimer;
  static const _replayTimeout = Duration(seconds: 45);
  static const _generationFirstTokenTimeout = Duration(seconds: 75);
  static const _generationQuietTimeout = Duration(seconds: 45);
  static const _generationFinalizationTimeout = Duration(seconds: 90);
  static const _streamRevealInterval = Duration(milliseconds: 18);

  /// A locally-chosen replay variant awaiting commit. The selection only
  /// becomes the canonical turn ("the truth") when the player takes their next
  /// action (sends a message / continues), at which point it is flushed.
  String? _pendingVariantEventId;
  int? _pendingVariantIndex;

  /// Voice lines belong to one version's prose (they hold positions in it), so
  /// each version's are kept by its text and never drawn over another's.
  final Map<String, List<SpokenLine>> _spokenLinesOfVersion = {};

  @visibleForTesting
  int? get pendingVariantIndex => _pendingVariantIndex;

  /// Held spoken lines that arrived before their event landed (keyed by eventId).
  final Map<String, List<SpokenLine>> _heldSpokenLines = {};
  final Map<String, Timer> _heldSpokenLinesTimers = {};
  static const _heldSpokenLinesTimeout = Duration(seconds: 30);

  @visibleForTesting
  Map<String, List<SpokenLine>> get heldSpokenLinesForTesting =>
      Map.unmodifiable(_heldSpokenLines);

  void _holdSpokenLines(String eventId, List<SpokenLine> lines) {
    if (eventId.isEmpty) return;
    _heldSpokenLinesTimers[eventId]?.cancel();
    _heldSpokenLines[eventId] = lines;
    _heldSpokenLinesTimers[eventId] = Timer(_heldSpokenLinesTimeout, () {
      _heldSpokenLines.remove(eventId);
      _heldSpokenLinesTimers.remove(eventId);
    });
  }

  List<SpokenLine>? _takeHeldSpokenLines(String eventId) {
    _heldSpokenLinesTimers[eventId]?.cancel();
    _heldSpokenLinesTimers.remove(eventId);
    return _heldSpokenLines.remove(eventId);
  }

  void _clearHeldSpokenLines() {
    for (final timer in _heldSpokenLinesTimers.values) {
      timer.cancel();
    }
    _heldSpokenLinesTimers.clear();
    _heldSpokenLines.clear();
  }

  final Future<void> Function()? _onRefreshInk;
  final RatingPrompt _rating;
  final String Function() _phoneLanguage;
  final Future<bool> Function() _readOfferDone;
  final Future<void> Function() _writeOfferDone;
  final Future<SettingsUpdateResult> Function(
    String instanceId, {
    String? narrationPov,
    String? mode,
    String? messageLength,
    String? narrativeStyleOverride,
    String? narrationTone,
    String? focusCharacterId,
    String? personaId,
    String? replyLanguage,
    bool clearFocusCharacter,
    bool clearNarrativeStyleOverride,
    bool clearPersona,
  })
  _saveSettings;
  final Future<void> Function(String instanceId) _clearInstanceCache;

  /// Whether this device has already answered, or chosen a language itself.
  /// Unknown until read, and an unknown flag offers nothing.
  bool _offerDone = true;
  bool _offerShownTracked = false;

  /// The accepted offer while its save is in flight.
  StoryLanguage? _switchingOffer;

  /// Every state passes through here, so the offer is always judged against
  /// the state it will sit beside and never needs its own bookkeeping.
  @override
  void emit(PlayState state) =>
      super.emit(
        state.copyWith(
          storyLanguageOffer: _offerFor(state),
          isSwitchingLanguage: _switchingOffer != null,
        ),
      );

  StoryLanguage? _offerFor(PlayState s) {
    if (_switchingOffer != null) return s.isGenerating ? null : _switchingOffer;
    final inst = s.instance;
    if (_offerDone || inst == null || s.isLoading || s.isGenerating) {
      return null;
    }
    if (s.template?.kind == 'group' || inst.replyLanguage != 'en') return null;
    if (s.totalEvents > 1 ||
        s.events.any((e) => (e.playerInput ?? '').trim().isNotEmpty)) {
      return null;
    }
    final code = _phoneLanguage();
    if (code == 'en' || storyLanguageOfferText(code) == null) return null;
    for (final language in inst.replyLanguages) {
      if (language.code != code) continue;
      if (!_offerShownTracked) {
        _offerShownTracked = true;
        Telemetry.instance.track('language_offer_shown');
      }
      return language;
    }
    return null;
  }

  Future<void> _loadOfferFlag() async {
    try {
      _offerDone = await _readOfferDone();
    } catch (_) {
      return; // unreadable: stay quiet rather than ask every visit
    }
    if (!isClosed) emit(state);
  }

  /// The phone said yes. A failed save leaves the offer standing.
  Future<bool> acceptLanguageOffer() async {
    final offer = state.storyLanguageOffer;
    if (offer == null || _switchingOffer != null) return false;
    _switchingOffer = offer;
    final bool saved;
    try {
      saved = await updateSettings(replyLanguage: offer.code);
    } finally {
      _switchingOffer = null;
    }
    if (!isClosed) emit(state);
    if (saved) {
      Telemetry.instance.track('language_offer_answered', {
        'answer': 'yes',
        'code': offer.code,
      });
    }
    return saved;
  }

  /// Not now: hidden for good on this device.
  Future<void> dismissLanguageOffer() async {
    final offer = state.storyLanguageOffer;
    if (offer == null || _switchingOffer != null) return;
    Telemetry.instance.track('language_offer_answered', {
      'answer': 'no',
      'code': offer.code,
    });
    await _markOfferDone();
  }

  Future<void> _markOfferDone() async {
    _offerDone = true;
    if (!isClosed) emit(state);
    try {
      await _writeOfferDone();
    } catch (_) {}
  }

  PlayCubit({
    required this.instanceId,
    WsManager? ws,
    MediaRepository? mediaRepo,
    AudioPlaybackController? audio,
    Future<void> Function()? onRefreshInk,
    RatingPrompt? rating,
    String Function()? phoneLanguage,
    Future<bool> Function()? readLanguageOfferDone,
    Future<void> Function()? writeLanguageOfferDone,
    Future<SettingsUpdateResult> Function(
      String instanceId, {
      String? narrationPov,
      String? mode,
      String? messageLength,
      String? narrativeStyleOverride,
      String? narrationTone,
      String? focusCharacterId,
      String? personaId,
      String? replyLanguage,
      bool clearFocusCharacter,
      bool clearNarrativeStyleOverride,
      bool clearPersona,
    })? saveSettings,
    Future<void> Function(String instanceId)? clearInstanceCache,
  })  : _ws = ws ?? WsManager(),
        _phoneLanguage = phoneLanguage ?? _devicePrimaryLanguage,
        _readOfferDone = readLanguageOfferDone ?? _readStoredOfferDone,
        _writeOfferDone = writeLanguageOfferDone ?? _writeStoredOfferDone,
        _saveSettings = saveSettings ?? ChronicleRepository.updateSettings,
        _clearInstanceCache = clearInstanceCache ?? LocalDb.clearInstanceCache,
        _mediaRepo = mediaRepo ?? MediaRepository(),
        audioController = audio ?? AudioPlaybackController.instance,
        _onRefreshInk = onRefreshInk,
        _rating = rating ?? RatingPrompt.instance,
        super(const PlayState()) {
    _init();
  }

  Future<void> _refreshInk() async {
    if (_onRefreshInk != null) {
      await _onRefreshInk();
      return;
    }
    try {
      await BillingRepository.instance.refreshWallet();
    } catch (_) {
      // Story playback remains usable when a background balance refresh is
      // temporarily unavailable; the next header resume/open retries it.
    }
  }

  List<GameEvent> _trimEvents(List<GameEvent> events) {
    if (events.length <= _activeEventLimit) return events;
    return events.sublist(events.length - _activeEventLimit);
  }

  List<Memory> _trimMemories(List<Memory> memories) {
    if (memories.length <= _activeMemoryLimit) return memories;
    return memories.sublist(memories.length - _activeMemoryLimit);
  }

  /// `story_opened` once per visit, not on every reconnect snapshot.
  bool _openTracked = false;

  void _init() {
    audioController.addListener(_onAudioChanged);
    _loadCachedEvents();
    unawaited(_loadOfferFlag());
    _connectAndLoad();

    _instanceSub = _ws.onInstanceLoaded.listen((msg) {
      final data = msg['data'];
      if (data == null) return;

      var instance = WorldInstance.fromJson(data['instance']);
      // The frame carries the story's language beside the instance; a frame
      // without it (older server, group) leaves what the instance said.
      if (data['reply_language'] is String && data['reply_languages'] is List) {
        instance = instance.copyWith(
          replyLanguage: (data['reply_language'] as String)
              .trim()
              .toLowerCase(),
          replyLanguages: StoryLanguage.parseList(data['reply_languages']),
        );
      }
      if (instance.id != instanceId) {
        _clearHeldSpokenLines();
        return;
      }
      final template = data['template'] != null
          ? WorldTemplate.fromJson(data['template'])
          : null;
      final events =
          (data['recentEvents'] as List?)
              ?.map((e) => GameEvent.fromJson(e))
              .toList() ??
          [];
      for (var i = 0; i < events.length; i++) {
        final held = _takeHeldSpokenLines(events[i].id);
        if (held != null && events[i].spokenLines.isEmpty) {
          events[i] = events[i].copyWith(spokenLines: held);
        }
      }
      // The snapshot replaces every bubble. A settling turn that was not saved
      // yet still lands through its own completion, matched by its server id.
      _settlingEventId = null;
      final catchUp = _takeCatchUp(events);
      final memories =
          (data['memories'] as List?)
              ?.map((e) => Memory.fromJson(e))
              .toList() ??
          [];
      // Only a pt/es solo save's frame carries this; a frame without it clears
      // a stale map from a previous save.
      final entityShownNames = <String, String>{};
      final rawNames = data['entity_names'];
      if (rawNames is Map) {
        rawNames.forEach((k, v) {
          if (k is String && v is String && v.trim().isNotEmpty) {
            entityShownNames[k] = v;
          }
        });
      }
      final characters =
          (data['characters'] as List?)
              ?.map(
                (e) => CharacterProfile.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [];
      final eventWindow = data['eventWindow'] as Map?;
      final totalEvents =
          (eventWindow?['total'] as num?)?.toInt() ?? instance.meta.totalEvents;
      final hasOlderEvents =
          eventWindow?['hasOlder'] == true || totalEvents > events.length;
      final operation = data['operation'] as Map?;
      final operationKind = operation?['kind']?.toString();
      final rewindSnapshotReady = state.isRewinding && _rewindRequestCompleted;
      _keepBrowsedVariant(events);
      if (catchUp != null && !catchUp.saved) events.add(catchUp.turn.draft);

      emit(
        state.copyWith(
          instance: instance,
          template: template,
          events: _trimEvents(events),
          memories: _trimMemories(memories),
          entityShownNames: entityShownNames,
          characters: characters,
          totalEvents: totalEvents,
          hasOlderEvents: hasOlderEvents,
          isLoadingOlder: false,
          milestones: instance.meta.milestones,
          isLoading: false,
          // A fresh load answers any earlier load or reconnect failure.
          error: null,
          // A rewind is complete only when the load requested AFTER its HTTP
          // rebuild completes arrives — never on an older socket snapshot.
          isRewinding: rewindSnapshotReady ? false : state.isRewinding,
          notice: rewindSnapshotReady ? null : state.notice,
        ),
      );
      if (catchUp != null) _applyCatchUp(catchUp);
      unawaited(_refreshInk());
      if (!_openTracked) {
        _openTracked = true;
        final worldId = template?.id;
        Telemetry.instance.track('story_opened', {
          if (isWorldId(worldId)) 'world_id': worldId,
        });
      }
      if (rewindSnapshotReady) _rewindRequestCompleted = false;
      _loadingOlderEvents = false;

      if (_queuedMessage != null) {
        if (operationKind != null) {
          emit(
            state.copyWith(
              notice: operationKind == 'rewind'
                  ? appL10n().playQueuedRewindSettling
                  : appL10n().playQueuedPreviousTurn,
            ),
          );
          _scheduleReconciliation();
        } else {
          _sendQueuedMessage();
        }
      }
    });

    _characterCodexSub = _ws.onCharacterCodexUpdated.listen((msg) {
      if (msg['instanceId']?.toString() != instanceId) return;
      final incoming =
          (msg['characters'] as List?)
              ?.map(
                (e) => CharacterProfile.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [];
      final focused = msg['focused_character_id']?.toString();
      // A card the codex did not hold before is a new Lore Tome entry; a
      // refresh of known ones, or the first fill of an empty codex, is not.
      final hasNewEntry =
          state.characters.isNotEmpty &&
          incoming.any((c) => !state.characters.any((o) => o.id == c.id));
      if (hasNewEntry) unawaited(_rating.notePayoff(RatingTrigger.lore));
      emit(
        state.copyWith(
          characters: incoming,
          instance: state.instance?.copyWith(
            focusCharacterId: focused == 'null' ? null : focused,
          ),
        ),
      );
    });

    // Tokens stream in here as the world weaves the tale. We buffer raw chunks
    // and reveal them on a short cadence so large network frames do not snap
    // abruptly into the narrator panel.
    _deltaSub = _ws.onGenerationDelta.listen((msg) {
      if (_ownerOf(msg) != _FrameOwner.active) return;
      _armGenerationWatchdog(_generationQuietTimeout);
      // Tokens are flowing again — drop any "retrying" notice.
      if (state.notice != null && !state.hasQueuedSend) {
        emit(state.copyWith(notice: null));
      }
      final delta = msg['delta']?.toString() ?? '';
      if (delta.isEmpty) return;

      // A retry must never append to the discarded attempt. Do the visible
      // hand-off only once a real replacement token exists, so the bubble is
      // never cleared to an empty placeholder between two attempts.
      if (_awaitingRetryReplacement) {
        _awaitingRetryReplacement = false;
        _streamRevealTimer?.cancel();
        _streamRevealTimer = null;
        _streamBuffer = delta;
        _streamTarget = delta;
        _proseStreamEnded = false;
        _replaceOptimisticAiResponse(delta);
        return;
      }
      _queueGenerationText(delta);
    });

    // The worker has accepted this turn and is assembling its context packet.
    // This happens before the provider can return a first token, especially on
    // a cold retrieval path, so give the otherwise-empty optimistic bubble an
    // accurate status instead of making it look stalled.
    _generationStartedSub = _ws.onGenerationStarted.listen((msg) {
      if (_ownerOf(msg) != _FrameOwner.active) return;
      if (!state.isGenerating || state.replayingEventId != null) return;
      emit(state.copyWith(notice: appL10n().playGatheringScene));
    });

    // A turn hit a transient failure and is being retried server-side. Keep the
    // loader up and tell the player it's still coming, rather than a dead stream.
    _retryingSub = _ws.onGenerationRetrying.listen((msg) {
      if (_ownerOf(msg) != _FrameOwner.active) return;
      if (!state.isGenerating) return;
      _armGenerationWatchdog(_generationQuietTimeout);
      emit(state.copyWith(notice: appL10n().playWorldStumbled));
    });

    // A provider attempt can fail after it has painted a provisional fragment.
    // Keep that fragment on screen while a retry is in flight; it is explicitly
    // not playable (choices are removed and the composer remains disabled).
    // Once replacement text arrives, [_deltaSub] swaps it atomically. This is
    // a recovery state, not a second canonical story turn.
    _generationResetSub = _ws.onGenerationReset.listen((msg) {
      // A settling turn's reset needs nothing on screen: its chips are already
      // gone, and its completion (or failure) still decides the bubble.
      if (_ownerOf(msg) != _FrameOwner.active) return;
      if (!state.isGenerating || state.replayingEventId != null) return;
      _activeProseEnded = false;

      final events = [...state.events];
      final idx = events.lastIndexWhere((event) => event.isOptimistic);
      final visibleNarrative = idx >= 0 ? events[idx].aiResponse ?? '' : '';

      _awaitingRetryReplacement = true;
      _streamRevealTimer?.cancel();
      _streamRevealTimer = null;
      _streamBuffer = visibleNarrative;
      _streamTarget = visibleNarrative;
      _proseStreamEnded = false;
      if (idx >= 0) {
        events[idx] = events[idx].copyWith(
          // Any chips came from the discarded attempt and must not be usable.
          choices: const [],
        );
      }
      emit(
        state.copyWith(
          events: events,
          narrativeStreaming: true,
          choicesPreview: false,
          nextTurnReady: false,
          notice: visibleNarrative.trim().isEmpty
              ? appL10n().playWorldStumbled
              : appL10n().playReconnectingScene,
        ),
      );
      _armGenerationWatchdog(_generationFirstTokenTimeout);
    });

    _streamEndSub = _ws.onGenerationStreamEnd.listen((msg) {
      if (_ownerOf(msg) != _FrameOwner.active) return;
      final narrative = msg['narrative']?.toString();
      if (narrative != null) {
        // The server may have removed only a provider's unfinished trailing
        // clause. A stream-end frame is authoritative, even when it is shorter
        // than text already painted from deltas; never leave that fragment on
        // screen while post-prose bookkeeping completes.
        _streamTarget = narrative;
        if (_streamBuffer.length > narrative.length) {
          _streamBuffer = narrative;
          _replaceOptimisticAiResponse(narrative);
        }
      }
      // The story prose is complete (any choices/bookkeeping tail is hidden and
      // still generating). Mark it so the reveal loop can drop the "writing"
      // indicator — and unlock the composer — once it finishes painting the
      // remaining buffered text. Continue/travel stay locked via isGenerating
      // until generation_complete.
      _proseStreamEnded = true;
      _activeProseEnded = true;
      _armGenerationWatchdog(_generationFinalizationTimeout);
      _refreshNextTurnReady();
      _startGenerationReveal();
    });

    _ackSub = _ws.onAck.listen((msg) {
      final jobId = msg['jobId']?.toString();
      if (jobId == null || jobId.isEmpty || !_awaitingAck) return;
      _awaitingAck = false;
      if (_abandonNextAck) {
        _abandonNextAck = false;
        _abandonedJobIds.add(jobId);
        return;
      }
      _activeJobId = jobId;
      _refreshNextTurnReady();
    });

    // The narrator's choices arrive ahead of generation_complete. Attach them to
    // the in-flight optimistic turn so the chips appear with the settled prose,
    // instead of after the post-prose bookkeeping. generation_complete will later
    // replace the event with the final (audited) choices.
    _choicesReadySub = _ws.onChoicesReady.listen((msg) {
      // A settling turn's chips stay off: the player has already moved on.
      if (_ownerOf(msg) != _FrameOwner.active) return;
      // A held next line already dismissed these chips; don't bring them back.
      if (state.hasQueuedSend) return;
      final choices = Choice.listFromAny(msg['choices']);
      if (choices.isEmpty) return;
      final events = [...state.events];
      final idx = events.lastIndexWhere((e) => e.isOptimistic);
      if (idx < 0) return;
      events[idx] = events[idx].copyWith(choices: choices);
      emit(state.copyWith(events: events, choicesPreview: true));
    });

    _generationSub = _ws.onGenerationComplete.listen((msg) {
      final owner = _ownerOf(msg);
      if (owner == _FrameOwner.settling) {
        _completeSettlingTurn(msg);
        return;
      }
      if (owner != _FrameOwner.active) return;

      final eventData = msg['event'] as Map<String, dynamic>;
      final narrative = eventData['narrative']?.toString() ?? _streamTarget;
      _finishGenerationReveal(narrative);
      final events = [...state.events];
      final idx = events.lastIndexWhere((e) => e.isOptimistic);
      final finalEvent = _finalEventFrom(
        msg,
        narrative: narrative,
        bubble: idx >= 0 ? events[idx] : null,
      );
      final statDeltas = _statDeltasFrom(eventData);

      if (idx >= 0) {
        events[idx] = finalEvent;
      } else {
        events.add(finalEvent);
      }

      LocalDb.insertEvent(_stripTempMedia(finalEvent)).ignore();
      _clearGenerationTimers();
      _streamBuffer = '';
      _streamTarget = '';
      _awaitingRetryReplacement = false;
      final trimmedEvents = _trimEvents(events);
      final nextTotalEvents = finalEvent.sequence > state.totalEvents
          ? finalEvent.sequence
          : state.totalEvents;

      _activeJobId = null;
      _activeProseEnded = false;
      emit(
        state.copyWith(
          events: trimmedEvents,
          isGenerating: false,
          narrativeStreaming: false,
          choicesPreview: false,
          hasQueuedSend: false,
          nextTurnReady: false,
          notice: null,
          instance: state.instance?.applyStateDiff(eventData['state_diff']),
          totalEvents: nextTotalEvents,
          hasOlderEvents:
              state.hasOlderEvents || nextTotalEvents > trimmedEvents.length,
          lastStatDeltas: statDeltas,
          restoreComposerText: null,
        ),
      );
      unawaited(_rating.recordSuccessfulTurn());
      _anchorReminders();
      unawaited(_refreshInk());
      // After the emit, so the sheet never lands on a reply still painting.
      GuestSession.instance.noteTurnCompleted();
      _sendQueuedMessage();
    });

    _milestoneSub = _ws.onMilestoneUnlocked.listen((msg) {
      if (msg['instanceId']?.toString() != instanceId) return;
      final raw = msg['milestone'];
      final label = (raw is Map ? raw['label'] : raw)?.toString();
      if (label == null || label.isEmpty) return;
      // Append to the timeline log (dedup by sequence) so the story-spine grows
      // live, in addition to firing the one-shot toast.
      final seq = (raw is Map ? raw['sequence'] as num? : null)?.toInt();
      final milestones = [...state.milestones];
      if (seq != null && !milestones.any((m) => m.sequence == seq)) {
        milestones.add(
          Milestone(label: label, sequence: seq, at: DateTime.now()),
        );
      }
      emit(
        state.copyWith(
          lastMilestone: label,
          milestoneStamp: DateTime.now().millisecondsSinceEpoch,
          milestones: milestones,
        ),
      );
    });

    // Replay streams an alternative for an existing turn — grow that event's
    // narrator panel in place as tokens arrive (same feel as a fresh turn).
    _replayDeltaSub = _ws.onReplayDelta.listen((msg) {
      if (msg['instanceId']?.toString() != instanceId) return;
      final eventId = msg['eventId']?.toString();
      if (eventId == null || eventId != _replayEventId) return;
      _armReplayWatchdog(); // tokens are flowing — keep the timeout fresh
      _queueReplayText(eventId, msg['delta']?.toString() ?? '');
    });

    _replayCompleteSub = _ws.onReplayComplete.listen((msg) {
      if (msg['instanceId']?.toString() != instanceId) return;
      final eventId = msg['eventId']?.toString();
      if (eventId == null) return;

      final variants =
          (msg['variants'] as List?)
              ?.map(
                (v) =>
                    ReplayVariant.fromJson(Map<String, dynamic>.from(v as Map)),
              )
              .toList() ??
          const <ReplayVariant>[];
      final selected = (msg['selected_index'] as num?)?.toInt() ?? 0;
      // The new version is the one on screen now; an older one browsed before
      // the replay must not be committed in its place.
      if (eventId == _pendingVariantEventId) _clearPendingVariant();
      final narrative = msg['narrative']?.toString() ?? _replayBuffer;
      _finishReplayReveal(eventId, narrative);
      final selectedVariant = selected >= 0 && selected < variants.length
          ? variants[selected]
          : null;

      final events = [...state.events];
      final idx = events.indexWhere((e) => e.id == eventId);
      if (idx >= 0) {
        final payloadLines = SpokenLine.listFromAny(msg['spoken_lines']);
        final heldLines = _takeHeldSpokenLines(eventId);
        final spokenLines = payloadLines.isNotEmpty
            ? payloadLines
            : (heldLines ?? const <SpokenLine>[]);

        events[idx] = events[idx].copyWith(
          aiResponse: narrative,
          modelUsed: selectedVariant?.modelUsed,
          replayVariants: variants,
          selectedReplayIndex: selected,
          // Fresh chips + scene presence, regenerated server-side from the new
          // variant (the old ones reflected the replaced prose).
          choices: Choice.listFromAny(msg['choices']),
          presentCharacters: GameEvent.presentFromAny(
            msg['present_characters'],
          ),
          presenceKnown: msg.containsKey('present_characters'),
          trackableMentions: TrackableMention.listFromAny(
            msg['trackable_mentions'],
          ),
          spokenLines: spokenLines,
        );
        LocalDb.insertEvent(_stripTempMedia(events[idx])).ignore();
      }
      _endReplay();

      // A replay can re-fold instance state (world_state / flags / scene /
      // location / time). The server now ships that snapshot on the frame; apply
      // it inline so the HUD + scene reflect the chosen variant without a
      // round-trip. If the snapshot is absent (older server), fall back to a
      // full reload to stay consistent.
      final instanceState = msg['instance_state'];
      if (instanceState is Map &&
          instanceState.isNotEmpty &&
          state.instance != null) {
        final updated = state.instance!.applyInstanceState(
          Map<String, dynamic>.from(instanceState),
        );
        emit(
          state.copyWith(
            events: events,
            instance: updated,
            isGenerating: false,
          ),
        );
      } else {
        emit(state.copyWith(events: events, isGenerating: false));
        _ws.loadInstance(instanceId);
      }
    });

    _memorySub = _ws.onMemoriesCurated.listen((msg) {
      if (msg['instanceId'] != instanceId) return;
      final newMems =
          (msg['memories'] as List?)?.map((m) => Memory.fromJson(m)).toList() ??
          [];
      emit(
        state.copyWith(
          memories: _trimMemories([...state.memories, ...newMems]),
        ),
      );
    });

    _errorSub = _ws.onError.listen((msg) {
      if (msg['code']?.toString() == 'SIGN_IN_REQUIRED') {
        // The guest's turns are spent. Not a failed turn and not an error to
        // show: the sign-in sheet is the whole answer.
        GuestSession.instance.raiseSignInRequired();
        _refuseForSignIn(msg);
        return;
      }
      // Only a turn's own failure frame names its turn; direct socket errors
      // (no id) answer the latest send, as before.
      final failedJobId = msg['jobId']?.toString();
      if (failedJobId != null && failedJobId.isNotEmpty) {
        final owner = _ownerOf(msg);
        if (owner == _FrameOwner.none) return;
        if (owner == _FrameOwner.settling) {
          _trackTurnFailed(msg);
          unawaited(_rating.recordSetback());
          unawaited(_refreshInk());
          _failSettlingTurn(msg);
          return;
        }
      }
      _trackTurnFailed(msg);
      unawaited(_rating.recordSetback());
      // Reservations are released on failed turns; refresh the header so it
      // reflects the settled/refunded ledger immediately.
      unawaited(_refreshInk());

      if (msg['code'] == 'STORY_RESTING') {
        final replayId = _replayEventId;
        final replayOriginal = _replayOriginalResponse;
        _replayWatchdog?.cancel();
        _replayWatchdog = null;
        _replayRevealTimer?.cancel();
        _replayRevealTimer = null;
        _replayEventId = null;
        _replayBuffer = '';
        _replayOriginalResponse = null;

        _streamBuffer = '';
        _streamTarget = '';
        _awaitingRetryReplacement = false;
        _clearGenerationTimers();
        final events = [...state.events];
        if (replayId != null && replayOriginal != null) {
          final idx = events.indexWhere((e) => e.id == replayId);
          if (idx >= 0) {
            events[idx] = events[idx].copyWith(aiResponse: replayOriginal);
          }
        }
        final droppedOptimistic = events
            .where((e) => e.isOptimistic)
            .toList();
        final droppedInput = droppedOptimistic.isNotEmpty
            ? droppedOptimistic.last.playerInput
            : null;
        final cleanEvents = events.where((e) => !e.isOptimistic).toList();
        emit(
          state.copyWith(
            events: cleanEvents,
            isGenerating: false,
            narrativeStreaming: false,
            choicesPreview: false,
            replayingEventId: null,
            notice: null,
            error: null,
            canRetry: false,
            lastFailedInput: droppedInput,
            hasQueuedSend: false,
            restoreComposerText: _takeQueuedSend(),
            restingResetAt: msg['resets_at']?.toString() ?? '',
          ),
        );
        return;
      }

      // An authored failure explains itself and is not worth resending; an
      // internal one is the only kind a verbatim retry can fix. This single
      // question decides both the copy and whether the bar offers an action.
      final authored = isAuthoredSocketError(msg);
      // A replay in flight takes precedence: ANY error frame (including
      // GENERATION_IN_PROGRESS) must tear the replay down so the loader can
      // never get stranded. Restore the turn's original prose.
      if (_replayEventId != null) {
        _restoreReplayedEvent(
          playerErrorMessage(msg, appL10n().playReplayFailed),
        );
        return;
      }

      if (msg['code'] == 'GENERATION_IN_PROGRESS') {
        final events = [...state.events];
        final idx = events.lastIndexWhere(
          (e) => e.isOptimistic && ((e.aiResponse ?? '').trim().isEmpty),
        );
        // The prior server operation may have completed while the socket was
        // down. Preserve this next action and reconcile instead of making the
        // player wait, retype, and manually resend it.
        final droppedInput = idx >= 0 ? events[idx].playerInput : null;
        if (idx >= 0) events.removeAt(idx);
        _clearGenerationTimers();
        _takeQueuedSend();
        emit(
          state.copyWith(
            events: events,
            isGenerating: false,
            notice: null,
            error: null,
            lastFailedInput: null,
            canRetry: false,
            hasQueuedSend: false,
            restoreComposerText: null,
          ),
        );
        if (droppedInput != null && droppedInput.trim().isNotEmpty) {
          _queueMessage(droppedInput);
        }
        _ws.loadInstance(instanceId);
        return;
      }

      final optimisticEvents = [...state.events];
      final optimisticIdx = optimisticEvents.lastIndexWhere(
        (e) => e.isOptimistic,
      );
      final hasVisibleOptimisticText =
          optimisticIdx >= 0 &&
          ((optimisticEvents[optimisticIdx].aiResponse ?? '')
              .trim()
              .isNotEmpty);
      final failedInput = optimisticIdx >= 0
          ? optimisticEvents[optimisticIdx].playerInput
          : null;
      if (hasVisibleOptimisticText) {
        // The prose remains as a visibly provisional draft rather than being
        // erased just before the error bar appears. It was never persisted, so
        // leave choices off and give the player one-tap retry for their action.
        _clearGenerationTimers();
        _awaitingRetryReplacement = false;
        emit(
          state.copyWith(
            events: optimisticEvents,
            isGenerating: false,
            narrativeStreaming: false,
            choicesPreview: false,
            notice: null,
            error: playerErrorMessage(
              msg,
              appL10n().playSceneNotSaved,
            ),
            errorCode: msg['code']?.toString(),
            canRetry: !authored,
            lastFailedInput: failedInput,
            hasQueuedSend: false,
            restoreComposerText: _takeQueuedSend(),
          ),
        );
        return;
      }

      _streamBuffer = '';
      _streamTarget = '';
      _awaitingRetryReplacement = false;
      _clearGenerationTimers();
      // Drop the in-progress optimistic turn but KEEP its text so the player can
      // resend with one tap rather than re-typing the whole message.
      final droppedOptimistic = state.events
          .where((e) => e.isOptimistic)
          .toList();
      final droppedInput = droppedOptimistic.isNotEmpty
          ? droppedOptimistic.last.playerInput
          : null;
      final events = state.events.where((e) => !e.isOptimistic).toList();
      emit(
        state.copyWith(
          events: events,
          isGenerating: false,
          notice: null,
          error: playerErrorMessage(
            msg,
            appL10n().playSceneNotStarted,
          ),
          errorCode: msg['code']?.toString(),
          canRetry: !authored,
          lastFailedInput: droppedInput,
          hasQueuedSend: false,
          restoreComposerText: _takeQueuedSend(),
        ),
      );
    });

    _connectionSub = _ws.onConnectionState.listen((connected) {
      emit(state.copyWith(isConnected: connected));
      if (!connected) {
        _wasDisconnected = true;
        return;
      }
      // Frames sent while the socket was down never arrive, so a turn that was
      // in flight (or never confirmed) is settled from the saved story. One
      // load per reconnect, shared with the queued-message reconcile.
      final reconnected = _wasDisconnected;
      _wasDisconnected = false;
      if (_queuedMessage != null ||
          (reconnected && _turnNeedsCatchUp()) ||
          _unconfirmed != null) {
        _requestCatchUp();
      }
    });

    unawaited(_checkMediaUsage());

    _spokenLinesSub = _ws.onSpokenLines.listen((msg) {
      if (msg['instanceId']?.toString() != instanceId) return;
      final eventId = (msg['eventId'] ?? '').toString();
      final lines = SpokenLine.listFromAny(msg['lines']);
      final events = [...state.events];
      final idx = events.indexWhere((e) => e.id == eventId);
      if (idx >= 0) {
        _takeHeldSpokenLines(eventId);
        events[idx] = events[idx].copyWith(spokenLines: lines);
        LocalDb.insertEvent(_stripTempMedia(events[idx])).ignore();
        emit(state.copyWith(events: events));
      } else if (eventId.isNotEmpty) {
        _holdSpokenLines(eventId, lines);
      }
    });

    _mediaReadySub = _ws.onMediaReady.listen((msg) {
      if (msg['instanceId'] != instanceId) return;
      final eventId = (msg['eventId'] ?? '').toString();
      final mediaId = (msg['media_id'] ?? msg['mediaId'] ?? '').toString();
      final kindStr = (msg['kind'] ?? '').toString();
      final url = msg['url']?.toString();
      final lineId = (msg['line_id'] ?? msg['lineId'])?.toString();
      final characterId =
          (msg['character_id'] ?? msg['characterId'])?.toString();

      if (kindStr == 'voice') {
        if (state.loadingVoiceEventId == eventId &&
            state.loadingVoiceLineId == lineId &&
            url != null &&
            url.isNotEmpty) {
          audioController.play(eventId: eventId, lineId: lineId!, url: url);
          emit(
            state.copyWith(
              loadingVoiceEventId: null,
              loadingVoiceLineId: null,
            ),
          );
        }
        return;
      }

      // Portraits show on cards, which fetch them when the chronicle opens.
      if (kindStr == 'portrait') return;

      final kind = kindStr == 'video' ? MediaKind.video : MediaKind.picture;
      final events = [...state.events];
      final idx = events.indexWhere((e) => e.id == eventId);
      if (idx >= 0) {
        final ev = events[idx];
        final mediaList = [...ev.media];
        final mIdx = mediaList.indexWhere(
          (m) =>
              m.mediaId == mediaId ||
              (m.isQueued &&
                  m.kind == kind &&
                  (lineId == null ? m.lineId == null : m.lineId == lineId)),
        );

        final readyItem = TurnMedia(
          mediaId: mediaId,
          kind: kind,
          status: MediaStatus.ready,
          url: url,
          lineId: lineId,
          characterId: characterId,
          justRequested: true,
        );

        if (mIdx >= 0) {
          mediaList[mIdx] = readyItem;
        } else {
          mediaList.add(readyItem);
        }

        events[idx] = ev.copyWith(media: mediaList);
        LocalDb.insertEvent(_stripTempMedia(events[idx])).ignore();
        emit(state.copyWith(events: events));
        // The picture the player asked for is now on screen.
        if (kind == MediaKind.picture) {
          unawaited(_rating.notePayoff(RatingTrigger.picture));
        }
      }
    });

    _mediaUnseenSub = _ws.onMediaUnseen.listen((msg) {
      if (msg['instanceId'] != instanceId) return;
      final eventId = (msg['eventId'] ?? '').toString();
      final mediaId = (msg['media_id'] ?? msg['mediaId'] ?? '').toString();
      final notice = _nextMediaNotice(
        appL10n().playMomentUnseen,
        NoticeTone.info,
      );
      emit(
        state.copyWith(
          events: _eventsWithoutMedia(eventId, mediaId, persist: true),
          mediaNotice: notice,
        ),
      );
    });

    _mediaFailedSub = _ws.onMediaFailed.listen((msg) {
      if (msg['instanceId'] != instanceId) return;
      final eventId = (msg['eventId'] ?? '').toString();
      final mediaId = (msg['media_id'] ?? msg['mediaId'] ?? '').toString();
      final lineId = (msg['line_id'] ?? msg['lineId'])?.toString();
      final kind = (msg['kind'] ?? '').toString();
      final isVoiceMatch =
          state.loadingVoiceEventId == eventId &&
          state.loadingVoiceLineId == lineId;
      if (isVoiceMatch) {
        audioController.setLoading(null, null);
      }
      final notice = _nextMediaNotice(
        _mediaFailureCopy(kind),
        NoticeTone.error,
      );
      emit(
        state.copyWith(
          events: _eventsWithoutMedia(eventId, mediaId, persist: true),
          mediaNotice: notice,
          loadingVoiceEventId: isVoiceMatch
              ? null
              : state.loadingVoiceEventId,
          loadingVoiceLineId: isVoiceMatch ? null : state.loadingVoiceLineId,
        ),
      );
    });
  }

  /// Each media notice gets a fresh [MediaNotice.sequence] so the screen's
  /// listener fires even when the same message repeats.
  MediaNotice _nextMediaNotice(String message, NoticeTone tone) =>
      MediaNotice(message: message, tone: tone, sequence: ++_mediaNoticeSeq);

  /// [state.events] with [mediaId] dropped from [eventId]'s media, or null
  /// when that event isn't loaded (so `copyWith` leaves the events alone).
  List<GameEvent>? _eventsWithoutMedia(
    String eventId,
    String mediaId, {
    required bool persist,
  }) {
    final events = [...state.events];
    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx < 0) return null;
    final ev = events[idx];
    events[idx] = ev.copyWith(
      media: ev.media.where((m) => m.mediaId != mediaId).toList(),
    );
    if (persist) LocalDb.insertEvent(_stripTempMedia(events[idx])).ignore();
    return events;
  }

  String _mediaFailureCopy(String kind) {
    return switch (kind) {
      'picture' => appL10n().playMediaPictureFailed,
      'video' => appL10n().playMediaFilmFailed,
      'voice' => appL10n().playMediaVoiceFailed,
      _ => appL10n().playMomentUnseen,
    };
  }

  @visibleForTesting
  static Future<Map<String, dynamic>> Function(
    String instanceId, {
    int limit,
    int? beforeSequence,
  })? olderEventsLoaderForTesting;

  /// Fetch an older page without using offsets. The cursor is the first loaded
  /// sequence, so a concurrently-created latest turn cannot shift this page.
  Future<void> loadOlderEvents() async {
    if (_loadingOlderEvents ||
        state.isLoadingOlder ||
        !state.hasOlderEvents ||
        state.events.isEmpty) {
      return;
    }
    final beforeSequence = state.events.first.sequence;
    if (beforeSequence <= 0) return;

    _loadingOlderEvents = true;
    emit(state.copyWith(isLoadingOlder: true));
    try {
      final page = olderEventsLoaderForTesting != null
          ? await olderEventsLoaderForTesting!(
              instanceId,
              limit: _olderEventsPageSize,
              beforeSequence: beforeSequence,
            )
          : await ChronicleRepository.getEvents(
              instanceId,
              limit: _olderEventsPageSize,
              beforeSequence: beforeSequence,
            );
      final incoming =
          (page['events'] as List<GameEvent>?) ?? const <GameEvent>[];
      // Ids survive reconnects; sequence is a fallback for legacy seed rows.
      final seen = <String>{
        for (final event in state.events)
          event.id.isNotEmpty ? 'id:${event.id}' : 'sequence:${event.sequence}',
      };
      final merged = <GameEvent>[
        ...incoming.where(
          (event) => seen.add(
            event.id.isNotEmpty
                ? 'id:${event.id}'
                : 'sequence:${event.sequence}',
          ),
        ),
        ...state.events,
      ]..sort((a, b) => a.sequence.compareTo(b.sequence));
      emit(
        state.copyWith(
          // Do not trim upward-paged history: a reader who deliberately loads
          // it must be able to scroll back down through the same window.
          events: merged,
          totalEvents: (page['total'] as num?)?.toInt() ?? state.totalEvents,
          hasOlderEvents: page['hasOlder'] == true && incoming.isNotEmpty,
          isLoadingOlder: false,
        ),
      );
      _trackStoryAction('history_loaded');
    } catch (_) {
      // A transient history-page failure must not surface as a story failure;
      // leave the current window intact and allow the next upward scroll to retry.
      emit(state.copyWith(isLoadingOlder: false));
    } finally {
      _loadingOlderEvents = false;
    }
  }

  Future<void> _connectAndLoad() async {
    final String? token;
    try {
      token = await SecureStore.getToken();
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          error: appL10n().playSignInToLoad,
        ),
      );
      return;
    }

    if (token == null || token.isEmpty) {
      emit(
        state.copyWith(
          isLoading: false,
          error: appL10n().playSignInToLoad,
        ),
      );
      return;
    }

    try {
      await _ws.connect(token, force: true);
      _ws.loadInstance(instanceId);
    } catch (_) {
      // Connect and load failures are handled by socket reconnection/state;
      // a transport or network issue must never tell the player to sign in.
    }
  }

  Future<void> _loadCachedEvents() async {
    try {
      final cached = await LocalDb.getEvents(instanceId, limit: 50);
      if (cached.isNotEmpty && state.events.isEmpty) {
        final sanitized = cached.map(_stripTempMedia).toList();
        emit(
          state.copyWith(
            events: sanitized,
            totalEvents: sanitized.length,
            hasOlderEvents: false,
          ),
        );
      }
    } catch (_) {}
  }

  void _trackStoryAction(String action) =>
      Telemetry.instance.track('story_action', {'action': action});

  /// Silent teardown of the turn a guest was refused: no error bar, no retry,
  /// the typed line goes back to the composer, and every flag the send set is
  /// released so the screen is usable the moment the player comes back.
  void _refuseForSignIn(Map<String, dynamic> frame) {
    final jobId = frame['jobId']?.toString();
    if (jobId != null &&
        jobId.isNotEmpty &&
        _ownerOf(frame) == _FrameOwner.none) {
      return;
    }
    _playerTurnsInFlight = 0;
    _streamBuffer = '';
    _streamTarget = '';
    _awaitingRetryReplacement = false;
    _proseStreamEnded = false;
    _clearGenerationTimers();
    if (_replayEventId != null) {
      _restoreReplayedEvent('');
    }
    final dropped = state.events.where((e) => e.isOptimistic).toList();
    final droppedInput = dropped.isNotEmpty ? dropped.last.playerInput : null;
    final queued = _takeQueuedSend();
    final restored = draftAfterRefusal(
      droppedInput: droppedInput,
      queued: queued,
    );
    emit(
      state.copyWith(
        events: state.events.where((e) => !e.isOptimistic).toList(),
        isGenerating: false,
        narrativeStreaming: false,
        choicesPreview: false,
        nextTurnReady: false,
        replayingEventId: null,
        notice: null,
        error: null,
        canRetry: false,
        lastFailedInput: null,
        hasQueuedSend: false,
        restoreComposerText: restored,
      ),
    );
    _rejoinOnNextSession();
  }

  VoidCallback? _sessionListener;

  /// Signing in swaps the socket onto the new session (and, on a merge, the
  /// save changes owner). Ask for the save again under it; the request waits
  /// in the socket's queue until the new connection is up.
  void _rejoinOnNextSession() {
    if (_sessionListener != null) return;
    void onSession() {
      AuthService.sessionEpoch.removeListener(onSession);
      _sessionListener = null;
      if (!isClosed) _ws.loadInstance(instanceId);
    }

    _sessionListener = onSession;
    AuthService.sessionEpoch.addListener(onSession);
  }

  void _trackTurnFailed(Map<String, dynamic> frame) {
    final reason = turnFailureReason(frame);
    if (reason == null) return;
    Telemetry.instance.track('turn_failed', {'reason': reason});
    // The failed turn will never complete, so it must not leave a debt that a
    // later travel or replay completion would pay off as a player turn.
    _playerTurnsInFlight = 0;
  }

  /// What the player last tapped from the choice chips. A tap only fills the
  /// composer, so the cubit learns of it here and compares at send time. Kept
  /// only on the device: telemetry gets the kind of input, never the text.
  String? _tappedChoice;

  void noteChoiceTapped(String choiceText) => _tappedChoice = choiceText;

  /// `choice` when the line went out as tapped, `choice_edited` when the
  /// player changed it first, `typed` when no choice was tapped since the last
  /// send. Clears the memory so the next send starts fresh.
  String _takeInputKind(String message) {
    final tapped = _tappedChoice;
    _tappedChoice = null;
    if (tapped == null) return 'typed';
    return tapped.trim() == message.trim() ? 'choice' : 'choice_edited';
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;
    if (state.isRewinding) {
      _queueMessage(message);
      return;
    }
    if (state.replayingEventId != null) return;
    // Prose is still appearing — the composer is locked, so this is a no-op
    // rather than a silent queue.
    if (state.narrativeStreaming) return;
    // The narrator's words are on screen but the turn has not persisted. Send
    // now when the server can hold the next turn for it; otherwise hold this
    // line locally and do not start the next generation job.
    if (state.isGenerating && !_canOverlapNextTurn()) {
      _holdSendUntilTurnSettles(message);
      return;
    }

    // Lock in any variant the player browsed to before this turn is generated,
    // so the world weaves forward from the prose they actually chose.
    await _flushPendingVariant();
    // The in-flight turn may have retried while that settled.
    if (state.isGenerating && !_canOverlapNextTurn()) {
      _holdSendUntilTurnSettles(message);
      return;
    }

    final priorEvents = _beginTurn();
    _streamBuffer = '';
    _streamTarget = '';
    _awaitingRetryReplacement = false;
    _proseStreamEnded = false;
    _clearGenerationTimers();
    final optimisticEvent = GameEvent.optimistic(
      instanceId: instanceId,
      playerInput: message,
    );

    emit(
      state.copyWith(
        events: _trimEvents([...priorEvents, optimisticEvent]),
        isGenerating: true,
        narrativeStreaming: true,
        choicesPreview: false,
        hasQueuedSend: false,
        nextTurnReady: false,
        restoreComposerText: null,
        hasOlderEvents:
            state.hasOlderEvents || state.events.length >= _activeEventLimit,
        error: null,
        notice: null,
        lastFailedInput: null,
        canRetry: false,
        lastStatDeltas: null,
      ),
    );

    _armGenerationWatchdog(_generationFirstTokenTimeout);
    Telemetry.instance.track('turn_sent', {'input': _takeInputKind(message)});
    _playerTurnsInFlight++;
    _ws.sendChatMessage(instanceId, message);
  }

  /// Resend the input from a turn that failed to send (lock held, error, or
  /// offline) without making the player re-type it.
  void retryLastFailed() {
    final pending = state.lastFailedInput;
    if (pending == null || pending.trim().isEmpty) return;
    if (state.isGenerating || state.replayingEventId != null) return;
    // The server may already hold this turn (it keeps writing while the app is
    // away). Ask the save first; [_applyCatchUp] sends it only if it is absent.
    if (_unconfirmed != null && !_retryOnVerify) {
      _retryOnVerify = true;
      emit(state.copyWith(error: null, canRetry: false));
      _requestCatchUp();
      _verifyTimer?.cancel();
      _verifyTimer = Timer(_verifyTimeout, _giveUpVerifying);
      return;
    }
    _retryOnVerify = false;
    // The retained prose was a recovery draft, never a persisted turn. Remove
    // it immediately before resending so the retried turn cannot leave two
    // copies of the same player action in the visible timeline.
    final events = state.events.where((event) => !event.isOptimistic).toList();
    emit(state.copyWith(events: events, error: null, lastFailedInput: null, canRetry: false));
    _trackStoryAction('retry');
    sendMessage(pending);
  }

  /// Let the world advance the story autonomously — no player message.
  /// [advance] turns the quiet continue into a time skip (calendar tick):
  /// 'hours' | 'day' | 'days' | 'season'.
  Future<void> continueStory({String? advance}) async {
    if (state.worldActionsLocked) return;

    await _flushPendingVariant();
    if (state.worldActionsLocked) return;

    final priorEvents = _beginTurn();
    _streamBuffer = '';
    _streamTarget = '';
    _awaitingRetryReplacement = false;
    _proseStreamEnded = false;
    _clearGenerationTimers();
    final optimisticEvent = GameEvent.optimistic(
      instanceId: instanceId,
      playerInput: '',
    );

    emit(
      state.copyWith(
        events: _trimEvents([...priorEvents, optimisticEvent]),
        isGenerating: true,
        narrativeStreaming: true,
        choicesPreview: false,
        nextTurnReady: false,
        hasOlderEvents:
            state.hasOlderEvents || state.events.length >= _activeEventLimit,
        error: null,
        lastStatDeltas: null,
      ),
    );

    _armGenerationWatchdog(_generationFirstTokenTimeout);
    Telemetry.instance.track('turn_sent', {'input': 'continue'});
    _playerTurnsInFlight++;
    if (advance != null) _trackStoryAction('time_advanced');
    _ws.sendContinue(instanceId, advance: advance);
  }

  /// Start a server-validated travel action. Destination, party, and optional
  /// time passage are all explicit player choices rather than prose inference.
  Future<void> travelTo({
    required String destination,
    required List<String> companions,
    String? advance,
  }) async {
    final sent = await _sendWorldAction(
      // Travel is a structured world-state command, not a chat line. The route
      // and destination are represented by the travel event / world_action
      // payload, while the narrator shows the resulting journey.
      optimisticInput: '',
      payload: {
        'kind': 'travel',
        'destination': destination,
        'companions': companions,
        if (advance != null) 'time_advance': advance,
      },
    );
    if (sent) _trackStoryAction('travel');
  }

  /// Confirm or correct a relationship as player-authored canon.
  Future<bool> setRelationship({
    required String character,
    required String relation,
    required bool correction,
    String? replacesRelation,
  }) async {
    if (state.isGenerating) return false;
    try {
      await ChronicleRepository.setKinship(
        instanceId,
        character: character,
        relation: relation,
        correction: correction,
        replacesRelation: replacesRelation,
      );
      _trackStoryAction('relationship_set');
      return true;
    } catch (_) {
      emit(state.copyWith(error: appL10n().playSaveRelationshipError));
      return false;
    }
  }

  /// True when the action was handed to the server, false when the story was
  /// busy and nothing was sent.
  Future<bool> _sendWorldAction({
    required String optimisticInput,
    required Map<String, dynamic> payload,
  }) async {
    if (state.worldActionsLocked) return false;
    await _flushPendingVariant();
    if (state.worldActionsLocked) return false;
    final priorEvents = _beginTurn();
    _streamBuffer = '';
    _streamTarget = '';
    _awaitingRetryReplacement = false;
    _proseStreamEnded = false;
    _clearGenerationTimers();
    final optimisticEvent = GameEvent.optimistic(
      instanceId: instanceId,
      playerInput: optimisticInput,
    );
    emit(
      state.copyWith(
        events: _trimEvents([...priorEvents, optimisticEvent]),
        isGenerating: true,
        narrativeStreaming: true,
        choicesPreview: false,
        nextTurnReady: false,
        hasOlderEvents:
            state.hasOlderEvents || state.events.length >= _activeEventLimit,
        error: null,
        notice: null,
        lastFailedInput: null,
        canRetry: false,
        lastStatDeltas: null,
      ),
    );
    _armGenerationWatchdog(_generationFirstTokenTimeout);
    _ws.sendWorldAction(instanceId, payload);
    return true;
  }

  /// One-shot acknowledgement of the milestone toast.
  void clearMilestone() {
    if (state.lastMilestone != null) {
      emit(state.copyWith(lastMilestone: null));
      _trackStoryAction('milestone_cleared');
    }
  }

  void clearError() {
    // Dismissing the error also abandons the retry — drop the held input.
    emit(state.copyWith(
      error: null,
      lastFailedInput: null,
      canRetry: false,
      restingResetAt: null,
    ));
  }

  void clearResting() {
    if (state.restingResetAt != null) {
      emit(state.copyWith(restingResetAt: null));
    }
  }

  bool _protagonistPrompted = false;

  /// GM worlds (non-sentient) need the player to define their own character
  /// (the locked protagonist) on first play. True until done or skipped.
  bool get shouldOnboardProtagonist {
    final t = state.template;
    if (t == null || state.isLoading || _protagonistPrompted) return false;
    if (t.isSentient) return false; // sentient protagonist is the AI persona
    return !state.characters.any((c) => c.isProtagonist);
  }

  void skipProtagonistOnboarding() {
    _protagonistPrompted = true;
    _trackStoryAction('protagonist_skipped');
  }

  /// Persist a player edit to a character/protagonist card and reflect it locally.
  Future<bool> editCharacter(
    String characterId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final updated = await ChronicleRepository.editCharacter(
        characterId,
        updates,
      );
      final list = state.characters
          .map((c) => c.id == characterId ? updated : c)
          .toList();
      emit(state.copyWith(characters: list));
      _trackStoryAction('character_edited');
      return true;
    } catch (_) {
      emit(state.copyWith(error: appL10n().playSaveCharacterError));
      return false;
    }
  }

  Future<List<RelationCandidate>> loadRelationCandidates() =>
      ChronicleRepository.getRelationCandidates(instanceId);

  Future<Map<String, String>> loadConfirmedKinship() =>
      ChronicleRepository.getConfirmedKinship(instanceId);

  Future<bool> resolveRelationCandidate(
    String candidateId,
    String action,
    String? relation,
  ) async {
    try {
      await ChronicleRepository.resolveRelationCandidate(
        candidateId,
        action: action,
        relation: relation,
      );
      _trackStoryAction('relation_resolved');
      return true;
    } catch (_) {
      emit(state.copyWith(error: appL10n().playUpdateDetailError));
      return false;
    }
  }

  /// Establish the player's character as the instance protagonist.
  Future<void> setPlayerProtagonist(String name, {String? identity}) async {
    _protagonistPrompted = true;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    // Optimistically add a protagonist card so onboarding won't re-trigger.
    final optimistic = CharacterProfile(
      id: 'pending-protagonist',
      canonicalName: trimmed,
      role: 'protagonist (the player)',
      isProtagonist: true,
    );
    emit(state.copyWith(characters: [optimistic, ...state.characters]));
    try {
      await ChronicleRepository.setProtagonist(
        instanceId,
        name: trimmed,
        identity: identity,
      );
      _trackStoryAction('protagonist_set');
    } catch (_) {
      // Best-effort: the card still seeds emergently on the next turn.
    }
  }

  Future<List<ReusableProtagonist>> loadReusableProtagonists() =>
      ChronicleRepository.getReusableProtagonists(instanceId);

  /// Copy a protagonist from another save of this exact GM world. The server
  /// enforces both the owner and template boundary; no mutable card is shared.
  Future<bool> reusePlayerProtagonist(ReusableProtagonist source) async {
    _protagonistPrompted = true;
    final optimistic = CharacterProfile(
      id: 'pending-protagonist',
      canonicalName: source.name,
      role: 'protagonist (the player)',
      isProtagonist: true,
    );
    emit(state.copyWith(characters: [optimistic, ...state.characters]));
    try {
      await ChronicleRepository.setProtagonist(
        instanceId,
        reuseFromInstanceId: source.sourceInstanceId,
      );
      _trackStoryAction('protagonist_reused');
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          characters: state.characters
              .where((character) => character.id != 'pending-protagonist')
              .toList(),
          error: appL10n().playReuseProtagonistError,
        ),
      );
      _protagonistPrompted = false;
      return false;
    }
  }

  /// Player-driven CORRECTION / PROMOTE surface ("Track this character" /
  /// "This person is my sister"). Mints/updates a codex card for a name visible
  /// in the prose that the projection pipeline missed, optionally asserting a
  /// typed kinship tie. Server-side this writes an EVENT-DERIVED projection
  /// (delta fold + stub promotion + typed edge + ledger entry), so the card is
  /// canonical and rewind-replayable. On success the codex list is refreshed;
  /// the WS `character_codex_updated` frame will also arrive to reconcile.
  Future<bool> trackEntity(
    String name, {
    String? role,
    String? appearance,
    String? persona,
    String? relationKind,
    String? relationLabel,
    String? relationTo,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    try {
      final result = await ChronicleRepository.trackEntity(
        instanceId,
        name: trimmed,
        role: role,
        appearance: appearance,
        persona: persona,
        relationKind: relationKind,
        relationLabel: relationLabel,
        relationTo: relationTo,
      );
      // Optimistically splice the tracked card in (dedup by id); the WS frame
      // will reconcile authoritatively when it arrives.
      final list = [
        ...state.characters.where((c) => c.id != result.character.id),
        result.character,
      ];
      emit(state.copyWith(characters: list));
      _trackStoryAction('character_tracked');
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          error: appL10n().playTrackCharacterError,
        ),
      );
      return false;
    }
  }

  /// Update in-chat settings (POV, mode, voice, narration tone, reply length). Optimistically reflects the
  /// change locally, then persists; the server busts its session cache so the
  /// next turn uses the new values.
  Future<bool> updateSettings({
    String? narrationPov,
    String? mode,
    String? messageLength,
    String? narrativeStyleOverride,
    String? narrationTone,
    String? focusCharacterId,
    String? personaId,
    String? replyLanguage,
    bool clearFocusCharacter = false,
    bool clearNarrativeStyleOverride = false,
    bool clearPersona = false,
  }) async {
    final inst = state.instance;
    // Work out what really changes before the optimistic copy overwrites it.
    // The settings sheet may resend every field; only a difference counts.
    final changed = <String>[
      if (inst != null) ...[
        if (narrationPov != null && narrationPov != inst.narrationPov) 'pov',
        if (mode != null && mode != inst.mode) 'mode',
        if (messageLength != null && messageLength != inst.messageLength)
          'length',
        if (clearNarrativeStyleOverride
            ? inst.narrativeStyleOverride != null
            : narrativeStyleOverride != null &&
                  narrativeStyleOverride != inst.narrativeStyleOverride)
          'voice',
        if (narrationTone != null && narrationTone != inst.narrationTone)
          'tone',
        if (clearFocusCharacter
            ? inst.focusCharacterId != null
            : focusCharacterId != null &&
                  focusCharacterId != inst.focusCharacterId)
          'focus',
        if (clearPersona
            ? inst.personaId != null
            : personaId != null && personaId != inst.personaId)
          'persona',
        if (replyLanguage != null && replyLanguage != inst.replyLanguage)
          'language',
      ],
    ];
    // Only a real change is sent; the sheet may resend the current language.
    final sendLanguage =
        inst != null &&
        replyLanguage != null &&
        replyLanguage != inst.replyLanguage;
    if (inst != null) {
      // Apply non-focus fields first, then touch focus ONLY when explicitly
      // clearing or setting it (copyWith's _unset sentinel keeps it otherwise).
      var nextInst = inst.copyWith(
        narrationPov: narrationPov,
        mode: mode,
        messageLength: messageLength,
        narrativeStyleOverride: clearNarrativeStyleOverride
            ? null
            : narrativeStyleOverride,
        narrationTone: narrationTone,
        replyLanguage: sendLanguage ? replyLanguage : null,
      );
      if (clearFocusCharacter) {
        nextInst = nextInst.copyWith(focusCharacterId: null);
      } else if (focusCharacterId != null) {
        nextInst = nextInst.copyWith(focusCharacterId: focusCharacterId);
      }
      if (clearPersona) {
        nextInst = nextInst.copyWith(personaId: null);
      } else if (personaId != null) {
        nextInst = nextInst.copyWith(personaId: personaId);
      }
      emit(state.copyWith(instance: nextInst));
    }
    try {
      final result = await _saveSettings(
        instanceId,
        narrationPov: narrationPov,
        mode: mode,
        messageLength: messageLength,
        narrativeStyleOverride: narrativeStyleOverride,
        narrationTone: narrationTone,
        focusCharacterId: focusCharacterId,
        personaId: personaId,
        replyLanguage: sendLanguage ? replyLanguage : null,
        clearFocusCharacter: clearFocusCharacter,
        clearNarrativeStyleOverride: clearNarrativeStyleOverride,
        clearPersona: clearPersona,
      );
      for (final setting in changed) {
        Telemetry.instance.track('story_settings_changed', {'setting': setting});
      }
      if (sendLanguage) {
        // Any explicit language choice settles the offer for good.
        final current = state.instance;
        if (current != null &&
            (result.replyLanguage != null || result.replyLanguages != null)) {
          emit(
            state.copyWith(
              instance: current.copyWith(
                replyLanguage: result.replyLanguage,
                replyLanguages: result.replyLanguages,
              ),
            ),
          );
        }
        await _markOfferDone();
        if (result.openingChanged) await _reloadAfterOpeningChange();
      }
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          instance: inst,
          error: appL10n().playUpdateSettingsError,
        ),
      );
      return false;
    }
  }

  /// The server rewrote the opening in the new language: drop the stale local
  /// copy and pull the fresh one. Unlike [resetChat] the screen is not blanked,
  /// and a turn that is generating, settling, replaying or rewinding is left
  /// alone (the next load of the story picks the opening up).
  Future<void> _reloadAfterOpeningChange() async {
    if (state.isGenerating ||
        state.isRewinding ||
        state.replayingEventId != null ||
        _settlingEventId != null) {
      return;
    }
    try {
      await _clearInstanceCache(instanceId);
    } catch (_) {}
    if (isClosed) return;
    _ws.loadInstance(instanceId);
  }

  /// Reset the entire playthrough to its opening line. Server wipes all events,
  /// memories, scene summaries, characters (+ Pinecone vectors) and restores
  /// default state; we clear local cache and reload the fresh opening turn.
  Future<void> resetChat() async {
    if (state.isGenerating || state.replayingEventId != null) return;
    _clearPendingVariant();
    _clearHeldSpokenLines();
    emit(
      state.copyWith(
        events: const [],
        totalEvents: 0,
        hasOlderEvents: false,
        isLoading: true,
        error: null,
      ),
    );
    try {
      await HomeRepository.resetInstance(instanceId);
      await LocalDb.clearInstanceCache(instanceId);
      _trackStoryAction('reset');
      _ws.loadInstance(instanceId); // pull the re-seeded opening line + state
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          error: appL10n().playResetError,
        ),
      );
      _ws.loadInstance(instanceId); // resync to server truth on failure
    }
  }

  /// Rewind the story to [sequence]: removes that turn and everything after it.
  /// The existing transcript remains visible behind a blocking veil until the
  /// authoritative post-rewind window arrives. This prevents a failed rewind
  /// from looking as though history was already deleted.
  Future<void> rewind(int sequence) async {
    if (state.isGenerating ||
        state.isRewinding ||
        state.replayingEventId != null) {
      return;
    }

    emit(
      state.copyWith(
        error: null,
        isRewinding: true,
        notice: appL10n().playRewindingToTurn,
      ),
    );
    _rewindRequestCompleted = false;
    _clearHeldSpokenLines();

    try {
      await ChronicleRepository.rewind(instanceId, sequence);
      await LocalDb.clearInstanceCache(instanceId);
      // Pull the rolled-back state (events, stats, memories) back from the server.
      _rewindRequestCompleted = true;
      _trackStoryAction('rewind');
      _ws.loadInstance(instanceId);
    } catch (_) {
      _rewindRequestCompleted = false;
      emit(
        state.copyWith(
          isRewinding: false,
          notice: null,
          error: appL10n().playRewindConfirmError,
        ),
      );
      _ws.loadInstance(instanceId); // resync to server truth on failure
      return;
    }
    // Keep the loading veil up until _instanceSub receives the canonical
    // post-rewind snapshot and clears isRewinding.
  }

  /// Edit a generated AI response and persist it to the backend. Memories
  /// sourced from that turn are re-curated server-side.
  Future<void> editAiResponse(GameEvent event, String aiResponse) async {
    if (state.isGenerating || event.id.isEmpty || event.isOptimistic) return;

    final next = aiResponse.trim();
    if (next.isEmpty || next == (event.aiResponse ?? '').trim()) return;

    // An edit belongs to the version on screen: committed later, the pick would
    // put that version's old text back over the edit.
    await _flushPendingVariant();
    if (isClosed || state.isGenerating) return;

    final idx = state.events.indexWhere((e) => e.id == event.id);
    if (idx < 0) return;

    final before = state.events[idx];
    final after = before.copyWith(aiResponse: next, isUserEdited: true);
    final optimistic = [...state.events];
    optimistic[idx] = after;
    emit(state.copyWith(events: optimistic, error: null));

    try {
      final meta = await ChronicleRepository.editEvent(
        event.id,
        aiResponse: next,
      );
      // Swap in the server-regenerated chips + presence for the rewritten prose
      // (the optimistic copy carried the old ones).
      final settled = meta == null
          ? after
          : after.copyWith(
              choices: meta.choices,
              presentCharacters: meta.presentCharacters,
              // Refresh underline data for the rewritten prose; the optimistic
              // copy carried the pre-edit mentions.
              trackableMentions: meta.trackableMentions,
            );
      final committed = [...state.events];
      final cIdx = committed.indexWhere((e) => e.id == event.id);
      if (cIdx >= 0) {
        committed[cIdx] = settled;
        emit(state.copyWith(events: committed));
      }
      _trackStoryAction('edit_reply');
      await LocalDb.insertEvent(_stripTempMedia(settled));
    } catch (_) {
      final reverted = [...state.events];
      final revertIdx = reverted.indexWhere((e) => e.id == before.id);
      if (revertIdx >= 0) {
        reverted[revertIdx] = before;
      }
      emit(
        state.copyWith(
          events: reverted,
          error: appL10n().playSaveEditError,
        ),
      );
    }
  }

  /// Stream a fresh alternative for [event] in place, the same way a normal
  /// turn streams. The bubble drops into a "weaving" state and the narration
  /// rewrites itself token-by-token.
  void replayAiResponse(GameEvent event) {
    if (state.isGenerating ||
        state.replayingEventId != null ||
        event.id.isEmpty ||
        event.isOptimistic) {
      return;
    }

    _replayEventId = event.id;
    _replayBuffer = '';
    _replayOriginalResponse = event.aiResponse;

    // Clear the displayed prose so the bubble shows the weaving indicator until
    // the first token lands, then streams in — exactly like a fresh turn.
    final events = [...state.events];
    final idx = events.indexWhere((e) => e.id == event.id);
    if (idx >= 0) {
      _rememberSpokenLines(events[idx]);
      events[idx] = events[idx].copyWith(aiResponse: '');
    }

    emit(
      state.copyWith(
        events: events,
        replayingEventId: event.id,
        isGenerating: true,
        error: null,
      ),
    );
    _armReplayWatchdog();
    _ws.sendReplay(instanceId, event.id);
    _trackStoryAction('replay_reply');
  }

  /// (Re)start the liveness timer for an in-flight replay.
  void _armReplayWatchdog() {
    _replayWatchdog?.cancel();
    _replayWatchdog = Timer(_replayTimeout, () {
      if (_replayEventId == null) return;
      _restoreReplayedEvent(appL10n().playReplayTimedOut);
    });
  }

  void _armGenerationWatchdog(Duration timeout) {
    _generationWatchdog?.cancel();
    _generationWatchdog = Timer(timeout, () {
      if (!state.isGenerating || state.replayingEventId != null) return;
      _generationWatchdog = null;

      _finishGenerationReveal(_streamTarget);
      final events = [...state.events];
      final idx = events.lastIndexWhere((e) => e.isOptimistic);
      final hasVisibleText =
          idx >= 0 && ((events[idx].aiResponse ?? '').trim().isNotEmpty);

      if (hasVisibleText) {
        // A dropped socket can look identical to a failed provider stream, and
        // the server keeps writing while the app is away, so the scene was
        // very likely saved. Keep the prose, ask the save, and say "lost" only
        // if the save lacks this turn ([_applyCatchUp]).
        _awaitingRetryReplacement = false;
        _unconfirmed = _UnconfirmedTurn(
          input: events[idx].playerInput ?? '',
          priorIds: {
            for (final e in events)
              if (!e.isOptimistic && e.id.isNotEmpty) e.id,
          },
          draft: events[idx],
        );
        emit(
          state.copyWith(
            events: events,
            isGenerating: false,
            narrativeStreaming: false,
            choicesPreview: false,
            notice: null,
            error: null,
            canRetry: false,
            lastFailedInput: null,
            hasQueuedSend: false,
            restoreComposerText: _takeQueuedSend(),
          ),
        );
        // Not connected: the reconnect handler loads it as soon as it is back.
        if (_ws.isConnected) _requestCatchUp();
        _verifyTimer?.cancel();
        _verifyTimer = Timer(_verifyTimeout, _giveUpVerifying);
        return;
      }

      _streamBuffer = '';
      _streamTarget = '';
      _awaitingRetryReplacement = false;
      _ws.loadInstance(instanceId);
      emit(
        state.copyWith(
          events: events.where((e) => !e.isOptimistic).toList(),
          isGenerating: false,
          error: null,
          hasQueuedSend: false,
          restoreComposerText: _takeQueuedSend(),
        ),
      );
    });
  }

  /// A turn is in flight: sent, with no end seen yet.
  bool _turnNeedsCatchUp() =>
      _unconfirmed != null ||
      (state.isGenerating &&
          state.replayingEventId == null &&
          state.events.any((e) => e.isOptimistic));

  void _requestCatchUp() {
    _catchUpPending = true;
    _ws.loadInstance(instanceId);
  }

  /// Reads the turn a snapshot has to settle, and whether the save holds it.
  /// Null when this snapshot is not a catch-up.
  _CatchUp? _takeCatchUp(List<GameEvent> saved) {
    final asked = _catchUpPending;
    _catchUpPending = false;
    _UnconfirmedTurn? turn = _unconfirmed;
    if (turn == null) {
      if (!asked || !_turnNeedsCatchUp()) return null;
      final draft = state.events.lastWhere((e) => e.isOptimistic);
      turn = _UnconfirmedTurn(
        input: draft.playerInput ?? '',
        priorIds: {
          for (final e in state.events)
            if (!e.isOptimistic && e.id.isNotEmpty) e.id,
        },
        draft: draft,
      );
    }
    // The optimistic bubble has no server id, so the turn is recognised by its
    // input among the events that were not there before it was sent.
    final input = turn.input.trim();
    final isSaved = saved.any(
      (e) =>
          !e.isOptimistic &&
          e.id.isNotEmpty &&
          // The server writes a turn's event once, with its whole reply
          // (worker/processors/generation.processor.ts:3203), so a saved
          // turn is a finished one; an empty reply is not.
          (e.aiResponse ?? '').trim().isNotEmpty &&
          !turn!.priorIds.contains(e.id) &&
          (input.isEmpty || (e.playerInput ?? '').trim() == input),
    );
    return _CatchUp(turn, isSaved);
  }

  void _applyCatchUp(_CatchUp c) {
    final wasWatchdog = _unconfirmed != null;
    if (c.saved) {
      // The saved reply replaces the draft: nothing was lost, nothing to retry.
      _unconfirmed = null;
      _retryOnVerify = false;
      _verifyTimer?.cancel();
      _clearGenerationTimers();
      _streamBuffer = '';
      _streamTarget = '';
      _awaitingRetryReplacement = false;
      _proseStreamEnded = false;
      _activeProseEnded = false;
      _activeJobId = null;
      _playerTurnsInFlight = 0;
      emit(
        state.copyWith(
          isGenerating: false,
          narrativeStreaming: false,
          choicesPreview: false,
          nextTurnReady: false,
          notice: null,
          error: null,
          canRetry: false,
          lastFailedInput: null,
        ),
      );
      return;
    }
    if (!wasWatchdog) return; // still generating on the server: keep waiting
    // The save was just read and lacks the turn, so Retry may send it.
    _showUnsavedError();
    _unconfirmed = null;
    _verifyTimer?.cancel();
    if (_retryOnVerify) retryLastFailed();
  }

  void _showUnsavedError() {
    final turn = _unconfirmed;
    if (turn == null) return;
    emit(
      state.copyWith(
        notice: null,
        error:
            appL10n().playLostConnectionUnsaved,
        canRetry: true,
        lastFailedInput: turn.input,
      ),
    );
  }

  /// No snapshot came back in time. Today's error stays, with Retry; Retry
  /// itself asks the save again before it sends anything.
  void _giveUpVerifying() {
    _verifyTimer = null;
    if (_unconfirmed == null || isClosed) return;
    _retryOnVerify = false;
    _showUnsavedError();
  }

  void _queueMessage(String message) {
    final next = message.trim();
    if (next.isEmpty) return;
    _queuedMessage = next;
    emit(
      state.copyWith(
        hasQueuedSend: true,
        notice: appL10n().playQueuedUntilReconnect,
        error: null,
        lastFailedInput: null,
        canRetry: false,
      ),
    );
    _scheduleReconciliation();
  }

  /// Hold a player line until the in-flight turn persists. Does not start a
  /// generation job, does not add a second optimistic bubble, and does not
  /// poll — [generation_complete] dispatches it.
  /// Which turn a frame belongs to. A frame without `jobId` (an older server)
  /// is the active turn's, as it always was. Before the active send's `ack`
  /// lands, any id that is not the settling turn's is taken as the active one:
  /// only one new turn is ever outstanding.
  _FrameOwner _ownerOf(Map<String, dynamic> msg) {
    if (msg['instanceId']?.toString() != instanceId) return _FrameOwner.none;
    final jobId = msg['jobId']?.toString();
    if (jobId == null || jobId.isEmpty) return _FrameOwner.active;
    if (_abandonedJobIds.contains(jobId)) return _FrameOwner.none;
    if (jobId == _settlingJobId) return _FrameOwner.settling;
    if (_activeJobId != null && jobId != _activeJobId) return _FrameOwner.none;
    _activeTurnTagged = true;
    return _FrameOwner.active;
  }

  /// The next turn may start now: the active turn's prose has fully ended, the
  /// server names this turn's frames, and no other turn is still settling.
  bool _canOverlapNextTurn() =>
      state.isGenerating &&
      !state.narrativeStreaming &&
      !state.isRewinding &&
      state.replayingEventId == null &&
      _activeProseEnded &&
      _activeTurnTagged &&
      _activeJobId != null &&
      _settlingJobId == null;

  void _refreshNextTurnReady() {
    final ready =
        state.isGenerating &&
        _activeProseEnded &&
        _activeTurnTagged &&
        _activeJobId != null &&
        _settlingJobId == null;
    if (ready != state.nextTurnReady) emit(state.copyWith(nextTurnReady: ready));
  }

  /// Starts tracking a new send and returns the events to append its bubble
  /// to. When the current turn is still settling after its prose, its bubble
  /// stops being the optimistic one (so every path that drives "the" in-flight
  /// bubble now drives the new one) and its chips go, as the player moved on.
  List<GameEvent> _beginTurn() {
    // A new turn supersedes one that was never confirmed, and its unsaved
    // draft goes with it.
    final dropDraft = _unconfirmed != null;
    _unconfirmed = null;
    _retryOnVerify = false;
    _verifyTimer?.cancel();
    final events = [
      for (final e in state.events)
        if (!(dropDraft && e.isOptimistic)) e,
    ];
    if (_canOverlapNextTurn()) {
      final idx = events.lastIndexWhere((e) => e.isOptimistic);
      if (idx >= 0) {
        _settlingEventId = events[idx].id;
        events[idx] = events[idx].copyWith(
          isOptimistic: false,
          choices: const [],
        );
      }
      _settlingJobId = _activeJobId;
      _settlingWatchdog?.cancel();
      // Its completion normally lands within seconds. If it never does, a
      // fresh snapshot is the truth.
      _settlingWatchdog = Timer(_settlingTimeout, () {
        if (_settlingJobId == null || isClosed) return;
        _abandonedJobIds.add(_settlingJobId!);
        _settlingJobId = null;
        _settlingEventId = null;
        _ws.loadInstance(instanceId);
      });
    }
    _activeJobId = null;
    _awaitingAck = true;
    _abandonNextAck = false;
    _activeTurnTagged = false;
    _activeProseEnded = false;
    return events;
  }

  void _clearSettlingTurn() {
    _settlingWatchdog?.cancel();
    _settlingWatchdog = null;
    _settlingJobId = null;
    _settlingEventId = null;
  }

  /// The settling turn was saved: put the final event in its bubble's place
  /// (or, after a snapshot replaced the bubbles, by its server id) without
  /// touching the active turn's loader, stream or timers.
  void _completeSettlingTurn(Map<String, dynamic> msg) {
    final eventData = msg['event'] as Map<String, dynamic>;
    final eventId = (eventData['id'] ?? '').toString();
    final events = [...state.events];
    var idx = _settlingEventId == null
        ? -1
        : events.indexWhere((e) => e.id == _settlingEventId);
    if (idx < 0 && eventId.isNotEmpty) {
      idx = events.indexWhere((e) => e.id == eventId);
    }
    final bubble = idx >= 0 ? events[idx] : null;
    final narrative =
        eventData['narrative']?.toString() ?? bubble?.aiResponse ?? '';
    final finalEvent = _finalEventFrom(msg, narrative: narrative, bubble: bubble);
    if (idx >= 0) {
      events[idx] = finalEvent;
    } else {
      // Not on screen at all: it belongs just before the active turn's bubble.
      final activeIdx = events.lastIndexWhere((e) => e.isOptimistic);
      events.insert(activeIdx >= 0 ? activeIdx : events.length, finalEvent);
    }
    _clearSettlingTurn();
    LocalDb.insertEvent(_stripTempMedia(finalEvent)).ignore();
    final trimmedEvents = _trimEvents(events);
    final nextTotalEvents = finalEvent.sequence > state.totalEvents
        ? finalEvent.sequence
        : state.totalEvents;
    emit(
      state.copyWith(
        events: trimmedEvents,
        instance: state.instance?.applyStateDiff(eventData['state_diff']),
        totalEvents: nextTotalEvents,
        hasOlderEvents:
            state.hasOlderEvents || nextTotalEvents > trimmedEvents.length,
        lastStatDeltas: _statDeltasFrom(eventData),
      ),
    );
    unawaited(_rating.recordSuccessfulTurn());
    _anchorReminders();
    unawaited(_refreshInk());
    // The active turn may still be streaming behind this one; it will raise
    // the sheet when it lands if this was the last allowed reply.
    GuestSession.instance.noteTurnCompleted(streaming: state.isGenerating);
  }

  /// A turn the player sent finished: move the story reminders to this save.
  void _anchorReminders() {
    if (_playerTurnsInFlight <= 0) return;
    _playerTurnsInFlight--;
    final title = state.template?.title;
    if (title == null) return;
    unawaited(
      ReminderService.instance.onAnchor(
        instanceId: instanceId,
        worldTitle: title,
        storyLanguage: state.instance?.replyLanguage,
      ),
    );
  }

  /// The settling turn failed after its prose. It was never saved, so the next
  /// turn (which the server holds behind it) fails too and never streams. Show
  /// the settling prose as the provisional draft with a one-tap retry, and
  /// hand the player's next line back to the composer instead of losing it.
  void _failSettlingTurn(Map<String, dynamic> msg) {
    final events = [...state.events];
    final idx = _settlingEventId == null
        ? -1
        : events.indexWhere((e) => e.id == _settlingEventId);
    final failedInput = idx >= 0 ? events[idx].playerInput : null;
    final nextIdx = events.lastIndexWhere((e) => e.isOptimistic);
    final nextInput = nextIdx >= 0 ? events[nextIdx].playerInput : null;
    if (nextIdx >= 0) events.removeAt(nextIdx);
    if (idx >= 0) {
      events[idx] = events[idx].copyWith(isOptimistic: true, choices: const []);
    }
    _abandonedJobIds.add(_settlingJobId!);
    if (_activeJobId != null) {
      _abandonedJobIds.add(_activeJobId!);
    } else if (_awaitingAck) {
      _abandonNextAck = true;
    }
    _clearSettlingTurn();
    _activeJobId = null;
    _activeProseEnded = false;
    _streamBuffer = '';
    _streamTarget = '';
    _awaitingRetryReplacement = false;
    _clearGenerationTimers();
    final queued = _takeQueuedSend();
    emit(
      state.copyWith(
        events: events,
        isGenerating: false,
        narrativeStreaming: false,
        choicesPreview: false,
        nextTurnReady: false,
        notice: null,
        error: playerErrorMessage(
          msg,
          appL10n().playSceneNotSaved,
        ),
        errorCode: msg['code']?.toString(),
        canRetry: !isAuthoredSocketError(msg),
        lastFailedInput: failedInput,
        hasQueuedSend: false,
        restoreComposerText: (nextInput != null && nextInput.trim().isNotEmpty)
            ? nextInput
            : queued,
      ),
    );
  }

  /// One finished turn as the server persisted it (player input + response).
  GameEvent _finalEventFrom(
    Map<String, dynamic> msg, {
    required String narrative,
    GameEvent? bubble,
  }) {
    final eventData = msg['event'] as Map<String, dynamic>;
    // Structured world actions have no player-authored chat bubble. Prefer
    // the server's persisted field even when it is intentionally empty;
    // older servers omit it, in which case the optimistic input remains the
    // backwards-compatible fallback.
    final playerInput = eventData.containsKey('player_input')
        ? eventData['player_input']?.toString()
        : bubble?.playerInput;

    final eventId = (eventData['id'] ?? '').toString();
    final payloadLines = SpokenLine.listFromAny(
      eventData['spoken_lines'] ?? msg['spoken_lines'],
    );
    final heldLines = _takeHeldSpokenLines(eventId);
    final spokenLines = payloadLines.isNotEmpty
        ? payloadLines
        : (heldLines ?? const <SpokenLine>[]);

    return GameEvent(
      id: eventId,
      instanceId: instanceId,
      sequence: eventData['sequence'] ?? 0,
      type: eventData['event_type']?.toString() ?? 'narration',
      playerInput: playerInput,
      aiResponse: narrative,
      sceneTag: eventData['scene_tag'],
      emotionalTone: eventData['emotional_tone'],
      modelUsed: eventData['model_used']?.toString() ?? '',
      createdAt: DateTime.now(),
      choices: Choice.listFromAny(eventData['choices']),
      milestone: eventData['milestone']?.toString(),
      timeAdvanced: eventData['time_advanced']?.toString(),
      fateThread: eventData['fate_thread']?.toString(),
      presentCharacters: GameEvent.presentFromAny(
        eventData['present_characters'],
      ),
      presenceKnown: eventData.containsKey('present_characters'),
      trackableMentions: TrackableMention.listFromAny(
        eventData['trackable_mentions'],
      ),
      spokenLines: spokenLines,
    );
  }

  /// Stat deltas vs the pre-turn state — drives HUD pulses + delta chips.
  Map<String, num>? _statDeltasFrom(Map<String, dynamic> eventData) {
    final stateDiff = eventData['state_diff'];
    if (stateDiff is! Map ||
        stateDiff['world_state'] is! Map ||
        state.instance == null) {
      return null;
    }
    final old = state.instance!.worldState;
    final next = Map<String, dynamic>.from(stateDiff['world_state'] as Map);
    final deltas = <String, num>{};
    next.forEach((key, value) {
      final nv = value is num ? value : num.tryParse(value.toString());
      if (nv == null) return;
      final ov = old[key];
      if (ov != null && nv != ov) deltas[key] = nv - ov;
    });
    return deltas.isEmpty ? null : deltas;
  }

  void _holdSendUntilTurnSettles(String message) {
    final next = message.trim();
    if (next.isEmpty) return;
    _queuedMessage = next;
    final events = [...state.events];
    final idx = events.lastIndexWhere((e) => e.isOptimistic);
    if (idx >= 0 && events[idx].choices.isNotEmpty) {
      events[idx] = events[idx].copyWith(choices: const []);
    }
    emit(
      state.copyWith(
        events: events,
        hasQueuedSend: true,
        choicesPreview: false,
        notice: appL10n().playSendingWhenSettles,
        error: null,
        lastFailedInput: null,
        canRetry: false,
      ),
    );
  }

  String? _takeQueuedSend() {
    final held = _queuedMessage;
    _queuedMessage = null;
    _reconciliationTimer?.cancel();
    _reconciliationTimer = null;
    return held;
  }

  void _scheduleReconciliation() {
    if (_queuedMessage == null || _reconciliationTimer != null) return;
    _reconciliationTimer = Timer.periodic(_reconciliationInterval, (_) {
      if (_queuedMessage == null || isClosed) {
        _reconciliationTimer?.cancel();
        _reconciliationTimer = null;
        return;
      }
      if (_ws.isConnected) _ws.loadInstance(instanceId);
    });
  }

  void _sendQueuedMessage() {
    final queued = _queuedMessage;
    if (queued == null ||
        state.isGenerating ||
        state.isRewinding ||
        !state.isConnected) {
      return;
    }
    _queuedMessage = null;
    _reconciliationTimer?.cancel();
    _reconciliationTimer = null;
    emit(state.copyWith(notice: null, hasQueuedSend: false));
    unawaited(sendMessage(queued));
  }

  void _clearGenerationTimers() {
    _generationWatchdog?.cancel();
    _generationWatchdog = null;
    _streamRevealTimer?.cancel();
    _streamRevealTimer = null;
  }

  void _queueGenerationText(String chunk) {
    if (chunk.isEmpty) return;
    _streamTarget += chunk;
    _startGenerationReveal();
  }

  void _startGenerationReveal() {
    if (_streamRevealTimer != null) return;
    _streamRevealTimer = Timer.periodic(_streamRevealInterval, (_) {
      if (_streamBuffer.length >= _streamTarget.length) {
        _streamRevealTimer?.cancel();
        _streamRevealTimer = null;
        // Reveal has caught up to the prose. If the server already signalled the
        // prose is done, the story is fully painted — drop the "writing"
        // indicator now instead of holding it until generation_complete.
        if (_proseStreamEnded && state.narrativeStreaming) {
          emit(state.copyWith(narrativeStreaming: false));
        }
        return;
      }

      final remaining = _streamTarget.length - _streamBuffer.length;
      final step = remaining <= 18
          ? remaining
          : (remaining / 3).ceil().clamp(8, 36);
      _streamBuffer = _streamTarget.substring(0, _streamBuffer.length + step);
      _replaceOptimisticAiResponse(_streamBuffer);
    });
  }

  void _finishGenerationReveal(String narrative) {
    _streamRevealTimer?.cancel();
    _streamRevealTimer = null;
    _proseStreamEnded = false;
    if (narrative.isEmpty) return;
    _streamTarget = narrative;
    _streamBuffer = narrative;
    _replaceOptimisticAiResponse(narrative);
  }

  void _replaceOptimisticAiResponse(String text) {
    if (text.isEmpty || isClosed) return;
    final events = [...state.events];
    final idx = events.lastIndexWhere((e) => e.isOptimistic);
    if (idx < 0) return;
    events[idx] = events[idx].copyWith(aiResponse: text);
    emit(state.copyWith(events: events));
  }

  void _queueReplayText(String eventId, String chunk) {
    if (chunk.isEmpty) return;
    _replayBuffer += chunk;
    if (_replayRevealTimer != null) return;
    _replayRevealTimer = Timer.periodic(_streamRevealInterval, (_) {
      final events = [...state.events];
      final idx = events.indexWhere((e) => e.id == eventId);
      if (idx < 0) {
        _replayRevealTimer?.cancel();
        _replayRevealTimer = null;
        return;
      }

      final current = events[idx].aiResponse ?? '';
      if (current.length >= _replayBuffer.length) {
        _replayRevealTimer?.cancel();
        _replayRevealTimer = null;
        return;
      }

      final remaining = _replayBuffer.length - current.length;
      final step = remaining <= 18
          ? remaining
          : (remaining / 3).ceil().clamp(8, 36);
      events[idx] = events[idx].copyWith(
        aiResponse: _replayBuffer.substring(0, current.length + step),
      );
      emit(state.copyWith(events: events));
    });
  }

  void _finishReplayReveal(String eventId, String narrative) {
    _replayRevealTimer?.cancel();
    _replayRevealTimer = null;
    _replayBuffer = narrative;
    final events = [...state.events];
    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx >= 0) {
      events[idx] = events[idx].copyWith(aiResponse: narrative);
      emit(state.copyWith(events: events));
    }
  }

  /// Clear all in-flight replay bookkeeping (success path).
  void _endReplay() {
    _replayWatchdog?.cancel();
    _replayWatchdog = null;
    _replayRevealTimer?.cancel();
    _replayRevealTimer = null;
    _replayEventId = null;
    _replayBuffer = '';
    _replayOriginalResponse = null;
    if (state.replayingEventId != null) {
      emit(state.copyWith(replayingEventId: null));
    }
  }

  /// Failure path: put the turn's original prose back, surface a message, and
  /// release the loader.
  void _restoreReplayedEvent(String message) {
    final id = _replayEventId;
    final original = _replayOriginalResponse;
    final events = [...state.events];
    if (id != null && original != null) {
      final idx = events.indexWhere((e) => e.id == id);
      if (idx >= 0) events[idx] = events[idx].copyWith(aiResponse: original);
    }
    _replayWatchdog?.cancel();
    _replayWatchdog = null;
    _replayRevealTimer?.cancel();
    _replayRevealTimer = null;
    _replayEventId = null;
    _replayBuffer = '';
    _replayOriginalResponse = null;
    emit(
      state.copyWith(
        events: events,
        isGenerating: false,
        replayingEventId: null,
        error: message,
      ),
    );
  }

  /// Browse to a replay variant. This is LOCAL ONLY — it previews the variant
  /// and remembers it as pending; the choice is committed as canonical when the
  /// player next acts (see [_flushPendingVariant]).
  void selectReplayVariant(GameEvent event, int index) {
    if (state.isGenerating || state.replayingEventId != null) return;
    if (index < 0 || index >= event.replayVariants.length) return;

    _pendingVariantEventId = event.id;
    _pendingVariantIndex = index;

    final next = [...state.events];
    final idx = next.indexWhere((e) => e.id == event.id);
    if (idx >= 0) {
      next[idx] = _showVariant(next[idx], event.replayVariants[index], index);
    }
    emit(state.copyWith(events: next, error: null));
    _trackStoryAction('pick_variant');
  }

  GameEvent _showVariant(GameEvent event, ReplayVariant variant, int index) {
    _rememberSpokenLines(event);
    return event.copyWith(
      aiResponse: variant.narrative,
      modelUsed: variant.modelUsed,
      selectedReplayIndex: index,
      // Show the browsed variant's OWN chips + presence + underline mentions
      // (all stored per variant) so the preview is internally consistent.
      choices: variant.choices,
      presentCharacters: variant.presentCharacters,
      trackableMentions: variant.trackableMentions,
      spokenLines: _spokenLinesOfVersion[variant.narrative] ?? const [],
    );
  }

  void _rememberSpokenLines(GameEvent event) {
    final prose = event.aiResponse;
    if (prose == null || event.spokenLines.isEmpty) return;
    _spokenLinesOfVersion[prose] = event.spokenLines;
  }

  /// A reload carries the server's pick. Keep showing the version the player
  /// had browsed to, or forget it when that turn is no longer the latest, so
  /// what is committed next is always what is on screen.
  void _keepBrowsedVariant(List<GameEvent> events) {
    final index = _pendingVariantIndex;
    if (index == null) return;
    final latest = events.isEmpty ? null : events.last;
    if (latest == null ||
        latest.id != _pendingVariantEventId ||
        index >= latest.replayVariants.length) {
      _clearPendingVariant();
      return;
    }
    events[events.length - 1] = _showVariant(
      latest,
      latest.replayVariants[index],
      index,
    );
  }

  void _clearPendingVariant() {
    _pendingVariantEventId = null;
    _pendingVariantIndex = null;
  }

  /// Commit a pending variant selection to the backend so the chosen prose
  /// becomes the canonical turn the next generation reads as history. Awaited
  /// before dispatching the next turn so there is no read-after-write race.
  Future<void> _flushPendingVariant() async {
    final id = _pendingVariantEventId;
    final index = _pendingVariantIndex;
    _clearPendingVariant();
    if (id == null || index == null) return;
    try {
      final updated = await ChronicleRepository.selectReplayVariant(id, index);
      final next = [...state.events];
      final idx = next.indexWhere((e) => e.id == id);
      if (idx >= 0) next[idx] = updated;
      await LocalDb.insertEvent(_stripTempMedia(updated));
      emit(state.copyWith(events: next));
    } catch (_) {
      // Non-fatal: the locally-previewed variant still shows; selection simply
      // wasn't persisted. Surfacing an error here would block the next turn.
    }
  }

  @override
  Future<void> close() async {
    final listener = _sessionListener;
    if (listener != null) AuthService.sessionEpoch.removeListener(listener);
    _sessionListener = null;
    _replayWatchdog?.cancel();
    _reconciliationTimer?.cancel();
    _reconciliationTimer = null;
    _clearGenerationTimers();
    _settlingWatchdog?.cancel();
    _replayRevealTimer?.cancel();
    await _ackSub.cancel();
    await _generationSub.cancel();
    await _generationStartedSub.cancel();
    await _deltaSub.cancel();
    await _streamEndSub.cancel();
    await _choicesReadySub.cancel();
    await _retryingSub.cancel();
    await _generationResetSub.cancel();
    await _memorySub.cancel();
    await _errorSub.cancel();
    _verifyTimer?.cancel();
    await _connectionSub.cancel();
    await _instanceSub.cancel();
    await _characterCodexSub.cancel();
    await _replayDeltaSub.cancel();
    await _replayCompleteSub.cancel();
    await _milestoneSub.cancel();
    await _spokenLinesSub.cancel();
    await _mediaReadySub.cancel();
    await _mediaUnseenSub.cancel();
    await _mediaFailedSub.cancel();
    await _ws.disconnect();
    _clearHeldSpokenLines();
    audioController.removeListener(_onAudioChanged);
    await super.close();
  }

  Future<void> _checkMediaUsage() async {
    try {
      final usage = await _mediaRepo.getUsage();
      emit(state.copyWith(isMediaAvailable: usage != null));
    } catch (_) {
      emit(state.copyWith(isMediaAvailable: false));
    }
  }

  Future<void> playVoiceLine(String eventId, String lineId) async {
    final lineKey = '$eventId:$lineId';
    if (state.unvoiceableLines.contains(lineKey)) {
      return;
    }

    if (audioController.isLinePlaying(eventId, lineId)) {
      await audioController.stop();
      emit(
        state.copyWith(
          playingVoiceEventId: null,
          playingVoiceLineId: null,
          loadingVoiceEventId: null,
          loadingVoiceLineId: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        loadingVoiceEventId: eventId,
        loadingVoiceLineId: lineId,
      ),
    );
    audioController.setLoading(eventId, lineId);

    try {
      final res = await _mediaRepo.requestVoice(
        instanceId: instanceId,
        eventId: eventId,
        lineId: lineId,
      );

      if (res.isReady) {
        // Clear loading before playing: play() resolves only when the line
        // ends, and the playing ids follow the controller (_onAudioChanged).
        emit(
          state.copyWith(
            loadingVoiceEventId: null,
            loadingVoiceLineId: null,
          ),
        );
        _trackStoryAction('voice_played');
        await audioController.play(
          eventId: eventId,
          lineId: lineId,
          url: res.url!,
        );
      }
    } on MediaUnvoiceableException {
      HapticFeedback.lightImpact();
      final updated = Set<String>.from(state.unvoiceableLines)..add(lineKey);
      audioController.setLoading(null, null);
      emit(
        state.copyWith(
          unvoiceableLines: updated,
          loadingVoiceEventId: null,
          loadingVoiceLineId: null,
        ),
      );
    } on MediaRestingException catch (e) {
      audioController.setLoading(null, null);
      emit(
        state.copyWith(
          mediaNotice: _nextMediaNotice(e.restingCopy, NoticeTone.info),
          loadingVoiceEventId: null,
          loadingVoiceLineId: null,
        ),
      );
    } catch (_) {
      audioController.setLoading(null, null);
      emit(
        state.copyWith(
          mediaNotice: _nextMediaNotice(
            _mediaFailureCopy('voice'),
            NoticeTone.error,
          ),
          loadingVoiceEventId: null,
          loadingVoiceLineId: null,
        ),
      );
    }
  }

  Future<void> stopVoicePlayback() async {
    await audioController.stop();
    emit(
      state.copyWith(
        playingVoiceEventId: null,
        playingVoiceLineId: null,
        loadingVoiceEventId: null,
        loadingVoiceLineId: null,
      ),
    );
  }

  Future<void> requestPicture(String eventId) {
    return _requestTurnMedia(
      eventId,
      kind: MediaKind.picture,
      request: () => _mediaRepo.requestPicture(
        instanceId: instanceId,
        eventId: eventId,
      ),
    );
  }

  Future<void> requestVideo(String eventId, String lineId) {
    return _requestTurnMedia(
      eventId,
      kind: MediaKind.video,
      lineId: lineId,
      request: () => _mediaRepo.requestVideo(
        instanceId: instanceId,
        eventId: eventId,
        lineId: lineId,
      ),
    );
  }

  Future<void> requestTurnVideo(String eventId) {
    return _requestTurnMedia(
      eventId,
      kind: MediaKind.video,
      request: () => _mediaRepo.requestTurnVideo(
        instanceId: instanceId,
        eventId: eventId,
      ),
    );
  }

  /// Puts a queued placeholder under [eventId] at once, then swaps it for the
  /// server's answer; a refusal removes it again and explains why.
  Future<void> _requestTurnMedia(
    String eventId, {
    required MediaKind kind,
    String? lineId,
    required Future<MediaRequestResponse> Function() request,
  }) async {
    final tempPrefix = kind == MediaKind.picture ? 'temp_pic' : 'temp_vid';
    final tempId = '${tempPrefix}_${DateTime.now().millisecondsSinceEpoch}';
    final placeholder = TurnMedia(
      mediaId: tempId,
      kind: kind,
      status: MediaStatus.queued,
      lineId: lineId,
    );

    final events = [...state.events];
    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx >= 0) {
      final ev = events[idx];
      events[idx] = ev.copyWith(media: [...ev.media, placeholder]);
      emit(state.copyWith(events: events));
    }

    try {
      final res = await request();

      final nextEvents = [...state.events];
      final nIdx = nextEvents.indexWhere((e) => e.id == eventId);
      if (nIdx >= 0) {
        final ev = nextEvents[nIdx];
        final mediaList = [...ev.media];
        final pIdx = mediaList.indexWhere((m) => m.mediaId == tempId);
        if (pIdx >= 0) {
          mediaList[pIdx] = TurnMedia(
            mediaId: res.mediaId ?? tempId,
            kind: kind,
            status: res.isReady ? MediaStatus.ready : MediaStatus.queued,
            url: res.isReady ? res.url : null,
            lineId: lineId,
            // A film the player just asked for plays once, muted, on arrival.
            justRequested: res.isReady && kind == MediaKind.video,
          );
          nextEvents[nIdx] = ev.copyWith(media: mediaList);
          LocalDb.insertEvent(_stripTempMedia(nextEvents[nIdx])).ignore();
          emit(state.copyWith(events: nextEvents));
        }
      }
    } on MediaRestingException catch (e) {
      _removeTempMedia(
        eventId,
        tempId,
        _nextMediaNotice(e.restingCopy, NoticeTone.info),
      );
    } catch (_) {
      _removeTempMedia(
        eventId,
        tempId,
        _nextMediaNotice(_mediaFailureCopy(kind.name), NoticeTone.error),
      );
    }
  }

  void _removeTempMedia(String eventId, String tempId, MediaNotice notice) {
    emit(
      state.copyWith(
        events: _eventsWithoutMedia(eventId, tempId, persist: false),
        mediaNotice: notice,
      ),
    );
  }

  static GameEvent _stripTempMedia(GameEvent event) {
    if (!event.media.any((m) => m.mediaId.startsWith('temp_'))) {
      return event;
    }
    return event.copyWith(
      media: event.media.where((m) => !m.mediaId.startsWith('temp_')).toList(),
    );
  }

  @visibleForTesting
  static GameEvent stripTempMedia(GameEvent event) => _stripTempMedia(event);

  /// The playing line mirrors the controller, so a line that ends on its
  /// own (or is buffering) is never shown as playing.
  void _onAudioChanged() {
    if (isClosed) return;
    final playing = audioController.isPlaying;
    final eventId = playing ? audioController.activeEventId : null;
    final lineId = playing ? audioController.activeLineId : null;
    if (eventId == state.playingVoiceEventId &&
        lineId == state.playingVoiceLineId) {
      return;
    }
    emit(
      state.copyWith(
        playingVoiceEventId: eventId,
        playingVoiceLineId: lineId,
      ),
    );
  }
}

/// Which turn a socket frame belongs to while two can overlap.
enum _FrameOwner { active, settling, none }
