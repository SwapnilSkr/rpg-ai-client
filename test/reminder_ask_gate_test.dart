import 'package:everlore/core/reminders/reminder_ask_gate.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime clock;
  late ReminderAskGate gate;

  setUp(() {
    clock = DateTime.utc(2026, 11, 18, 12);
    gate = ReminderAskGate(now: () => clock);
  });

  void advance(int seconds) => clock = clock.add(Duration(seconds: seconds));

  test('held right after a resume, shown once 5 s of foreground have passed', () {
    gate.noteLifecycle(AppLifecycleState.paused);
    advance(10);
    gate.noteLifecycle(AppLifecycleState.resumed);

    final held = gate.waitFor(composerInUse: false);
    expect(held, isNotNull);
    expect(held! > Duration.zero, isTrue);
    expect(held, const Duration(seconds: 5));

    advance(4);
    expect(gate.waitFor(composerInUse: false), const Duration(seconds: 1));
    advance(1);
    expect(gate.waitFor(composerInUse: false), Duration.zero);
  });

  test('an interruption restarts the foreground count', () {
    gate.noteLifecycle(AppLifecycleState.resumed);
    advance(4);
    gate.noteLifecycle(AppLifecycleState.inactive);
    advance(1);
    gate.noteLifecycle(AppLifecycleState.resumed);
    expect(gate.waitFor(composerInUse: false), const Duration(seconds: 5));
  });

  test('backgrounded means check again later, never shown', () {
    gate.noteLifecycle(AppLifecycleState.paused);
    advance(60);
    expect(gate.waitFor(composerInUse: false), isNull);
  });

  test('held while the composer has text or focus, shown once it is clear', () {
    gate.noteLifecycle(AppLifecycleState.resumed);
    advance(30);
    expect(gate.waitFor(composerInUse: true), isNull);
    expect(gate.waitFor(composerInUse: false), Duration.zero);
  });

  test('the newest reply must have finished revealing 3 s ago', () {
    gate.noteLifecycle(AppLifecycleState.resumed);
    advance(30);
    gate.noteRevealing(true);
    expect(gate.waitFor(composerInUse: false), isNull);
    advance(5);
    gate.noteRevealing(false);
    expect(gate.waitFor(composerInUse: false), const Duration(seconds: 3));
    advance(2);
    expect(gate.waitFor(composerInUse: false), const Duration(seconds: 1));
    advance(1);
    expect(gate.waitFor(composerInUse: false), Duration.zero);
  });

  test('the longer of the two windows wins', () {
    gate.noteLifecycle(AppLifecycleState.resumed);
    advance(1);
    gate.noteRevealing(true);
    gate.noteRevealing(false);
    // foreground needs 4 more, the reveal 3 more.
    expect(gate.waitFor(composerInUse: false), const Duration(seconds: 4));
  });
}
