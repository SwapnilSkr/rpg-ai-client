import 'dart:async';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/core/onboarding/pick_reveal.dart';
import 'package:everlore/screens/onboarding_dealt_card.dart';
import 'package:everlore/screens/onboarding_pick_step.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/everlore_network_image.dart';
import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

String _id(int n) => n.toRadixString(16).padLeft(24, '0');

WorldTemplate _template(
  int n, {
  String? title,
  String? genre,
  String? desc,
  String? imageUrl,
  String? imageThumbUrl,
}) => WorldTemplate.fromJson({
  '_id': _id(n),
  'title': title ?? 'World $n',
  'genre': genre ?? 'Epic',
  'description': desc ?? 'Description for world $n',
  'image_url': ?imageUrl,
  'image_thumb_url': ?imageThumbUrl,
});

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MaterialApp(
    theme: EverloreTheme.dark,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester, {int steps = 40}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('OnboardingPickStep UI', () {
    testWidgets(
      'a pick card builds an EverloreNetworkImage with the template\'s imageUrl and imageThumbUrl',
      (tester) async {
        final templates = [
          _template(
            1,
            title: 'The Don\'s Debt',
            genre: 'Romance',
            imageUrl: 'https://cdn/full1.png',
            imageThumbUrl: 'https://cdn/thumb1.png',
          ),
          _template(
            2,
            title: 'Ember Academy',
            genre: 'Epic',
            imageUrl: 'https://cdn/full2.png',
            imageThumbUrl: 'https://cdn/thumb2.png',
          ),
          _template(
            3,
            title: 'Theo\'s Books',
            genre: 'Modern',
            imageUrl: 'https://cdn/full3.png',
            imageThumbUrl: 'https://cdn/thumb3.png',
          ),
          _template(
            4,
            title: 'The Dark Loop',
            genre: 'Horror',
            imageUrl: 'https://cdn/full4.png',
            imageThumbUrl: 'https://cdn/thumb4.png',
          ),
        ];

        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        // Settle past deal (1100 ms) and flip (680 ms)
        await _settle(tester);

        final imageFinders = find.byType(EverloreNetworkImage);
        expect(imageFinders, findsNWidgets(4));

        for (var i = 0; i < 4; i++) {
          final image = tester.widget<EverloreNetworkImage>(imageFinders.at(i));
          final expected = templates[i];
          expect(image.imageUrl, expected.imageUrl);
          expect(image.thumbUrl, expected.imageThumbUrl);
          expect(image.fit, BoxFit.cover);
          expect(image.semanticLabel, expected.title);
          expect(image.errorWidget, isA<ColoredBox>());
          final errorBox = image.errorWidget as ColoredBox;
          expect(errorBox.color, EverloreTheme.void3);
        }
        reveal.dispose();
      },
    );

    testWidgets(
      'a pick card with both urls empty builds the void3 ColoredBox directly without EverloreNetworkImage',
      (tester) async {
        final templates = [
          _template(1, title: 'No Cover 1', imageUrl: '', imageThumbUrl: ''),
          _template(2, title: 'No Cover 2', imageUrl: '', imageThumbUrl: ''),
          _template(3, title: 'No Cover 3', imageUrl: '', imageThumbUrl: ''),
          _template(4, title: 'No Cover 4', imageUrl: '', imageThumbUrl: ''),
        ];

        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        await _settle(tester);

        // No EverloreNetworkImage built
        expect(find.byType(EverloreNetworkImage), findsNothing);

        // Void3 ColoredBoxes are built for cards
        final void3Boxes = tester
            .widgetList<ColoredBox>(find.byType(ColoredBox))
            .where((b) => b.color == EverloreTheme.void3);
        expect(void3Boxes.length, greaterThanOrEqualTo(4));
        reveal.dispose();
      },
    );

    testWidgets("a card's corner label is in the app's language", (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final choices = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async => [
          for (final (i, genre) in ['cozy', 'horror', 'modern', 'epic'].indexed)
            _template(i, title: 'World $i', genre: genre),
        ],
      );
      await choices.load();
      final reveal = PickReveal(choices)..start();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: EverloreTheme.dark,
          home: Scaffold(
            body: OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        ),
      );
      await _settle(tester);
      for (final label in ['ACOGEDOR', 'TERROR', 'MODERNO', 'ÉPICO']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('COZY'), findsNothing);
      reveal.dispose();
    });

    testWidgets(
      'while loading no card shows, then all four appear in the same frame (assert 4 cards at once, never 1-3)',
      (tester) async {
        final completer = Completer<List<WorldTemplate>>();
        final templates = [
          _template(1, title: 'T1', imageUrl: 'https://cdn/1.png'),
          _template(2, title: 'T2', imageUrl: 'https://cdn/2.png'),
          _template(3, title: 'T3', imageUrl: 'https://cdn/3.png'),
          _template(4, title: 'T4', imageUrl: 'https://cdn/4.png'),
        ];

        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) => completer.future,
        );

        // Kick off loading
        unawaited(choices.load());
        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // While loading: 4 card backs are shown, exactly 0 front cards show
        expect(find.byType(OnboardingDealtCard), findsNWidgets(4));
        expect(find.byType(EverloreNetworkImage), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(1)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(2)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(3)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(4)}')), findsNothing);

        // Complete the loader
        completer.complete(templates);
        await tester.idle();

        // Settle past reveal
        await _settle(tester);

        // In this frame, all four appear at once (never 1, 2, or 3)
        final cardsCount = find.byType(EverloreNetworkImage).evaluate().length;
        expect(cardsCount, isNot(1));
        expect(cardsCount, isNot(2));
        expect(cardsCount, isNot(3));
        expect(cardsCount, 4);

        expect(find.byKey(ValueKey('starter.card.${_id(1)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(2)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(3)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(4)}')), findsOneWidget);
        reveal.dispose();
      },
    );

    testWidgets(
      'the grid swap is one fade via AnimatedSwitcher keyed by the set ids (220 ms), and the same for Show me others',
      (tester) async {
        final loadGate = Completer<List<WorldTemplate>>();
        final set1 = [
          _template(1, title: 'Set1 A', imageUrl: 'https://cdn/1.png'),
          _template(2, title: 'Set1 B', imageUrl: 'https://cdn/2.png'),
          _template(3, title: 'Set1 C', imageUrl: 'https://cdn/3.png'),
          _template(4, title: 'Set1 D', imageUrl: 'https://cdn/4.png'),
        ];
        final set2 = [
          _template(5, title: 'Set2 A', imageUrl: 'https://cdn/5.png'),
          _template(6, title: 'Set2 B', imageUrl: 'https://cdn/6.png'),
          _template(7, title: 'Set2 C', imageUrl: 'https://cdn/7.png'),
          _template(8, title: 'Set2 D', imageUrl: 'https://cdn/8.png'),
        ];

        var callCount = 0;
        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async {
            callCount++;
            if (callCount == 1) {
              return await loadGate.future;
            }
            return set2;
          },
        );

        unawaited(choices.load());
        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // Initial state before cards arrive: 4 card backs
        expect(find.byType(OnboardingDealtCard), findsNWidgets(4));

        // Let set1 arrive
        loadGate.complete(set1);
        await tester.idle();
        await _settle(tester);

        // AnimatedSwitcher config for swap
        final switcherFinder = find.byType(AnimatedSwitcher);
        expect(switcherFinder, findsOneWidget);
        final switcher = tester.widget<AnimatedSwitcher>(switcherFinder);
        expect(switcher.duration, const Duration(milliseconds: 220));

        // Cards grid is keyed by set 1's ids
        final expectedKeySet1 = ValueKey(set1.map((c) => c.id).join(','));
        expect(find.byKey(expectedKeySet1), findsOneWidget);
        expect(find.text('Set1 A'), findsOneWidget);

        // Tap "Show me others"
        final showOthersBtn = find.text('Show me others');
        expect(showOthersBtn, findsOneWidget);
        await tester.tap(showOthersBtn);

        // Settle the swap cross-fade
        await _settle(tester);

        // Cards grid is keyed by set 2's ids
        final expectedKeySet2 = ValueKey(set2.map((c) => c.id).join(','));
        expect(find.byKey(expectedKeySet2), findsOneWidget);
        expect(find.text('Set2 A'), findsOneWidget);
        expect(find.text('Set1 A'), findsNothing);
        reveal.dispose();
      },
    );

    testWidgets(
      'before revealed: 4 card backs, no _StarterCard front visible, a tap on a card does not call onPick, Show me others is disabled',
      (tester) async {
        final templates = [
          _template(1, title: 'Title 1'),
          _template(2, title: 'Title 2'),
          _template(3, title: 'Title 3'),
          _template(4, title: 'Title 4'),
        ];
        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        var picked = false;
        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) => picked = true,
            ),
          ),
        );
        // Step appeared: pump during deal (e.g. 500 ms)
        await tester.pump(const Duration(milliseconds: 500));

        // 4 card backs
        expect(find.byType(OnboardingDealtCard), findsNWidgets(4));

        // No _StarterCard front visible
        expect(find.text('Title 1'), findsNothing);
        expect(find.text('Title 2'), findsNothing);
        expect(find.text('Title 3'), findsNothing);
        expect(find.text('Title 4'), findsNothing);

        // A tap on a card does not call onPick
        await tester.tap(find.byType(OnboardingDealtCard).first);
        await tester.pump();
        expect(picked, isFalse);

        // "Show me others" is disabled at 35% opacity
        final showOthersFinder = find.widgetWithText(
          TextButton,
          'Show me others',
        );
        expect(showOthersFinder, findsOneWidget);
        final button = tester.widget<TextButton>(showOthersFinder);
        expect(button.onPressed, isNull);

        final opacityFinder = find.ancestor(
          of: showOthersFinder,
          matching: find.byType(Opacity),
        );
        expect(opacityFinder, findsWidgets);
        final opacity = tester.widget<Opacity>(opacityFinder.first);
        expect(opacity.opacity, 0.35);
        reveal.dispose();
      },
    );

    testWidgets(
      'at revealed: after the flip duration, 4 fronts with the templates titles, tap calls onPick',
      (tester) async {
        final templates = [
          _template(1, title: 'Title 1'),
          _template(2, title: 'Title 2'),
          _template(3, title: 'Title 3'),
          _template(4, title: 'Title 4'),
        ];
        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        WorldTemplate? pickedCard;
        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (card) => pickedCard = card,
            ),
          ),
        );

        // Settle past deal (1100 ms) and flip (680 ms)
        await tester.pump(const Duration(milliseconds: 1100));
        expect(reveal.phase, PickPhase.revealed);
        await tester.pump(const Duration(milliseconds: 700));

        // 4 fronts with the templates' titles
        expect(find.text('Title 1'), findsOneWidget);
        expect(find.text('Title 2'), findsOneWidget);
        expect(find.text('Title 3'), findsOneWidget);
        expect(find.text('Title 4'), findsOneWidget);

        // Tap calls onPick
        await tester.tap(find.text('Title 1'));
        await tester.pump();
        expect(pickedCard, isNotNull);
        expect(pickedCard!.id, _id(1));
        reveal.dispose();
      },
    );

    testWidgets(
      'reduced motion: no Transform with a rotation is ever built, fronts appear after 220 ms',
      (tester) async {
        final templates = [
          _template(1, title: 'Title 1'),
          _template(2, title: 'Title 2'),
          _template(3, title: 'Title 3'),
          _template(4, title: 'Title 4'),
        ];
        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        final reveal = PickReveal(choices)..start();

        Widget wrapReduced(Widget child) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _wrap(child),
        );

        await tester.pumpWidget(
          wrapReduced(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // 4 backs in place
        expect(find.byType(OnboardingDealtCard), findsNWidgets(4));

        // Check all Transforms in OnboardingPickStep: no rotation is ever built
        final stepTransforms = tester.widgetList<Transform>(
          find.descendant(
            of: find.byType(OnboardingPickStep),
            matching: find.byType(Transform),
          ),
        );
        for (final t in stepTransforms) {
          final s = t.transform.storage;
          expect(s[1], 0.0);
          expect(s[2], 0.0);
          expect(s[4], 0.0);
          expect(s[6], 0.0);
          expect(s[8], 0.0);
          expect(s[9], 0.0);
        }

        // Advance to revealed
        await tester.pump(const Duration(milliseconds: 1100));
        expect(reveal.phase, PickPhase.revealed);

        // Before 220 ms cross-fade finishes (e.g. at 50 ms)
        await tester.pump(const Duration(milliseconds: 50));

        // After 220 ms cross-fade
        await tester.pump(const Duration(milliseconds: 180));
        expect(find.text('Title 1'), findsOneWidget);
        expect(find.text('Title 2'), findsOneWidget);
        expect(find.text('Title 3'), findsOneWidget);
        expect(find.text('Title 4'), findsOneWidget);

        // Again: no rotation Transform is ever built in OnboardingPickStep
        final stepTransformsAfter = tester.widgetList<Transform>(
          find.descendant(
            of: find.byType(OnboardingPickStep),
            matching: find.byType(Transform),
          ),
        );
        for (final t in stepTransformsAfter) {
          final s = t.transform.storage;
          expect(s[1], 0.0);
          expect(s[2], 0.0);
          expect(s[4], 0.0);
          expect(s[6], 0.0);
          expect(s[8], 0.0);
          expect(s[9], 0.0);
        }
        reveal.dispose();
      },
    );

    testWidgets('no overflow at 360x640 and 412x915 at every phase', (
      tester,
    ) async {
      final templates = [
        _template(
          1,
          title: 'Title 1',
          desc: 'A long description 1',
          imageUrl: 'https://cdn/1.png',
        ),
        _template(
          2,
          title: 'Title 2',
          desc: 'A long description 2',
          imageUrl: 'https://cdn/2.png',
        ),
        _template(
          3,
          title: 'Title 3',
          desc: 'A long description 3',
          imageUrl: 'https://cdn/3.png',
        ),
        _template(
          4,
          title: 'Title 4',
          desc: 'A long description 4',
          imageUrl: 'https://cdn/4.png',
        ),
      ];

      final sizes = [
        const Size(320, 568),
        const Size(360, 640),
        const Size(360, 780),
        const Size(393, 852),
        const Size(412, 915),
        const Size(480, 1040),
      ];

      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
            size: size,
          ),
        );

        // Phase: dealing (0 - 1100 ms)
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        // Phase: revealed & flip (1100 ms + 340 ms)
        await tester.pump(const Duration(milliseconds: 450));
        expect(reveal.phase, PickPhase.revealed);
        await tester.pump(const Duration(milliseconds: 340));
        expect(tester.takeException(), isNull);

        // Phase: after flip completed
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(find.byType(EverloreNetworkImage), findsNWidgets(4));
        reveal.dispose();
      }
    });

    testWidgets(
      'with fake choices of three cards, pumping the pick step calls precache for each card\'s cover url once',
      (tester) async {
        final templates = [
          _template(
            1,
            title: 'Card 1',
            imageUrl: 'https://cdn/full1.png',
            imageThumbUrl: 'https://cdn/thumb1.png',
          ),
          _template(
            2,
            title: 'Card 2',
            imageUrl: 'https://cdn/full2.png',
          ),
          _template(
            3,
            title: 'Card 3',
            imageUrl: 'https://cdn/full3.png',
            imageThumbUrl: 'https://cdn/thumb3.png',
          ),
        ];

        final choices = StarterChoices(
          warmer: (urls, {timeout = coverWarmTimeout}) async {},
          loader: ({count = 4, exclude = const []}) async => templates,
        );
        await choices.load();

        final reveal = PickReveal(choices)..start();

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              reveal: reveal,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        final dynamic state = tester.state(find.byType(OnboardingPickStep));
        expect(state.precachedUrls, {
          'https://cdn/thumb1.png',
          'https://cdn/full2.png',
          'https://cdn/thumb3.png',
        });

        // Calling choices changed again does not duplicate or re-add
        choices.notifyListeners();
        await tester.pump();

        expect(state.precachedUrls, {
          'https://cdn/thumb1.png',
          'https://cdn/full2.png',
          'https://cdn/thumb3.png',
        });
        expect(state.precachedUrls.length, 3);
        reveal.dispose();
      },
    );
  });
}
