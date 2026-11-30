import 'dart:async';

import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/core/network/ws_manager.dart';
import 'package:everlore/features/chronicle/data/chronicle_repository.dart';
import 'package:everlore/features/group_chat/data/group_chat_gateway.dart';
import 'package:everlore/features/group_chat/state/group_chat_cubit.dart';
import 'package:everlore/features/group_chat/state/group_chat_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/group_chat/fakes.dart';

const _en = {'code': 'en', 'label': 'English'};
const _pt = {'code': 'pt', 'label': 'Português'};
const _es = {'code': 'es', 'label': 'Español'};

/// The room's load with the group switch on (or off, when [language] is null).
Map<String, dynamic> langFrame({
  String? language = 'en',
  List<Map<String, String>> languages = const [_en, _pt, _es],
  List<Map<String, dynamic>> events = const [],
}) {
  final frame = loadedFrame(events: events);
  final data = frame['data'] as Map<String, dynamic>;
  if (language != null) {
    data['reply_language'] = language;
    data['reply_languages'] = languages;
  }
  return frame;
}

class SaveCall {
  final String instanceId;
  final String code;
  final Completer<SettingsUpdateResult> done = Completer();
  SaveCall(this.instanceId, this.code);
}

class LangHarness {
  final clock = FakeClock();
  final gateway = FakeGateway();
  final repo = FakeRepository();
  final saves = <SaveCall>[];
  final stored = <bool>[]; // each write of the offer flag
  bool offerDone;
  late final GroupChatCubit cubit;

  LangHarness({this.offerDone = false, String phone = 'pt'}) {
    cubit = GroupChatCubit(
      instanceId: instanceId,
      gateway: gateway,
      repository: repo,
      clock: clock,
      phoneLanguage: () => phone,
      readLanguageOfferDone: () async => offerDone,
      writeLanguageOfferDone: () async {
        offerDone = true;
        stored.add(true);
      },
      saveLanguage: (id, {required replyLanguage}) {
        final call = SaveCall(id, replyLanguage);
        saves.add(call);
        return call.done.future;
      },
    );
  }

  GroupChatState get state => cubit.state;

  Future<void> open(Map<String, dynamic> frame) async {
    await cubit.start();
    await Future<void>.delayed(Duration.zero); // the stored flag is read
    gateway.pushLoaded(frame);
  }

  Future<void> close() => cubit.close();
}

class _FrameWs extends Fake implements WsManager {
  final sent = <Map<String, dynamic>>[];
  @override
  void send(Map<String, dynamic> message) => sent.add(message);
}

