import 'dart:async';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/core/network/ws_manager.dart';
import 'package:everlore/features/media/data/media_repository.dart';
import 'package:everlore/features/media/models/media_usage.dart';
import 'package:everlore/features/media/services/audio_playback_controller.dart';
import 'package:everlore/features/play/state/play_cubit.dart';

const _iid = 'inst_min';

/// A socket whose frames the test pushes in exact server order, and which
/// records every send the cubit makes.
class MinWs extends Fake implements WsManager {
  final ctrls = <String, StreamController<Map<String, dynamic>>>{};
  final connectionCtrl = StreamController<bool>.broadcast();
  final sends = <String>[];
  bool connected = true;
  int loads = 0;

  StreamController<Map<String, dynamic>> _c(String name) =>
      ctrls.putIfAbsent(name, () => StreamController.broadcast());
  void push(String name, Map<String, dynamic> frame) => _c(name).add(frame);

  @override
  Stream<bool> get onConnectionState => connectionCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onAck => _c('ack').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStarted => _c('started').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationDelta => _c('delta').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStreamEnd =>
      _c('stream_end').stream;
  @override
  Stream<Map<String, dynamic>> get onChoicesReady => _c('choices').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationComplete =>
      _c('complete').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationReset => _c('reset').stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationRetrying =>
      _c('retrying').stream;
  @override
  Stream<Map<String, dynamic>> get onError => _c('error').stream;
  @override
  Stream<Map<String, dynamic>> get onInstanceLoaded => _c('loaded').stream;
  @override
  Stream<Map<String, dynamic>> get onMemoriesCurated => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onCharacterCodexUpdated =>
      const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onReplayDelta => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onReplayComplete => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onMilestoneUnlocked => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onSpokenLines => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onMediaReady => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onMediaUnseen => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onMediaFailed => const Stream.empty();
  @override
  bool get isConnected => connected;
  @override
  void loadInstance(String instanceId) => loads++;
  @override
  Future<void> connect(String token, {bool force = false}) async {}
  @override
  Future<void> disconnect({bool clearToken = false}) async {}
  @override
  void sendChatMessage(String instanceId, String message) =>
      sends.add('chat:$message');
  @override
  void sendContinue(String instanceId, {String? advance}) =>
      sends.add('continue');
  @override
  void sendWorldAction(String instanceId, Map<String, dynamic> payload) =>
      sends.add('world:${payload['kind']}');
  @override
  void dispose() {
    for (final c in ctrls.values) {
      c.close();
    }
    connectionCtrl.close();
  }
}

class FakeMediaRepository extends Fake implements MediaRepository {
  @override
  Future<MediaUsage?> getUsage() async => null;
}

class FakeAudioPlaybackController extends Fake
    with ChangeNotifier
    implements AudioPlaybackController {
  @override
  bool isLinePlaying(String eventId, String lineId) => false;
  @override
  Future<void> stop() async {}
}

Map<String, dynamic> f([String? jobId, Map<String, dynamic> extra = const {}]) =>
    {'instanceId': _iid, if (jobId != null) 'jobId': jobId, ...extra};

Map<String, dynamic> snapshot(List<Map<String, dynamic>> events) => {
  'data': {
    'instance': {'_id': _iid},
    'recentEvents': events,
  },
};

Map<String, dynamic> saved(String id, String input, String text) => {
  'id': id,
  'sequence': 1,
  'instance_id': _iid,
  'data': {'player_input': input, 'ai_response': text},
};

