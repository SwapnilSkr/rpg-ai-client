import 'package:everlore/core/guide/guide_anchor.dart';
import 'package:everlore/core/guide/guide_beat.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/guide/guide_flows.dart';
import 'package:everlore/core/guide/guide_motion.dart';
import 'package:everlore/core/guide/widgets/guide_cutout.dart';
import 'package:everlore/core/guide/widgets/guide_host.dart';
import 'package:everlore/core/guide/widgets/guide_speech_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// A beat whose target has to be scrolled into view must show nothing but the
// dim until the scroll has landed, then show its opening and card once, where
// they will stay. The Chronicle's "Tomes" beat used to open its card at the top
// of the screen against the half-scrolled list and jump below it a moment
// later (owner, 2026-11-29).

const _flow = GuideFlow(
  id: 'test.settle',
  label: 'Settle arc',
  beats: [GuideBeat(anchor: 'test.tomes', title: 'The Tomes', body: 'Four.')],
);

/// Test surface is 800x600. The group is 360 tall — taller than half the
/// viewport, so it is scrolled to the top — and starts [top] down the page.
Widget _page(ScrollController controller, {required double top}) => MaterialApp(
  home: GuideHost(
    child: Scaffold(
      body: SingleChildScrollView(
        controller: controller,
        child: Column(
          children: [
            SizedBox(height: top),
            GuideAnchor(
              id: 'test.tomes',
              child: Container(
                height: 360,
                decoration: BoxDecoration(
                  color: const Color(0xFF332211),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 1500),
          ],
        ),
      ),
    ),
  ),
);

/// What is painted of the beat on one frame.
class _Frame {
  final double scroll;
  final double cardOpacity;
  final Rect? card;
  final Rect? hole;
  _Frame(this.scroll, this.cardOpacity, this.card, this.hole);
}

_Frame _look(WidgetTester tester, ScrollController controller) {
  final card = find.byType(GuideSpeechCard);
  var opacity = 0.0;
  Rect? rect;
  if (card.evaluate().isNotEmpty) {
    rect = tester.getRect(card);
    opacity = 1;
    // Every ancestor opacity multiplies in, whichever widget draws it.
    for (final element
        in find.ancestor(of: card, matching: find.byType(Opacity)).evaluate()) {
      opacity *= (element.renderObject as RenderOpacity).opacity;
    }
    for (final element
        in find
            .ancestor(of: card, matching: find.byType(AnimatedOpacity))
            .evaluate()) {
      final box = element.findRenderObject();
      if (box is RenderAnimatedOpacity) opacity *= box.opacity.value;
    }
  }
  final cutouts = tester.widgetList<GuideCutout>(find.byType(GuideCutout));
  final hole = cutouts.isEmpty ? null : cutouts.first.hole?.outerRect;
  return _Frame(controller.offset, opacity, rect, hole);
}

/// Run an arc from its first frame to well after everything has settled,
/// recording every frame. `replay` ran in the real zone, so the reveal's
/// continuation needs a real turn of the event loop to see the scroll end.
Future<List<_Frame>> _record(
  WidgetTester tester,
  ScrollController controller,
) async {
  await tester.runAsync(() => guide.replay(_flow));
  final frames = <_Frame>[];
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    frames.add(_look(tester, controller));
  }
  return frames;
}

void main() {
  setUp(() async {
    await guide.onSignedOut();
    GuideController.arcGap = Duration.zero;
  });

  tearDown(() async {
    await guide.onSignedOut();
    GuideController.arcGap = Duration.zero;
  });

  // Visible enough to resolve (the owner's case: some of the tomes already on
  // screen), yet running off the bottom, so the beat starts a scroll.
  for (final (name, top) in [
    ('part-visible', 300.0),
    ('scrolled past', 500.0),
  ]) {
    testWidgets(
      'a $name target shows nothing of the beat until it has landed',
      (tester) async {
        final controller = ScrollController();
        await tester.pumpWidget(_page(controller, top: top));
        final frames = await _record(tester, controller);

        final end = frames.last;
        expect(end.scroll, greaterThan(top - 60), reason: 'the page scrolled');
        expect(end.scroll, lessThan(top + 1));
        expect(end.cardOpacity, closeTo(1, 0.01), reason: 'the card arrived');
        expect(end.hole, isNotNull);

        // While the page is still moving, no card and no opening is drawn.
        var scrolling = 0;
        for (final f in frames) {
          if ((f.scroll - end.scroll).abs() < 0.5) continue;
          scrolling++;
          expect(
            f.cardOpacity,
            lessThan(0.01),
            reason: 'card visible mid-scroll at offset ${f.scroll}',
          );
          expect(f.hole, isNull, reason: 'opening drawn mid-scroll');
        }
        expect(scrolling, greaterThan(5), reason: 'there was a scroll to hide');

        // Once any of it is visible, the card never moves again.
        final visible = frames.where((f) => f.cardOpacity > 0.01).toList();
        expect(visible, isNotEmpty);
        for (final f in visible) {
          expect(f.card!.top, closeTo(end.card!.top, GuideMotion.rise + 0.5));
          expect(f.card!.height, closeTo(end.card!.height, 0.5));
          expect(f.hole == null || f.hole!.top.isFinite, isTrue);
        }
        // ...and it sits clear of the lit group rather than over it.
        expect(end.card!.top, greaterThanOrEqualTo(end.hole!.bottom - 0.5));

        guide.skip();
        await tester.pump(const Duration(milliseconds: 500));
      },
    );
  }

  testWidgets('a target already in place is shown without any wait', (
    tester,
  ) async {
    final controller = ScrollController();
    await tester.pumpWidget(_page(controller, top: 100));
    final frames = await _record(tester, controller);
    expect(frames.last.scroll, 0);
    expect(frames.last.cardOpacity, closeTo(1, 0.01));
    expect(frames.last.hole, isNotNull);
    // No scroll, so nothing held it back: it is up within a second.
    final up = frames.indexWhere((f) => f.cardOpacity > 0.9);
    expect(up, lessThan(60));

    guide.skip();
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets(
    'a target that never resolves after the reveal still gets its card',
    (tester) async {
      // Mounted, so the guide scrolls for it, but the scroll can never bring it
      // on screen (painted far outside the viewport). Holding the card for a
      // rect that never comes would leave an invisible card under the dim with
      // no Skip or Next.
      final controller = ScrollController();
      await tester.pumpWidget(
        MaterialApp(
          home: GuideHost(
            child: Scaffold(
              body: SingleChildScrollView(
                controller: controller,
                child: Column(
                  children: [
                    const SizedBox(height: 300),
                    Transform.translate(
                      offset: const Offset(0, 5000),
                      child: GuideAnchor(
                        id: 'test.tomes',
                        child: const SizedBox(width: 100, height: 360),
                      ),
                    ),
                    const SizedBox(height: 1500),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() => guide.replay(_flow));
      var sawReveal = false;
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        sawReveal = sawReveal || guide.isRevealing;
      }
      expect(sawReveal, isTrue, reason: 'the guide scrolled for it');
      expect(guide.activeFlow, isNotNull, reason: 'the beat is still running');
      expect(guide.isRevealing, isFalse);
      expect(_look(tester, controller).cardOpacity, closeTo(1, 0.01));
      final skip = find.text('Skip');
      expect(skip, findsOneWidget);
      await tester.tap(skip);
      await tester.pump(const Duration(milliseconds: 500));
      expect(guide.activeFlow, isNull, reason: 'Skip must be tappable');
    },
  );

  testWidgets(
    'every beat card fits a 360x640 phone without scrolling inside it',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The card is placed in the band left beside the lit control; the smallest
      // band it is ever offered is a third of the usable height (`minBand`).
      // Taller than that and it would have to scroll inside the band.
      const room = (640 - 24 - 34) * 0.5;
      var worst = 0.0;
      for (final flow in GuideFlows.all) {
        for (var i = 0; i < flow.beats.length; i++) {
          await tester.pumpWidget(
            MaterialApp(
              home: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GuideSpeechCard(
                    reduce: true,
                    beat: flow.beats[i],
                    step: i,
                    total: flow.beats.length,
                    onNext: () {},
                    onSkip: () {},
                    onBack: i > 0 ? () {} : null,
                  ),
                ),
              ),
            ),
          );
          final height = tester.getSize(find.byType(GuideSpeechCard)).height;
          worst = height > worst ? height : worst;
          expect(
            height,
            lessThanOrEqualTo(room),
            reason: '${flow.id} beat $i is ${height.round()}pt tall',
          );
        }
      }
      // ignore: avoid_print
      print('tallest guide card at 360x640: ${worst.round()}pt');
    },
  );
}
