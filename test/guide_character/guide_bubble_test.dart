import 'package:everlore/core/guide/character/guide_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFF0F0C0A),
    body: Center(child: SizedBox(width: 260, child: child)),
  ),
);

/// The letters currently painted opaque (the visible prefix).
String _typed(WidgetTester t) {
  final rich = t.widget<Text>(find.byKey(const ValueKey('guide.bubble.text')));
  final span = rich.textSpan! as TextSpan;
  return (span.children![0] as TextSpan).text!;
}

void main() {
  testWidgets('types about 40 letters a second', (t) async {
    await t.pumpWidget(
      _host(const GuideBubble(text: 'abcdefghijklmnopqrstuvwxyz0123456789')),
    );
    expect(_typed(t), '');
    await t.pump(const Duration(milliseconds: 250));
    expect(_typed(t).length, 10);
    await t.pump(const Duration(milliseconds: 250));
    expect(_typed(t).length, 20);
    await t.pump(const Duration(seconds: 2));
    expect(_typed(t).length, 36);
  });

  testWidgets('a tap while typing shows the whole line; onDone once', (
    t,
  ) async {
    var done = 0;
    await t.pumpWidget(
      _host(
        GuideBubble(
          text: 'A long enough line to still be typing.',
          onDone: () => done++,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(_typed(t).length, 4);
    expect(done, 0);
    await t.tap(find.byType(GuideBubble));
    await t.pump();
    expect(_typed(t), 'A long enough line to still be typing.');
    expect(done, 1);
    await t.tap(find.byType(GuideBubble)); // second tap does nothing
    await t.pump(const Duration(seconds: 3));
    expect(done, 1);
  });

  testWidgets('onDone fires when typing finishes by itself, once', (t) async {
    var done = 0;
    await t.pumpWidget(_host(GuideBubble(text: 'Hi.', onDone: () => done++)));
    await t.pump(const Duration(milliseconds: 80));
    expect(done, 1);
    await t.pump(const Duration(seconds: 2));
    expect(done, 1);
  });

  testWidgets('an empty line is done at once, exactly once', (t) async {
    var done = 0;
    await t.pumpWidget(_host(GuideBubble(text: '', onDone: () => done++)));
    await t.pump();
    expect(done, 1);
    await t.pump(const Duration(seconds: 1));
    expect(done, 1);
  });

  testWidgets('graphemes never split: accents and emoji', (t) async {
    const text = 'Olá, você 👩🏽‍🚀!';
    final n = text.characters.length;
    await t.pumpWidget(_host(const GuideBubble(text: text)));
    for (var i = 1; i <= n; i++) {
      await t.pump(const Duration(milliseconds: 25));
      expect(_typed(t).characters.length, i);
      expect(text.startsWith(_typed(t)), isTrue);
    }
    // the family emoji arrived as one step, never a lone surrogate or joiner
    expect(_typed(t), text);
  });

  testWidgets('a decomposed accent stays with its letter', (t) async {
    const text = 'éa'; // e + combining acute
    await t.pumpWidget(_host(const GuideBubble(text: text)));
    await t.pump(const Duration(milliseconds: 25));
    expect(_typed(t), 'é');
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('new text restarts typing and onDone for the new line', (
    t,
  ) async {
    var done = 0;
    Widget build(String s) => _host(GuideBubble(text: s, onDone: () => done++));
    await t.pumpWidget(build('First line'));
    await t.pump(const Duration(seconds: 1));
    expect(done, 1);
    await t.pumpWidget(build('Second line'));
    expect(_typed(t), '');
    await t.pump(const Duration(milliseconds: 100));
    expect(_typed(t), 'Seco');
    await t.pump(const Duration(seconds: 1));
    expect(done, 2);
  });

  testWidgets('full text is in the semantics label from the start', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _host(const GuideBubble(text: 'Pick one. I will know.')),
    );
    expect(find.bySemanticsLabel('Pick one. I will know.'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    h.dispose();
  });

  testWidgets('skip label shows only with onSkip and calls it', (t) async {
    var skipped = 0;
    await t.pumpWidget(_host(const GuideBubble(text: 'Hi')));
    expect(find.text('Skip'), findsNothing);
    await t.pump(const Duration(seconds: 1));
    await t.pumpWidget(_host(GuideBubble(text: 'Hi', onSkip: () => skipped++)));
    await t.tap(find.text('Skip'));
    expect(skipped, 1);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('dispose mid-typing leaves no timer', (t) async {
    await t.pumpWidget(
      _host(const GuideBubble(text: 'Still typing when removed')),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpWidget(const SizedBox());
    // teardown fails on a pending Timer
  });

  testWidgets('all tails lay out without overflow', (t) async {
    for (final tail in GuideBubbleTail.values) {
      await t.pumpWidget(
        _host(GuideBubble(text: 'Hello there, traveller.', tail: tail)),
      );
      await t.pump(const Duration(seconds: 2));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('GuideBubbleTail.right pads the right side, not the left', (t) async {
    await t.pumpWidget(
      _host(const GuideBubble(text: 'Hello there, traveller.', tail: GuideBubbleTail.right)),
    );
    final paddingWidget = t.widget<Padding>(
      find.descendant(
        of: find.byType(GuideBubble),
        matching: find.byType(Padding),
      ).first,
    );
    final insets = paddingWidget.padding as EdgeInsets;
    expect(insets.right, greaterThan(insets.left));
    expect(insets.right, 28.0);
    expect(insets.left, 14.0);
  });
}