const _lost =
    'We lost the connection before this scene could be saved. Please try again.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Runs [body] under fake time with a cubit whose turn "hello" has streamed
  /// some prose and then gone silent, as when the app is minimised.
  void scenario(
    String name,
    void Function(FakeAsync async, MinWs ws, PlayCubit cubit) body,
  ) {
    test(name, () {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (call) async => null,
          );
      fakeAsync((async) {
        final ws = MinWs();
        final cubit = PlayCubit(
          instanceId: _iid,
          ws: ws,
          mediaRepo: FakeMediaRepository(),
          audio: FakeAudioPlaybackController(),
          onRefreshInk: () async {},
        );
        ws.connectionCtrl.add(true);
        async.flushMicrotasks();
        body(async, ws, cubit);
      });
    });
  }

  void startTurn(FakeAsync async, MinWs ws, PlayCubit cubit) {
    cubit.sendMessage('hello');
    async.flushMicrotasks();
    ws.push('ack', {'type': 'ack', 'jobId': 'j1'});
    ws.push('started', f('j1'));
    ws.push('delta', f('j1', {'delta': 'The door creaks open.'}));
    async.elapse(const Duration(milliseconds: 300));
    expect(cubit.state.isGenerating, isTrue);
  }

  // The watchdog fires with the prose visible and the socket down.
  void goQuiet(FakeAsync async, MinWs ws) {
    ws.connected = false;
    ws.connectionCtrl.add(false);
    async.elapse(const Duration(seconds: 50));
    async.flushMicrotasks();
  }

  scenario('(c) visible text, reload holds the turn: no error, no Retry', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    goQuiet(async, ws);
    // Nothing is claimed lost while the save is unread.
    expect(cubit.state.error, isNull);
    expect(cubit.state.canRetry, isFalse);
    final loadsBefore = ws.loads;

    ws.connected = true;
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    expect(ws.loads, loadsBefore + 1);
    ws.push('loaded', snapshot([saved('e1', 'hello', 'The door creaks open.')]));
    async.flushMicrotasks();

    expect(cubit.state.error, isNull);
    expect(cubit.state.canRetry, isFalse);
    expect(cubit.state.isGenerating, isFalse);
    expect(cubit.state.events.map((e) => e.id), ['e1']);
    expect(cubit.state.events.single.isOptimistic, isFalse);
    // Retry can never double-send what the server has.
    cubit.retryLastFailed();
    async.flushMicrotasks();
    expect(ws.sends, ['chat:hello']);
    cubit.close();
  });

  scenario('(d) visible text, reload lacks the turn: error and Retry', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    goQuiet(async, ws);
    ws.connected = true;
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    ws.push('loaded', snapshot([saved('old', 'earlier', 'Before.')]));
    async.flushMicrotasks();

    expect(cubit.state.error, _lost);
    expect(cubit.state.canRetry, isTrue);
    expect(cubit.state.lastFailedInput, 'hello');
    // The unsaved prose stays visible.
    expect(cubit.state.events.last.isOptimistic, isTrue);
    cubit.retryLastFailed();
    async.flushMicrotasks();
    expect(ws.sends, ['chat:hello', 'chat:hello']);
    cubit.close();
  });

  scenario('(d2) Retry asks the save first and skips a saved turn', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    goQuiet(async, ws);
    // No snapshot ever came: the error stands.
    async.elapse(const Duration(seconds: 30));
    expect(cubit.state.error, _lost);
    expect(cubit.state.canRetry, isTrue);

    ws.connected = true;
    final loads = ws.loads;
    cubit.retryLastFailed();
    async.flushMicrotasks();
    expect(ws.loads, loads + 1);
    expect(ws.sends, ['chat:hello']);
    ws.push('loaded', snapshot([saved('e1', 'hello', 'The door creaks open.')]));
    async.flushMicrotasks();
    expect(ws.sends, ['chat:hello']);
    expect(cubit.state.error, isNull);
    cubit.close();
  });

  scenario('(e) a reconnect mid-turn reloads the save exactly once', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    final before = ws.loads;
    ws.connected = false;
    ws.connectionCtrl.add(false);
    async.flushMicrotasks();
    expect(ws.loads, before);
    ws.connected = true;
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    expect(ws.loads, before + 1);
    // The server still writes: the draft stays and the turn goes on.
    ws.push('loaded', snapshot([]));
    async.flushMicrotasks();
    expect(cubit.state.isGenerating, isTrue);
    expect(cubit.state.events.last.isOptimistic, isTrue);
    expect(cubit.state.error, isNull);
    // A steady socket reloads nothing more.
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    expect(ws.loads, before + 1);
    cubit.close();
  });

  scenario('(e2) a reconnect with the saved reply replaces the draft', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    ws.connected = false;
    ws.connectionCtrl.add(false);
    ws.connected = true;
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    ws.push('loaded', snapshot([saved('e1', 'hello', 'The door creaks open.')]));
    async.flushMicrotasks();
    expect(cubit.state.isGenerating, isFalse);
    expect(cubit.state.events.map((e) => e.id), ['e1']);
    cubit.close();
  });

  scenario('(f) a saved turn with no reply yet is not a finished turn', (
    async,
    ws,
    cubit,
  ) {
    startTurn(async, ws, cubit);
    ws.connected = false;
    ws.connectionCtrl.add(false);
    ws.connected = true;
    ws.connectionCtrl.add(true);
    async.flushMicrotasks();
    ws.push('loaded', snapshot([saved('e1', 'hello', '')]));
    async.flushMicrotasks();
    expect(cubit.state.isGenerating, isTrue);
    expect(cubit.state.events.last.isOptimistic, isTrue);
    cubit.close();
  });
}
