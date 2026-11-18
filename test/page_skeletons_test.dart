import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/shared/widgets/loading_shimmer.dart';
import 'package:everlore/shared/widgets/page_skeletons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapAt360({required Widget child, double height = 640}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: Size(360, height)),
      child: Scaffold(
        backgroundColor: EverloreTheme.void1,
        body: SizedBox(
          width: 360,
          height: height,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('LoadingShimmer', () {
    testWidgets('paints no sweep before 250 ms, sweeps after', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LoadingShimmer(width: 120, height: 24),
          ),
        ),
      );

      // Frame 0 (0 ms): flat base only, no sweep
      final state0 = tester.state<LoadingShimmerState>(find.byType(LoadingShimmer));
      expect(state0.isSweeping, isFalse);
      expect(find.byType(LoadingShimmer), paints..rrect(color: EverloreTheme.void2));
      expect(tester.getSize(find.byType(LoadingShimmer)), const Size(120, 24));

      // Before 250 ms (200 ms elapsed): still flat base only, no sweep
      await tester.pump(const Duration(milliseconds: 200));
      final state200 = tester.state<LoadingShimmerState>(find.byType(LoadingShimmer));
      expect(state200.isSweeping, isFalse);
      expect(find.byType(LoadingShimmer), paints..rrect(color: EverloreTheme.void2));

      // At / after 250 ms (50 ms more, 250 ms total): sweep begins
      await tester.pump(const Duration(milliseconds: 50));
      final state250 = tester.state<LoadingShimmerState>(find.byType(LoadingShimmer));
      expect(state250.isSweeping, isTrue);

      // Further in: still sweeping
      await tester.pump(const Duration(milliseconds: 100));
      final state350 = tester.state<LoadingShimmerState>(find.byType(LoadingShimmer));
      expect(state350.isSweeping, isTrue);
    });

    testWidgets('shows sweep on first frame with delay: Duration.zero', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LoadingShimmer(
              width: 120,
              height: 24,
              delay: Duration.zero,
            ),
          ),
        ),
      );

      final state = tester.state<LoadingShimmerState>(find.byType(LoadingShimmer));
      expect(state.isSweeping, isTrue);
      expect(tester.getSize(find.byType(LoadingShimmer)), const Size(120, 24));
    });

    testWidgets('respects MediaQuery.disableAnimations', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: LoadingShimmer(
                width: 120,
                height: 24,
                delay: Duration.zero,
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('Page skeletons layout at 360 dp without overflow', () {
    testWidgets('CoverGridSkeleton lays out at 360 dp', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const CoverGridSkeleton(count: 6),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(CoverGridSkeleton), findsOneWidget);
      expect(find.byType(LoadingShimmer), findsNWidgets(6));
    });

    testWidgets('SliverCoverGridSkeleton lays out at 360 dp inside CustomScrollView', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const CustomScrollView(
            slivers: [
              CoverGridSkeleton.sliver(count: 6),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SliverCoverGridSkeleton), findsOneWidget);
      expect(find.byType(LoadingShimmer), findsNWidgets(6));
    });

    testWidgets('ListRowSkeleton (square) lays out at 360 dp', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const ListRowSkeleton(count: 6, leadingSquare: true),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ListRowSkeleton), findsOneWidget);
      expect(find.byType(ListRowItemSkeleton), findsNWidgets(6));
    });

    testWidgets('ListRowSkeleton (circular) lays out at 360 dp', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const ListRowSkeleton(count: 6, leadingSquare: false),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ListRowSkeleton), findsOneWidget);
      expect(find.byType(ListRowItemSkeleton), findsNWidgets(6));
    });

    testWidgets('SliverListRowSkeleton lays out at 360 dp inside CustomScrollView', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const CustomScrollView(
            slivers: [
              ListRowSkeleton.sliver(count: 6),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SliverListRowSkeleton), findsOneWidget);
      expect(find.byType(ListRowItemSkeleton), findsNWidgets(6));
    });

    testWidgets('DetailHeroSkeleton lays out at 360 dp', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const DetailHeroSkeleton(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(DetailHeroSkeleton), findsOneWidget);
    });

    testWidgets('BillingCardsSkeleton lays out at 360 dp', (tester) async {
      await tester.pumpWidget(
        _wrapAt360(
          child: const BillingCardsSkeleton(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(BillingCardsSkeleton), findsOneWidget);
    });
  });

  group('CrossFadeIn', () {
    testWidgets('fades in content over 250 ms', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CrossFadeIn(
              child: Text('Arrived'),
            ),
          ),
        ),
      );

      final fadeFinder = find.descendant(
        of: find.byType(CrossFadeIn),
        matching: find.byType(FadeTransition),
      );
      expect(fadeFinder, findsOneWidget);

      // Frame 0: opacity is 0.0
      FadeTransition fade = tester.widget(fadeFinder);
      expect(fade.opacity.value, 0.0);

      // 125 ms: opacity is ~0.5
      await tester.pump(const Duration(milliseconds: 125));
      fade = tester.widget(fadeFinder);
      expect(fade.opacity.value, greaterThan(0.0));
      expect(fade.opacity.value, lessThan(1.0));

      // 125 ms more (total 250 ms): opacity reaches 1.0
      await tester.pump(const Duration(milliseconds: 125));
      fade = tester.widget(fadeFinder);
      expect(fade.opacity.value, 1.0);
    });
  });
}
