import 'dart:math';

import 'package:everlore/core/guide/character/guide_figure.dart';
// ignore: depend_on_referenced_packages -- ships with flutter_test; the repo's other tests import it too
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scripted randomness: [ints] feed nextInt, [doubles] feed nextDouble.
class _Script implements Random {
  _Script({this.ints = const [], this.doubles = const []});
  final List<int> ints;
  final List<double> doubles;
  @override
  int nextInt(int max) => ints.isEmpty ? 0 : ints.removeAt(0);
  @override
  double nextDouble() => doubles.isEmpty ? 0.9 : doubles.removeAt(0);
  @override
  bool nextBool() => false;
}

void main() {
  test('defaults: folded, smirk, level brows, eyes open', () {
    final c = GuideFigureController();
    expect(c.currentPose, GuidePose.folded);
    expect(c.currentMouth, GuideMouth.smirk);
    expect(c.browRaised, isFalse);
    expect(c.eyes, GuideEyes.open);
    c.dispose();
  });

  test('pose and mouth change and notify once', () {
    final c = GuideFigureController();
    var n = 0;
    c.addListener(() => n++);
    c.pose(GuidePose.point);
    c.pose(GuidePose.point);
    c.mouth(GuideMouth.smile);
    expect(
      (c.currentPose, c.currentMouth, n),
      (GuidePose.point, GuideMouth.smile, 2),
    );
    c.dispose();
  });

  test('raiseBrow holds then lowers; a repeat restarts the hold', () {
    fakeAsync((a) {
      final c = GuideFigureController();
      c.raiseBrow();
      expect(c.browRaised, isTrue);
      a.elapse(const Duration(milliseconds: 1000));
      c.raiseBrow(); // restart
      a.elapse(const Duration(milliseconds: 1000));
      expect(c.browRaised, isTrue);
      a.elapse(const Duration(milliseconds: 150));
      expect(c.browRaised, isFalse);
      c.dispose();
    });
  });

  test('blinkNow plays half, closed, closed, half, open at 50 ms', () {
    fakeAsync((a) {
      final c = GuideFigureController();
      final seen = <(int, GuideEyes)>[];
      var t = 0;
      c.addListener(() => seen.add((t, c.eyes)));
      c.blinkNow();
      for (t = 1; t <= 300; t++) {
        a.elapse(const Duration(milliseconds: 1));
      }
      expect(seen, [
        (0, GuideEyes.half),
        (50, GuideEyes.closed),
        (100, GuideEyes.closed),
        (150, GuideEyes.half),
        (200, GuideEyes.open),
      ]);
      expect(a.pendingTimers, isEmpty);
      c.dispose();
    });
  });

  test(
    'automatic blink lands 3 s in; a 0.1 roll adds a second 180 ms later',
    () {
      fakeAsync((a) {
        // Wait 3000 ms (nextInt 0), double roll 0.1 (< 0.25).
        final c = GuideFigureController(
          random: _Script(ints: [0, 0], doubles: [0.1]),
        );
        var t = 0;
        final halves = <int>[];
        final opens = <int>[];
        c.addListener(() {
          if (c.eyes == GuideEyes.half) halves.add(t);
          if (c.eyes == GuideEyes.open) opens.add(t);
        });
        c.setActive(true);
        for (t = 1; t <= 4000; t++) {
          a.elapse(const Duration(milliseconds: 1));
        }
        expect(halves.first, 3000);
        expect(opens.first, 3200);
        // second blink starts 180 ms after the first one ends
        expect(halves[2], 3200 + 180);
        expect(opens.length, 2);
        c.dispose();
      });
    },
  );

  test('no second blink when the roll is 0.25 or more', () {
    fakeAsync((a) {
      final c = GuideFigureController(
        random: _Script(ints: [0, 3000], doubles: [0.25]),
      );
      var opens = 0;
      c.addListener(() {
        if (c.eyes == GuideEyes.open) opens++;
      });
      c.setActive(true);
      a.elapse(const Duration(milliseconds: 3000 + 200 + 500));
      expect(opens, 1);
      c.dispose();
    });
  });

  test('inactive: no blinks; dispose and stop leave no timers', () {
    fakeAsync((a) {
      final c = GuideFigureController(random: _Script());
      c.setActive(true);
      c.raiseBrow();
      expect(a.pendingTimers, isNotEmpty);
      c.setActive(false);
      c.dispose();
      expect(a.pendingTimers, isEmpty);
    });
    fakeAsync((a) {
      final c = GuideFigureController(random: _Script());
      c.setActive(true);
      c.blinkNow();
      c.raiseBrow();
      c.dispose(); // mid-blink, mid-brow
      expect(a.pendingTimers, isEmpty);
    });
  });
}
