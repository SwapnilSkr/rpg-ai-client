import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/billing/data/billing_repository.dart';
import 'package:everlore/shared/chat_modes.dart';
import 'package:everlore/shared/narration_tones.dart';
import 'package:everlore/shared/narrative_styles.dart';
import 'package:everlore/shared/text_format.dart';
import 'package:everlore/shared/widgets/age_confirm_dialog.dart';
import 'package:everlore/shared/widgets/error_banner.dart';
import 'package:everlore/shared/widgets/everlore_nav_bar.dart';
import 'package:everlore/shared/widgets/everlore_notice.dart';
import 'package:everlore/shared/widgets/everlore_sheet.dart';
import 'package:everlore/shared/widgets/everlore_top_bar.dart';
import 'package:everlore/shared/widgets/interest_picker.dart';
import 'package:everlore/shared/widgets/mature_content_chip.dart';
import 'package:everlore/shared/widgets/neu.dart';
import 'package:everlore/shared/widgets/story_prose.dart';
import 'package:everlore/shared/widgets/world_opening_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    key: UniqueKey(),
    theme: EverloreTheme.dark,
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: home,
      ),
    ),
  );
}

void _setPhoneSize(WidgetTester tester, {Size size = const Size(360, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });
}

Finder _findSemantics(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
  description: 'Semantics(label: "$label")',
);

