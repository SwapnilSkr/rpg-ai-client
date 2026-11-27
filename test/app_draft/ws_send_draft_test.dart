import 'dart:async';
import 'dart:convert';

import 'package:everlore/core/network/ws_manager.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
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
  List<String> get sent => _sink.sent;
}

void main() {
  late List<_Channel> opened;
  late WsManager ws;

  setUp(() {
    dotenv.loadFromString(envString: 'WS_BASE_URL=ws://test.invalid');
    opened = [];
    ws = WsManager.forTest((uri) {
      final ch = _Channel();
      opened.add(ch);
      return ch;
    });
  });

  void settle(FakeAsync async) {
    async.flushMicrotasks();
    async.elapse(Duration.zero);
    async.flushMicrotasks();
  }

  test('sendDraft while disconnected: no error, nothing queued', () {
    fakeAsync((async) {
      final errors = <Map<String, dynamic>>[];
      ws.onError.listen(errors.add);
      ws.sendDraft('inst', 'hello there');
      settle(async);
      expect(errors, isEmpty);

      // Had it been queued, it would flush on connect.
      ws.connect('tok');
      settle(async);
      opened.single.incoming.add(jsonEncode({'type': 'connected'}));
      settle(async);
      expect(ws.isConnected, isTrue);
      expect(opened.single.sent, isEmpty);
    });
  });

  test('sendDraft while connected sends the draft frame', () {
    fakeAsync((async) {
      ws.connect('tok');
      settle(async);
      opened.single.incoming.add(jsonEncode({'type': 'connected'}));
      settle(async);
      ws.sendDraft('inst', 'hello there');
      expect(
        [for (final s in opened.single.sent) jsonDecode(s)],
        [
          {
            'action': 'draft',
            'instance_id': 'inst',
            'payload': {'text': 'hello there'},
          },
        ],
      );
    });
  });
}
