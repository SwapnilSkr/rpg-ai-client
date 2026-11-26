import 'dart:io';

import 'package:everlore/core/onboarding/interest_tiles.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_interests_step.dart';
import 'package:everlore/shared/narrative_styles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the twelve tiles', () {
    test('are in the approved order with the approved labels', () {
      expect(kInterestTiles.map((t) => t.id).toList(), [
        'epic',
        'battle',
        'romance',
        'flirty',
        'darkrom',
        'noir',
        'cyber',
        'academia',
        'horror',
        'everyday',
        'comedy',
        'cozy',
      ]);
      expect(kInterestTiles.map((t) => t.label).toList(), [
        'Epic fantasy',
        'Anime & battles',
        'Slow-burn romance',
        'Flirty & teasing',
        'Dark romance',
        'Mystery & noir',
        'Cyberpunk',
        'Dark academia',
        'Horror',
        'Everyday life',
        'Comedy',
        'Cozy & whimsical',
      ]);
    });

    test('cover every real style key, none twice', () {
      final all = kInterestTiles.expand((t) => t.styleKeys).toList();
      final real = kNarrativeStyles
          .map((s) => s.key)
          .where((k) => k.isNotEmpty)
          .toSet();
      expect(real, hasLength(21));
      expect(all.toSet(), real, reason: 'every style is reachable');
      expect(all, hasLength(real.length), reason: 'no key on two tiles');
    });

    test('each has its art in the folder and in the pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('assets/onboarding/interests/'));
      for (final t in kInterestTiles) {
        expect(t.asset, 'assets/onboarding/interests/${t.id}.webp');
        expect(File(t.asset).existsSync(), isTrue, reason: t.asset);
      }
    });
  });

  group('InterestPicks', () {
    test('adds in tap order and removes', () {
      final p = InterestPicks();
      expect(p.toggle('noir'), InterestToggle.added);
      expect(p.toggle('epic'), InterestToggle.added);
      expect(p.picked, ['noir', 'epic']);
      expect(p.toggle('noir'), InterestToggle.removed);
      expect(p.picked, ['epic']);
    });

    test('a sixth add changes nothing', () {
      final p = InterestPicks();
      for (final id in ['epic', 'battle', 'romance', 'flirty', 'darkrom']) {
        expect(p.toggle(id), InterestToggle.added);
      }
      var notified = 0;
      p.addListener(() => notified++);
      expect(p.toggle('noir'), InterestToggle.atLimit);
      expect(p.picked, hasLength(5));
      expect(p.picked, isNot(contains('noir')));
      expect(notified, 0, reason: 'nothing changed, nothing to rebuild');
      // Removing one makes room again.
      expect(p.toggle('epic'), InterestToggle.removed);
      expect(p.toggle('noir'), InterestToggle.added);
    });

    test('styleKeys is the union in tile order, each key once', () {
      final p = InterestPicks()
        ..toggle('flirty') // tapped first, but later in tile order
        ..toggle('epic')
        ..toggle('battle');
      expect(p.styleKeys, [
        'epic_fantasy',
        'shonen',
        'litrpg',
        'anime',
        'flirty',
        'tsundere',
      ]);
      expect(p.styleKeys.toSet(), hasLength(p.styleKeys.length));
    });

    test('notifies on add and remove', () {
      final p = InterestPicks();
      var n = 0;
      p.addListener(() => n++);
      p.toggle('epic');
      p.toggle('epic');
      expect(n, 2);
    });

    test('interestTilesFor counts tiles from stored style keys', () {
      expect(interestTilesFor(const []), 0);
      expect(interestTilesFor(const ['shonen', 'anime', 'noir']), 2);
    });
  });

  group("Noa's line", () {
    test('follows the toggle result and the count', () {
      expect(
        interestsLineFor(InterestToggle.added, 1),
        'Good taste. Keep going, or carry on.',
      );
      expect(
        interestsLineFor(InterestToggle.added, 4),
        'Good taste. Keep going, or carry on.',
      );
      expect(
        interestsLineFor(InterestToggle.added, 5),
        'Five. Decisive. I like that.',
      );
      expect(
        interestsLineFor(InterestToggle.atLimit, 5),
        'Five is plenty. Drop one if you must.',
      );
      expect(
        interestsLineFor(InterestToggle.removed, 4),
        'Good taste. Keep going, or carry on.',
      );
      expect(
        interestsLineFor(InterestToggle.removed, 0),
        'What pulls you in? Pick up to five.',
      );
    });
  });

  group('planInterestGrid', () {
    test('roomy: 3 x 4 at the 4:3 height', () {
      final plan = planInterestGrid(width: 320, height: 600);
      expect(plan.mode, InterestGridMode.threeByFour);
      expect(plan.tileHeight, closeTo((320 - 16) / 3 * 0.75, 0.01));
    });

    test('shrinks the tile to the height, down to 60', () {
      final plan = planInterestGrid(width: 320, height: 4 * 60 + 3 * 8);
      expect(plan.mode, InterestGridMode.threeByFour);
      expect(plan.tileHeight, closeTo(60, 0.01));
    });

    test('under 60 per tile: 4 x 3', () {
      final plan = planInterestGrid(width: 320, height: 4 * 60 + 3 * 8 - 4);
      expect(plan.mode, InterestGridMode.fourByThree);
      expect(plan.columns, 4);
    });

    test('too short for either: scrolls, tiles keep 60', () {
      final plan = planInterestGrid(width: 280, height: 100);
      expect(plan.mode, InterestGridMode.scrolling);
      expect(plan.tileHeight, greaterThanOrEqualTo(60));
    });

    test('no height limit: 3 x 4', () {
      expect(
        planInterestGrid(width: 280, height: double.infinity).mode,
        InterestGridMode.threeByFour,
      );
    });
  });
}
