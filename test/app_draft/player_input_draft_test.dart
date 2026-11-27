import 'package:everlore/features/play/presentation/widgets/player_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _pause = Duration(milliseconds: 700);

void main() {
  late List<String> drafts;
  late List<String> sent;

  Future<void> pump(WidgetTester tester) async {
    drafts = [];
    sent = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayerInput(
            composerLocked: false,
            worldActionsLocked: false,
            hasQueuedSend: false,
            isConnected: true,
            onSend: sent.add,
            onDraft: drafts.add,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  testWidgets('a pause sends the text once; more typing sends the new text', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'hello there');
    await tester.pump(const Duration(milliseconds: 600));
    expect(drafts, isEmpty);
    await tester.pump(const Duration(milliseconds: 100));
    expect(drafts, ['hello there']);

    await type(tester, 'hello there friend');
    await tester.pump(_pause);
    expect(drafts, ['hello there', 'hello there friend']);
  });

  testWidgets('the same text twice is sent once', (tester) async {
    await pump(tester);
    await type(tester, 'hello there');
    await tester.pump(_pause);
    await type(tester, 'hello there ');
    await tester.pump(_pause);
    expect(drafts, ['hello there']);
  });

  testWidgets('under three characters is never sent', (tester) async {
    await pump(tester);
    await type(tester, 'hi');
    await tester.pump(_pause * 2);
    expect(drafts, isEmpty);
  });

  testWidgets('over 600 characters is never sent', (tester) async {
    await pump(tester);
    await type(tester, 'a' * 601);
    await tester.pump(_pause * 2);
    expect(drafts, isEmpty);
  });

  testWidgets('sending cancels a pending draft', (tester) async {
    await pump(tester);
    await type(tester, 'hello there');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    await tester.pump(_pause * 2);
    expect(sent, ['hello there']);
    expect(drafts, isEmpty);
  });

  testWidgets('after a send the same text can be drafted again', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'hello there');
    await tester.pump(_pause);
    expect(drafts, ['hello there']);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    await type(tester, 'hello there');
    await tester.pump(_pause);
    expect(drafts, ['hello there', 'hello there']);
  });
}
