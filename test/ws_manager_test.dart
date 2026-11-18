import 'dart:async';
import 'dart:convert';

import 'package:everlore/core/network/ws_manager.dart';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class _Sink implements WebSocketSink {
  final sent = <String>[];
  @override
  void add(dynamic data) => sent.add(data as String);
  @override
  void addError(Object error, [StackTrace? stackTrace]) {}
  @override
  Future<dynamic> addStream(Stream<dynamic> stream) async {}
  @override
  Future<dynamic> close([int? closeCode, String? closeReason]) async {}
  @override
  Future<dynamic> get done => Completer<dynamic>().future;
}

class _Channel extends StreamChannelMixin<dynamic> implements WebSocketChannel {
  final incoming = StreamController<dynamic>();
  final _sink = _Sink();
  @override
  Stream<dynamic> get stream => incoming.stream;
  @override
  WebSocketSink get sink => _sink;
  @override
  Future<void> get ready async {}
  @override
  String? get protocol => null;
  @override
  int? get closeCode => null;
  @override
  String? get closeReason => null;

  List<Map<String, dynamic>> get frames => [
    for (final s in _sink.sent) jsonDecode(s) as Map<String, dynamic>,
  ];
  void serverSaysConnected() => incoming.add(jsonEncode({'type': 'connected'}));
  void dropped() => incoming.close();
}

void main() {
  late List<_Channel> opened;
  late WsManager ws;
  var failOpen = false;

  var clockNow = DateTime(2026, 11, 18);
  WsManager make() => WsManager.forTest((uri) {
    if (failOpen) throw StateError('refused');
    final ch = _Channel();
    opened.add(ch);
    return ch;
  }, now: () => clockNow);

  setUp(() {
    dotenv.loadFromString(envString:'WS_BASE_URL=ws://test.invalid');
    opened = [];
    failOpen = false;
    clockNow = DateTime(2026, 11, 18);
    ws = make();
  });

  void settle(FakeAsync async) {
    async.flushMicrotasks();
    async.elapse(Duration.zero);
    async.flushMicrotasks();
  }

  test('away with the retries spent, coming back reconnects at once', () {
    fakeAsync((async) {
      ws.connect('tok');
      settle(async);
      opened.single.serverSaysConnected();
      settle(async);
      expect(ws.isConnected, isTrue);

      ws.applyLifecycle(AppLifecycleState.paused);
      opened.single.dropped();
      settle(async);
      // Minutes in the background: no attempt is made or counted.
      async.elapse(const Duration(minutes: 5));
      settle(async);
      expect(opened.length, 1);

      ws.applyLifecycle(AppLifecycleState.resumed);
      settle(async);
      expect(opened.length, 2);
    });
  });

  test('retries spent in the foreground are restarted by a resume', () {
    fakeAsync((async) {
      failOpen = true;
      ws.connect('tok');
      settle(async);
      // 2+4+...+20 s and then silence: the cap is reached.
      async.elapse(const Duration(minutes: 10));
      settle(async);
      failOpen = false;
      expect(opened, isEmpty);

      ws.applyLifecycle(AppLifecycleState.paused);
      ws.applyLifecycle(AppLifecycleState.resumed);
      settle(async);
      expect(opened.length, 1);
    });
  });

  test('a send after the retries gave up starts the cycle again', () {
    fakeAsync((async) {
      failOpen = true;
      ws.connect('tok');
      settle(async);
      async.elapse(const Duration(minutes: 10));
      failOpen = false;
      ws.send({'action': 'ping'});
      settle(async);
      expect(opened.length, 1);
    });
  });

  test('inactive (notification shade) sends no presence change', () {
    fakeAsync((async) {
      ws.connect('tok');
      settle(async);
      opened.single.serverSaysConnected();
      settle(async);

      ws.applyLifecycle(AppLifecycleState.inactive);
      settle(async);
      expect(opened.single.frames.where((f) => f['type'] == 'presence'), isEmpty);

      ws.applyLifecycle(AppLifecycleState.paused);
      ws.applyLifecycle(AppLifecycleState.inactive);
      ws.applyLifecycle(AppLifecycleState.resumed);
      final presence = opened.single.frames
          .where((f) => f['type'] == 'presence')
          .map((f) => f['foreground'])
          .toList();
      expect(presence, [false, true]);
    });
  });

  test('a handshake in progress is not restarted by a resume', () {
    fakeAsync((async) {
      ws.connect('tok');
      settle(async);
      expect(opened.length, 1); // opened, no "connected" frame yet
      ws.applyLifecycle(AppLifecycleState.paused);
      ws.applyLifecycle(AppLifecycleState.resumed);
      settle(async);
      expect(opened.length, 1);
    });
  });

  group('half-open socket after a long background', () {
    Future<void> away(FakeAsync async, Duration d) async {
      ws.applyLifecycle(AppLifecycleState.paused);
      clockNow = clockNow.add(d);
      ws.applyLifecycle(AppLifecycleState.resumed);
      settle(async);
    }

    List<Map<String, dynamic>> pings(_Channel c) =>
        c.frames.where((f) => f['action'] == 'ping').toList();

    void connected(FakeAsync async) {
      ws.connect('tok');
      settle(async);
      opened.single.serverSaysConnected();
      settle(async);
    }

    test('silence after the ping for 5 s replaces the socket', () {
      fakeAsync((async) {
        connected(async);
        final drops = <bool>[];
        ws.onConnectionState.listen(drops.add);
        away(async, const Duration(seconds: 30));
        expect(pings(opened.first), hasLength(1));
        expect(opened.length, 1);
        async.elapse(const Duration(seconds: 6));
        settle(async);
        expect(opened.length, 2);
        expect(drops, [false]);
      });
    });

    test('any frame within 5 s keeps the socket', () {
      fakeAsync((async) {
        connected(async);
        away(async, const Duration(seconds: 30));
        opened.first.incoming.add(jsonEncode({'type': 'pong'}));
        async.elapse(const Duration(seconds: 10));
        settle(async);
        expect(opened.length, 1);
      });
    });

    test('under 20 s away sends no ping', () {
      fakeAsync((async) {
        connected(async);
        away(async, const Duration(seconds: 10));
        async.elapse(const Duration(seconds: 10));
        settle(async);
        expect(pings(opened.first), isEmpty);
        expect(opened.length, 1);
      });
    });
  });
}
