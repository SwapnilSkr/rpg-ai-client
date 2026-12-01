import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:everlore/shared/models/explore_genre.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/text_format.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _serverLabels = {
  'romance': 'Romance',
  'epic': 'Epic',
  'dark': 'Dark',
  'horror': 'Horror',
  'modern': 'Modern',
  'cozy': 'Cozy',
};

ExploreGenre _genre(String key, String label) =>
    ExploreGenre(key: key, label: label);

Map<String, dynamic> _template(Map<String, dynamic> extra) => {
  '_id': 't1',
  'title': 'T',
  ...extra,
};

void main() {
  group('X-App-Language header', () {
    test('absent for English', () {
      expect(appLanguageHeader('en'), isEmpty);
    });

    test('present for pt and es', () {
      expect(appLanguageHeader('pt'), {'X-App-Language': 'pt'});
      expect(appLanguageHeader('es'), {'X-App-Language': 'es'});
    });
  });

  group('ExploreGenre.labelIn', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));
    final es = lookupAppLocalizations(const Locale('es'));

    test('English equals the server label for all six keys', () {
      for (final e in _serverLabels.entries) {
        expect(_genre(e.key, e.value).labelIn(en), e.value);
      }
    });

    test('pt and es read in their language', () {
      expect(_genre('epic', 'Epic').labelIn(pt), 'Épico');
      expect(_genre('cozy', 'Cozy').labelIn(pt), 'Aconchegante');
      expect(_genre('dark', 'Dark').labelIn(es), 'Oscuro');
      expect(_genre('cozy', 'Cozy').labelIn(es), 'Acogedor');
    });

    test('an unknown key shows the server label', () {
      expect(_genre('noir', 'Noir').labelIn(pt), 'Noir');
    });
  });

  group('WorldTemplate stat labels', () {
    test('parses stat_labels and display_language', () {
      final t = WorldTemplate.fromJson(
        _template({
          'stat_labels': {'health': 'Vida', 'trust': 'Confiança'},
          'display_language': 'pt',
        }),
      );
      expect(t.statLabels, {'health': 'Vida', 'trust': 'Confiança'});
      expect(t.displayLanguage, 'pt');
      expect(t.statLabel('health'), 'Vida');
    });

    test('absent gives empty and the key', () {
      final t = WorldTemplate.fromJson(_template({}));
      expect(t.statLabels, isEmpty);
      expect(t.displayLanguage, isNull);
      expect(t.statLabel('health'), 'health');
    });

    test('junk entries are dropped', () {
      final t = WorldTemplate.fromJson(
        _template({
          'stat_labels': {'health': 'Vida', 'bad': 3, 'blank': '  ', 'n': null},
          'display_language': 7,
        }),
      );
      expect(t.statLabels, {'health': 'Vida'});
      expect(t.displayLanguage, isNull);
      expect(t.statLabel('bad'), 'bad');
      expect(
        WorldTemplate.fromJson(_template({'stat_labels': 'x'})).statLabels,
        isEmpty,
      );
    });

    test('copyWith keeps the new fields', () {
      final t = WorldTemplate.fromJson(
        _template({
          'stat_labels': {'health': 'Vida'},
          'display_language': 'pt',
        }),
      ).copyWith(title: 'U');
      expect(t.statLabel('health'), 'Vida');
      expect(t.displayLanguage, 'pt');
    });
  });

  group('statDisplayName', () {
    test('an English key capitalises every word', () {
      expect(statDisplayName('peace and quiet', translated: false),
          'Peace And Quiet');
    });
    test('a translated name keeps its own casing', () {
      expect(statDisplayName('paz y tranquilidad', translated: true),
          'Paz y tranquilidad');
      expect(statDisplayName('Reputación en el pueblo', translated: true),
          'Reputación en el pueblo');
    });
    test('empty stays empty', () {
      expect(statDisplayName('', translated: false), '');
      expect(statDisplayName('', translated: true), '');
    });
  });
}
