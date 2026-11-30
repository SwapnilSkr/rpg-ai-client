import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/features/group_chat/presentation/widgets/group_composer.dart';

void main() {
  late List<String> drafts;
  late List<String> sent;

  Future<void> mount(WidgetTester tester) async {
    drafts = [];
    sent = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: GroupComposer(
              onSend: (t, _) => sent.add(t),
              onDraft: drafts.add,
              onRetryFailed: (_) {},
              onDiscardFailed: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  const pause = Duration(milliseconds: 750);

  testWidgets('a pause fires one draft with the exact send text', (t) async {
    await mount(t);
    await t.enterText(find.byType(TextField), '  hello there  ');
    await t.pump(pause);
    expect(drafts, ['hello there']);
    // The send path trims the same way.
    await t.tap(find.byIcon(Icons.arrow_upward_rounded));
    expect(sent, ['hello there']);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('typing again within 700 ms fires nothing yet', (t) async {
    await mount(t);
    await t.enterText(find.byType(TextField), 'hello');
    await t.pump(const Duration(milliseconds: 500));
    await t.enterText(find.byType(TextField), 'hello w');
    await t.pump(const Duration(milliseconds: 500));
    expect(drafts, isEmpty);
    await t.pump(const Duration(milliseconds: 300));
    expect(drafts, ['hello w']);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the same text twice fires once', (t) async {
    await mount(t);
    await t.enterText(find.byType(TextField), 'hello');
    await t.pump(pause);
    await t.enterText(find.byType(TextField), 'hello!');
    await t.enterText(find.byType(TextField), 'hello');
    await t.pump(pause);
    expect(drafts, ['hello']);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('under 3 characters fires nothing', (t) async {
    await mount(t);
    await t.enterText(find.byType(TextField), 'hi');
    await t.pump(pause);
    expect(drafts, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('sending cancels a pending draft', (t) async {
    await mount(t);
    await t.enterText(find.byType(TextField), 'hello there');
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byIcon(Icons.arrow_upward_rounded));
    await t.pump(pause);
    expect(sent, ['hello there']);
    expect(drafts, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('no onDraft, no timer left behind', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GroupComposer(
            onSend: (_, __) {},
            onRetryFailed: (_) {},
            onDiscardFailed: (_) {},
          ),
        ),
      ),
    );
    await t.enterText(find.byType(TextField), 'hello there');
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });
}
