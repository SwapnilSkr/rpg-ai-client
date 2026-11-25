import 'dart:async';

import 'package:everlore/core/telemetry/telemetry_vocabulary.dart';
import 'package:everlore/features/chronicle/data/chronicle_repository.dart';
import 'package:everlore/features/play/state/play_cubit.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fast_reply_send_test.dart'
    show FakeAudioPlaybackController, FakeMediaRepository, FrameWs;

const _iid = 'inst_lang';

class _Ws extends FrameWs {
  int loads = 0;
  @override
  void loadInstance(String instanceId) => loads++;
}

const _pt = {'code': 'pt', 'label': 'Português'};
const _es = {'code': 'es', 'label': 'Español'};

Map<String, dynamic> _frame({
  String language = 'en',
  List<Map<String, String>>? languages =
      const [_pt, _es] as List<Map<String, String>>?,
  String kind = 'world',
  int total = 1,
  List<Map<String, dynamic>> events = const [
    {'id': 'open', 'sequence': 1, 'narrative': 'Rain.'},
  ],
}) => {
  'instanceId': _iid,
  'data': {
    'instance': {'_id': _iid, 'template_id': 't'},
    'template': {'_id': 't', 'kind': kind},
    'recentEvents': events,
    'eventWindow': {'total': total, 'hasOlder': false},
    if (languages != null) 'reply_language': language,
    if (languages != null) 'reply_languages': languages,
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Ws ws;
  late PlayCubit cubit;
  late String phone;
  late bool flag;
  late int flagWrites;
  late List<Map<String, Object?>> saves;
  late int cacheClears;
  late Future<SettingsUpdateResult> Function() saveBehaviour;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
    phone = 'pt';
    flag = false;
    flagWrites = 0;
    saves = [];
    cacheClears = 0;
    saveBehaviour = () async => const SettingsUpdateResult();
  });

  Future<void> start() async {
    ws = _Ws();
    cubit = PlayCubit(
      instanceId: _iid,
      ws: ws,
      mediaRepo: FakeMediaRepository(),
      audio: FakeAudioPlaybackController(),
      onRefreshInk: () async {},
      phoneLanguage: () => phone,
      readLanguageOfferDone: () async => flag,
      writeLanguageOfferDone: () async {
        flag = true;
        flagWrites++;
      },
      saveSettings:
          (
            id, {
            narrationPov,
            mode,
            messageLength,
            narrativeStyleOverride,
            narrationTone,
            focusCharacterId,
            personaId,
            replyLanguage,
            clearFocusCharacter = false,
            clearNarrativeStyleOverride = false,
            clearPersona = false,
          }) {
            saves.add({'replyLanguage': replyLanguage, 'tone': narrationTone});
            return saveBehaviour();
          },
      clearInstanceCache: (id) async => cacheClears++,
    );
    ws.connectionCtrl.add(true);
    await pumpEventQueue();
  }

  Future<void> load([Map<String, dynamic>? frame]) async {
    ws.push('loaded', frame ?? _frame());
    await pumpEventQueue();
  }

  tearDown(() async {
    await cubit.close();
    ws.dispose();
  });

  group('the offer', () {
    test('shows for a pt phone in a new English story', () async {
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer?.code, 'pt');
      expect(cubit.state.storyLanguageOffer?.label, 'Português');
    });

    test('the phone code is the base language', () async {
      phone = 'es';
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer?.code, 'es');
    });

    test('empty or absent list: nothing', () async {
      await start();
      await load(_frame(languages: const []));
      expect(cubit.state.storyLanguageOffer, isNull);
      await load(_frame(languages: null));
      expect(cubit.state.storyLanguageOffer, isNull);
      expect(cubit.state.instance!.replyLanguages, isEmpty);
    });

    test('a group story: nothing', () async {
      await start();
      await load(_frame(kind: 'group'));
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('story already in another language: nothing', () async {
      await start();
      await load(_frame(language: 'es'));
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('a player message in the story: nothing', () async {
      await start();
      await load(
        _frame(
          total: 2,
          events: const [
            {'id': 'a', 'sequence': 1, 'narrative': 'Rain.'},
            {
              'id': 'b',
              'sequence': 2,
              'narrative': 'Fog.',
              'player_input': 'hi',
            },
          ],
        ),
      );
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('more than one event, even without player text: nothing', () async {
      await start();
      await load(_frame(total: 2));
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('phone is English: nothing', () async {
      phone = 'en';
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('phone language not on the server list: nothing', () async {
      phone = 'de';
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('on the list but no offer text: nothing', () async {
      phone = 'fr';
      await start();
      await load(
        _frame(
          languages: const [
            {'code': 'fr', 'label': 'Français'},
          ],
        ),
      );
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('device flag set: nothing', () async {
      flag = true;
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('the flag is read after the first frame: still offered', () async {
      await start();
      await load();
      await pumpEventQueue();
      expect(cubit.state.storyLanguageOffer, isNotNull);
    });

    test('while generating: nothing', () async {
      await start();
      await load();
      await cubit.continueStory();
      expect(cubit.state.isGenerating, isTrue);
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('the first sent message hides it without setting the flag', () async {
      await start();
      await load();
      expect(cubit.state.storyLanguageOffer, isNotNull);
      await cubit.sendMessage('hello');
      expect(cubit.state.storyLanguageOffer, isNull);
      expect(flag, isFalse);
      expect(flagWrites, 0);
    });

    test('accept: sends the code, sets the flag, hides', () async {
      await start();
      await load();
      expect(await cubit.acceptLanguageOffer(), isTrue);
      expect(saves.single['replyLanguage'], 'pt');
      expect(flag, isTrue);
      expect(cubit.state.instance!.replyLanguage, 'pt');
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('accept that fails: rolled back, offer stays, no flag', () async {
      await start();
      await load();
      saveBehaviour = () async => throw Exception('down');
      expect(await cubit.acceptLanguageOffer(), isFalse);
      expect(flag, isFalse);
      expect(cubit.state.instance!.replyLanguage, 'en');
      expect(cubit.state.storyLanguageOffer?.code, 'pt');
    });

    test('accept: the offer stays while the story is switched, one save only',
        () async {
      await start();
      await load();
      final gate = Completer<SettingsUpdateResult>();
      saveBehaviour = () => gate.future;
      final first = cubit.acceptLanguageOffer();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isSwitchingLanguage, isTrue);
      expect(cubit.state.storyLanguageOffer?.code, 'pt');
      expect(await cubit.acceptLanguageOffer(), isFalse);
      await cubit.dismissLanguageOffer();
      expect(flag, isFalse);
      gate.complete(const SettingsUpdateResult(replyLanguage: 'pt'));
      expect(await first, isTrue);
      expect(saves, hasLength(1));
      expect(cubit.state.isSwitchingLanguage, isFalse);
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('dismiss: sets the flag, hides, sends nothing', () async {
      await start();
      await load();
      await cubit.dismissLanguageOffer();
      expect(flag, isTrue);
      expect(saves, isEmpty);
      expect(cubit.state.storyLanguageOffer, isNull);
    });

    test('an explicit language choice in settings sets the flag', () async {
      await start();
      await load();
      await cubit.updateSettings(replyLanguage: 'es');
      expect(flag, isTrue);
      expect(cubit.state.storyLanguageOffer, isNull);
    });
  });

  group('updateSettings and the language', () {
    test('sent only when it differs', () async {
      await start();
      await load(_frame(language: 'pt'));
      await cubit.updateSettings(replyLanguage: 'pt', narrationTone: 'modern');
      expect(saves.single['replyLanguage'], isNull);
      expect(flagWrites, 0);
      await cubit.updateSettings(replyLanguage: 'es');
      expect(saves.last['replyLanguage'], 'es');
    });

    test('rolled back with the rest on failure', () async {
      await start();
      await load();
      saveBehaviour = () async => throw Exception('down');
      final ok = await cubit.updateSettings(
        replyLanguage: 'es',
        narrationTone: 'gothic',
      );
      expect(ok, isFalse);
      expect(cubit.state.instance!.replyLanguage, 'en');
      expect(cubit.state.instance!.narrationTone, 'modern');
      expect(flag, isFalse);
    });

    test('the answer updates the language and list', () async {
      await start();
      await load();
      saveBehaviour = () async => const SettingsUpdateResult(
        replyLanguage: 'es',
        replyLanguages: [StoryLanguage(code: 'es', label: 'Español')],
      );
      await cubit.updateSettings(replyLanguage: 'es');
      expect(cubit.state.instance!.replyLanguage, 'es');
      expect(cubit.state.instance!.replyLanguages.single.code, 'es');
    });

    test('opening_changed clears the cache and reloads, no blanking', () async {
      await start();
      await load();
      final loadsBefore = ws.loads;
      saveBehaviour = () async =>
          const SettingsUpdateResult(openingChanged: true);
      final seen = <bool>[];
      final sub = cubit.stream.listen((s) => seen.add(s.isLoading));
      await cubit.updateSettings(replyLanguage: 'pt');
      await sub.cancel();
      expect(cacheClears, 1);
      expect(ws.loads, loadsBefore + 1);
      expect(seen, everyElement(isFalse));
      expect(cubit.state.events, isNotEmpty);
    });

    test('no opening_changed: no reload', () async {
      await start();
      await load();
      final loadsBefore = ws.loads;
      await cubit.updateSettings(replyLanguage: 'pt');
      expect(cacheClears, 0);
      expect(ws.loads, loadsBefore);
    });

    test('opening_changed leaves a generating turn alone', () async {
      await start();
      await load();
      await cubit.continueStory();
      expect(cubit.state.isGenerating, isTrue);
      final loadsBefore = ws.loads;
      saveBehaviour = () async =>
          const SettingsUpdateResult(openingChanged: true);
      await cubit.updateSettings(replyLanguage: 'pt');
      expect(cacheClears, 0);
      expect(ws.loads, loadsBefore);
      expect(cubit.state.isGenerating, isTrue);
    });

    test('the language and a change of another setting both go', () async {
      await start();
      await load();
      await cubit.updateSettings(replyLanguage: 'es', narrationTone: 'gothic');
      expect(saves.single, {'replyLanguage': 'es', 'tone': 'gothic'});
    });
  });

  group('telemetry vocabulary', () {
    test('the three new reports are accepted, bad shapes are not', () {
      expect(validateEvent('language_offer_shown', {}), isNull);
      expect(
        validateEvent('language_offer_answered', {
          'answer': 'yes',
          'code': 'pt',
        }),
        isNull,
      );
      expect(
        validateEvent('language_offer_answered', {
          'answer': 'maybe',
          'code': 'pt',
        }),
        isNotNull,
      );
      expect(
        validateEvent('story_settings_changed', {'setting': 'language'}),
        isNull,
      );
    });
  });

  group('repository answer', () {
    test('parses, and tolerates an empty or odd body', () {
      final r = SettingsUpdateResult.fromJson({
        'opening_changed': true,
        'reply_language': 'PT',
        'reply_languages': [
          {'code': 'pt', 'label': 'Português'},
          'bad',
        ],
      });
      expect(r.openingChanged, isTrue);
      expect(r.replyLanguage, 'pt');
      expect(r.replyLanguages!.single.code, 'pt');
      for (final body in [null, 'ok', <String, dynamic>{}]) {
        final e = SettingsUpdateResult.fromJson(body);
        expect(e.openingChanged, isFalse);
        expect(e.replyLanguage, isNull);
        expect(e.replyLanguages, isNull);
      }
    });
  });
}