void main() {
  group('the chat language in the state', () {
    test('a load with the pair exposes the code and the list', () async {
      final h = LangHarness();
      await h.open(langFrame(language: 'pt'));
      expect(h.state.replyLanguage, 'pt');
      expect(h.state.replyLanguages.map((l) => l.code), ['en', 'pt', 'es']);
      expect(h.state.replyLanguages[1].label, 'Português');
      await h.close();
    });

    test('a load without the keys means no row and no offer', () async {
      final h = LangHarness();
      await h.open(langFrame(language: null));
      expect(h.state.replyLanguage, 'en');
      expect(h.state.replyLanguages, isEmpty);
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('nothing extra is requested to learn it', () async {
      final h = LangHarness();
      await h.open(langFrame());
      expect(h.gateway.loads, hasLength(1));
      await h.close();
    });

    test('a later load without the keys clears the list', () async {
      final h = LangHarness();
      await h.open(langFrame());
      h.gateway.pushLoaded(langFrame(language: null));
      expect(h.state.replyLanguages, isEmpty);
      await h.close();
    });
  });

  group('changing the language', () {
    test('shows the choice at once, saves it, and keeps it', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      final future = h.cubit.setReplyLanguage('es');
      expect(h.state.replyLanguage, 'es');
      expect(h.state.changingLanguage, isTrue);
      expect(h.saves.single.code, 'es');
      expect(h.saves.single.instanceId, instanceId);
      h.saves.single.done.complete(
        const SettingsUpdateResult(replyLanguage: 'es'),
      );
      expect(await future, isTrue);
      expect(h.state.replyLanguage, 'es');
      expect(h.state.changingLanguage, isFalse);
      expect(h.state.languageError, isNull);
      await h.close();
    });

    test('a failed save goes back and says why', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame(language: 'pt'));
      final future = h.cubit.setReplyLanguage('es');
      expect(h.state.replyLanguage, 'es');
      h.saves.single.done.completeError(
        ApiException(statusCode: 429, message: 'slow down'),
      );
      expect(await future, isFalse);
      expect(h.state.replyLanguage, 'pt');
      expect(h.state.changingLanguage, isFalse);
      expect(h.state.languageError, GroupChatError.rateLimited);
      // The next try clears the old failure.
      unawaited(h.cubit.setReplyLanguage('es'));
      expect(h.state.languageError, isNull);
      await h.close();
    });

    test('a code the server did not list is not sent', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      expect(await h.cubit.setReplyLanguage('fr'), isFalse);
      expect(await h.cubit.setReplyLanguage('en'), isFalse); // already it
      expect(h.saves, isEmpty);
      await h.close();
    });

    test(
      'opening_changed reads the room again and replaces the opening',
      () async {
        final h = LangHarness(offerDone: true);
        await h.open(
          langFrame(
            events: [
              eventRow(
                id: 'e1',
                sequence: 1,
                origin: 'opening',
                lines: [storedLine(jess, 'Hello there', h.clock.now())],
              ),
            ],
          ),
        );
        expect(h.state.thread().lines.map((l) => l.text), ['Hello there']);
        final future = h.cubit.setReplyLanguage('pt');
        h.saves.single.done.complete(
          const SettingsUpdateResult(openingChanged: true, replyLanguage: 'pt'),
        );
        await future;
        expect(h.gateway.loads, hasLength(2));
        h.gateway.pushLoaded(
          langFrame(
            language: 'pt',
            events: [
              eventRow(
                id: 'e1',
                sequence: 1,
                origin: 'opening',
                lines: [
                  {...storedLine(jess, 'Olá', h.clock.now()), 'id': 'x'},
                ],
              ),
            ],
          ),
        );
        expect(h.state.thread().lines.map((l) => l.text), ['Olá']);
        await h.close();
      },
    );

    test('without opening_changed nothing is reloaded', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      final future = h.cubit.setReplyLanguage('pt');
      h.saves.single.done.complete(
        const SettingsUpdateResult(replyLanguage: 'pt'),
      );
      await future;
      expect(h.gateway.loads, hasLength(1));
      await h.close();
    });
  });

  group('the offer', () {
    test('is made to a phone language on the list, in a new chat', () async {
      final h = LangHarness();
      await h.open(langFrame());
      expect(h.state.languageOffer?.code, 'pt');
      expect(
        h.state.languageOfferText?.question,
        'Prefere conversar em português?',
      );
      await h.close();
    });

    test('has its own wording per language, "chat" not "play"', () async {
      final h = LangHarness(phone: 'es');
      await h.open(langFrame());
      expect(
        h.state.languageOfferText?.question,
        '¿Prefieres chatear en español?',
      );
      await h.close();
    });

    test('is not made to a chat already in another language', () async {
      final h = LangHarness(phone: 'pt');
      await h.open(langFrame(language: 'es'));
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made when the phone speaks the chat language', () async {
      final h = LangHarness(phone: 'pt');
      await h.open(langFrame(language: 'pt'));
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made for a phone language off the list', () async {
      final h = LangHarness(phone: 'pt');
      await h.open(langFrame(languages: const [_en, _es]));
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made for a listed language the app has no text for', () async {
      final h = LangHarness(phone: 'fr');
      await h.open(
        langFrame(
          languages: const [
            _en,
            {'code': 'fr', 'label': 'Français'},
          ],
        ),
      );
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made when the group switch is off', () async {
      final h = LangHarness();
      await h.open(langFrame(language: null));
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made once this device has answered', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('is not made when the chat already has a player message', () async {
      final h = LangHarness();
      await h.open(
        langFrame(
          events: [eventRow(id: 'e1', sequence: 1, playerInput: 'hi')],
        ),
      );
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('goes on the first message', () async {
      final h = LangHarness();
      await h.open(langFrame());
      expect(h.state.languageOffer, isNotNull);
      h.cubit.send('hello');
      expect(h.state.languageOffer, isNull);
      await h.close();
    });

    test('"not now" hides it for good on the device', () async {
      final h = LangHarness();
      await h.open(langFrame());
      await h.cubit.dismissLanguageOffer();
      expect(h.state.languageOffer, isNull);
      expect(h.stored, [true]);
      // A fresh chat on the same device stays quiet.
      final again = LangHarness(offerDone: h.offerDone);
      await again.open(langFrame());
      expect(again.state.languageOffer, isNull);
      await h.close();
      await again.close();
    });

    test(
      'accepting saves that language, keeps the line while it does',
      () async {
        final h = LangHarness();
        await h.open(langFrame());
        final future = h.cubit.acceptLanguageOffer();
        expect(h.saves.single.code, 'pt');
        expect(h.state.languageOffer?.code, 'pt'); // still there while saving
        h.saves.single.done.complete(
          const SettingsUpdateResult(replyLanguage: 'pt'),
        );
        expect(await future, isTrue);
        expect(h.state.replyLanguage, 'pt');
        expect(h.state.languageOffer, isNull);
        expect(h.stored, isEmpty); // accepting is not "not now"
        await h.close();
      },
    );

    test('a failed accept leaves the offer standing', () async {
      final h = LangHarness();
      await h.open(langFrame());
      final future = h.cubit.acceptLanguageOffer();
      h.saves.single.done.completeError(
        ApiException(statusCode: 500, message: 'x'),
      );
      expect(await future, isFalse);
      expect(h.state.replyLanguage, 'en');
      expect(h.state.languageOffer?.code, 'pt');
      expect(h.state.languageError, GroupChatError.failed);
      await h.close();
    });
  });

  group('idea taps', () {
    test('an idea goes out marked, a typed line does not', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      expect(h.cubit.sendIdea('maybe later'), isTrue);
      expect(h.gateway.chats.single['from_idea'], isTrue);
      expect(h.gateway.chats.single['text'], 'maybe later');
      await h.close();

      final t = LangHarness(offerDone: true);
      await t.open(langFrame());
      t.cubit.send('typed');
      expect(t.gateway.chats.single.containsKey('from_idea'), isFalse);
      await t.close();
    });

    test('on the wire: from_idea only with a tap, typed is unchanged', () {
      final ws = _FrameWs();
      final gateway = WsGroupChatGateway(ws);
      gateway.sendChat(instanceId, 'typed');
      gateway.sendChat(instanceId, 'tapped', directWith: jess, fromIdea: true);
      expect(ws.sent[0], {
        'action': 'chat',
        'instance_id': instanceId,
        'payload': {'message': 'typed'},
      });
      expect(ws.sent[1], {
        'action': 'chat',
        'instance_id': instanceId,
        'direct_with': jess,
        'payload': {'message': 'tapped', 'from_idea': true},
      });
    });

    test('a failed idea is retried as an idea', () async {
      final h = LangHarness(offerDone: true);
      await h.open(langFrame());
      h.cubit.sendIdea('tap');
      h.gateway.pushError({'code': 'RATE_LIMITED', 'instanceId': instanceId});
      final failed = h.state.failedSends.single;
      expect(failed.fromIdea, isTrue);
      expect(h.cubit.retryFailed(failed.id), isTrue);
      expect(h.gateway.chats.last['from_idea'], isTrue);
      await h.close();
    });
  });
}
