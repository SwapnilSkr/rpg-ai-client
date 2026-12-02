import 'dart:ui';

import 'package:everlore/features/notifications/models/app_notification.dart';
import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification row(
  String type, {
  String? speaker,
  String? thread,
  String title = 'Mara',
}) => AppNotification(
  id: 'n1',
  type: type,
  instanceId: 'i1',
  thread: thread,
  title: title,
  body: 'server english',
  speaker: speaker,
  createdAt: DateTime.utc(2026, 12, 1),
);

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final pt = lookupAppLocalizations(const Locale('pt'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('film ready', () {
    expect(bellBody(row('film_ready'), es), 'Tu video está listo');
    expect(bellBody(row('film_ready'), pt), 'Seu vídeo está pronto');
  });

  test('story reply: named, solo, and an older group row', () {
    expect(bellBody(row('story_reply', speaker: 'Mara'), es), 'Mara respondió');
    expect(bellBody(row('story_reply', speaker: 'Mara'), pt), 'Mara respondeu');
    expect(bellBody(row('story_reply'), es), 'Tu historia siguió adelante');
    expect(bellBody(row('story_reply'), pt), 'Sua história seguiu em frente');
    expect(bellBody(row('story_reply', thread: 'room'), es), 'server english');
  });

  test('group direct and selfie use the speaker, else the title', () {
    expect(
      bellBody(row('group_direct', speaker: 'Kes'), es),
      'Kes te envió un mensaje',
    );
    expect(bellBody(row('group_direct'), pt), 'Mara te mandou uma mensagem');
    expect(
      bellBody(row('group_selfie', speaker: 'Kes'), es),
      'Kes te envió una foto',
    );
    expect(bellBody(row('group_selfie'), pt), 'Mara te mandou uma foto');
  });

  test('other kinds keep the server words', () {
    expect(bellBody(row('app_update'), es), 'server english');
    expect(bellBody(row('mystery'), pt), 'server english');
  });

  test('English is exactly what the server sent', () {
    for (final type in [
      'film_ready',
      'story_reply',
      'group_direct',
      'group_selfie',
      'whats_new',
      'app_update',
      'mystery',
    ]) {
      expect(bellBody(row(type, speaker: 'Mara'), en), 'server english');
    }
  });

  test('speaker parses; blank reads as unset', () {
    Map<String, Object?> raw(Object? speaker) => {
      'id': 'a',
      'type': 'story_reply',
      'instance_id': 'i',
      'created_at': '2026-12-01T00:00:00Z',
      'speaker': speaker,
    };
    expect(AppNotification.parse(raw('Mara'))!.speaker, 'Mara');
    expect(AppNotification.parse(raw('  '))!.speaker, isNull);
    expect(AppNotification.parse(raw(3))!.speaker, isNull);
  });
}
