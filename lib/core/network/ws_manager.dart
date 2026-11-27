import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/env.dart';

class WsManager {
  static final WsManager _instance = WsManager._internal();
  factory WsManager() => _instance;
  WsManager._internal()
    : _openSocket = WebSocketChannel.connect,
      _watchConnectivity = true,
      _now = DateTime.now;

  /// A manager with its own socket factory and no connectivity plugin.
  @visibleForTesting
  WsManager.forTest(
    WebSocketChannel Function(Uri uri) openSocket, {
    DateTime Function()? now,
  }) : _openSocket = openSocket,
       _watchConnectivity = false,
       _now = now ?? DateTime.now;

  final DateTime Function() _now;

  final WebSocketChannel Function(Uri uri) _openSocket;
  final bool _watchConnectivity;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _socketSub;
  String? _token;
  bool _isConnected = false;
  bool _awaitingHandshake = false;
  bool _userInitiatedDisconnect = false;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 10;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  /// Bumped when replacing the socket so stale [onDone]/[onError] never reconnect.
  int _connectionEpoch = 0;

  final _generationDeltaController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _generationStartedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _generationCompleteController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _generationStreamEndController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// The narrator's choices, parsed from the streamed tail and delivered the moment
  /// the prose settles — ahead of generation_complete (which waits on post-prose
  /// bookkeeping). Lets the chips appear with the story instead of after the wait.
  final _choicesReadyController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// The server accepted a send and names its turn (`jobId`). Every later frame
  /// of that turn carries the same id, which is how two overlapping turns of one
  /// save are told apart.
  final _ackController = StreamController<Map<String, dynamic>>.broadcast();

