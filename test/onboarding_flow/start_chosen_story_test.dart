import 'dart:async';
import 'dart:convert';

import 'package:everlore/core/telemetry/telemetry.dart';
import 'package:everlore/features/home/presentation/realm_entry_flow.dart';
import 'package:everlore/shared/models/world_instance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../telemetry/fakes.dart';

const _worldId = '66f0c0ffee66f0c0ffee66f0';

WorldInstance _instance(String id) => WorldInstance.fromJson({
  '_id': id,
  'template_id': _worldId,
  'player_id': 'p1',
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Rig rig;

  setUp(() async {
    rig = Rig();
    await rig.start();
    Telemetry.replaceInstance(rig.telemetry);
  });

  Future<List<Map<String, dynamic>>> events(String name) async {
    await rig.telemetry.settle();
    await rig.telemetry.flush(ignoreBackoff: true);
    return [
      for (final b in rig.transport.bodies)
        for (final e in jsonDecode(b)['events'] as List)
          if (e['name'] == name) e as Map<String, dynamic>,
    ];
  }

  test('the picked world becomes the play route with telemetry', () async {
    final created = <String>[];
    final route = await startChosenStory(
      _worldId,
      loadInstances: () async => [],
      createStory: (id) async {
        created.add(id);
        return _instance('inst1');
      },
    );
    expect(route, '/play/inst1?starter=1');
    expect(created, [_worldId]);
    expect(
      (await events('starter_started')).single['props']['world_id'],
      _worldId,
    );
  });

  test('a player with saves goes to Explore and no story is made', () async {
    var made = 0;
    final route = await startChosenStory(
      _worldId,
      loadInstances: () async => [_instance('old')],
      createStory: (id) async {
        made++;
        return _instance('x');
      },
    );
    expect(route, '/discover');
    expect(made, 0);
    expect(
      (await events('starter_fallback')).single['props']['reason'],
      'has_saves',
    );
  });

  test('a double tap joins the in-flight call: one story', () async {
    final gate = Completer<WorldInstance>();
    var made = 0;
    Future<WorldInstance> create(String id) {
      made++;
      return gate.future;
    }

    final a = startChosenStory(
      _worldId,
      loadInstances: () async => [],
      createStory: create,
    );
    final b = startChosenStory(
      _worldId,
      loadInstances: () async => [],
      createStory: create,
    );
    await Future<void>.delayed(Duration.zero);
    gate.complete(_instance('inst2'));
    expect(await a, '/play/inst2?starter=1');
    expect(await b, '/play/inst2?starter=1');
    expect(made, 1);
  });

  test('a failed create falls back to Explore with a reason', () async {
    final route = await startChosenStory(
      _worldId,
      loadInstances: () async => [],
      createStory: (id) async => throw Exception('boom'),
    );
    expect(route, '/discover');
    expect(
      (await events('starter_fallback')).single['props']['reason'],
      'error',
    );
  });

  test('an invalid id never reaches the server', () async {
    var made = 0;
    final route = await startChosenStory(
      'not-an-id',
      loadInstances: () async => [],
      createStory: (id) async {
        made++;
        return _instance('x');
      },
    );
    expect(route, '/discover');
    expect(made, 0);
  });
}
