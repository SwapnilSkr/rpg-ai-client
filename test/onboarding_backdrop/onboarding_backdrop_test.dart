import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_backdrop.dart';
import 'package:everlore/shared/widgets/realm_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(
  Widget child, {
  Size size = const Size(390, 844),
  bool disableAnimations = false,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('OnboardingBackdrop', () {
    testWidgets(
      'builds at 320x568, 360x640, 412x915 and 480x1040 with no overflow',
      (tester) async {
        const sizes = [
          Size(320, 568),
          Size(360, 640),
          Size(412, 915),
          Size(480, 1040),
        ];

        for (final size in sizes) {
          _setPhoneSize(tester, size);
          await tester.pumpWidget(
            _wrap(
              const OnboardingBackdrop(
                step: OnboardingStep.hello,
                child: SizedBox.expand(),
              ),
              size: size,
            ),
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
          expect(find.byType(OnboardingBackdrop), findsOneWidget);
        }
      },
    );

    testWidgets(
      'with disableAnimations no ticker runs and column offsets are unchanged',
      (tester) async {
        _setPhoneSize(tester, const Size(390, 844));

        await tester.pumpWidget(
          _wrap(
            const OnboardingBackdrop(
              step: OnboardingStep.hello,
              child: SizedBox.expand(),
            ),
            disableAnimations: true,
          ),
        );
        await tester.pump();

        final state = tester.state<OnboardingBackdropState>(
          find.byType(OnboardingBackdrop),
        );

        // Verify animation controllers are stopped (no ticker running for backdrop elements).
        expect(state.leftController.isAnimating, isFalse);
        expect(state.rightController.isAnimating, isFalse);
        expect(state.glowController.isAnimating, isFalse);

        final leftOffset0 = state.leftColumnOffset;
        final rightOffset0 = state.rightColumnOffset;

        // Pump for several seconds.
        await tester.pump(const Duration(seconds: 4));

        expect(state.leftController.isAnimating, isFalse);
        expect(state.rightController.isAnimating, isFalse);
        expect(state.glowController.isAnimating, isFalse);
        expect(state.leftColumnOffset, equals(leftOffset0));
        expect(state.rightColumnOffset, equals(rightOffset0));
      },
    );

    testWidgets(
      'the card layer opacity is 0.2 on hello and 0.08 on pick after 400 ms',
      (tester) async {
        _setPhoneSize(tester, const Size(390, 844));

        await tester.pumpWidget(
          _wrap(
            const OnboardingBackdrop(
              step: OnboardingStep.hello,
              child: SizedBox.expand(),
            ),
          ),
        );
        await tester.pump();

        final state = tester.state<OnboardingBackdropState>(
          find.byType(OnboardingBackdrop),
        );
        final fadeFinder = find.byKey(
          const ValueKey('onboarding_backdrop.card_layer_fade'),
        );
        expect(fadeFinder, findsOneWidget);

        // On hello step: opacity is 0.20
        expect(state.cardLayerOpacity, 0.20);
        FadeTransition fade = tester.widget<FadeTransition>(fadeFinder);
        expect(fade.opacity.value, 0.20);

        // Transition to pick step
        await tester.pumpWidget(
          _wrap(
            const OnboardingBackdrop(
              step: OnboardingStep.pick,
              child: SizedBox.expand(),
            ),
          ),
        );

        // Frame 0 of transition
        await tester.pump();
        fade = tester.widget<FadeTransition>(fadeFinder);
        expect(fade.opacity.value, 0.20);

        // Halfway (200 ms)
        await tester.pump(const Duration(milliseconds: 200));
        fade = tester.widget<FadeTransition>(fadeFinder);
        expect(fade.opacity.value, lessThan(0.20));
        expect(fade.opacity.value, greaterThan(0.08));

        // After 400 ms: reaches 0.08
        await tester.pump(const Duration(milliseconds: 200));
        fade = tester.widget<FadeTransition>(fadeFinder);
        expect(fade.opacity.value, closeTo(0.08, 0.001));
        expect(state.cardLayerOpacity, closeTo(0.08, 0.001));
      },
    );

    testWidgets('the ashes layer is still present', (tester) async {
      _setPhoneSize(tester, const Size(390, 844));

      await tester.pumpWidget(
        _wrap(
          const OnboardingBackdrop(
            step: OnboardingStep.hello,
            child: SizedBox.expand(),
          ),
        ),
      );
      await tester.pump();

      // Today's backdrop (vignette and ashes) is still under everything,
      // without its portrait bands.
      final realm = tester.widget<RealmBackdrop>(find.byType(RealmBackdrop));
      expect(realm.showPortraits, isFalse);
      expect(
        find.descendant(
          of: find.byType(RealmBackdrop),
          matching: find.byKey(
            const ValueKey('onboarding_backdrop.card_layer_fade'),
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
