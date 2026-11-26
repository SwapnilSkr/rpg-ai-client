import 'dart:async';

import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/core/onboarding/pick_reveal.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter_test/flutter_test.dart';

/// A manual clock: timers fire only when [advance] passes their time.
class _FakeTimers {
  Duration now = Duration.zero;
  final List<_FakeTimer> _all = [];

  Timer create(Duration after, void Function() fire) {
    final t = _FakeTimer(now + after, fire);
    _all.add(t);
    return t;
  }

  int get active => _all.where((t) => t.isActive).length;

  /// Moves to [to] (from the start), firing due timers in order.
  void advanceTo(Duration to) {
    while (true) {
      final due = _all.where((t) => t.isActive && t.at <= to).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      final t = due.first;
      now = t.at;
      t.fire();
    }
    now = to;
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.at, this._fire);
  final Duration at;
  final void Function() _fire;
  bool _active = true;

  void fire() {
    _active = false;
    _fire();
  }

  @override
  void cancel() => _active = false;
  @override
  bool get isActive => _active;
  @override
  int get tick => 0;
}

WorldTemplate _t(int n) => WorldTemplate.fromJson({
  '_id': n.toRadixString(16).padLeft(24, '0'),
  'title': 'World $n',
});

/// A StarterChoices whose list and warm are released by the test.
class _Rig {
  final listGate = Completer<List<WorldTemplate>>();
  final warmGate = Completer<void>();
  late final StarterChoices choices = StarterChoices(
    loader: ({count = 4, exclude = const []}) => exclude.isEmpty
        ? listGate.future
        : Completer<List<WorldTemplate>>().future, // the prefetch never lands
    warmer: (urls, {timeout = coverWarmTimeout}) => warmGate.future,
  );
  final timers = _FakeTimers();
  late final PickReveal reveal = PickReveal(choices, timer: timers.create);

  Future<void> listArrives() async {
    listGate.complete([_t(1), _t(2), _t(3), _t(4)]);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> coversArrive() async {
    warmGate.complete();
    await Future<void>.delayed(Duration.zero);
  }

  PickPhase at(int ms) {
    timers.advanceTo(Duration(milliseconds: ms));
    return reveal.phase;
  }
}

Future<_Rig> _rig() async {
  final r = _Rig();
  unawaited(r.choices.load());
  await Future<void>.delayed(Duration.zero);
  return r;
}

void main() {
  test('the constants are the approved ones', () {
    expect(dealSettle, const Duration(milliseconds: 1100));
    expect(almostAt, const Duration(milliseconds: 3000));
    expect(revealCap, const Duration(milliseconds: 6000));
  });

  test('covers ready before the step opens: revealed at exactly dealSettle', () async {
    final r = await _rig();
    await r.listArrives();
    await r.coversArrive();
    expect(r.choices.coversReady, isTrue);

    r.reveal.start();
    expect(r.reveal.phase, PickPhase.dealing);
    expect(r.at(1099), PickPhase.dealing);
    expect(r.at(1100), PickPhase.revealed);
    expect(r.at(6500), PickPhase.revealed, reason: 'never goes back');
  });

  test('covers ready at 4.6 s: finding, almost at 3 s, revealed at 4.6 s', () async {
    final r = await _rig();
    await r.listArrives();
    r.reveal.start();
    expect(r.at(1100), PickPhase.finding);
    expect(r.at(2999), PickPhase.finding);
    expect(r.at(3000), PickPhase.almost);
    expect(r.at(4599), PickPhase.almost);
    r.timers.advanceTo(const Duration(milliseconds: 4600));
    await r.coversArrive();
    expect(r.reveal.phase, PickPhase.revealed);
  });

  test('covers never ready: revealed at the 6 s cap', () async {
    final r = await _rig();
    await r.listArrives();
    r.reveal.start();
    expect(r.at(5999), PickPhase.almost);
    expect(r.at(6000), PickPhase.revealed);
  });

  test('the list arriving at 7 s with covers not ready reveals at 7 s', () async {
    final r = await _rig();
    r.reveal.start();
    expect(r.at(6000), PickPhase.almost, reason: 'no cards to turn over yet');
    r.timers.advanceTo(const Duration(milliseconds: 7000));
    expect(r.reveal.phase, PickPhase.almost);
    await r.listArrives();
    expect(r.choices.coversReady, isFalse);
    expect(r.reveal.phase, PickPhase.revealed);
  });

  test('start() again restarts from dealing', () async {
    final r = await _rig();
    await r.listArrives();
    await r.coversArrive();
    r.reveal.start();
    expect(r.at(1100), PickPhase.revealed);

    r.reveal.start();
    expect(r.reveal.phase, PickPhase.dealing);
    expect(r.at(1100 + 1099), PickPhase.dealing);
    expect(r.at(1100 + 1100), PickPhase.revealed);
  });

  test('a restart drops the old timers', () async {
    final r = await _rig();
    r.reveal.start();
    r.reveal.start();
    expect(r.timers.active, 3, reason: 'only the second set of three');
  });

  test('dispose cancels the timers and stops listening', () async {
    final r = await _rig();
    r.reveal.start();
    expect(r.timers.active, 3);
    var notified = 0;
    r.reveal.addListener(() => notified++);
    r.reveal.dispose();
    expect(r.timers.active, 0);
    await r.listArrives(); // would notify the choices' listeners
    await r.coversArrive();
    expect(notified, 0);
  });

  test('phase changes notify, once each', () async {
    final r = await _rig();
    await r.listArrives();
    final seen = <PickPhase>[];
    r.reveal.addListener(() => seen.add(r.reveal.phase));
    r.reveal.start();
    r.at(1100);
    r.at(3000);
    await r.coversArrive();
    expect(seen, [
      PickPhase.dealing,
      PickPhase.finding,
      PickPhase.almost,
      PickPhase.revealed,
    ]);
  });

  test('covers arriving mid-deal do not turn the cards before dealSettle', () async {
    final r = await _rig();
    r.reveal.start();
    r.at(500);
    await r.listArrives();
    await r.coversArrive();
    expect(r.reveal.phase, PickPhase.dealing);
    expect(r.at(1099), PickPhase.dealing);
    expect(r.at(1100), PickPhase.revealed);
  });

  test('never goes back from revealed, even if the choices reload', () async {
    var warms = 0;
    final hang = Completer<void>();
    final choices = StarterChoices(
      loader: ({count = 4, exclude = const []}) async =>
          exclude.isEmpty ? [_t(1)] : [],
      warmer: (urls, {timeout = coverWarmTimeout}) =>
          ++warms == 1 ? Future.value() : hang.future,
    );
    await choices.load();
    final timers = _FakeTimers();
    final reveal = PickReveal(choices, timer: timers.create)..start();
    timers.advanceTo(const Duration(milliseconds: 1100));
    expect(reveal.phase, PickPhase.revealed);

    unawaited(choices.load()); // coversReady drops to false again
    await Future<void>.delayed(Duration.zero);
    expect(choices.coversReady, isFalse);
    timers.advanceTo(const Duration(milliseconds: 3000));
    expect(reveal.phase, PickPhase.revealed);
  });
}