  /// A turn hit a transient failure and is being retried — the stream is still
  /// coming. Lets the UI keep the loader up (with a hint) instead of a dead end.
  final _generationRetryingController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// The server discarded a partial narrator stream. The next retry must start
  /// with a fresh optimistic bubble rather than append to a cut-off fragment.
  final _generationResetController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _memoriesCuratedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _errorController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionStateController = StreamController<bool>.broadcast();
  final _instanceLoadedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _characterCodexUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _replayDeltaController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _replayCompleteController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// A backend world-projection (bonds/threads/recap/places/calendar/codex/...)
  /// changed for an instance — the Chronicle tabs derived from it are now stale.
  final _worldProjectionUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _milestoneUnlockedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _spokenLinesController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _selfieStartedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _mediaReadyController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _mediaUnseenController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _mediaFailedController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Lines of a group chat reply, whole and timed, ahead of the turn's
  /// completion. Only the group chat feature listens.
  final _groupLinesController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// What the player could say next, after a saved reply. Group chat only.
  final _groupIdeasController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// A new notification for this player: `{ item, unread }`. The app-wide
  /// notifications list listens.
  final _notificationController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Fired when the server reports this account was deleted (e.g. from another
  /// device). A live session must drop to the auth screen rather than keep
  /// running against a dead account until the next request 401s.
  final _accountDeletedController = StreamController<void>.broadcast();

  Stream<Map<String, dynamic>> get onGenerationDelta =>
      _generationDeltaController.stream;
  Stream<Map<String, dynamic>> get onGenerationStarted =>
      _generationStartedController.stream;
  Stream<Map<String, dynamic>> get onGenerationComplete =>
      _generationCompleteController.stream;
  Stream<Map<String, dynamic>> get onGenerationStreamEnd =>
      _generationStreamEndController.stream;
  Stream<Map<String, dynamic>> get onChoicesReady =>
      _choicesReadyController.stream;
  Stream<Map<String, dynamic>> get onAck => _ackController.stream;
  Stream<Map<String, dynamic>> get onGenerationRetrying =>
      _generationRetryingController.stream;
  Stream<Map<String, dynamic>> get onGenerationReset =>
      _generationResetController.stream;
  Stream<Map<String, dynamic>> get onMemoriesCurated =>
      _memoriesCuratedController.stream;
  Stream<Map<String, dynamic>> get onError => _errorController.stream;
  Stream<void> get onAccountDeleted => _accountDeletedController.stream;
  Stream<bool> get onConnectionState => _connectionStateController.stream;
  Stream<Map<String, dynamic>> get onInstanceLoaded =>
      _instanceLoadedController.stream;
  Stream<Map<String, dynamic>> get onCharacterCodexUpdated =>
      _characterCodexUpdatedController.stream;
  Stream<Map<String, dynamic>> get onReplayDelta =>
      _replayDeltaController.stream;
  Stream<Map<String, dynamic>> get onReplayComplete =>
      _replayCompleteController.stream;
  Stream<Map<String, dynamic>> get onWorldProjectionUpdated =>
      _worldProjectionUpdatedController.stream;
  Stream<Map<String, dynamic>> get onMilestoneUnlocked =>
      _milestoneUnlockedController.stream;
  Stream<Map<String, dynamic>> get onSpokenLines =>
      _spokenLinesController.stream;
  Stream<Map<String, dynamic>> get onSelfieStarted =>
      _selfieStartedController.stream;
  Stream<Map<String, dynamic>> get onMediaReady => _mediaReadyController.stream;
  Stream<Map<String, dynamic>> get onMediaUnseen =>
      _mediaUnseenController.stream;
  Stream<Map<String, dynamic>> get onMediaFailed =>
      _mediaFailedController.stream;
  Stream<Map<String, dynamic>> get onGroupLines => _groupLinesController.stream;
  Stream<Map<String, dynamic>> get onGroupIdeas => _groupIdeasController.stream;
  Stream<Map<String, dynamic>> get onNotification =>
      _notificationController.stream;

  bool get isConnected => _isConnected;

  final List<Map<String, dynamic>> _offlineQueue = [];

  /// Connect to the play WebSocket.
  ///
  /// [force] — close any existing socket and open a new one (use when entering
  /// play so re-entry is never stuck on a stale half-open channel).
  Future<void> connect(String token, {bool force = false}) async {
    if (token.isEmpty) return;
    if (!force && _token == token && _isConnected && _channel != null) return;

    if (force) _offlineQueue.clear();

    _userInitiatedDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    final hadSocket = _channel != null;
    await _closeChannelOnly(notifyDisconnected: hadSocket && _isConnected);

    _token = token;
    _reconnectAttempts = 0;
    await _openChannel();

    if (_watchConnectivity) {
      _connectivitySub ??= Connectivity().onConnectivityChanged.listen((
        result,
      ) {
        if (result.isEmpty || result.first == ConnectivityResult.none) return;
        _reconnectNow();
      });
    }
  }

  /// Reconnect right now, whatever the attempt count says. Used when the app
  /// comes back to the front, the network returns, or a send finds the socket
  /// given up on: the only time the retry cap may not decide.
  void _reconnectNow() {
    if (_userInitiatedDisconnect || _token == null) return;
    if (_isConnected && _channel != null) return;
    // A handshake in progress is already the reconnect; opening another would
    // only restart it.
    if (_channel != null && _awaitingHandshake) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    unawaited(_openChannel());
  }

  DateTime? _awaySince;
  Timer? _probeTimer;
  bool _probeAnswered = false;
  static const _probeAfterAway = Duration(seconds: 20);
  static const _probeWait = Duration(seconds: 5);

  /// After a long time away the socket may be half-open: [_isConnected] true
  /// over a dead connection. Ask it something; any frame back means it lives,
  /// silence for [_probeWait] means it does not, so replace it.
  void _probeAfterReturn() {
    if (!_isConnected || _channel == null) return;
    _probeAnswered = false;
    try {
      _channel!.sink.add(jsonEncode({'action': 'ping'}));
    } catch (_) {
      _onDisconnected();
      return;
    }
    final epoch = _connectionEpoch;
    _probeTimer?.cancel();
    _probeTimer = Timer(_probeWait, () {
      if (_probeAnswered || epoch != _connectionEpoch || !_isConnected) return;
      unawaited(_replaceDeadSocket());
    });
  }

  /// Tells listeners the connection dropped (so they catch up on what it
  /// missed), then opens a fresh one.
  Future<void> _replaceDeadSocket() async {
    if (_userInitiatedDisconnect || _token == null) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    await _closeChannelOnly(notifyDisconnected: true);
    await _openChannel();
  }

  Uri _playWsUri(String token) {
    final base = AppConfig.wsBaseUrl.replaceAll(RegExp(r'/$'), '');
    return Uri.parse(
      '$base/ws/play',
    ).replace(queryParameters: {'token': token});
  }

  Future<void> _closeChannelOnly({required bool notifyDisconnected}) async {
    _pingTimer?.cancel();
    _pingTimer = null;
    _probeTimer?.cancel();
    _probeTimer = null;
    // Cancelling stops delivery at once; the returned future is not needed.
    unawaited(_socketSub?.cancel());
    _socketSub = null;

    final ch = _channel;
    _channel = null;
    _awaitingHandshake = false;

    final wasConnected = _isConnected;
    _isConnected = false;

    if (notifyDisconnected && wasConnected) {
      _connectionStateController.add(false);
    }

    if (ch != null) {
      try {
        await ch.sink.close();
      } catch (_) {}
    }
  }

  Future<void> _openChannel() async {
    if (_token == null || _userInitiatedDisconnect) return;

    await _closeChannelOnly(notifyDisconnected: false);

    try {
      final uri = _playWsUri(_token!);
      final channel = _openSocket(uri);
      _channel = channel;
      _awaitingHandshake = true;

      final epoch = ++_connectionEpoch;
      _socketSub = channel.stream.listen(
        _onMessage,
        onDone: () {
          if (epoch != _connectionEpoch) return;
          _onDisconnected();
        },
        onError: (_, __) {
          if (epoch != _connectionEpoch) return;
          _onDisconnected();
        },
        cancelOnError: true,
      );

      // Do not set [_isConnected] / flush queue until server sends [connected].
    } catch (_) {
      _channel = null;
      _awaitingHandshake = false;
      if (!_userInitiatedDisconnect) {
        _connectionStateController.add(false);
        _scheduleReconnect();
      }
    }
  }

  void _onMessage(dynamic data) {
    _probeAnswered = true;
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    switch (msg['type']) {
      case 'connected':
        if (_awaitingHandshake) {
          _awaitingHandshake = false;
          _isConnected = true;
          _reconnectAttempts = 0;
          _connectionStateController.add(true);
          _pingTimer?.cancel();
          _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
            if (_isConnected) send({'action': 'ping'});
          });
          _flushOfflineQueue();
          // A fresh socket counts as in front; one opened while the app is
          // in the background must say so, or replies land unannounced.
          if (!_foreground) _sendPresence();
        }
        break;
      case 'generation_delta':
        _generationDeltaController.add(msg);
        break;
      case 'generation_started':
        _generationStartedController.add(msg);
        break;
      case 'generation_complete':
        _generationCompleteController.add(msg);
        break;
      case 'generation_stream_end':
        _generationStreamEndController.add(msg);
        break;
      case 'choices_ready':
        _choicesReadyController.add(msg);
        break;
      case 'generation_retrying':
        _generationRetryingController.add(msg);
        break;
      case 'generation_reset':
        _generationResetController.add(msg);
        break;
      case 'memories_curated':
        _memoriesCuratedController.add(msg);
        break;
      case 'generation_failed':
      case 'error':
        _errorController.add(msg);
        break;
      // Server-side message-schema rejection. Surface it as an error so the UI
      // recovers (resets any in-flight loader) instead of waiting/timing out.
      case 'validation':
        _errorController.add({
          ...msg,
          'message': "That action couldn't be processed. Please try again.",
        });
        break;
      case 'instance_loaded':
        _instanceLoadedController.add(msg);
        break;
      case 'character_codex_updated':
        _characterCodexUpdatedController.add(msg);
        break;
      case 'replay_delta':
        _replayDeltaController.add(msg);
        break;
      case 'replay_complete':
        _replayCompleteController.add(msg);
        break;
      case 'world_projection_updated':
        _worldProjectionUpdatedController.add(msg);
        break;
      case 'milestone_unlocked':
        _milestoneUnlockedController.add(msg);
        break;
      case 'spoken_lines':
        _spokenLinesController.add(msg);
        break;
      case 'selfie_started':
        _selfieStartedController.add(msg);
        break;
      case 'media_ready':
        _mediaReadyController.add(msg);
        break;
      case 'media_unseen':
        _mediaUnseenController.add(msg);
        break;
      case 'media_failed':
        _mediaFailedController.add(msg);
        break;
      case 'group_lines':
        _groupLinesController.add(msg);
        break;
      case 'group_ideas':
        _groupIdeasController.add(msg);
        break;
      case 'notification':
        _notificationController.add(msg);
        break;
      case 'account_deleted':
        _accountDeletedController.add(null);
        break;
      case 'ack':
        _ackController.add(msg);
        break;
      case 'pong':
        break;
      default:
        // Unknown / future frame — don't silently swallow it; surface for
        // visibility so a new server frame isn't invisibly dropped.
        debugPrint('[ws] unhandled frame type: ${msg['type']}');
    }
  }

  void _onDisconnected() {
    _pingTimer?.cancel();
    _pingTimer = null;
    _probeTimer?.cancel();
    _probeTimer = null;
    _awaitingHandshake = false;
    final was = _isConnected;
    _isConnected = false;
    _channel = null;
    unawaited(_socketSub?.cancel());
    _socketSub = null;

    if (was) {
      _connectionStateController.add(false);
    }

    if (!_userInitiatedDisconnect && _token != null) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_userInitiatedDisconnect || _token == null) return;
    // Away, retries only burn the cap (and the battery). Coming back to the
    // front reconnects at once ([setForeground]).
    if (!_foreground) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectTimer?.cancel();
    final delay = Duration(
      seconds: (2 * (_reconnectAttempts + 1)).clamp(2, 30),
    );
    _reconnectTimer = Timer(delay, () {
      _reconnectAttempts++;
      unawaited(_openChannel());
    });
  }

  bool _foreground = true;

  /// The app moved to the background or back. A backgrounded socket is not
  /// watching its story, so a reply that finishes meanwhile is announced.
  /// Never queued and never an error: offline, the next handshake carries it.
  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    if (!foreground) {
      // A retry pending from before the app left would run unwatched.
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _awaySince = _now();
    }
    _sendPresence();
    if (foreground) {
      final away = _awaySince == null
          ? Duration.zero
          : _now().difference(_awaySince!);
      _awaySince = null;
      _reconnectNow();
      if (away >= _probeAfterAway) _probeAfterReturn();
    }
  }

  /// Maps the app lifecycle to presence. `inactive` is the notification shade
  /// or a system dialog over a story still in view, so it changes nothing.
  void applyLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        setForeground(true);
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        setForeground(false);
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _sendPresence() {
    if (!_isConnected || _channel == null) return;
    try {
      _channel!.sink.add(
        jsonEncode({'type': 'presence', 'foreground': _foreground}),
      );
    } catch (_) {
      _onDisconnected();
    }
  }

  void send(Map<String, dynamic> message) {
    if (_isConnected && _channel != null) {
      try {
        _channel!.sink.add(jsonEncode(message));
      } catch (_) {
        _onDisconnected();
      }
      return;
    }
    // Offline. Only actions that are SAFE to replay after a reconnect may be
    // queued. A generation-triggering action (chat/continue/replay)
    // must NOT be blindly re-sent: if the pre-drop send already reached the
    // server, replaying it on reconnect double-posts the turn. Drop it and
    // surface, so the player resends once reconnected (the optimistic turn is
    // torn down by the error handler). `load_instance` is an idempotent
    // reconcile, safe to queue; `ping` and `draft` are pointless offline, dropped silently.
    // A send after the retries gave up starts the cycle again.
    if (_channel == null &&
        !(_reconnectTimer?.isActive ?? false) &&
        _reconnectAttempts >= _maxReconnectAttempts) {
      _reconnectNow();
    }
    final action = message['action']?.toString() ?? '';
    if (action == 'load_instance') {
      _offlineQueue.add(message);
    } else if (action != 'ping' && action != 'draft') {
      _errorController.add({
        'message':
            "You're offline — that didn't send. Reconnect and try again.",
      });
    }
  }

  void _flushOfflineQueue() {
    while (_offlineQueue.isNotEmpty && _isConnected && _channel != null) {
      try {
        _channel!.sink.add(jsonEncode(_offlineQueue.removeAt(0)));
      } catch (_) {
        _onDisconnected();
        break;
      }
    }
  }

  void sendChatMessage(String instanceId, String message) {
    send({
      'action': 'chat',
      'instance_id': instanceId,
      'payload': {'message': message},
    });
  }

  /// The player's unsent text, sent while they pause so the server can check
  /// it ahead of time. Never answered, never queued, never an error offline.
  void sendDraft(String instanceId, String text) {
    send({
      'action': 'draft',
      'instance_id': instanceId,
      'payload': {'text': text},
    });
  }

  void loadInstance(String instanceId) {
    send({'action': 'load_instance', 'instance_id': instanceId});
  }

  /// Ask the world to advance the story on its own (no player input).
  /// [advance] turns the quiet continue into a time skip — one of
  /// 'hours' | 'day' | 'days' | 'season'.
  void sendContinue(String instanceId, {String? advance}) {
    send({
      'action': 'continue',
      'instance_id': instanceId,
      if (advance != null) 'payload': {'advance': advance},
    });
  }

  /// Submit a player-confirmed world-state action. Unlike a chat message, this
  /// payload is structured and server-validated before narration begins.
  void sendWorldAction(String instanceId, Map<String, dynamic> payload) {
    send({
      'action': 'world_action',
      'instance_id': instanceId,
      'payload': payload,
    });
  }

  /// Request a streaming alternative response for an existing turn.
  void sendReplay(String instanceId, String eventId) {
    send({'action': 'replay', 'instance_id': instanceId, 'event_id': eventId});
  }

  Future<void> disconnect({bool clearToken = false}) async {
    _userInitiatedDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _offlineQueue.clear();
    final had = _isConnected;
    await _closeChannelOnly(notifyDisconnected: had);
    if (clearToken) _token = null;
  }

  void dispose() {
    _connectivitySub?.cancel();
    _generationDeltaController.close();
    _generationStartedController.close();
    _generationCompleteController.close();
    _generationStreamEndController.close();
    _choicesReadyController.close();
    _ackController.close();
    _generationRetryingController.close();
    _generationResetController.close();
    _memoriesCuratedController.close();
    _errorController.close();
    _connectionStateController.close();
    _instanceLoadedController.close();
    _characterCodexUpdatedController.close();
    _replayDeltaController.close();
    _replayCompleteController.close();
    _worldProjectionUpdatedController.close();
    _milestoneUnlockedController.close();
    _spokenLinesController.close();
    _selfieStartedController.close();
    _mediaReadyController.close();
    _mediaUnseenController.close();
    _mediaFailedController.close();
    _groupLinesController.close();
    _groupIdeasController.close();
  }
}
