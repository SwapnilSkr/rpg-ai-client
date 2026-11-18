import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import '../telemetry/telemetry.dart';
import 'rating_prompt_policy.dart';
import 'rating_prompt_store.dart';

export 'rating_prompt_policy.dart';
export 'rating_prompt_store.dart';

/// Minimal interface over Google Play in-app review operations.
abstract class RatingReviewClient {
  Future<bool> isAvailable();
  Future<void> requestReview();
}

/// Default implementation wrapping `in_app_review`.
class InAppReviewClient implements RatingReviewClient {
  final InAppReview _plugin;

  InAppReviewClient([InAppReview? plugin])
    : _plugin = plugin ?? InAppReview.instance;

  @override
  Future<bool> isAvailable() => _plugin.isAvailable();

  @override
  Future<void> requestReview() => _plugin.requestReview();
}

/// Starts [callback] after [delay]; injectable so tests can fire it by hand.
typedef RatingTimerFactory = Timer Function(
  Duration delay,
  void Function() callback,
);

/// Service managing when to request in-app review from Google Play.
///
/// Asks at a high point: once the install is eligible (6 turns, clean streak
/// of 3) a payoff moment ([RatingTrigger]) starts a short delay, and the gate
/// is checked again when it ends. At most two tries per install, 30 days
/// apart, never in the first two minutes after the app is opened.
class RatingPrompt {
  /// Wait between a payoff moment and the ask; a setback or the app leaving
  /// the front cancels it.
  static const Duration payoffDelay = Duration(seconds: 3);

  final RatingPromptStore _store;
  final RatingPromptPolicy _policy;
  final RatingReviewClient _client;
  final DateTime Function() _now;
  final RatingTimerFactory _timerFactory;

  static final RatingPrompt instance = RatingPrompt();

  RatingPrompt({
    RatingPromptStore? store,
    RatingPromptPolicy? policy,
    RatingReviewClient? client,
    DateTime Function()? now,
    RatingTimerFactory? timerFactory,
  }) : _store = store ?? const RatingPromptStore(),
       _policy = policy ?? const RatingPromptPolicy(),
       _client = client ?? InAppReviewClient(),
       _now = now ?? DateTime.now,
       _timerFactory = timerFactory ?? Timer.new {
    _sessionStartedAt = _now();
  }

  late DateTime _sessionStartedAt;
  bool _wasBackgrounded = false;
  bool _inForeground = true;
  Timer? _pending;
  AppLifecycleListener? _lifecycle;

  Future<void> _opQueue = Future.value();

  /// Serializes operations in a simple in-flight Future chain so rapid turns
  /// cannot both pass the gate concurrently.
  Future<void> _synchronized(Future<void> Function() action) {
    final prev = _opQueue;
    final nextCompleter = Completer<void>();
    _opQueue = nextCompleter.future;

    return prev.catchError((_) {}).then((_) => action()).whenComplete(() {
      nextCompleter.complete();
    });
  }

  /// Marks the app as just opened and follows it to the background, so the
  /// quiet period counts from process start and from every return. Called once
  /// at startup.
  void attachLifecycle() {
    _sessionStartedAt = _now();
    _lifecycle ??= AppLifecycleListener(onStateChange: handleLifecycle);
  }

  @visibleForTesting
  void handleLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _inForeground = true;
        // Coming back from the background counts as opening the app.
        if (_wasBackgrounded) {
          _wasBackgrounded = false;
          _sessionStartedAt = _now();
        }
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _inForeground = false;
        _wasBackgrounded = true;
        _cancelPending('app left the front');
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _cancelPending(String why) {
    if (_pending == null) return;
    _pending!.cancel();
    _pending = null;
    debugPrint('[rating] Pending ask cancelled: $why');
  }

  /// Reads the stored state, restarting a legacy "already asked" install's
  /// cooldown from now when it never recorded when.
  Future<RatingPromptState> _load() async {
    var state = await _store.read();
    if (state.attempts >= 1 && state.lastAttemptAt == null) {
      state = state.copyWith(lastAttemptAt: _now());
      await _store.write(state);
    }
    return state;
  }

  /// Records a successful story turn and, from the fallback turn count on,
  /// treats it as a payoff moment.
  Future<void> recordSuccessfulTurn() => _synchronized(() async {
    final currentState = await _load();
    final nextState = currentState.copyWith(
      successfulTurns: currentState.successfulTurns + 1,
      cleanStreak: currentState.cleanStreak + 1,
    );
    await _store.write(nextState);
    debugPrint(
      '[rating] Turn recorded: successfulTurns=${nextState.successfulTurns}, '
      'cleanStreak=${nextState.cleanStreak}',
    );
    _consider(nextState, RatingTrigger.turns);
  });

  /// A payoff moment the player enjoyed happened (a new Lore Tome entry, a
  /// picture shown, a voice line played to the end). Starts the delayed ask
  /// when the install is eligible.
  Future<void> notePayoff(RatingTrigger trigger) => _synchronized(() async {
    _consider(await _load(), trigger);
  });

  void _consider(RatingPromptState state, RatingTrigger trigger) {
    if (_pending != null || !_inForeground) return;
    final blocker = _policy.blocker(
      state,
      _now(),
      sessionStartedAt: _sessionStartedAt,
      trigger: trigger,
    );
    debugPrint('[rating] ${trigger.name} trigger: ${blocker ?? 'eligible'}');
    if (blocker != null) return;
    _pending = _timerFactory(payoffDelay, () {
      _pending = null;
      unawaited(_ask(trigger));
    });
  }

  /// The delay ended: check the gate again against the latest state, then ask.
  Future<void> _ask(RatingTrigger trigger) => _synchronized(() async {
    if (!_inForeground) return;
    var state = await _load();
    final currentTime = _now();
    final blocker = _policy.blocker(
      state,
      currentTime,
      sessionStartedAt: _sessionStartedAt,
      trigger: trigger,
    );
    debugPrint('[rating] Gate re-check: ${blocker ?? 'eligible'}');
    if (blocker != null) return;

    // Record the attempt timestamp immediately. Even if the plugin reports
    // unavailable or throws, this attempt starts the 30-day cooldown.
    state = state.copyWith(lastAttemptAt: currentTime);
    await _store.write(state);
    debugPrint('[rating] Attempt recorded at $currentTime');

    try {
      final available = await _client.isAvailable();
      debugPrint('[rating] Review availability: $available');

      if (available) {
        final attempt = state.attempts + 1;
        Telemetry.instance.track('review_prompt_shown', {
          'trigger': trigger.name,
          'attempt': attempt,
        });
        await _client.requestReview();
        state = state.copyWith(attempts: attempt);
        await _store.write(state);
        debugPrint('[rating] Review requested; attempts=$attempt');
      } else {
        debugPrint('[rating] In-app review unavailable; cooldown active');
      }
    } catch (e) {
      debugPrint('[rating] Review request failed: $e; cooldown active');
    }
  });

  /// Records a setback (error, resting, refund, or paywall), resetting the
  /// clean streak and cancelling an ask waiting out its delay.
  Future<void> recordSetback() {
    _cancelPending('setback');
    return _synchronized(() async {
      final currentState = await _load();
      final nextState = currentState.copyWith(cleanStreak: 0);
      await _store.write(nextState);
      debugPrint(
        '[rating] Setback recorded: cleanStreak reset to 0 '
        '(successfulTurns=${nextState.successfulTurns})',
      );
    });
  }

  @visibleForTesting
  Future<RatingPromptState> getStateForTesting() => _store.read();
}
