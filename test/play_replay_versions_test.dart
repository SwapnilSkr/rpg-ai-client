import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/features/play/state/play_cubit.dart';

import 'play_cubit_minimise_test.dart'
    show FakeAudioPlaybackController, FakeMediaRepository, MinWs, f;

/// Moving between the versions of a replayed turn: what is committed on the
/// next action is always the version on screen.
class _ReplayWs extends MinWs {
  final replayCtrl = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> get onReplayComplete => replayCtrl.stream;
  @override
  void sendReplay(String instanceId, String eventId) =>
      sends.add('replay:$eventId');
}

Map<String, dynamic> _version(int n) => {
  'narrative': 'Version $n.',
  'model_used': 'm',
  'choices': [
    {'label': 'Choice $n', 'kind': 'say', 'send': 'Line $n'},
  ],
};

Map<String, dynamic> _turn(String id, int sequence, int versions) => {
  'id': id,
  'sequence': sequence,
  'instance_id': 'inst_min',
  'data': {
    'player_input': 'hello',
    'ai_response': 'Version $versions.',
    'replay_variants': [for (var n = 1; n <= versions; n++) _version(n)],
    'selected_replay_index': versions - 1,
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void scenario(
    String name,
    void Function(FakeAsync async, _ReplayWs ws, PlayCubit cubit) body,
  ) {
    test(name, () {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (call) async => null,
          );
      fakeAsync((async) {
        final ws = _ReplayWs();
        final cubit = PlayCubit(
          instanceId: 'inst_min',
          ws: ws,
          mediaRepo: FakeMediaRepository(),
          audio: FakeAudioPlaybackController(),
          onRefreshInk: () async {},
        );
        ws.connectionCtrl.add(true);
        async.flushMicrotasks();
        body(async, ws, cubit);
        cubit.close();
      });
    });
  }

  void load(FakeAsync async, _ReplayWs ws, List<Map<String, dynamic>> events) {
    ws.push('loaded', {
      'data': {
        'instance': {'_id': 'inst_min'},
        'recentEvents': events,
      },
    });
    async.flushMicrotasks();
  }

  scenario('back and forward shows each version with its own choices', (
    async,
    ws,
    cubit,
  ) {
    load(async, ws, [_turn('e1', 1, 3)]);
    for (final index in [1, 0, 1, 2, 0]) {
      cubit.selectReplayVariant(cubit.state.events.single, index);
      final shown = cubit.state.events.single;
      expect(shown.aiResponse, 'Version ${index + 1}.');
      expect(shown.choices.single.label, 'Choice ${index + 1}');
      expect(shown.selectedReplayIndex, index);
      expect(shown.replayVariants, hasLength(3));
      expect(cubit.pendingVariantIndex, index);
    }
  });

  scenario('voice lines stay with the version they were read from', (
    async,
    ws,
    cubit,
  ) {
    final turn = _turn('e1', 1, 2);
    (turn['data'] as Map)['spoken_lines'] = [
      {
        'line_id': 'l1',
        'kind': 'dialogue',
        'text': 'Version 2.',
        'start': 0,
        'end': 10,
      },
    ];
    load(async, ws, [turn]);
    expect(cubit.state.events.single.spokenLines, hasLength(1));
    cubit.selectReplayVariant(cubit.state.events.single, 0);
    expect(cubit.state.events.single.spokenLines, isEmpty);
    cubit.selectReplayVariant(cubit.state.events.single, 1);
    expect(cubit.state.events.single.spokenLines, hasLength(1));
  });

  scenario('a replay after going back leaves the new version as the pick', (
    async,
    ws,
    cubit,
  ) {
    load(async, ws, [_turn('e1', 1, 2)]);
    cubit.selectReplayVariant(cubit.state.events.single, 0);
    cubit.replayAiResponse(cubit.state.events.single);
    expect(ws.sends, ['replay:e1']);
    // A replay that fails keeps the version the player was on.
    expect(cubit.pendingVariantIndex, 0);

    ws.replayCtrl.add(
      f(null, {
        'eventId': 'e1',
        'narrative': 'Version 3.',
        'selected_index': 2,
        'variants': [for (var n = 1; n <= 3; n++) _version(n)],
        'choices': [
          {'label': 'Choice 3', 'kind': 'say', 'send': 'Line 3'},
        ],
      }),
    );
    async.flushMicrotasks();
    expect(cubit.state.events.single.aiResponse, 'Version 3.');
    expect(cubit.pendingVariantIndex, isNull);
  });

  scenario('a reload keeps the version the player went back to', (
    async,
    ws,
    cubit,
  ) {
    load(async, ws, [_turn('e1', 1, 3)]);
    cubit.selectReplayVariant(cubit.state.events.single, 0);
    load(async, ws, [_turn('e1', 1, 3)]);
    expect(cubit.state.events.single.aiResponse, 'Version 1.');
    expect(cubit.state.events.single.choices.single.label, 'Choice 1');
    expect(cubit.pendingVariantIndex, 0);

    // Once the story has moved past it, the old pick is forgotten.
    load(async, ws, [_turn('e1', 1, 3), _turn('e2', 2, 1)]);
    expect(cubit.state.events.first.aiResponse, 'Version 3.');
    expect(cubit.pendingVariantIndex, isNull);
  });

  scenario('an edit commits the version on screen first', (async, ws, cubit) {
    load(async, ws, [_turn('e1', 1, 3)]);
    cubit.selectReplayVariant(cubit.state.events.single, 0);
    cubit.editAiResponse(cubit.state.events.single, 'My own words.');
    async.flushMicrotasks();
    expect(cubit.pendingVariantIndex, isNull);
  });
}
