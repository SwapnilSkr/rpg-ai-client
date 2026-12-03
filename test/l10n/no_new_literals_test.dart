import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The ratchet that keeps the app's words in the ARB files
/// (`everlore-docs/phases/app-language.md` §1.5).
///
/// It scans `lib/` for user-facing string literals: the argument of `Text(`,
/// and the named arguments `label:`, `title:`, `hintText:`, `tooltip:`,
/// `subtitle:`, `message:` and `semanticLabel:` given a quoted literal that
/// holds a letter once its `$interpolations` are taken out. It also counts any
/// literal shaped like a sentence (a capital, a space, a full stop at the end)
/// wherever it sits, because cubits, models and enums hold player copy too;
/// comments, logs, asserts and exceptions are skipped. Counts per area
/// are compared with `literal_baseline.json`: more fails and names the file
/// and line, fewer passes and says to lower the baseline. A structural scan
/// only; it reads no list of words.
///
/// After moving strings into the ARB, lower the numbers:
/// `UPDATE_L10N_BASELINE=1 flutter test test/l10n/no_new_literals_test.dart`.
void main() {
  test('no new user-facing string literal outside the ARB files', () {
    final found = _scan(Directory('lib'));
    final areas = <String, int>{};
    final files = <String, int>{};
    found.forEach((file, hits) {
      files[file] = hits.length;
      final area = _areaOf(file);
      areas[area] = (areas[area] ?? 0) + hits.length;
    });

    final baselineFile = File('test/l10n/literal_baseline.json');
    if (Platform.environment['UPDATE_L10N_BASELINE'] == '1') {
      baselineFile.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert({'areas': _sorted(areas), 'files': _sorted(files)})}\n',
      );
      return;
    }

    final baseline =
        jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>;
    final baseAreas = (baseline['areas'] as Map).cast<String, int>();
    final baseFiles = (baseline['files'] as Map).cast<String, int>();

    final problems = <String>[];
    final lowered = <String>[];
    for (final area in {...areas.keys, ...baseAreas.keys}) {
      final now = areas[area] ?? 0;
      final was = baseAreas[area] ?? 0;
      if (now > was) {
        problems.add('$area: $now literals, baseline $was.');
        for (final entry in found.entries) {
          if (_areaOf(entry.key) != area) continue;
          if (entry.value.length <= (baseFiles[entry.key] ?? 0)) continue;
          for (final hit in entry.value) {
            problems.add('    ${entry.key}:${hit.line}  ${hit.text}');
          }
        }
      } else if (now < was) {
        lowered.add('$area $was -> $now');
      }
    }
    if (lowered.isNotEmpty) {
      // ignore: avoid_print
      print(
        'Fewer literals than the baseline; lower the baseline: '
        '${lowered.join(', ')}',
      );
    }
    expect(
      problems,
      isEmpty,
      reason:
          'New user-facing literals. Put the words in lib/l10n/app_en.arb and '
          'read them with context.l10n.\n${problems.join('\n')}',
    );
  });
}

class _Hit {
  _Hit(this.line, this.text);
  final int line;
  final String text;
}

Map<String, T> _sorted<T>(Map<String, T> m) =>
    Map.fromEntries(m.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));

/// `lib/core`, `lib/shared`, `lib/screens`, `lib/features/<x>`; anything else
/// is its own top-level folder, or `lib` for a file directly in it.
String _areaOf(String file) {
  final parts = file.split('/');
  if (parts.length < 3) return 'lib';
  if (parts[1] == 'features' && parts.length > 3) {
    return 'lib/features/${parts[2]}';
  }
  return 'lib/${parts[1]}';
}

final _quoted = r'''(?:r)?('(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*")''';
final _textCall = RegExp('\\bText\\(\\s*$_quoted');
final _namedArg = RegExp(
  '\\b(?:label|title|hintText|tooltip|subtitle|message|semanticLabel)'
  '\\s*:\\s*$_quoted',
);
/// `'Add a title.'` in a model, `"Names can't contain …"` in a cubit.
final _sentence = RegExp(
  r'''(?:'[A-Z](?:\\.|[^'\\\n])* (?:\\.|[^'\\\n])*[.!?…]'|"[A-Z](?:\\.|[^"\\\n])* (?:\\.|[^"\\\n])*[.!?…]")''',
);
final _notForPlayers = RegExp(
  r'^\s*(?:///?|\*)|\b(?:debugPrint|print|log|assert|throw|StateError|UnsupportedError|ArgumentError)\b',
);
final _interpolation = RegExp(r'\$\{[^}]*\}|\$[A-Za-z_]\w*');
final _letter = RegExp(r'\p{L}', unicode: true);

Map<String, List<_Hit>> _scan(Directory lib) {
  final out = <String, List<_Hit>>{};
  final files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.startsWith('lib/l10n/gen/'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final source = file.readAsStringSync();
    final hits = <_Hit>[];
    for (final re in [_textCall, _namedArg]) {
      for (final m in re.allMatches(source)) {
        // Skip a match that sits inside a comment on its line.
        final lineStart = source.lastIndexOf('\n', m.start) + 1;
        final before = source.substring(lineStart, m.start);
        if (before.contains('//')) continue;
        final literal = m.group(m.groupCount)!;
        final inner = literal.substring(1, literal.length - 1);
        if (!_letter.hasMatch(inner.replaceAll(_interpolation, ''))) continue;
        final line = '\n'.allMatches(source.substring(0, m.start)).length + 1;
        hits.add(_Hit(line, literal));
      }
    }
    final lines = source.split('\n');
    for (var i = 0; i < lines.length; i++) {
      // A literal both scans see is one hit, not two.
      if (_notForPlayers.hasMatch(lines[i]) ||
          hits.any((hit) => hit.line == i + 1)) {
        continue;
      }
      for (final m in _sentence.allMatches(lines[i])) {
        hits.add(_Hit(i + 1, m.group(0)!));
      }
    }
    hits.sort((a, b) => a.line.compareTo(b.line));
    if (hits.isNotEmpty) out[file.path] = hits;
  }
  return out;
}
