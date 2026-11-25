import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/features/play/presentation/play_screen.dart';
import 'package:everlore/features/play/presentation/widgets/language_offer_line.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:everlore/shared/widgets/everlore_ring.dart';

const _pt = StoryLanguage(code: 'pt', label: 'Português');
const _es = StoryLanguage(code: 'es', label: 'Español');
const _en = StoryLanguage(code: 'en', label: 'English');

Widget _wrapWithTheme({
  required Widget child,
  double textScale = 1.0,
  Size size = const Size(360, 800),
  EdgeInsets viewInsets = EdgeInsets.zero,
}) {
  return MaterialApp(
    theme: ThemeData.dark(),
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        platformBrightness: Brightness.dark,
        viewInsets: viewInsets,
      ),
      child: Scaffold(
        backgroundColor: EverloreTheme.void0,
        body: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LanguageOfferLine', () {
    testWidgets('renders question, accept, decline for Portuguese', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: _pt,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      expect(find.text('Prefere jogar em português?'), findsOneWidget);
      expect(find.text('Sim'), findsOneWidget);
      expect(find.text('Agora não'), findsOneWidget);
    });

    testWidgets('renders question, accept, decline for Spanish', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: _es,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      expect(find.text('¿Prefieres jugar en español?'), findsOneWidget);
      expect(find.text('Sí'), findsOneWidget);
      expect(find.text('Ahora no'), findsOneWidget);
    });

    testWidgets('tapping accept invokes onAccept', (tester) async {
      var accepted = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: _pt,
            onAccept: () => accepted = true,
            onDecline: () {},
          ),
        ),
      );

      await tester.tap(find.text('Sim'));
      await tester.pump();
      expect(accepted, isTrue);
    });

    testWidgets('tapping decline invokes onDecline', (tester) async {
      var declined = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: _pt,
            onAccept: () {},
            onDecline: () => declined = true,
          ),
        ),
      );

      await tester.tap(find.text('Agora não'));
      await tester.pump();
      expect(declined, isTrue);
    });

    testWidgets('saving state (isSwitching: true) shows ring, keeps label, disables buttons', (tester) async {
      var accepted = false;
      var declined = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: _pt,
            isSwitching: true,
            onAccept: () => accepted = true,
            onDecline: () => declined = true,
          ),
        ),
      );

      // Label is kept in place alongside the gold ring
      expect(find.text('Sim'), findsOneWidget);
      expect(find.byType(EverloreRing), findsOneWidget);

      // Buttons are disabled
      await tester.tap(find.text('Sim'));
      await tester.pump();
      expect(accepted, isFalse);

      await tester.tap(find.text('Agora não'));
      await tester.pump();
      expect(declined, isFalse);
    });

    testWidgets('hidden when null or unknown offer text', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: null,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      expect(find.byType(Text), findsNothing);

      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferLine(
            offer: const StoryLanguage(code: 'unknown', label: 'Unknown'),
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('LanguageOfferSlot animates with fade and size transition', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          child: LanguageOfferSlot(
            offer: _pt,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      expect(find.text('Prefere jogar em português?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LanguageOfferSlot),
          matching: find.byType(SizeTransition),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(LanguageOfferSlot),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );
    });

    testWidgets('360 dp at 1.6 scale, dark theme, keyboard open: no overflow, tap target >= 44dp, semantics clean', (tester) async {
      tester.view.physicalSize = const Size(360 * 2.0, 800 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _wrapWithTheme(
          textScale: 1.6,
          size: const Size(360, 800),
          viewInsets: const EdgeInsets.only(bottom: 300),
          child: LanguageOfferLine(
            offer: _pt,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );

      // Verify no overflow occurred
      expect(tester.takeException(), isNull);
      expect(find.text('Prefere jogar em português?'), findsOneWidget);
      expect(find.text('Sim'), findsOneWidget);
      expect(find.text('Agora não'), findsOneWidget);

      // Check tap targets are >= 44 dp
      final acceptInkWell = find.ancestor(
        of: find.text('Sim'),
        matching: find.byType(InkWell),
      );
      final declineInkWell = find.ancestor(
        of: find.text('Agora não'),
        matching: find.byType(InkWell),
      );

      final acceptSize = tester.getSize(acceptInkWell);
      final declineSize = tester.getSize(declineInkWell);

      expect(acceptSize.height, greaterThanOrEqualTo(44.0));
      expect(acceptSize.width, greaterThanOrEqualTo(44.0));
      expect(declineSize.height, greaterThanOrEqualTo(44.0));
      expect(declineSize.width, greaterThanOrEqualTo(44.0));

      // Screen reader labels: Semantics exists and inner text is excluded
      expect(
        find.bySemanticsLabel('Sim'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Agora não'),
        findsOneWidget,
      );
    });
  });

  group('SettingsSheet Story language row', () {
    Widget buildSheet({
      List<StoryLanguage> replyLanguages = const [],
      String initialReplyLanguage = 'en',
      Future<bool> Function(String, String, String?, String, String, String?, String)? onApply,
      double textScale = 1.0,
      Size size = const Size(360, 800),
      EdgeInsets viewInsets = EdgeInsets.zero,
    }) {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
            platformBrightness: Brightness.dark,
            viewInsets: viewInsets,
          ),
          child: Scaffold(
            body: SettingsSheet(
              artAsset: 'assets/art/forge-muse.webp',
              initialPov: 'third',
              initialMode: 'narrative',
              initialVoiceOverride: null,
              worldVoice: '',
              initialTone: 'modern',
              initialLength: 'medium',
              initialPersonaId: null,
              isGmWorld: true,
              personas: const [],
              initialReplyLanguage: initialReplyLanguage,
              replyLanguages: replyLanguages,
              onApply: onApply ?? (_, __, ___, ____, _____, ______, _______) async => true,
              onReset: () {},
              onDelete: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('hidden when replyLanguages is empty', (tester) async {
      await tester.pumpWidget(buildSheet(replyLanguages: const []));
      await tester.pump();

      expect(find.text('STORY LANGUAGE'), findsNothing);
      expect(
        find.text('Replies from your next message are in this language.'),
        findsNothing,
      );
    });

    testWidgets('shows row and helper line, with initial language selected', (tester) async {
      await tester.pumpWidget(
        buildSheet(
          replyLanguages: const [_en, _pt, _es],
          initialReplyLanguage: 'pt',
        ),
      );
      await tester.pump();

      expect(find.text('STORY LANGUAGE'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Português'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(
        find.text('Replies from your next message are in this language.'),
        findsOneWidget,
      );

      // Verify Português is selected and English is not
      final ptSemantics = tester.getSemantics(find.bySemanticsLabel('Português'));
      final enSemantics = tester.getSemantics(find.bySemanticsLabel('English'));
      expect(ptSemantics.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(enSemantics.flagsCollection.isSelected, ui.Tristate.isFalse);
      // A screen reader can tap it.
      expect(
        enSemantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
        isTrue,
      );

      // Initially no changes
      expect(find.text('No changes'), findsOneWidget);
    });

    testWidgets('selecting a new language stages change and applies it', (tester) async {
      String? appliedLanguage;
      await tester.pumpWidget(
        buildSheet(
          replyLanguages: const [_en, _pt, _es],
          initialReplyLanguage: 'en',
          onApply: (pov, mode, voice, tone, length, personaId, replyLanguage) async {
            appliedLanguage = replyLanguage;
            return true;
          },
        ),
      );
      await tester.pump();

      expect(find.text('No changes'), findsOneWidget);

      // Tap Português
      await tester.tap(find.text('Português'));
      await tester.pump();

      // Now dirty: Apply changes button appears
      expect(find.text('Apply changes'), findsOneWidget);

      final ptSemantics = tester.getSemantics(find.bySemanticsLabel('Português'));
      expect(ptSemantics.flagsCollection.isSelected, ui.Tristate.isTrue);

      // Tap Apply changes
      await tester.tap(find.text('Apply changes'));
      await tester.pump();

      expect(appliedLanguage, 'pt');
    });

    testWidgets('360 dp at 1.6 scale: no overflow and tap targets >= 44dp', (tester) async {
      tester.view.physicalSize = const Size(360 * 2.0, 800 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildSheet(
          replyLanguages: const [_en, _pt, _es],
          initialReplyLanguage: 'en',
          textScale: 1.6,
          size: const Size(360, 800),
          viewInsets: const EdgeInsets.only(bottom: 300),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('STORY LANGUAGE'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Português'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);

      // Check each option container size >= 44 dp height
      for (final label in ['English', 'Português', 'Español']) {
        final optionFinder = find.ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        );
        final size = tester.getSize(optionFinder);
        expect(size.height, greaterThanOrEqualTo(44.0));
      }
    });
  });
}
