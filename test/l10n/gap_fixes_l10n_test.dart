
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/chronicle/data/calendar_data.dart';
import 'package:everlore/features/group_chat/models/group_draft.dart';
import 'package:everlore/features/play/presentation/widgets/world_state_bar.dart';
import 'package:everlore/shared/widgets/everlore_top_bar.dart';
import 'package:everlore/shared/widgets/neu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The gaps the 2026-12-03 read of the whole app found.
void main() {
  AppLocalizations words(String code) => lookupAppLocalizations(Locale(code));

  group('countries', () {
    test('every dial code has a Portuguese and a Spanish name', () {
      for (final language in ['pt', 'es']) {
        for (final code in kDialCodes) {
          expect(
            words(language).countryName(code.iso),
            isNotEmpty,
            reason: '${code.name} in $language',
          );
        }
      }
    });

    test('a country is found by its own name, accents aside', () {
      List<String> found(String query, String language) => [
        for (final c in searchDialCodes(query, words(language))) c.name,
      ];
      expect(found('Brasil', 'pt'), ['Brazil']);
      expect(found('espana', 'es'), ['Spain']);
      expect(found('germany', 'pt'), ['Germany']);
      expect(found('+55', 'pt'), contains('Brazil'));
      expect(found('', 'en'), [for (final c in kDialCodes) c.name]);
      final shown = [
        for (final c in searchDialCodes('', words('pt'))) c.nameIn(words('pt')),
      ];
      expect(shown.first, 'Afeganistão');
      expect(shown.indexOf('Alemanha'), lessThan(shown.indexOf('Brasil')));
    });
  });

  test('a stat is named as the world page names it', () {
    const labels = {'crew_trust': 'confianza_de_la_tripulación'};
    expect(worldStatLabel('crew_trust', labels), 'Confianza de la tripulación');
    expect(worldStatLabel('crew_trust', const {}), 'Crew Trust');
  });

  testWidgets('the story stats panel and its ticker use the shown names', (
    tester,
  ) async {
    Widget bar({required bool expanded}) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          body: WorldStateBar(
            worldState: const {'renown': 40},
            labels: const {'renown': 'renome'},
            deltas: const {'renown': 5},
            expanded: expanded,
            onToggle: () {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(bar(expanded: false));
    expect(find.text('+5 Renome'), findsOneWidget);
    await tester.pumpWidget(bar(expanded: true));
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Renome'), findsWidgets);
    expect(find.textContaining('Renown'), findsNothing);
  });

  test('a short Ink figure uses the language\'s decimal mark', () {
    expect(compactInk(1200000, 'pt'), '1,2M');
    expect(compactInk(1200000, 'es'), '1,2M');
    expect(compactInk(1200000), '1.2M');
  });

  test('English story dates and form errors read as they did', () {
    const calendar = StoryCalendar(
      id: 'c',
      name: 'c',
      months: [CalendarMonth(name: 'Frost', days: 30)],
    );
    String date({int? day, int? month, int? year}) =>
        calendar.formatDate(StoryDate(day: day, month: month, year: year));
    expect(date(day: 3, month: 1, year: 5), 'Day 3 of Frost, Year 5');
    expect(date(day: 3), 'Day 3');
    expect(date(month: 1), 'of Frost');
    expect(date(year: 5), 'Year 5');
    expect(date(), 'Unrecorded time');

    final errors = const GroupForm().validate();
    expect(errors['title'], 'Add a title.');
    expect(errors['setting'], 'Add where they are.');
  });

  test('the new lines are translated, not copied', () {
    final en = lookupAppLocalizations(const Locale('en'));
    for (final code in ['pt', 'es']) {
      final l10n = lookupAppLocalizations(Locale(code));
      expect(l10n.groupErrorAddTitle, isNot(en.groupErrorAddTitle));
      expect(l10n.groupErrorTooLong(40), contains('40'));
      expect(l10n.mediaVideoResting, isNot(en.mediaVideoResting));
      expect(l10n.chronicleErrorLoad, isNot(en.chronicleErrorLoad));
      expect(l10n.storyDateDayOfMonth(3, 'Frost'), endsWith('3 de Frost'));
    }
  });
}
