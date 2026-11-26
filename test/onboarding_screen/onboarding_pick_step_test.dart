import 'dart:async';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_pick_step.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/everlore_network_image.dart';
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
}) =>
    WorldTemplate.fromJson({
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
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: child,
        ),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester, {int steps = 8}) async {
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

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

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

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // No EverloreNetworkImage built
        expect(find.byType(EverloreNetworkImage), findsNothing);

        // Void3 ColoredBoxes are built for cards
        final void3Boxes = tester
            .widgetList<ColoredBox>(find.byType(ColoredBox))
            .where((b) => b.color == EverloreTheme.void3);
        expect(void3Boxes.length, greaterThanOrEqualTo(4));
      },
    );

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

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // While loading: skeleton is shown, exactly 0 cards show
        expect(find.byKey(const ValueKey('starter.cards.skeleton')), findsOneWidget);
        expect(find.byType(EverloreNetworkImage), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(1)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(2)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(3)}')), findsNothing);
        expect(find.byKey(ValueKey('starter.card.${_id(4)}')), findsNothing);

        // Complete the loader
        completer.complete(templates);
        await tester.idle();

        // Pump the single frame when cards arrive
        await tester.pump();

        // In this exact frame, all four appear at once (never 1, 2, or 3)
        final cardsCount = find.byType(EverloreNetworkImage).evaluate().length;
        expect(cardsCount, isNot(1));
        expect(cardsCount, isNot(2));
        expect(cardsCount, isNot(3));
        expect(cardsCount, 4);

        expect(find.byKey(ValueKey('starter.card.${_id(1)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(2)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(3)}')), findsOneWidget);
        expect(find.byKey(ValueKey('starter.card.${_id(4)}')), findsOneWidget);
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

        await tester.pumpWidget(
          _wrap(
            OnboardingPickStep(
              choices: choices,
              onPick: (_) {},
            ),
          ),
        );
        await tester.pump();

        // 1. AnimatedSwitcher config
        final switcherFinder = find.byType(AnimatedSwitcher);
        expect(switcherFinder, findsOneWidget);
        final switcher = tester.widget<AnimatedSwitcher>(switcherFinder);
        expect(switcher.duration, const Duration(milliseconds: 220));

        // Initial state before cards arrive: skeleton
        expect(
          find.byKey(const ValueKey('starter.cards.skeleton')),
          findsOneWidget,
        );

        // Let set1 arrive
        loadGate.complete(set1);
        await tester.idle();
        await _settle(tester);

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
      },
    );

    testWidgets(
      'no overflow at 360x640 and 412x915 with four cards',
      (tester) async {
        final templates = [
          _template(1, title: 'Title 1', desc: 'A long description 1', imageUrl: 'https://cdn/1.png'),
          _template(2, title: 'Title 2', desc: 'A long description 2', imageUrl: 'https://cdn/2.png'),
          _template(3, title: 'Title 3', desc: 'A long description 3', imageUrl: 'https://cdn/3.png'),
          _template(4, title: 'Title 4', desc: 'A long description 4', imageUrl: 'https://cdn/4.png'),
        ];

        final sizes = [const Size(360, 640), const Size(412, 915)];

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

          await tester.pumpWidget(
            _wrap(
              OnboardingPickStep(
                choices: choices,
                onPick: (_) {},
              ),
              size: size,
            ),
          );
          await _settle(tester);

          expect(find.byType(EverloreNetworkImage), findsNWidgets(4));
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
