import 'package:everlore/shared/models/world_instance.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:flutter_test/flutter_test.dart';

WorldInstance full() => WorldInstance.fromJson({
  '_id': 'i1',
  'template_id': 't1',
  'template_version': 3,
  'player_id': 'p1',
  'world_state': {'trust': 4},
  'active_flags': {'met': true},
  'current_scene': {'tag': 'combat', 'turn_count': 5, 'summary_pending': true},
  'narration_pov': 'first',
  'mode': 'slow_burn',
  'message_length': 'long',
  'narrative_style_override': 'noir',
  'narration_tone': 'gothic',
  'focus_character_id': 'c1',
  'persona_id': 'per1',
  'persona_snapshot': {'name': 'Ana'},
  'reply_language': 'pt',
  'reply_languages': [
    {'code': 'pt', 'label': 'Português'},
    {'code': 'es', 'label': 'Español'},
  ],
  'meta': {'total_events': 7},
  'created_at': '2026-11-01T10:00:00Z',
  'template': {'kind': 'world'},
});

void expectSame(
  WorldInstance got,
  WorldInstance want, {
  bool scene = true,
  bool state = true,
}) {
  expect(got.id, want.id);
  expect(got.templateId, want.templateId);
  expect(got.templateVersion, want.templateVersion);
  expect(got.playerId, want.playerId);
  if (state) {
    expect(got.worldState, want.worldState);
    expect(got.activeFlags, want.activeFlags);
  }
  if (scene) expect(got.currentScene.tag, want.currentScene.tag);
  expect(got.narrationPov, want.narrationPov);
  expect(got.mode, want.mode);
  expect(got.messageLength, want.messageLength);
  expect(got.narrativeStyleOverride, want.narrativeStyleOverride);
  expect(got.narrationTone, want.narrationTone);
  expect(got.focusCharacterId, want.focusCharacterId);
  expect(got.personaId, want.personaId);
  expect(got.personaName, want.personaName);
  expect(got.replyLanguage, want.replyLanguage);
  expect(got.replyLanguages, want.replyLanguages);
  expect(got.meta.totalEvents, want.meta.totalEvents);
  expect(got.createdAt, want.createdAt);
  expect(got.template, want.template);
}

void main() {
  group('reply language fields', () {
    test('parsed when present', () {
      final i = full();
      expect(i.replyLanguage, 'pt');
      expect(i.replyLanguages.map((l) => l.code), ['pt', 'es']);
      expect(i.replyLanguages.first.label, 'Português');
    });

    test('an older server sends none: English and an empty list', () {
      final i = WorldInstance.fromJson({'_id': 'i1'});
      expect(i.replyLanguage, 'en');
      expect(i.replyLanguages, isEmpty);
    });

    test('malformed rows are skipped, the rest kept', () {
      final i = WorldInstance.fromJson({
        '_id': 'i1',
        'reply_language': 7,
        'reply_languages': [
          {'code': 'pt', 'label': 'Português'},
          {'code': 'es'},
          'nonsense',
          {'code': '', 'label': 'x'},
          null,
        ],
      });
      expect(i.replyLanguage, 'en');
      expect(i.replyLanguages.map((l) => l.code), ['pt']);
      expect(
        WorldInstance.fromJson({
          '_id': 'i1',
          'reply_languages': 'x',
        }).replyLanguages,
        isEmpty,
      );
    });
  });

  group('every field survives', () {
    test('applyStateDiff keeps tone, voice and the rest', () {
      final i = full();
      final next = i.applyStateDiff({
        'world_state': {'trust': 9},
        'active_flags': {'later': 1},
      });
      expectSame(next, i, state: false);
      // the diff itself still applies
      expect(next.worldState['trust'], 9);
      expect(next.activeFlags, {'met': true, 'later': 1});
      expect(next.narrationTone, 'gothic');
      expect(next.narrativeStyleOverride, 'noir');
    });

    test('applyInstanceState keeps tone, voice and the rest', () {
      final i = full();
      final next = i.applyInstanceState({
        'world_state': {'trust': 1},
        'current_scene': {'tag': 'dialogue', 'turn_count': 9},
      });
      expectSame(next, i, scene: false, state: false);
      expect(next.currentScene.tag, 'dialogue');
      expect(next.currentScene.turnCount, 9);
      expect(next.narrationTone, 'gothic');
      expect(next.narrativeStyleOverride, 'noir');
      expect(next.replyLanguage, 'pt');
    });

    test('applyInstanceState without a scene keeps the scene', () {
      final i = full();
      expect(i.applyInstanceState({}).currentScene.tag, 'combat');
    });

    test('copyWith changes only what it is given', () {
      final i = full();
      final next = i.copyWith(
        replyLanguage: 'es',
        replyLanguages: const [StoryLanguage(code: 'es', label: 'Español')],
      );
      expect(next.replyLanguage, 'es');
      expect(next.replyLanguages.single.code, 'es');
      expectSame(
        next.copyWith(replyLanguage: 'pt', replyLanguages: i.replyLanguages),
        i,
      );
    });
  });

  group('offer wording', () {
    test('by code, and none for a code without text', () {
      expect(
        storyLanguageOfferText('pt')!.question,
        'Prefere jogar em português?',
      );
      expect(storyLanguageOfferText('pt')!.accept, 'Sim');
      expect(storyLanguageOfferText('pt')!.decline, 'Agora não');
      expect(
        storyLanguageOfferText('es')!.question,
        '¿Prefieres jugar en español?',
      );
      expect(storyLanguageOfferText('es')!.accept, 'Sí');
      expect(storyLanguageOfferText('es')!.decline, 'Ahora no');
      expect(storyLanguageOfferText('fr'), isNull);
    });
  });
}
