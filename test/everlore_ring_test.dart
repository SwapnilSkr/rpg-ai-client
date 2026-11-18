import 'package:everlore/shared/widgets/everlore_ring.dart';
import 'package:everlore/shared/widgets/neu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EverloreRing', () {
    testWidgets(
      'paints nothing before 250 ms, keeps its size, and paints something after',
      (tester) async {
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: EverloreRing(size: 20),
            ),
          ),
        );

        // Frame 0: paints nothing, but box size is already 20x20
        expect(find.byType(EverloreRing), paintsNothing);
        expect(tester.getSize(find.byType(EverloreRing)), const Size(20, 20));

        // Before 250 ms (e.g. 200 ms elapsed): still paints nothing, size stays 20x20
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(EverloreRing), paintsNothing);
        expect(tester.getSize(find.byType(EverloreRing)), const Size(20, 20));

        // At / after 250 ms (e.g. 50 ms more, total 250 ms): paints something, size 20x20
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(EverloreRing), isNot(paintsNothing));
        expect(tester.getSize(find.byType(EverloreRing)), const Size(20, 20));

        // Further in (after 250 ms, e.g. 150 ms more): still paints, keeps size
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.byType(EverloreRing), isNot(paintsNothing));
        expect(tester.getSize(find.byType(EverloreRing)), const Size(20, 20));
      },
    );

    testWidgets('shows on first frame with delay: Duration.zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: EverloreRing(
              size: 24,
              delay: Duration.zero,
            ),
          ),
        ),
      );

      // Shows immediately on the first frame
      expect(find.byType(EverloreRing), isNot(paintsNothing));
      expect(tester.getSize(find.byType(EverloreRing)), const Size(24, 24));
    });

    testWidgets('respects MediaQuery.disableAnimations', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: EverloreRing(
                size: 20,
                delay: Duration.zero,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(EverloreRing), isNot(paintsNothing));
    });
  });

  group('NeuButton waiting state', () {
    testWidgets(
      "loading: true, loadingLabel: 'Saving…' shows that text and no label text",
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: NeuButton(
                  label: 'Save',
                  loadingLabel: 'Saving…',
                  loading: true,
                  onTap: () {},
                ),
              ),
            ),
          ),
        );

        // Shows loadingLabel text
        expect(find.text('Saving…'), findsOneWidget);
        // Does not show idle label text
        expect(find.text('Save'), findsNothing);
        // Shows EverloreRing with size 16
        expect(find.byType(EverloreRing), findsOneWidget);
        final ring = tester.widget<EverloreRing>(find.byType(EverloreRing));
        expect(ring.size, 16);
      },
    );

    testWidgets('loading: true without loadingLabel shows ring alone (size 18)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: NeuButton(
                label: 'Save',
                loading: true,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      // Does not show idle label text
      expect(find.text('Save'), findsNothing);
      // Shows EverloreRing with size 18
      expect(find.byType(EverloreRing), findsOneWidget);
      final ring = tester.widget<EverloreRing>(find.byType(EverloreRing));
      expect(ring.size, 18);
    });
  });
}
