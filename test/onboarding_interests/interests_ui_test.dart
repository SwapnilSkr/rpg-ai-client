import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/onboarding/interest_tiles.dart';
import 'package:everlore/screens/onboarding_interests_step.dart';
import 'package:everlore/shared/widgets/everlore_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildStep({
    required InterestPicks picks,
    ValueChanged<String>? onToggle,
    VoidCallback? onContinue,
    VoidCallback? onSurprise,
    bool saving = false,
    bool disableAnimations = false,
  }) {
    final step = OnboardingInterestsStep(
      picks: picks,
      onToggle: onToggle ?? (id) => picks.toggle(id),
      onContinue: onContinue ?? () {},
      onSurprise: onSurprise ?? () {},
      saving: saving,
    );

    return MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(
            size: const Size(393, 852),
            disableAnimations: disableAnimations,
          ),
          child: Center(
            child: SizedBox(
              width: 360,
              height: 600,
              child: step,
            ),
          ),
        ),
      ),
    );
  }

  group('Tile selected and unselected look', () {
    testWidgets(
      'a selected tile shows the check and the 2 px border, an unselected one neither',
      (tester) async {
        final picks = InterestPicks();
        await tester.pumpWidget(buildStep(picks: picks));
        await tester.pumpAndSettle();

        // Initially both are unselected.
        expect(find.byKey(const ValueKey('interest.tile.check.epic')), findsNothing);
        expect(find.byKey(const ValueKey('interest.tile.check.battle')), findsNothing);

        AnimatedContainer epicContainer() => tester.widget<AnimatedContainer>(
              find.byKey(const ValueKey('interest.tile.container.epic')),
            );

        AnimatedContainer battleContainer() => tester.widget<AnimatedContainer>(
              find.byKey(const ValueKey('interest.tile.container.battle')),
            );

        // Check unselected border: 1 px border with gold at 16% alpha.
        final unselectedBorder =
            (epicContainer().decoration as BoxDecoration).border! as Border;
        expect(unselectedBorder.top.width, 1.0);
        expect(
          unselectedBorder.top.color,
          EverloreTheme.gold.withValues(alpha: 0.16),
        );

        // Tap 'Epic fantasy'.
        await tester.tap(find.text('Epic fantasy'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Selected tile shows check mark and 2 px border.
        expect(
          find.byKey(const ValueKey('interest.tile.check.epic')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('interest.tile.check.epic')),
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsOneWidget,
        );
        final selectedBorder =
            (epicContainer().decoration as BoxDecoration).border! as Border;
        expect(selectedBorder.top.width, 2.0);
        expect(selectedBorder.top.color, EverloreTheme.gold);

        // Unselected tile shows NEITHER check mark NOR 2 px border.
        expect(
          find.byKey(const ValueKey('interest.tile.check.battle')),
          findsNothing,
        );
        final battleBorder =
            (battleContainer().decoration as BoxDecoration).border! as Border;
        expect(battleBorder.top.width, 1.0);
        expect(battleBorder.top.width, isNot(2.0));
      },
    );

    testWidgets('at five the unselected tiles are at 0.38 opacity', (
      tester,
    ) async {
      final picks = InterestPicks();
      await tester.pumpWidget(buildStep(picks: picks));
      await tester.pumpAndSettle();

      // Pick 4 tiles.
      await tester.tap(find.text('Epic fantasy'));
      await tester.tap(find.text('Anime & battles'));
      await tester.tap(find.text('Slow-burn romance'));
      await tester.tap(find.text('Flirty & teasing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(picks.count, 4);

      // At 4 picks, an unselected tile is at 1.0 opacity.
      final opBefore = tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('interest.tile.opacity.darkrom')),
      );
      expect(opBefore.opacity, 1.0);

      // Pick the 5th tile.
      await tester.tap(find.text('Dark romance'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(picks.count, 5);

      // Selected tile is at 1.0 opacity.
      final opSelected = tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('interest.tile.opacity.epic')),
      );
      expect(opSelected.opacity, 1.0);

      // At five, unselected tiles dim to 0.38 opacity.
      // 'Mystery & noir' is unselected:
      final opUnselected = tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('interest.tile.opacity.noir')),
      );
      expect(opUnselected.opacity, closeTo(0.38, 0.001));

      // Remove one to go back to 4.
      await tester.tap(find.text('Dark romance'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(picks.count, 4);
      final opAfter = tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('interest.tile.opacity.noir')),
      );
      expect(opAfter.opacity, 1.0);
    });
  });

  group('Grid shake', () {
    testWidgets(
      'an atLimit tap runs the shake (the grid offset is non-zero during it and zero after)',
      (tester) async {
        final picks = InterestPicks();
        await tester.pumpWidget(buildStep(picks: picks));
        await tester.pumpAndSettle();

        // Pick 5 tiles.
        for (final id in ['epic', 'battle', 'romance', 'flirty', 'darkrom']) {
          picks.toggle(id);
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(picks.count, 5);

        Transform transform() => tester.widget<Transform>(
              find.byKey(const ValueKey('interests.grid.shake')),
            );

        // Before any 6th tap: offset is 0.0.
        expect(transform().transform.getTranslation().x, 0.0);

        // 6th tap on an unpicked tile ('Mystery & noir').
        await tester.tap(find.text('Mystery & noir'));
        await tester.pump();
        // 65 ms into the 520 ms shake: offset is peak (+4 dp).
        await tester.pump(const Duration(milliseconds: 65));

        final duringX = transform().transform.getTranslation().x;
        expect(duringX, isNot(0.0));
        expect(duringX, closeTo(4.0, 0.2));

        // After the 520 ms animation finishes: offset returns to 0.0.
        await tester.pump(const Duration(milliseconds: 500));
        expect(transform().transform.getTranslation().x, 0.0);
      },
    );

    testWidgets('with disableAnimations it never moves', (tester) async {
      final picks = InterestPicks();
      await tester.pumpWidget(
        buildStep(picks: picks, disableAnimations: true),
      );
      await tester.pumpAndSettle();

      for (final id in ['epic', 'battle', 'romance', 'flirty', 'darkrom']) {
        picks.toggle(id);
      }
      await tester.pump();
      expect(picks.count, 5);

      Transform transform() => tester.widget<Transform>(
            find.byKey(const ValueKey('interests.grid.shake')),
          );

      expect(transform().transform.getTranslation().x, 0.0);

      // Sixth tap with disableAnimations: does not shake.
      await tester.tap(find.text('Mystery & noir'));
      await tester.pump(const Duration(milliseconds: 65));
      expect(transform().transform.getTranslation().x, 0.0);

      await tester.pump(const Duration(milliseconds: 500));
      expect(transform().transform.getTranslation().x, 0.0);
    });
  });

  group('Continue styles and states', () {
    testWidgets('Continue disabled and enabled styles', (tester) async {
      final picks = InterestPicks();
      var continuePressed = false;

      await tester.pumpWidget(
        buildStep(
          picks: picks,
          onContinue: () => continuePressed = true,
        ),
      );
      await tester.pumpAndSettle();

      Container continueContainer() => tester.widget<Container>(
            find.byKey(const ValueKey('interests.continue')),
          );
      Text continueText() => tester.widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('interests.continue')),
              matching: find.text('Continue'),
            ),
          );

      // 0 picks: Disabled style.
      final disabledDeco = continueContainer().decoration! as BoxDecoration;
      expect(disabledDeco.color, EverloreTheme.void3);
      expect(disabledDeco.borderRadius, BorderRadius.circular(14));
      final disabledBorder = disabledDeco.border! as Border;
      expect(disabledBorder.top.width, 1.0);
      expect(
        disabledBorder.top.color,
        EverloreTheme.gold.withValues(alpha: 0.15),
      );

      final disabledText = continueText();
      expect(
        disabledText.style!.color,
        EverloreTheme.ash.withValues(alpha: 0.60),
      );
      expect(disabledText.style!.fontSize, 15);
      expect(disabledText.style!.fontWeight, FontWeight.w600);

      // Tapping disabled does not trigger callback.
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(continuePressed, isFalse);

      // Pick 1 tile: Enabled style.
      await tester.tap(find.text('Epic fantasy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final enabledDeco = continueContainer().decoration! as BoxDecoration;
      expect(enabledDeco.color, EverloreTheme.void4);
      expect(enabledDeco.borderRadius, BorderRadius.circular(14));
      final enabledBorder = enabledDeco.border! as Border;
      expect(enabledBorder.top.width, 1.0);
      expect(enabledBorder.top.color, EverloreTheme.goldDim);

      final enabledText = continueText();
      expect(enabledText.style!.color, EverloreTheme.goldGlow);
      expect(enabledText.style!.fontSize, 15);
      expect(enabledText.style!.fontWeight, FontWeight.w600);

      // Tapping enabled triggers callback.
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(continuePressed, isTrue);
    });

    testWidgets('Continue saving state shows gold ring and Saving… pattern', (
      tester,
    ) async {
      final picks = InterestPicks();
      await tester.pumpWidget(
        buildStep(
          picks: picks,
          saving: true,
        ),
      );
      await tester.pump();

      expect(find.byType(EverloreRing), findsOneWidget);
      expect(find.text('Saving…'), findsOneWidget);

      final saveText = tester.widget<Text>(find.text('Saving…'));
      expect(saveText.style!.color, EverloreTheme.goldGlow);
      expect(saveText.style!.fontSize, 15);
      expect(saveText.style!.fontWeight, FontWeight.w600);

      final ring = tester.widget<EverloreRing>(find.byType(EverloreRing));
      expect(ring.size, 16);
      expect(ring.color, EverloreTheme.goldGlow);
    });
  });

  group('Header row and Surprise me', () {
    testWidgets('Header row shows title and counter with goldGlow at five', (
      tester,
    ) async {
      final picks = InterestPicks();
      await tester.pumpWidget(buildStep(picks: picks));
      await tester.pumpAndSettle();

      final headerTitle = tester.widget<Text>(find.text('WHAT YOU LIKE'));
      expect(headerTitle.style!.fontSize, 12);
      expect(headerTitle.style!.fontWeight, FontWeight.w600);
      expect(headerTitle.style!.letterSpacing, closeTo(1.4, 0.01));
      expect(headerTitle.style!.color, EverloreTheme.goldDim);

      Text counterText() => tester.widget<Text>(find.text('${picks.count} of 5'));

      // 0 of 5: color is ash.
      expect(counterText().style!.color, EverloreTheme.ash);
      expect(counterText().style!.fontSize, 13);
      expect(counterText().style!.fontWeight, FontWeight.w600);

      for (final id in ['epic', 'battle', 'romance', 'flirty', 'darkrom']) {
        picks.toggle(id);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // 5 of 5: color turns goldGlow.
      expect(counterText().style!.color, EverloreTheme.goldGlow);
    });

    testWidgets('Surprise me is styled with 13 ash and minHeight 40', (
      tester,
    ) async {
      final picks = InterestPicks();
      var surprised = false;
      await tester.pumpWidget(
        buildStep(
          picks: picks,
          onSurprise: () => surprised = true,
        ),
      );
      await tester.pumpAndSettle();

      final btn = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Surprise me'),
      );
      final text = tester.widget<Text>(find.text('Surprise me'));
      expect(text.style!.fontSize, 13);
      expect(text.style!.color, EverloreTheme.ash);

      final minSize = btn.style?.minimumSize?.resolve({});
      expect(minSize?.height, 40);

      await tester.tap(find.text('Surprise me'));
      await tester.pump();
      expect(surprised, isTrue);
    });
  });
}
