import 'dart:async';
import 'package:everlore/core/network/ws_manager.dart';
import 'package:everlore/core/rating/rating_prompt.dart';
import 'package:everlore/features/play/state/play_cubit.dart';
import 'package:everlore/core/telemetry/telemetry.dart';
import 'telemetry/fakes.dart';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeReviewClient implements RatingReviewClient {
  int isAvailableCalls = 0;
  int requestReviewCalls = 0;
  bool isAvailableResult = true;
  bool throwOnAvailable = false;
  bool throwOnRequest = false;

  @override
  Future<bool> isAvailable() async {
    isAvailableCalls++;
    if (throwOnAvailable) {
      throw Exception('Play core library missing or unavailable');
    }
    return isAvailableResult;
  }

  @override
  Future<void> requestReview() async {
    requestReviewCalls++;
    if (throwOnRequest) {
      throw Exception('Play review flow failed');
    }
  }
}

class _TestWsManager extends Fake implements WsManager {
  final _genCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _errCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _emptyCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _boolCtrl = StreamController<bool>.broadcast();

  @override
  Stream<Map<String, dynamic>> get onGenerationDelta => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStarted => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationComplete => _genCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationStreamEnd => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onAck => const Stream.empty();

  @override
  Stream<Map<String, dynamic>> get onChoicesReady => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationRetrying => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onGenerationReset => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMemoriesCurated => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onError => _errCtrl.stream;
  @override
  Stream<bool> get onConnectionState => _boolCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onInstanceLoaded => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onCharacterCodexUpdated => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onReplayDelta => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onReplayComplete => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onWorldProjectionUpdated =>
      _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMilestoneUnlocked => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onSpokenLines => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaReady => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaUnseen => _emptyCtrl.stream;
  @override
  Stream<Map<String, dynamic>> get onMediaFailed => _emptyCtrl.stream;

  @override
  Future<void> disconnect({bool clearToken = false}) async {}

  void emitGenerationComplete(Map<String, dynamic> msg) => _genCtrl.add(msg);
  void emitError(Map<String, dynamic> msg) => _errCtrl.add(msg);
}

class _FakeTimers {
  void Function()? _cb;
  Duration? delay;
  int created = 0;
  bool cancelled = false;
  Object? pending;
  _FakeTimer? _timer;

  Timer create(Duration d, void Function() cb) {
    created++;
    delay = d;
    _cb = cb;
    cancelled = false;
    _timer = _FakeTimer(this);
    pending = _timer;
    return _timer!;
  }

  /// Runs the stored callback as the platform timer would, cancelled or not
  /// (a cancel racing a fire must still be safe).
  Future<void> fire() async {
    final cb = _cb;
    _cb = null;
    pending = null;
    cb?.call();
    await pumpEventQueue();
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this._owner);
  final _FakeTimers _owner;
  @override
  void cancel() {
    _owner.cancelled = true;
    _owner.pending = null;
  }

  @override
  bool get isActive => _owner.pending != null;
  @override
  int get tick => 0;
}

class _RecordingRatingPrompt extends Fake implements RatingPrompt {
  int recordSuccessfulTurnCalls = 0;
  int recordSetbackCalls = 0;

  @override
  Future<void> recordSuccessfulTurn() async {
    recordSuccessfulTurnCalls++;
  }

  @override
  Future<void> recordSetback() async {
    recordSetbackCalls++;
  }

