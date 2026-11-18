import 'dart:async';

import 'package:everlore/features/play/presentation/play_screen.dart';
import 'package:everlore/features/play/presentation/widgets/player_input.dart';
import 'package:everlore/shared/widgets/world_opening_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _title = 'The Iron Verdict';

Widget _app(Widget home) => MaterialApp(
  // A notch, so a layout that ignores the safe area would show up.
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 24)),
    child: child!,
  ),
  home: home,
);

Future<Offset> _titleInDialog(WidgetTester tester) async {
  final done = Completer<void>();
  await tester.pumpWidget(
    _app(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showWorldOpening<void>(
              context,
              title: _title,
              task: () => done.future,
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pump(const Duration(milliseconds: 400));
  final at = tester.getTopLeft(find.text(_title));
  await tester.pumpWidget(const SizedBox());
  return at;
}

Future<Offset> _titleInline(WidgetTester tester) async {
  await tester.pumpWidget(
    _app(
      Scaffold(
        body: Stack(
          children: [
            Column(
              children: const [
                SizedBox(height: 90, width: double.infinity),
                Expanded(child: SizedBox()),
              ],
            ),
            const Positioned.fill(
              child: PlayOpeningOverlay(show: true, title: _title),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  final at = tester.getTopLeft(find.text(_title));
  await tester.pumpWidget(const SizedBox());
  return at;
}

void main() {
  group('opening screen hand-over', () {
    testWidgets('the title sits at the same place in the dialog and inline', (
      tester,
    ) async {
      final dialog = await _titleInDialog(tester);
      final inline = await _titleInline(tester);
      expect(inline, dialog);
    });

    testWidgets('inside the story column (the old layout) it sits elsewhere', (
      tester,
    ) async {
      // The cause of the jump: the same view below a header is shorter, so its
      // centred title moves. This keeps the test above honest.
      final dialog = await _titleInDialog(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Column(
              children: const [
                SizedBox(height: 90),
                Expanded(
                  child: WorldOpeningView(title: _title, startVisible: true),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      final nested = tester.getTopLeft(find.text(_title));
      await tester.pumpWidget(const SizedBox());
      expect(nested, isNot(dialog));
    });

    testWidgets('it fades away once show turns false', (tester) async {
      Widget build(bool show) => _app(
        Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: PlayOpeningOverlay(show: show, title: _title),
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(_title), findsOneWidget);
      await tester.pumpWidget(build(false));
      await tester.pump(const Duration(milliseconds: 100));
      // Mid-fade: still there, so there is no cut.
      expect(find.text(_title), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_title), findsNothing);
    });

    test(
      'the opening stays while loaded but empty, goes once events exist',
      () {
        bool held({
          bool hasEvents = false,
          bool error = false,
          bool gaveUp = false,
        }) => playOpeningHeld(
          hasOpening: true,
          hasEvents: hasEvents,
          hasError: error,
          gaveUp: gaveUp,
        );
        expect(held(), isTrue); // loaded, no events yet: the dark gap
        expect(held(hasEvents: true), isFalse);
        expect(held(error: true), isFalse);
        expect(held(gaveUp: true), isFalse);
        expect(
          playOpeningHeld(
            hasOpening: false,
            hasEvents: false,
            hasError: false,
            gaveUp: false,
          ),
          isFalse,
        ); // a returning save with no cover is unchanged
      },
    );
  });

  group('composer during the first connect', () {
    Future<void> pumpComposer(
      WidgetTester tester, {
      required bool connecting,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerInput(
              composerLocked: false,
              worldActionsLocked: false,
              hasQueuedSend: false,
              isConnected: false,
              connecting: connecting,
              onSend: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('does not say Reconnecting before the first connect', (
      tester,
    ) async {
      await pumpComposer(tester, connecting: true);
      expect(find.text('Reconnecting…'), findsNothing);
    });

    testWidgets('does say it once the socket has dropped', (tester) async {
      await pumpComposer(tester, connecting: false);
      expect(find.text('Reconnecting…'), findsOneWidget);
    });
  });
}
