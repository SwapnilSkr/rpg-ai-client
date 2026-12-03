import 'dart:io';
import 'dart:ui' show Locale;

import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/features/group_chat/models/group_language_offer.dart';
import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('one language list', () {
    test('kAppLocales is derived from kAppLanguageCodes', () {
      expect(kAppLocales, [for (final code in kAppLanguageCodes) Locale(code)]);
    });

    test('offers return null for English, unsupported, and empty codes', () {
      expect(storyLanguageOfferText('en'), isNull);
      expect(groupLanguageOfferText('en'), isNull);
      expect(storyLanguageOfferText('fr'), isNull);
      expect(groupLanguageOfferText('fr'), isNull);
      expect(storyLanguageOfferText(''), isNull);
      expect(groupLanguageOfferText(''), isNull);
    });

    test('group offer texts match exact pt and es wording', () {
      final pt = groupLanguageOfferText('pt');
      expect(pt, isNotNull);
      expect(pt!.question, 'Prefere conversar em português?');
      expect(pt.accept, 'Sim');
      expect(pt.decline, 'Agora não');

      final es = groupLanguageOfferText('es');
      expect(es, isNotNull);
      expect(es!.question, '¿Prefieres chatear en español?');
      expect(es.accept, 'Sí');
      expect(es.decline, 'Ahora no');
    });

    test(
      'defaultAppLanguage and noaLanguageLine handle pt, es, en, fr, ""',
      () {
        expect(defaultAppLanguage('pt'), 'pt');
        expect(defaultAppLanguage('es'), 'es');
        expect(defaultAppLanguage('en'), 'en');
        expect(defaultAppLanguage('fr'), 'en');
        expect(defaultAppLanguage(''), 'en');

        const allCodes = ['pt', 'es', 'en', 'fr'];
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('pt')),
            visible: true,
            phone: 'pt',
            serverCodes: allCodes,
          ),
          lookupAppLocalizations(const Locale('pt')).onboardingLanguageHint,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('es')),
            visible: true,
            phone: 'es',
            serverCodes: allCodes,
          ),
          lookupAppLocalizations(const Locale('es')).onboardingLanguageHint,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('en')),
            visible: true,
            phone: 'en',
            serverCodes: allCodes,
          ),
          isNull,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('en')),
            visible: true,
            phone: 'fr',
            serverCodes: allCodes,
          ),
          isNull,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('en')),
            visible: true,
            phone: '',
            serverCodes: allCodes,
          ),
          isNull,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('pt')),
            visible: false,
            phone: 'pt',
            serverCodes: allCodes,
          ),
          isNull,
        );
        expect(
          noaLanguageLine(
            l10n: lookupAppLocalizations(const Locale('pt')),
            visible: true,
            phone: 'pt',
            serverCodes: const ['es'],
          ),
          isNull,
        );
      },
    );

    test('no Dart file under lib/ hardcodes pt or es outside the one list', () {
      final literal = RegExp(r'''['"](?:pt|es)['"]''');
      final violations = <String>[];

      final files =
          Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))
              .where((f) => !f.path.startsWith('lib/l10n/gen/'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      for (final file in files) {
        final lines = file.readAsLinesSync();
        final isCodesFile =
            file.path == 'lib/core/l10n/app_language_codes.dart';
        var inLanguageNames = false;

        for (var i = 0; i < lines.length; i++) {
          final raw = lines[i];
          final commentAt = raw.indexOf('//');
          final code = commentAt == -1 ? raw : raw.substring(0, commentAt);

          if (isCodesFile) {
            if (code.contains('kAppLanguageCodes')) continue;
            if (code.contains('kAppLanguageNames')) {
              inLanguageNames = true;
              continue;
            }
            if (inLanguageNames) {
              if (code.contains('};')) inLanguageNames = false;
              continue;
            }
          }

          if (literal.hasMatch(code)) {
            violations.add('${file.path}:${i + 1}  ${raw.trim()}');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Hardcoded language code literal outside kAppLanguageCodes / '
            'kAppLanguageNames:\n${violations.join('\n')}',
      );
    });
  });
}
