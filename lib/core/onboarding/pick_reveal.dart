import 'dart:async';

import 'package:flutter/foundation.dart';

import 'onboarding_flow.dart';

/// The pick step in four beats: the cards are dealt face down, Noa looks for
/// stories, says it is almost done, and the cards turn over.
enum PickPhase { dealing, finding, almost, revealed }

/// The deal has to finish before anything turns over.
const Duration dealSettle = Duration(milliseconds: 1100);

/// Noa's second line, if the cards have not turned over yet.
const Duration almostAt = Duration(milliseconds: 3000);

/// The cards turn over by now even if a cover is still on its way.
const Duration revealCap = Duration(milliseconds: 6000);

typedef PickTimerFactory = Timer Function(Duration after, void Function() fire);

Timer _realTimer(Duration after, void Function() fire) => Timer(after, fire);

/// Decides when the dealt cards turn over. It reads [StarterChoices] and runs
/// three timers from [start]; no clock is read, so tests drive it with their
/// own [PickTimerFactory].
class PickReveal extends ChangeNotifier {
  PickReveal(this.choices, {PickTimerFactory? timer})
    : _timer = timer ?? _realTimer {
    choices.addListener(_evaluate);
  }

  final StarterChoices choices;
  final PickTimerFactory _timer;

  final List<Timer> _timers = [];
  PickPhase _phase = PickPhase.dealing;
  bool _started = false;
  bool _settled = false;
  bool _almost = false;
  bool _capped = false;
  bool _disposed = false;

  PickPhase get phase => _phase;

  /// The pick step opened (again): restart from the deal.
  void start() {
    if (_disposed) return;
    _cancel();
    _started = true;
    _settled = false;
    _almost = false;
    _capped = false;
    _phase = PickPhase.dealing;
    _timers
      ..add(_timer(dealSettle, () => _tick(() => _settled = true)))
      ..add(_timer(almostAt, () => _tick(() => _almost = true)))
      ..add(_timer(revealCap, () => _tick(() => _capped = true)));
    notifyListeners();
  }

  void _tick(void Function() mark) {
    mark();
    _evaluate();
  }

  void _evaluate() {
    if (!_started || _disposed || _phase == PickPhase.revealed) return;
    final next =
        _settled &&
            choices.cards.isNotEmpty &&
            (choices.coversReady || _capped)
        ? PickPhase.revealed
        : _almost
        ? PickPhase.almost
        : _settled
        ? PickPhase.finding
        : PickPhase.dealing;
    if (next == _phase) return;
    _phase = next;
    notifyListeners();
  }

  void _cancel() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancel();
    choices.removeListener(_evaluate);
    super.dispose();
  }
}
