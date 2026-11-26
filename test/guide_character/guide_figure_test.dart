import 'dart:io';

import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

GuideManifest _manifest() =>
    GuideManifest.parse(File('assets/guide/manifest.json').readAsStringSync());

Widget _host(Widget child, {double width = 280}) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFF0F0C0A),
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

double _bodyOpacity(WidgetTester t, GuidePose p) => t
    .widget<AnimatedOpacity>(find.byKey(ValueKey('guide.body.${p.name}')))
    .opacity;

void main() {
  testWidgets('280 px wide: lays out, no overflow, crop height 0.67 of frame', (
    t,
  ) async {
    final ctrl = GuideFigureController();
    await t.pumpWidget(
      _host(GuideFigure(controller: ctrl, manifest: _manifest())),
    );
    expect(t.takeException(), isNull);
    // width 280 -> the frame scaled to 280 wide, cropped to 0.67 of the height
    final m = _manifest();
    final size = t.getSize(find.byType(GuideFigure));
    expect(size.width, 280);
    expect(size.height, closeTo(280 / m.width * m.height * 0.67, 0.01));
    await t.pumpWidget(const SizedBox());
    ctrl.dispose();
  });

  testWidgets('a custom crop changes the height', (t) async {
    await t.pumpWidget(_host(GuideFigure(crop: 1, manifest: _manifest())));
    expect(
      t.getSize(find.byType(GuideFigure)).height,
      closeTo(280 / _manifest().width * _manifest().height, 0.01),
    );
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('parts sit at the manifest positions', (t) async {
    final m = _manifest();
    await t.pumpWidget(_host(GuideFigure(manifest: m)));
    final p = m.part('eyes_open');
    final pos = t.widget<Positioned>(
      find.ancestor(
        of: find.byKey(ValueKey('guide.part.${p.file}')),
        matching: find.byType(Positioned),
      ),
    );
    expect([pos.left, pos.top, pos.width, pos.height], [p.x, p.y, p.w, p.h]);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('pose, mouth, brow and blink reach the right asset', (t) async {
    final ctrl = GuideFigureController();
    await t.pumpWidget(
      _host(GuideFigure(controller: ctrl, manifest: _manifest())),
    );
    expect(_bodyOpacity(t, GuidePose.folded), 1);
    expect(_bodyOpacity(t, GuidePose.point), 0);
    // each layer really draws its own file, not just its own opacity
    for (final p in GuidePose.values) {
      final img = t.widget<Image>(
        find.descendant(
          of: find.byKey(ValueKey('guide.body.${p.name}')),
          matching: find.byType(Image),
        ),
      );
      expect(
        (img.image as AssetImage).assetName,
        'assets/guide/body_${p.name}.webp',
      );
    }
    expect(
      find.byKey(const ValueKey('guide.part.mouth_smirk.webp')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide.part.brows_level.webp')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide.part.eyes_open.webp')),
      findsOneWidget,
    );

    ctrl.pose(GuidePose.greet);
    ctrl.mouth(GuideMouth.smile);
    ctrl.raiseBrow(hold: const Duration(milliseconds: 500));
    await t.pump();
    expect(_bodyOpacity(t, GuidePose.greet), 1);
    expect(_bodyOpacity(t, GuidePose.folded), 0);
    expect(
      find.byKey(const ValueKey('guide.part.mouth_smile.webp')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide.part.brows_raised.webp')),
      findsOneWidget,
    );

    ctrl.blinkNow();
    await t.pump();
    expect(
      find.byKey(const ValueKey('guide.part.eyes_half.webp')),
      findsOneWidget,
    );
    await t.pump(const Duration(milliseconds: 60));
    expect(
      find.byKey(const ValueKey('guide.part.eyes_closed.webp')),
      findsOneWidget,
    );
    await t.pump(const Duration(milliseconds: 500));
    expect(
      find.byKey(const ValueKey('guide.part.eyes_open.webp')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide.part.brows_level.webp')),
      findsOneWidget,
    );

    await t.pumpWidget(const SizedBox());
    ctrl.dispose();
  });

  testWidgets('breathing moves the frame; reduceMotion keeps it still', (
    t,
  ) async {
    Matrix4 breath() => t
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(GuideFigure),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform;
    await t.pumpWidget(_host(GuideFigure(manifest: _manifest())));
    await t.pump(const Duration(milliseconds: 1050)); // quarter period: sin = 1
    expect(breath().getMaxScaleOnAxis(), greaterThan(1.0));
    await t.pumpWidget(const SizedBox());

    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(GuideFigure(manifest: _manifest())),
      ),
    );
    await t.pump(const Duration(milliseconds: 1050));
    expect(breath().isIdentity(), isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('reduceMotion still blinks', (t) async {
    final ctrl = GuideFigureController();
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(GuideFigure(controller: ctrl, manifest: _manifest())),
      ),
    );
    ctrl.blinkNow();
    await t.pump();
    expect(
      find.byKey(const ValueKey('guide.part.eyes_half.webp')),
      findsOneWidget,
    );
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpWidget(const SizedBox());
    ctrl.dispose();
  });

  testWidgets('disposing the figure leaves no timers and no running ticker', (
    t,
  ) async {
    // The testing binding fails the test on a pending timer at teardown.
    final ctrl = GuideFigureController();
    await t.pumpWidget(
      _host(GuideFigure(controller: ctrl, manifest: _manifest())),
    );
    ctrl.raiseBrow();
    ctrl.blinkNow();
    await t.pumpWidget(const SizedBox());
    ctrl.dispose();
  });

  testWidgets('TickerMode off pauses breathing and blinking', (t) async {
    final ctrl = GuideFigureController();
    await t.pumpWidget(
      _host(
        TickerMode(
          enabled: false,
          child: GuideFigure(controller: ctrl, manifest: _manifest()),
        ),
      ),
    );
    var changes = 0;
    ctrl.addListener(() => changes++);
    // Past the longest blink wait (6 s): a running blink loop would have fired.
    await t.pump(const Duration(seconds: 7));
    expect(changes, 0);
    // And the breath ticker is muted, so the tree settles.
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    ctrl.dispose();
  });
}
