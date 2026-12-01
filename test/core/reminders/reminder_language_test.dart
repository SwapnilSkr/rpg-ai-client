import 'dart:convert';

import 'package:everlore/core/reminders/reminder_policy.dart';
import 'package:everlore/core/reminders/reminder_record.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reminder anchor language', () {
    test('an old-format anchor loads with no language', () {
      final raw = jsonEncode({
        'remindersEnabled': true,
        'askCount': 1,
        'anchor': {
          'instanceId': 'i1',
          'worldTitle': 'T',
          'at': '2026-11-01T10:00:00.000',
        },
      });
      final record = ReminderRecord.decode(raw);
      expect(record.anchor!.instanceId, 'i1');
      expect(record.anchor!.storyLanguage, isNull);
    });

    test('toJson omits the key without a language and keeps it with one', () {
      final at = DateTime(2026, 11, 1, 10);
      final none = ReminderAnchor(instanceId: 'i', worldTitle: 'T', at: at);
      expect(none.toJson().containsKey('storyLanguage'), isFalse);
      final pt = ReminderAnchor(
        instanceId: 'i',
        worldTitle: 'T',
        at: at,
        storyLanguage: 'pt',
      );
      expect(ReminderAnchor.fromJson(pt.toJson())!.storyLanguage, 'pt');
    });

    test('a non-string language is ignored', () {
      final a = ReminderAnchor.fromJson({
        'instanceId': 'i',
        'at': '2026-11-01T10:00:00.000',
        'storyLanguage': 7,
      });
      expect(a!.storyLanguage, isNull);
    });
  });

  group('PlannedReminder.bodyIn', () {
    test('null, en and an unknown language are the English lines', () {
      for (var n = 1; n <= reminderCount; n++) {
        final r = PlannedReminder(nth: n, at: DateTime(2026, 11, 1, 12));
        for (final code in [null, 'en', 'fr', '']) {
          expect(r.bodyIn(code), reminderBodies[n - 1]);
        }
      }
    });

    test('pt and es are the translations', () {
      final r1 = PlannedReminder(nth: 1, at: DateTime(2026, 11, 1, 12));
      final r3 = PlannedReminder(nth: 3, at: DateTime(2026, 11, 1, 12));
      expect(r1.bodyIn('pt'), 'Sua história está esperando onde você parou.');
      expect(r3.bodyIn('es-MX'), 'Tu lugar en la historia sigue guardado.');
    });
  });

  group('User.replyLanguages', () {
    Map<String, dynamic> base() => {'id': 'u', 'email': 'e', 'username': 'n'};

    test('missing is empty', () {
      expect(User.fromJson(base()).replyLanguages, isEmpty);
      expect(
        User.fromJson(base()).toJson().containsKey('reply_languages'),
        isFalse,
      );
    });

    test('a list is read, junk entries dropped, and it round-trips', () {
      final u = User.fromJson(
        base()..['reply_languages'] = ['en', 3, null, 'pt'],
      );
      expect(u.replyLanguages, ['en', 'pt']);
      expect(User.fromJson(u.toJson()).replyLanguages, ['en', 'pt']);
      expect(u.copyWith(username: 'x').replyLanguages, ['en', 'pt']);
    });

    test('a non-list is empty', () {
      expect(
        User.fromJson(base()..['reply_languages'] = 'en').replyLanguages,
        isEmpty,
      );
    });

    test('the server\'s {code, label} entries keep their codes', () {
      final u = User.fromJson(
        base()
          ..['reply_languages'] = [
            {'code': 'en', 'label': 'English'},
            {'code': 'pt', 'label': 'Português'},
            {'label': 'no code'},
            7,
          ],
      );
      expect(u.replyLanguages, ['en', 'pt']);
      expect(User.fromJson(u.toJson()).replyLanguages, ['en', 'pt']);
    });
  });
}