Future<void> _pumpSharedSurfaces(
  WidgetTester tester, {
  required Locale locale,
  required double textScale,
}) async {
  final l10n = lookupAppLocalizations(locale);

  // 1. Nav bar + Create chooser sheet
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showCreateChooser(context),
              child: const Text('open_create'),
            ),
          ),
          bottomNavigationBar: EverloreNavBar(
            currentIndex: 0,
            hasUnreadChats: true,
            onSelect: (_) {},
            onCreate: () => showCreateChooser(context),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(find.text(l10n.exploreTitle), findsOneWidget);
  expect(find.text(l10n.sharedNavRealms), findsOneWidget);
  expect(find.text(l10n.groupChatTitle), findsOneWidget);
  expect(find.text(l10n.keepsakesTitle), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.tap(find.text('open_create'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.text(l10n.sharedCreateForgeWorldTitle), findsOneWidget);
  expect(find.text(l10n.sharedCreateForgeWorldSubtitle), findsOneWidget);
  expect(find.text(l10n.sharedCreateCharacterTitle), findsOneWidget);
  expect(find.text(l10n.sharedCreateCharacterSubtitle), findsOneWidget);
  expect(find.text(l10n.sharedCreatePersonaTitle), findsOneWidget);
  expect(find.text(l10n.sharedCreatePersonaSubtitle), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 2. Top bar + Ink balance chip variants + Mature chip + Error banner + SheetGrabHandle
  const unlimitedWallet = BillingWallet(
    balance: 0,
    tier: 'creator',
    monthlyInk: 0,
    dailyStorySafetyCap: 100,
    purchasesEnabled: false,
    simulationEnabled: false,
    unlimitedInk: true,
  );
  const countedWallet = BillingWallet(
    balance: 250,
    tier: 'free',
    monthlyInk: 500,
    dailyStorySafetyCap: 100,
    purchasesEnabled: false,
    simulationEnabled: false,
    unlimitedInk: false,
  );
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EverloreTopBar(
                title: l10n.exploreTitle,
                showBack: false,
                showProfile: true,
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  EverloreInkBalanceChip(previewWallet: unlimitedWallet),
                  SizedBox(width: 12),
                  EverloreInkBalanceChip(previewWallet: countedWallet),
                  SizedBox(width: 12),
                  MatureContentChip(),
                ],
              ),
              const SizedBox(height: 8),
              ErrorBanner(message: 'Network hiccup', onRetry: () {}),
              const SheetGrabHandle(),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(find.byTooltip(l10n.sharedTopBarProfileTooltip), findsOneWidget);
  expect(_findSemantics(l10n.sharedInkUnlimitedSemantic), findsOneWidget);
  expect(_findSemantics(l10n.sharedInkCountSemantic(250)), findsOneWidget);
  expect(find.byTooltip(l10n.sharedInkMembershipTooltip), findsAtLeast(2));
  expect(find.text(l10n.forgeMatureLabel), findsOneWidget);
  expect(find.text(l10n.playRetry), findsOneWidget);
  expect(
    find.descendant(
      of: find.byType(SheetGrabHandle),
      matching: _findSemantics(l10n.playMenuDismissLabel),
    ),
    findsOneWidget,
  );
  expect(tester.takeException(), isNull);

  // 3. Age confirm dialog
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const Scaffold(body: AgeConfirmDialog()),
    ),
  );
  await tester.pump();
  expect(find.text(l10n.sharedAgeConfirmTitle), findsOneWidget);
  expect(find.text(l10n.sharedAgeConfirmBody), findsOneWidget);
  expect(find.text(l10n.sharedAgeConfirmButton), findsOneWidget);
  expect(find.text(l10n.playCancel), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 4. Notice banner
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showEverloreNotice(
                context,
                'Saved',
                duration: const Duration(milliseconds: 500),
              ),
              child: const Text('show_notice'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('show_notice'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(_findSemantics(l10n.playMenuDismissLabel), findsOneWidget);
  expect(tester.takeException(), isNull);
  // Let the short notice timer retire cleanly so no pending timer remains.
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump(const Duration(milliseconds: 300));

  // 5. Dial code picker sheet
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showDialCodePicker(context),
              child: const Text('open_dial'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open_dial'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.text(l10n.sharedDialCodeTitle), findsOneWidget);
  expect(find.text(l10n.sharedDialCodeSearchHint), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 6. ExpandableProse (long text triggers Read more / Show less)
  final longProse = List.filled(20, 'The old lantern hums in the rain.').join(' ');
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: ExpandableProse(
              text: longProse,
              collapsedLines: 2,
              style: EverloreTheme.ui(size: 14, color: EverloreTheme.parchment),
              accent: EverloreTheme.gold,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(find.text(l10n.sharedReadMore), findsOneWidget);
  await tester.tap(find.text(l10n.sharedReadMore));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(find.text(l10n.sharedShowLess), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 7. WorldOpeningView cycling stages (endless animation — timed pumps only!)
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const WorldOpeningView(title: 'The Sunken Keep'),
    ),
  );
  await tester.pump();
  expect(find.text(l10n.sharedOpeningStageGate), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 1500));
  expect(find.text(l10n.sharedOpeningStageStirs), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 1500));
  expect(find.text(l10n.sharedOpeningStageWaiting), findsOneWidget);
  expect(tester.takeException(), isNull);

  // 8. InterestPickerGrid (all families and styles)
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: InterestPickerGrid(
            selected: const {'epic_fantasy', 'noir'},
            onToggle: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  for (final family in kStyleFamilies) {
    expect(find.text(family.labelIn(l10n).toUpperCase()), findsOneWidget);
  }
  for (final style in kInterestStyles) {
    expect(find.text(style.labelIn(l10n)), findsOneWidget);
  }
  expect(tester.takeException(), isNull);
}

void main() {
  group('shared l10n — English verbatim pin (a)', () {
    test('every style family, style, tone, mode, length and scene moment matches original English', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Style families (5)
      expect(famModern.label, 'Modern & Everyday');
      expect(famEpic.label, 'Epic & Adventure');
      expect(famDark.label, 'Atmospheric & Dark');
      expect(famRomance.label, 'Romance & Charged');
      expect(famCozy.label, 'Cozy & Playful');
      expect(famModern.labelIn(en), 'Modern & Everyday');
      expect(famEpic.labelIn(en), 'Epic & Adventure');
      expect(famDark.labelIn(en), 'Atmospheric & Dark');
      expect(famRomance.labelIn(en), 'Romance & Charged');
      expect(famCozy.labelIn(en), 'Cozy & Playful');

      // Narrative styles (22)
      const expectedStyles = <String, (String, String)>{
        '': ('Default', 'Neutral — let the world set its own voice.'),
        'modern_casual': (
          'Modern Casual',
          'Contemporary, conversational — how people actually talk.',
        ),
        'anime': (
          'Anime / Expressive',
          'Lively, emotionally heightened, character-driven.',
        ),
        'tsundere': (
          'Tsundere',
          'Hot-and-cold: prickly outside, secretly soft.',
        ),
        'romcom': ('Rom-Com', 'Warm, witty, flirty banter.'),
        'flirty': ('Flirty / Lustful', 'Charged, sensual tension and desire.'),
        'noir': ('Noir', 'Moody, terse, cynical — shadows and edges.'),
        'slice_of_life': (
          'Slice of Life',
          'Cozy, grounded, gentle everyday moments.',
        ),
        'whimsical': (
          'Whimsical',
          'Playful, imaginative, lightly fantastical.',
        ),
        'epic_fantasy': (
          'Epic Fantasy',
          'Grand, mythic, sweeping high-fantasy.',
        ),
        'grimdark': (
          'Grimdark',
          'Bleak, brutal, morally grey and unflinching.',
        ),
        'yandere': (
          'Yandere',
          'Sweetly obsessive — tender devotion with a dangerous edge.',
        ),
        'dark_romance': (
          'Dark Romance',
          "Dangerous, magnetic, morally grey — the love you shouldn't want.",
        ),
        'shonen': (
          'Shōnen / Battle',
          'Explosive battle-anime energy — guts, rivalry, never giving up.',
        ),
        'cyberpunk': (
          'Cyberpunk',
          'Neon-soaked, high-tech low-life — rain on chrome and megacorps.',
        ),
        'kdrama': (
          'K-Drama',
          'Tender slow-burn — aching longing and feelings too big to say.',
        ),
        'cozy_comfort': (
          'Cozy Comfort',
          'Warm, gentle, safe — a soothing soft place to land.',
        ),
        'dark_academia': (
          'Dark Academia',
          'Gothic and intellectual — candlelit libraries and old secrets.',
        ),
        'regency': (
          'Regency Romance',
          'Courtly and swoony — ballrooms, wit, and longing behind manners.',
        ),
        'horror': (
          'Horror / Dread',
          'Eerie and creeping — wrongness in the ordinary, dread in the dark.',
        ),
        'litrpg': (
          'LitRPG / System',
          'Gamified progression — stats, skills, levels, and quest prompts.',
        ),
        'chaotic_comedy': (
          'Chaotic Comedy',
          'Unhinged, fast, absurd — gremlin energy that still moves the plot.',
        ),
      };
      expect(kNarrativeStyles.length, expectedStyles.length);
      for (final s in kNarrativeStyles) {
        final pair = expectedStyles[s.key]!;
        expect(s.label, pair.$1, reason: 'style ${s.key} label');
        expect(s.blurb, pair.$2, reason: 'style ${s.key} blurb');
        expect(s.labelIn(en), pair.$1);
        expect(s.blurbIn(en), pair.$2);
        expect(narrativeStyleLabel(s.key), pair.$1);
        expect(narrativeStyleLabelIn(s.key, en), pair.$1);
      }
      expect(narrativeStyleLabel('unknown_style'), 'Default');

      // Narration tones (7)
      const expectedTones = <String, (String, String)>{
        'modern': (
          'Modern natural',
          'Contemporary, clear, and emotionally real.',
        ),
        'cinematic': (
          'Cinematic',
          'Visual, vivid, and controlled — like a great scene on screen.',
        ),
        'literary': (
          'Literary',
          'Evocative and polished, without purple prose.',
        ),
        'tense': ('Tense', 'Lean, sharp, and suspenseful.'),
        'warm': ('Warm', 'Human, intimate, and quietly tender.'),
        'wry': ('Wry', 'Dry, contemporary wit with a little bite.'),
        'formal_period': (
          'Formal & period',
          'Deliberate, elegant, and more ceremonious.',
        ),
      };
      expect(kNarrationTones.length, expectedTones.length);
      for (final t in kNarrationTones) {
        final pair = expectedTones[t.key]!;
        expect(t.label, pair.$1, reason: 'tone ${t.key} label');
        expect(t.blurb, pair.$2, reason: 'tone ${t.key} blurb');
        expect(t.labelIn(en), pair.$1);
        expect(t.blurbIn(en), pair.$2);
        expect(narrationToneLabel(t.key), pair.$1);
        expect(narrationToneLabelIn(t.key, en), pair.$1);
      }
      expect(narrationToneLabel('unknown_tone'), 'Modern natural');

      // Chat modes (6)
      const expectedModes = <String, (String, String)>{
        'free_play': ('Free Play', 'Versatile — follows your lead.'),
        'saga': ('Saga', 'Plot momentum — events, stakes, twists.'),
        'slow_burn': ('Slow Burn', 'Closeness builds gradually.'),
        'grounded': ('Grounded', 'Natural and present — understated.'),
        'composed': ('Composed', 'Calm, measured, restrained.'),
        'ardent': ('Ardent', 'Passionate and fast — heat rises quickly.'),
      };
      expect(kChatModes.length, expectedModes.length);
      for (final m in kChatModes) {
        final pair = expectedModes[m.key]!;
        expect(m.label, pair.$1, reason: 'mode ${m.key} label');
        expect(m.blurb, pair.$2, reason: 'mode ${m.key} blurb');
        expect(m.labelIn(en), pair.$1);
        expect(m.blurbIn(en), pair.$2);
        expect(chatModeLabel(m.key), pair.$1);
        expect(chatModeLabelIn(m.key, en), pair.$1);
      }
      expect(chatModeLabel('unknown_mode'), 'Free Play');

      // Message lengths (3)
      expect(kMessageLengths, const [
        ('short', 'Short'),
        ('medium', 'Medium'),
        ('long', 'Long'),
      ]);
      expect(messageLengthLabel('short'), 'Short');
      expect(messageLengthLabel('medium'), 'Medium');
      expect(messageLengthLabel('long'), 'Long');
      expect(messageLengthLabel('unknown'), 'Medium');
      expect(messageLengthLabelIn('short', en), 'Short');
      expect(messageLengthLabelIn('medium', en), 'Medium');
      expect(messageLengthLabelIn('long', en), 'Long');

      // Scene moments (9)
      const expectedMoments = <String, String>{
        'dialogue': 'Words exchanged',
        'combat': 'Blows exchanged',
        'romantic': 'A tender moment',
        'intimate': 'A private hour',
        'exploration': 'Ground covered',
        'existential': 'A hard reckoning',
        'cosmic': 'Something vast',
        'mundane': 'An ordinary hour',
      };
      for (final e in expectedMoments.entries) {
        expect(sceneMomentLabel(e.key, ''), e.value);
        expect(sceneMomentLabel(e.key, '', l10n: en), e.value);
      }
      expect(sceneMomentLabel(null, ''), 'A moment');
      expect(sceneMomentLabel(null, '', l10n: en), 'A moment');
      expect(sceneMomentLabel('war_council', '', l10n: en), 'War council');

      // Shared widget English strings
      expect(en.exploreTitle, 'Explore');
      expect(en.sharedNavRealms, 'Realms');
      expect(en.groupChatTitle, 'Chats');
      expect(en.keepsakesTitle, 'Keepsakes');
      expect(en.sharedCreateForgeWorldTitle, 'Forge a World');
      expect(
        en.sharedCreateForgeWorldSubtitle,
        'A full RPG setting — lore, scenes, cast, and a narrator or lead character.',
      );
      expect(en.sharedCreateCharacterTitle, 'Create a Character');
      expect(
        en.sharedCreateCharacterSubtitle,
        'A character-first story — one central companion; the wider cast can emerge over time.',
      );
      expect(en.sharedCreatePersonaTitle, 'Create a Persona');
      expect(
        en.sharedCreatePersonaSubtitle,
        'A saved identity — who you are when you cross over into a story.',
      );
      expect(en.sharedAgeConfirmTitle, 'Before you continue');
      expect(en.sharedAgeConfirmBody, 'Mature themes are for adults only.');
      expect(en.sharedAgeConfirmButton, "I'm 18 or older");
      expect(en.playCancel, 'Cancel');
      expect(en.playRetry, 'Retry');
      expect(en.playMenuDismissLabel, 'Dismiss');
      expect(en.groupChatBackLabel, 'Back');
      expect(en.sharedTopBarProfileTooltip, 'Profile');
      expect(en.sharedInkUnlimitedSemantic, 'Unlimited Story Ink');
      expect(en.sharedInkBalanceSemantic, 'Story Ink balance');
      expect(en.sharedInkCountSemantic(42), '42 Story Ink');
      expect(en.sharedInkMembershipTooltip, 'Story Ink · open Membership');
      expect(en.forgeMatureLabel, 'Mature');
      expect(MatureContentChip.label, 'Mature');
      expect(en.sharedDialCodeTitle, 'Choose your realm');
      expect(en.sharedDialCodeSearchHint, 'Search country or code');
      expect(en.sharedReadMore, 'Read more');
      expect(en.sharedShowLess, 'Show less');
      expect(en.sharedOpeningStageGate, 'Opening the gate…');
      expect(en.sharedOpeningStageStirs, 'The world stirs…');
      expect(en.sharedOpeningStageWaiting, 'Your story is waiting…');
    });

    testWidgets('shared widgets render in en with original strings', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await _pumpSharedSurfaces(
        tester,
        locale: const Locale('en'),
        textScale: 1.0,
      );
    });
  });

  group('shared l10n — pt and es at 360x800, textScale 1.3 (b)', () {
    testWidgets('pt renders all shared surfaces without overflow', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await _pumpSharedSurfaces(
        tester,
        locale: const Locale('pt'),
        textScale: 1.3,
      );
    });

    testWidgets('es renders all shared surfaces without overflow', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await _pumpSharedSurfaces(
        tester,
        locale: const Locale('es'),
        textScale: 1.3,
      );
    });
  });

  group('shared l10n — every list entry has non-empty pt and es copy (c)', () {
    for (final code in const ['pt', 'es']) {
      test('$code has non-empty labels and blurbs for every list entry', () {
        final l10n = lookupAppLocalizations(Locale(code));
        for (final f in kStyleFamilies) {
          expect(f.labelIn(l10n).trim(), isNotEmpty, reason: '$code family ${f.key}');
        }
        for (final s in kNarrativeStyles) {
          expect(s.labelIn(l10n).trim(), isNotEmpty, reason: '$code style ${s.key} label');
          expect(s.blurbIn(l10n).trim(), isNotEmpty, reason: '$code style ${s.key} blurb');
        }
        for (final t in kNarrationTones) {
          expect(t.labelIn(l10n).trim(), isNotEmpty, reason: '$code tone ${t.key} label');
          expect(t.blurbIn(l10n).trim(), isNotEmpty, reason: '$code tone ${t.key} blurb');
        }
        for (final m in kChatModes) {
          expect(m.labelIn(l10n).trim(), isNotEmpty, reason: '$code mode ${m.key} label');
          expect(m.blurbIn(l10n).trim(), isNotEmpty, reason: '$code mode ${m.key} blurb');
        }
        for (final l in kMessageLengths) {
          expect(messageLengthLabelIn(l.$1, l10n).trim(), isNotEmpty);
        }
        for (final tag in const [
          'dialogue',
          'combat',
          'romantic',
          'intimate',
          'exploration',
          'existential',
          'cosmic',
          'mundane',
          '',
        ]) {
          expect(sceneMomentLabel(tag, '', l10n: l10n).trim(), isNotEmpty);
        }
      });
    }
  });

  group('NeuButton — size proof and overflow guard (d)', () {
    testWidgets('keeps exact English size at scale 1.0 on real labels', (
      tester,
    ) async {
      _setPhoneSize(tester);

      // Bounded width: always fills available width at exact 54px height.
      for (final entry in const <(String, IconData?)>[
        ('Continue', null),
        ("I'm 18 or older", null),
        ('Sign in', Icons.login),
      ]) {
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            textScale: 1.0,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 280,
                  child: NeuButton(
                    label: entry.$1,
                    icon: entry.$2,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.getSize(find.byType(NeuButton)),
          const Size(280, 54),
          reason: 'bounded size for "${entry.$1}"',
        );
        // Inner Text is not scaled down when it fits.
        final textBox = tester.renderObject<RenderBox>(find.text(entry.$1));
        expect(textBox.size.height, greaterThan(0));
        expect(tester.takeException(), isNull);
      }

      // Unbounded width (inside FittedBox, like my_worlds_screen.dart):
      // height stays 54 and width equals the natural Row width.
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('en'),
          textScale: 1.0,
          home: Scaffold(
            body: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: NeuButton(
                  label: 'Sign in',
                  icon: Icons.login,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final fittedBtnSize = tester.getSize(find.byType(NeuButton));
      final innerRowSize = tester.getSize(find.byType(Row));
      expect(fittedBtnSize.height, 54.0);
      expect(fittedBtnSize.width, innerRowSize.width);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow with long es label at scale 1.3', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('es'),
          textScale: 1.3,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 140,
                    child: NeuButton(
                      label: 'Iniciar sesión',
                      icon: Icons.login,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 140,
                    child: NeuButton(
                      label: 'Continuar',
                      loading: true,
                      loadingLabel: 'Iniciando sesión…',
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Iniciando sesión…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