  final payoffs = <RatingTrigger>[];
  @override
  Future<void> notePayoff(RatingTrigger trigger) async {
    payoffs.add(trigger);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RatingPromptPolicy pure logic', () {
    const policy = RatingPromptPolicy();
    final now = DateTime(2026, 10, 21, 12, 0);
    final session = now.subtract(const Duration(minutes: 10));
    String? check(
      RatingPromptState s, {
      RatingTrigger t = RatingTrigger.lore,
      DateTime? at,
      DateTime? since,
    }) => policy.blocker(
      s,
      at ?? now,
      sessionStartedAt: since ?? session,
      trigger: t,
    );

    test('refuses below 6 turns', () {
      const s = RatingPromptState(successfulTurns: 5, cleanStreak: 5);
      expect(check(s), contains('successful turns (5/6)'));
    });

    test('refuses when clean streak < 3', () {
      const s = RatingPromptState(successfulTurns: 8, cleanStreak: 2);
      expect(check(s), contains('clean streak (2/3)'));
    });

    test('allows at 6 turns with a streak of 3', () {
      const s = RatingPromptState(successfulTurns: 6, cleanStreak: 3);
      expect(check(s), isNull);
    });

    test('turns fallback needs 10 turns', () {
      const nine = RatingPromptState(successfulTurns: 9, cleanStreak: 9);
      const ten = RatingPromptState(successfulTurns: 10, cleanStreak: 10);
      expect(check(nine, t: RatingTrigger.turns), contains('turn fallback'));
      expect(check(ten, t: RatingTrigger.turns), isNull);
    });

    test('refuses in the first 2 minutes of the app being open', () {
      const s = RatingPromptState(successfulTurns: 8, cleanStreak: 8);
      final just = now.subtract(const Duration(minutes: 1, seconds: 59));
      final past = now.subtract(const Duration(minutes: 2));
      expect(check(s, since: just), contains('first 2 minutes'));
      expect(check(s, since: past), isNull);
    });

    test('second try only after 30 days', () {
      final s = RatingPromptState(
        successfulTurns: 12,
        cleanStreak: 5,
        attempts: 1,
        lastAttemptAt: now.subtract(const Duration(days: 29)),
      );
      expect(check(s), contains('in cooldown'));
      expect(
        check(s, at: now.add(const Duration(days: 1))),
        isNull,
      );
    });

    test('never a third try', () {
      final s = RatingPromptState(
        successfulTurns: 50,
        cleanStreak: 50,
        attempts: 2,
        lastAttemptAt: now.subtract(const Duration(days: 400)),
      );
      expect(check(s), contains('already tried 2/2'));
    });
  });

  group('legacy state', () {
    test('requested:true counts as try 1 at its last_attempt_at', () {
      final s = RatingPromptState.fromJson({
        'successful_turns': 21,
        'clean_streak': 4,
        'last_attempt_at': '2026-10-01T10:00:00.000',
        'requested': true,
      });
      expect(s.attempts, 1);
      expect(s.lastAttemptAt, DateTime(2026, 10, 1, 10));
    });

    test('old JSON without the new fields parses to defaults', () {
      final s = RatingPromptState.fromJson({
        'successful_turns': 3,
        'clean_streak': 1,
      });
      expect(s.attempts, 0);
      expect(s.requested, isFalse);
    });

    test('requested without a timestamp restarts the cooldown from now', () async {
      FlutterSecureStorage.setMockInitialValues({
        'rating_prompt_state':
            '{"successful_turns":30,"clean_streak":30,"requested":true}',
      });
      final now = DateTime(2026, 11, 18, 12);
      final client = _FakeReviewClient();
      final timers = _FakeTimers();
      final service = RatingPrompt(
        client: client,
        now: () => now,
        timerFactory: timers.create,
      );
      service.handleLifecycle(AppLifecycleState.resumed);
      await service.notePayoff(RatingTrigger.lore);
      expect(timers.pending, isNull, reason: 'try 1 just counted; cooldown');
      final st = await service.getStateForTesting();
      expect(st.attempts, 1);
      expect(st.lastAttemptAt, now);
    });
  });

  group('RatingPromptStore', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('reads zero state when storage is empty', () async {
      const store = RatingPromptStore();
      final state = await store.read();
      expect(state, equals(RatingPromptState.zero));
    });

    test('persists and round-trips state', () async {
      const store = RatingPromptStore();
      final expected = RatingPromptState(
        successfulTurns: 22,
        cleanStreak: 5,
        lastAttemptAt: DateTime(2026, 10, 21, 10, 0),
        attempts: 1,
      );

      await store.write(expected);
      final read = await store.read();

      expect(read.successfulTurns, equals(22));
      expect(read.cleanStreak, equals(5));
      expect(read.lastAttemptAt, equals(expected.lastAttemptAt));
      expect(read.requested, isTrue);
    });

    test('corrupt stored value reads as zero state', () async {
      FlutterSecureStorage.setMockInitialValues({
        'rating_prompt_state': 'this is not valid json { [ ]',
      });
      const store = RatingPromptStore();
      final state = await store.read();
      expect(state, equals(RatingPromptState.zero));
    });

    test(
      'malformed field types in stored JSON read safely as zero state defaults',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'rating_prompt_state':
              '{"successful_turns":"corrupt","clean_streak":null,"requested":"not-bool"}',
        });
        const store = RatingPromptStore();
        final state = await store.read();
        expect(state.successfulTurns, equals(0));
        expect(state.cleanStreak, equals(0));
        expect(state.requested, isFalse);
        expect(state.lastAttemptAt, isNull);
      },
    );
  });

  group('RatingPrompt service', () {
    late _FakeReviewClient client;
    late _FakeTimers timers;
    late DateTime now;
    late RatingPrompt service;
    late Rig rig;

    // Opened 10 minutes before the first moment, so the quiet period is over.
    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      rig = Rig();
      await rig.start();
      Telemetry.replaceInstance(rig.telemetry);
      client = _FakeReviewClient();
      timers = _FakeTimers();
      now = DateTime(2026, 11, 18, 12, 0);
      service = RatingPrompt(
        client: client,
        now: () => now,
        timerFactory: timers.create,
      );
      now = now.add(const Duration(minutes: 10));
    });

    Future<void> turns(int n) async {
      for (var i = 0; i < n; i++) {
        await service.recordSuccessfulTurn();
      }
    }

    test('not eligible at 5 turns: a payoff starts nothing', () async {
      await turns(5);
      await service.notePayoff(RatingTrigger.picture);
      expect(timers.pending, isNull);
      expect(client.requestReviewCalls, 0);
    });

    test('6 turns + streak 3: a payoff asks after 3 s', () async {
      await turns(6);
      expect(timers.pending, isNull, reason: 'a turn alone is not a payoff');
      await service.notePayoff(RatingTrigger.lore);
      expect(timers.pending, isNotNull);
      expect(timers.delay, const Duration(seconds: 3));
      expect(client.requestReviewCalls, 0, reason: 'not before the delay');

      await timers.fire();
      expect(client.isAvailableCalls, 1);
      expect(client.requestReviewCalls, 1);
      final st = await service.getStateForTesting();
      expect(st.attempts, 1);
      expect(st.lastAttemptAt, now);
    });

    test('a setback inside the 3 s cancels; the next trigger can fire',
        () async {
      await turns(6);
      await service.notePayoff(RatingTrigger.picture);
      await service.recordSetback();
      expect(timers.cancelled, isTrue);
      expect(client.requestReviewCalls, 0);

      // The delay still ran out on a stale timer: the re-check catches it.
      await timers.fire();
      expect(client.requestReviewCalls, 0);

      await turns(3);
      await service.notePayoff(RatingTrigger.voice);
      await timers.fire();
      expect(client.requestReviewCalls, 1);
    });

    test('the app leaving the front inside the 3 s cancels', () async {
      await turns(6);
      await service.notePayoff(RatingTrigger.lore);
      service.handleLifecycle(AppLifecycleState.paused);
      expect(timers.cancelled, isTrue);
      await timers.fire();
      expect(client.requestReviewCalls, 0);
    });

    test('a trigger in the first 2 minutes is ignored', () async {
      await turns(6);
      service.handleLifecycle(AppLifecycleState.paused);
      now = now.add(const Duration(minutes: 5));
      service.handleLifecycle(AppLifecycleState.resumed); // opened again
      now = now.add(const Duration(seconds: 90));
      await service.notePayoff(RatingTrigger.picture);
      expect(timers.pending, isNull);

      now = now.add(const Duration(seconds: 31));
      await service.notePayoff(RatingTrigger.picture);
      expect(timers.pending, isNotNull);
    });

    test('turn-10 fallback fires on a plain successful turn', () async {
      await turns(9);
      expect(timers.pending, isNull);
      await turns(1);
      expect(timers.pending, isNotNull);
      await timers.fire();
      expect(client.requestReviewCalls, 1);
    });

    test('second try only after 30 days, never a third', () async {
      await turns(6);
      await service.notePayoff(RatingTrigger.lore);
      await timers.fire();
      expect(client.requestReviewCalls, 1);

      now = now.add(const Duration(days: 29));
      await service.notePayoff(RatingTrigger.lore);
      expect(timers.pending, isNull);

      now = now.add(const Duration(days: 1));
      await service.notePayoff(RatingTrigger.lore);
      await timers.fire();
      expect(client.requestReviewCalls, 2);
      expect((await service.getStateForTesting()).attempts, 2);

      now = now.add(const Duration(days: 365));
      await service.notePayoff(RatingTrigger.lore);
      await turns(12);
      expect(timers.pending, isNull);
      expect(client.requestReviewCalls, 2);
    });

    test('unavailable uses the cooldown but not a try', () async {
      client.isAvailableResult = false;
      await turns(6);
      await service.notePayoff(RatingTrigger.lore);
      await timers.fire();
      expect(client.requestReviewCalls, 0);
      var st = await service.getStateForTesting();
      expect(st.attempts, 0);
      expect(st.lastAttemptAt, now);

      await service.notePayoff(RatingTrigger.lore);
      expect(timers.pending, isNull, reason: 'in cooldown');

      client.isAvailableResult = true;
      now = now.add(const Duration(days: 30));
      await service.notePayoff(RatingTrigger.lore);
      await timers.fire();
      expect(client.requestReviewCalls, 1);
      st = await service.getStateForTesting();
      expect(st.attempts, 1);
    });

    test('a throwing plugin does not crash and is not a try', () async {
      client.throwOnRequest = true;
      await turns(6);
      await service.notePayoff(RatingTrigger.lore);
      await timers.fire();
      expect(client.requestReviewCalls, 1);
      final st = await service.getStateForTesting();
      expect(st.attempts, 0);
      expect(st.lastAttemptAt, now);
    });

    test('two triggers at once make one ask', () async {
      await turns(6);
      await Future.wait([
        service.notePayoff(RatingTrigger.lore),
        service.notePayoff(RatingTrigger.picture),
      ]);
      expect(timers.created, 1);
      await timers.fire();
      expect(client.requestReviewCalls, 1);
    });

    test('telemetry carries trigger and attempt', () async {
      await turns(6);
      await service.notePayoff(RatingTrigger.voice);
      await timers.fire();
      now = now.add(const Duration(days: 30));
      await service.notePayoff(RatingTrigger.picture);
      await timers.fire();
      await rig.telemetry.settle();
      await rig.telemetry.flush();
      final shown = [
        for (final b in rig.transport.bodies)
          for (final e in jsonDecode(b)['events'] as List)
            if (e['name'] == 'review_prompt_shown') e['props'],
      ];
      expect(shown, [
        {'trigger': 'voice', 'attempt': 1},
        {'trigger': 'picture', 'attempt': 2},
      ]);
    });
  });

  group('PlayCubit rating integration', () {
    late _TestWsManager ws;
    late _RecordingRatingPrompt rating;

    setUp(() {
      ws = _TestWsManager();
      rating = _RecordingRatingPrompt();
    });

    test('generation_complete invokes recordSuccessfulTurn()', () async {
      final cubit = PlayCubit(
        instanceId: 'test_inst',
        ws: ws,
        rating: rating,
        onRefreshInk: () async {},
      );

      expect(rating.recordSuccessfulTurnCalls, 0);

      ws.emitGenerationComplete({
        'instanceId': 'test_inst',
        'event': {
          'id': 'ev_1',
          'sequence': 1,
          'narrative': 'The gates open wide.',
          'event_type': 'narration',
        },
      });

      await pumpEventQueue();

      expect(rating.recordSuccessfulTurnCalls, 1);
      expect(rating.recordSetbackCalls, 0);

      await cubit.close();
    });

    test('error invokes recordSetback()', () async {
      final cubit = PlayCubit(
        instanceId: 'test_inst',
        ws: ws,
        rating: rating,
        onRefreshInk: () async {},
      );

      expect(rating.recordSetbackCalls, 0);

      ws.emitError({
        'instanceId': 'test_inst',
        'code': 'RATE_LIMITED',
        'message': 'Slow down, traveler.',
      });

      await pumpEventQueue();

      expect(rating.recordSetbackCalls, 1);
      expect(rating.recordSuccessfulTurnCalls, 0);

      await cubit.close();
    });
  });
}
