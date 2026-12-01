import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:everlore/shared/text_format.dart';

void main() {
  // The four labels the server's generation worker sends (TIME_ADVANCE_LABELS).
  const server = ['several hours', 'a day', 'several days', 'a season'];

  test('English reads exactly what the server sent', () {
    final en = lookupAppLocalizations(const Locale('en'));
    for (final label in server) {
      expect(timeAdvanceLabel(label, en), label);
    }
    expect(timeAdvanceLabel('Two days', en), 'Two days');
    expect(timeAdvanceLabel(' a day ', en), ' a day ');
  });

  test('pt and es translate the four labels; anything else is as sent', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));
    expect(timeAdvanceLabel('a season', pt), 'uma estação');
    expect(timeAdvanceLabel('several days', es), 'varios días');
    for (final label in server) {
      expect(timeAdvanceLabel(label, pt), isNot(label), reason: 'pt $label');
      expect(timeAdvanceLabel(label, es), isNot(label), reason: 'es $label');
    }
    expect(timeAdvanceLabel('Two days', pt), 'Two days');
  });
}
