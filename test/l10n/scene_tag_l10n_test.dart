import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:everlore/shared/text_format.dart';

void main() {
  const tags = [
    'dialogue',
    'combat',
    'romantic',
    'intimate',
    'exploration',
    'existential',
    'cosmic',
    'mundane',
  ];

  test('English scene tag badges read exactly as humanizeTag did', () {
    final en = lookupAppLocalizations(const Locale('en'));
    for (final tag in tags) {
      expect(sceneTagLabel(tag, en), humanizeTag(tag), reason: tag);
    }
    expect(sceneTagLabel('free_play', en), humanizeTag('free_play'));
  });

  test('pt and es badges are translated; unknown tags fall back', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));
    expect(sceneTagLabel('dialogue', pt), 'Diálogo');
    expect(sceneTagLabel('exploration', es), 'Exploración');
    for (final tag in tags) {
      expect(
        sceneTagLabel(tag, pt),
        isNot(humanizeTag(tag)),
        reason: 'pt $tag',
      );
    }
    expect(sceneTagLabel('heist_night', pt), 'Heist night');
  });
}
