import 'package:flutter/widgets.dart';

/// Decides whether the player has had time to read before the reminder ask
/// may cover the screen.
///
/// The ask is armed the moment a turn completes, so on its own it landed the
/// instant the app came back from the home screen, over the reply the player
/// had returned to read. It now waits for: the app in the foreground without a
/// break for [foregroundFor], the newest reply done revealing for [settleFor],
/// and a composer that is empty and not in use. A held ask is not dropped; the
/// caller asks again until [waitFor] says go.
class ReminderAskGate with WidgetsBindingObserver {
  ReminderAskGate({
    this.foregroundFor = const Duration(seconds: 5),
    this.settleFor = const Duration(seconds: 3),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration foregroundFor;
  final Duration settleFor;
  final DateTime Function() _now;

  DateTime? _foregroundSince;
  DateTime? _revealEndedAt;
  bool _revealing = false;
  bool _attached = false;

  /// Starts watching the app lifecycle. A screen opened in the foreground
  /// counts as foreground from now.
  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      _foregroundSince = _now();
    }
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    noteLifecycle(state);
  }

  @visibleForTesting
  void noteLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foregroundSince ??= _now();
    } else {
      // Any interruption (home, a system sheet, a call) restarts the count.
      _foregroundSince = null;
    }
  }

  /// Feed the reply state on every change. The falling edge is "finished
  /// revealing".
  void noteRevealing(bool revealing) {
    if (_revealing && !revealing) _revealEndedAt = _now();
    _revealing = revealing;
  }

  /// How long to hold the ask. [Duration.zero] means show it now; null means
  /// the player is mid-reply or in the composer and nothing can be predicted,
  /// so check again shortly.
  Duration? waitFor({required bool composerInUse}) {
    if (composerInUse || _revealing) return null;
    final since = _foregroundSince;
    if (since == null) return null;
    final now = _now();
    var wait = foregroundFor - now.difference(since);
    final ended = _revealEndedAt;
    if (ended != null) {
      final settle = settleFor - now.difference(ended);
      if (settle > wait) wait = settle;
    }
    return wait.isNegative ? Duration.zero : wait;
  }
}
