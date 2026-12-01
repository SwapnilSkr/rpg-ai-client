import 'dart:io';

import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/l10n/relation_labels.dart';
import 'package:everlore/core/l10n/story_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Locale locale, Widget Function(BuildContext) build) => MaterialApp(
  locale: locale,
  supportedLocales: kAppLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Builder(builder: (c) => Scaffold(body: build(c))),
);

const _keys = [
  'mother', 'father', 'sister', 'brother', 'daughter', 'son', 'aunt', 'uncle',
  'grandmother', 'grandfather', 'niece', 'nephew', 'cousin', 'wife', 'husband',
  'fiance', 'fiancee', 'partner', //
];

void main() {
  group('bond drafts follow the story language', () {
    test(
      'en, pt, es stories each get their own words; English is unchanged',
      () {
        expect(
          bondDraft(BondDraft.approach, 'Mira', storyCode: 'en'),
          '*I approach Mira.* ',
        );
        expect(
          bondDraft(BondDraft.checkIn, 'Mira', storyCode: 'en'),
          '*I turn to Mira.* "How are you feeling?" ',
        );
        expect(
          bondDraft(BondDraft.seekOut, 'Mira', storyCode: 'en'),
          '*I set out to find Mira.* ',
        );
        expect(
          bondDraft(BondDraft.approach, 'Mira', storyCode: 'pt'),
          '*Me aproximo de Mira.* ',
        );
        expect(
          bondDraft(BondDraft.checkIn, 'Mira', storyCode: 'pt'),
          '*Me volto para Mira.* "Como você está se sentindo?" ',
        );
        expect(
          bondDraft(BondDraft.seekOut, 'Mira', storyCode: 'es'),
          '*Salgo a buscar a Mira.* ',
        );
        expect(
          bondDraft(BondDraft.checkIn, 'Mira', storyCode: 'es'),
          '*Me vuelvo hacia Mira.* "¿Cómo te sientes?" ',
        );
      },
    );

    test('an unknown, empty or regional code falls back sensibly', () {
      expect(
        bondDraft(BondDraft.approach, 'Mira', storyCode: 'de'),
        '*I approach Mira.* ',
      );
      expect(
        bondDraft(BondDraft.approach, 'Mira', storyCode: null),
        '*I approach Mira.* ',
      );
      expect(
        bondDraft(BondDraft.approach, 'Mira', storyCode: 'pt-BR'),
        '*Me aproximo de Mira.* ',
      );
    });

    testWidgets('a Portuguese app holding an English story drafts English', (
      tester,
    ) async {
      late String appSide;
      late String draft;
      await tester.pumpWidget(
        _app(const Locale('pt'), (c) {
          appSide = c.l10n.languageSectionTitle;
          draft = bondDraft(BondDraft.approach, 'Mira', storyCode: 'en');
          return const SizedBox();
        }),
      );
      expect(appSide, 'Idioma'); // the app really is Portuguese
      expect(draft, '*I approach Mira.* ');
    });

    testWidgets('an English app holding a Portuguese story drafts Portuguese', (
      tester,
    ) async {
      late String draft;
      await tester.pumpWidget(
        _app(const Locale('en'), (c) {
          draft = bondDraft(BondDraft.seekOut, 'Mira', storyCode: 'pt');
          return const SizedBox();
        }),
      );
      expect(draft, '*Saio em busca de Mira.* ');
    });
  });

  group('relationship labels', () {
    testWidgets('shown translated by App language; English unchanged', (
      tester,
    ) async {
      final shown = <String, List<String>>{};
      for (final code in ['en', 'pt', 'es']) {
        await tester.pumpWidget(
          _app(Locale(code), (c) {
            shown[code] = [for (final k in _keys) relationLabel(c.l10n, k)];
            return const SizedBox();
          }),
        );
      }
      // Today's English labels, byte for byte.
      expect(shown['en'], [
        'Mother', 'Father', 'Sister', 'Brother', 'Daughter', 'Son', 'Aunt',
        'Uncle', 'Grandmother', 'Grandfather', 'Niece', 'Nephew', 'Cousin',
        'Wife', 'Husband', 'Fiancé', 'Fiancée', 'Partner', //
      ]);
      expect(shown['pt']!.first, 'Mãe');
      expect(shown['es']!.first, 'Madre');
      for (var i = 0; i < _keys.length; i++) {
        expect(shown['pt']![i].trim(), isNotEmpty, reason: _keys[i]);
        expect(shown['es']![i].trim(), isNotEmpty, reason: _keys[i]);
      }
    });

    test('an unknown key keeps its capitalised self', () {
      expect(relationLabel(storyStrings('en'), 'stepmother'), 'Stepmother');
    });

    test('the picker still sends the English key, never a label', () {
      final src = File(
        'lib/features/play/presentation/widgets/world_actions_button.dart',
      ).readAsStringSync();
      // Every key is a value in the picker's list, and each item's value is
      // the key itself; only the child Text is translated.
      for (final k in _keys) {
        expect(src, contains("'$k',"));
      }
      expect(
        RegExp(
          r'value: item,\s*child: Text\(_relationLabel\(context, item\)\)',
        ).allMatches(src).length,
        2,
      );
      expect(src, contains('relation == item'));
      expect(src, contains('relation = item;'));
    });
  });
}
