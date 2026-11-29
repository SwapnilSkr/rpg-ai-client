import 'package:everlore/features/group_chat/models/group_chat_models.dart';
import 'package:everlore/features/group_chat/state/group_chat_cubit.dart';
import 'package:everlore/features/group_chat/state/group_chat_state.dart';
import 'package:everlore/features/group_chat/state/group_intro_seen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/group_chat/fakes.dart';

/// Records every call; [failReads] / [failWrites] make storage throw.
class _Storage implements FlutterSecureStorage {
  final Map<String, String> data = {};
  bool failReads = false;
  bool failWrites = false;
  int reads = 0;
  int writes = 0;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    reads++;
    if (failReads) throw StateError('read');
    return data[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writes++;
    if (failWrites) throw StateError('write');
    data[key] = value!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('unused');
}

Map<String, dynamic> _frame({String? description, bool members = true}) {
  final f = loadedFrame(characters: members ? null : const []);
  final data = f['data'] as Map<String, dynamic>;
  data['template'] = {
    'is_nsfw_capable': false,
    'description': ?description,
  };
  if (!members) {
    (data['instance'] as Map<String, dynamic>)['seed_cast_snapshot'] = const [];
  }
  return f;
}

class _H {
  final storage = _Storage();
  final gateway = FakeGateway();
  late final GroupChatCubit cubit;

  _H({Set<String> seen = const {}}) {
    if (seen.isNotEmpty) {
      storage.data['group_intro_seen'] =
          '[${seen.map((s) => '"$s"').join(',')}]';
      storage.reads = 0;
    }
    cubit = GroupChatCubit(
      instanceId: instanceId,
      gateway: gateway,
      repository: FakeRepository(),
      clock: FakeClock(),
      introSeen: GroupIntroSeen(storage),
    );
  }

  GroupChatState get state => cubit.state;

  Future<void> load(Map<String, dynamic> frame) async {
    gateway.pushLoaded(frame);
    await pumpEventQueue();
  }

  Future<void> open(Map<String, dynamic> frame) async {
    await cubit.start();
    await load(frame);
  }
}

void main() {
  group('description', () {
    test('is parsed from the template and kept in the state', () async {
      final h = _H();
      await h.open(_frame(description: 'Four friends, one dorm.'));
      expect(h.state.description, 'Four friends, one dorm.');
    });

    test('is empty when the template has none', () async {
      final h = _H();
      await h.open(_frame());
      expect(h.state.description, '');
      expect(GroupSnapshot.parse(_frame())!.description, '');
    });
  });

  group('first visit', () {
    test('opens as first after the first load when not seen', () async {
      final h = _H();
      await h.cubit.start();
      expect(h.state.intro, GroupIntro.none);
      await h.load(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.first);
    });

    test('does not open when this device has seen the group', () async {
      final h = _H(seen: {instanceId});
      await h.open(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.none);
    });

    test('a different group in the seen set does not hide this one', () async {
      final h = _H(seen: {'other'});
      await h.open(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.first);
    });

    test('does not open with no description and no members', () async {
      final h = _H();
      await h.open(_frame(members: false));
      expect(h.state.intro, GroupIntro.none);
    });

    test('opens on members alone, and on a description alone', () async {
      final a = _H();
      await a.open(_frame());
      expect(a.state.intro, GroupIntro.first);
      final b = _H();
      await b.open(_frame(description: 'p', members: false));
      expect(b.state.intro, GroupIntro.first);
    });

    test('a reload or reconnect never opens it again', () async {
      final h = _H();
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      // Seen is forgotten, as if the write had been lost: only the cubit's own
      // once-per-life rule keeps it shut now.
      h.storage.data.clear();
      await h.load(_frame(description: 'p'));
      h.gateway.setConnected(false);
      h.gateway.setConnected(true);
      await h.load(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.none);
    });

    test('a read failure shows it once, and only once', () async {
      final h = _H();
      h.storage.failReads = true;
      await h.open(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.first);
      await h.cubit.dismissIntro();
      await h.load(_frame(description: 'p'));
      expect(h.state.intro, GroupIntro.none);
    });
  });

  group('dismiss and reopen', () {
    test('dismissing the first card records it and closes it', () async {
      final h = _H();
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      expect(h.state.intro, GroupIntro.none);
      expect(await GroupIntroSeen(h.storage).read(), {instanceId});
    });

    test('recording keeps the other groups already seen', () async {
      final h = _H(seen: {'other'});
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      expect(await GroupIntroSeen(h.storage).read(), {'other', instanceId});
    });

    test('openIntro gives reopened and leaves storage alone', () async {
      final h = _H(seen: {instanceId});
      await h.open(_frame(description: 'p'));
      final before = (h.storage.reads, h.storage.writes);
      h.cubit.openIntro();
      expect(h.state.intro, GroupIntro.reopened);
      expect((h.storage.reads, h.storage.writes), before);
    });

    test('dismissing a reopened card writes nothing', () async {
      final h = _H(seen: {'other'});
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      final writes = h.storage.writes;
      h.cubit.openIntro();
      await h.cubit.dismissIntro();
      expect(h.state.intro, GroupIntro.none);
      expect(h.storage.writes, writes);
    });

    test('dismissing with nothing open does nothing', () async {
      final h = _H(seen: {instanceId});
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      expect(h.storage.writes, 0);
    });

    test('a failed write is ignored', () async {
      final h = _H();
      h.storage.failWrites = true;
      await h.open(_frame(description: 'p'));
      await h.cubit.dismissIntro();
      expect(h.state.intro, GroupIntro.none);
    });

    test('a card reopened while storage is read is not overridden', () async {
      final h = _H();
      await h.cubit.start();
      h.gateway.pushLoaded(_frame(description: 'p'));
      h.cubit.openIntro();
      await pumpEventQueue();
      expect(h.state.intro, GroupIntro.reopened);
    });
  });
}
