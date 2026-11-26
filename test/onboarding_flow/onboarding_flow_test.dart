import 'dart:async';

import 'package:everlore/core/guide/character/guide_figure_controller.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/features/templates/data/template_repository.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

String _id(int n) => n.toRadixString(16).padLeft(24, '0');
WorldTemplate _t(int n) =>
    WorldTemplate.fromJson({'_id': _id(n), 'title': 'World $n'});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('steps', () {
    test('order is hello, name, interests, gender, mature, pick', () {
      final order = [
        OnboardingStep.hello,
        OnboardingStep.name,
        OnboardingStep.interests,
        OnboardingStep.gender,
        OnboardingStep.mature,
        OnboardingStep.pick,
      ];
      expect(onboardingBeats.map((b) => b.step).toList(), order);
      expect(OnboardingStep.values, order);
      expect(OnboardingStep.interests.index, 2);
    });

    test('each step carries the mock line, pose, mouth and brow', () {
      OnboardingBeat b(OnboardingStep s) => beatFor(s);
      expect(guideName, 'Noa');
      expect(
        b(OnboardingStep.hello).line,
        "So. You found your way to Everlore. I'm Noa. I'll have you in a story in under a minute.",
      );
      expect(b(OnboardingStep.hello).pose, GuidePose.greet);
      expect(b(OnboardingStep.hello).mouth, GuideMouth.smirk);
      expect(b(OnboardingStep.hello).raiseBrow, isFalse);

      expect(b(OnboardingStep.name).line, 'First, what should I call you?');
      expect(b(OnboardingStep.name).pose, GuidePose.folded);
      expect(b(OnboardingStep.name).mouth, GuideMouth.smirk);
      expect(b(OnboardingStep.name).raiseBrow, isTrue);

      expect(
        b(OnboardingStep.interests).line,
        'What pulls you in? Pick up to five.',
      );
      expect(b(OnboardingStep.interests).pose, GuidePose.folded);
      expect(b(OnboardingStep.interests).mouth, GuideMouth.smirk);
      expect(b(OnboardingStep.interests).raiseBrow, isFalse);

      expect(
        b(OnboardingStep.gender).line,
        'And how should the story see you?',
      );
      expect(b(OnboardingStep.gender).pose, GuidePose.folded);
      expect(b(OnboardingStep.gender).mouth, GuideMouth.neutral);
      expect(b(OnboardingStep.gender).raiseBrow, isFalse);

      expect(
        b(OnboardingStep.mature).line,
        'Some stories get… warm. Are you over 18?',
      );
      expect(b(OnboardingStep.mature).pose, GuidePose.folded);
      expect(b(OnboardingStep.mature).mouth, GuideMouth.smirk);
      expect(b(OnboardingStep.mature).raiseBrow, isTrue);

      expect(
        b(OnboardingStep.pick).line,
        "Pick one. I'll know if you're stalling.",
      );
      expect(b(OnboardingStep.pick).pose, GuidePose.point);
      expect(b(OnboardingStep.pick).mouth, GuideMouth.smirk);
      expect(b(OnboardingStep.pick).raiseBrow, isFalse);
    });
  });

  group('resume', () {
    OnboardingStep? r({
      String name = '',
      bool interests = false,
      bool gender = false,
      bool mature = false,
      bool finished = false,
    }) => resolveOnboardingStep(
      playerName: name,
      interestsDone: interests,
      genderDone: gender,
      matureDone: mature,
      finished: finished,
    );

    test('nothing answered starts at hello', () {
      expect(r(), OnboardingStep.hello);
    });
    test('name done goes to interests', () {
      expect(r(name: 'Kael'), OnboardingStep.interests);
    });
    test('interests done goes to gender', () {
      expect(r(name: 'Kael', interests: true), OnboardingStep.gender);
    });
    test('gender done goes to mature', () {
      expect(
        r(name: 'Kael', interests: true, gender: true),
        OnboardingStep.mature,
      );
    });
    test('mature done goes to pick', () {
      expect(
        r(name: 'Kael', interests: true, gender: true, mature: true),
        OnboardingStep.pick,
      );
    });
    test('a missing name always means hello, whatever else is done', () {
      expect(
        r(interests: true, gender: true, mature: true),
        OnboardingStep.hello,
      );
    });
    test('gender passed under the old order but no interests: interests first', () {
      expect(r(name: 'Kael', gender: true), OnboardingStep.interests);
    });
    test('a player who finished the old order is never sent through it', () {
      expect(
        r(
          name: 'Kael',
          interests: true,
          gender: true,
          mature: true,
          finished: true,
        ),
        isNull,
      );
    });

    group('stepAfterInterests', () {
      test('new player: gender', () {
        expect(
          stepAfterInterests(genderDone: false, matureDone: false),
          OnboardingStep.gender,
        );
      });
      test('gender already answered: mature', () {
        expect(
          stepAfterInterests(genderDone: true, matureDone: false),
          OnboardingStep.mature,
        );
      });
      test('everything else answered: pick', () {
        expect(
          stepAfterInterests(genderDone: true, matureDone: true),
          OnboardingStep.pick,
        );
      });
    });

    group('from storage', () {
      test('old-order finished (interests done) resolves to null', () async {
        FlutterSecureStorage.setMockInitialValues({
          'onboarding_gender_done': 'true',
          'onboarding_interests_done': 'true',
          'onboarding_mature_done': 'true',
        });
        final user = _user('Kael');
        expect(await resolveStartStepV2(user: user), isNull);
        expect(await InterestsStore.hasCompletedOnboarding(user: user), isTrue);
      });

      test(
        'new-order finished (flow mark, no interests) resolves to null',
        () async {
          FlutterSecureStorage.setMockInitialValues({
            'onboarding_gender_done': 'true',
            'onboarding_mature_done': 'true',
            'onboarding_flow_done': 'true',
          });
          final user = _user('Kael');
          expect(await resolveStartStepV2(user: user), isNull);
          expect(
            await InterestsStore.hasCompletedOnboarding(user: user),
            isTrue,
          );
        },
      );

      test(
        'this order, interests done mid-way and no flow mark: on to the pick, not finished',
        () async {
          FlutterSecureStorage.setMockInitialValues({});
          await InterestsStore.markInterestsStepPassed();
          await InterestsStore.markGenderStepDone();
          await InterestsStore.markMatureStepDone();
          expect(
            await resolveStartStepV2(user: _user('Kael')),
            OnboardingStep.pick,
          );
          await InterestsStore.markFlowDone();
          expect(await resolveStartStepV2(user: _user('Kael')), isNull);
        },
      );

      test('old order, passed gender, no interests flag: goes to interests', () async {
        FlutterSecureStorage.setMockInitialValues({
          'onboarding_gender_done': 'true',
        });
        expect(
          await resolveStartStepV2(user: _user('Kael')),
          OnboardingStep.interests,
        );
      });

      test('the old resolver still answers for the current screen', () async {
        FlutterSecureStorage.setMockInitialValues({});
        expect(await InterestsStore.resolveStartStep(user: _user('Kael')), 1);
      });
    });
  });

  group('starterChoices', () {
    tearDown(() => TemplateRepository.starterChoicesFetch = null);

    test('parses templates and sends count and exclude', () async {
      String? path;
      TemplateRepository.starterChoicesFetch = (p) async {
        path = p;
        return {
          'templates': [
            {'_id': _id(1), 'title': 'A'},
            {'_id': _id(2), 'title': 'B'},
          ],
        };
      };
      final out = await TemplateRepository.starterChoices(
        exclude: [_id(9), _id(8)],
      );
      expect(out.map((t) => t.id), [_id(1), _id(2)]);
      final uri = Uri.parse(path!);
      expect(uri.path, '/templates/starter-choices');
      expect(uri.queryParameters['count'], '4');
      expect(uri.queryParameters['exclude'], '${_id(9)},${_id(8)}');
    });

    test('drops items without a valid id', () async {
      TemplateRepository.starterChoicesFetch = (_) async => {
        'templates': [
          {'_id': _id(1), 'title': 'A'},
          {'title': 'no id'},
          {'_id': 'nope', 'title': 'bad id'},
          'junk',
        ],
      };
      final out = await TemplateRepository.starterChoices();
      expect(out.map((t) => t.id), [_id(1)]);
    });

    test('a throw, a bad payload or a timeout gives []', () async {
      TemplateRepository.starterChoicesFetch = (_) async =>
          throw Exception('x');
      expect(await TemplateRepository.starterChoices(), isEmpty);
      TemplateRepository.starterChoicesFetch = (_) async => 'nonsense';
      expect(await TemplateRepository.starterChoices(), isEmpty);
      TemplateRepository.starterChoicesFetch = (_) async => {'templates': 5};
      expect(await TemplateRepository.starterChoices(), isEmpty);
      TemplateRepository.starterChoicesFetch = (_) =>
          Future.delayed(const Duration(seconds: 1), () => {});
      expect(
        await TemplateRepository.starterChoices(
          timeout: const Duration(milliseconds: 20),
        ),
        isEmpty,
      );
    });
  });

  group('StarterChoices', () {
    test('load fills the cards', () async {
      final c = StarterChoices(
        loader: ({count = 4, exclude = const []}) async => [_t(1), _t(2)],
      );
      await c.load();
      expect(c.cards.map((t) => t.id), [_id(1), _id(2)]);
      expect(c.failed, isFalse);
      expect(c.loading, isFalse);
    });

    test('a failed first load is reported', () async {
      final c = StarterChoices(
        loader: ({count = 4, exclude = const []}) async => [],
      );
      await c.ensureLoaded(); // on the pick step a failure is final
      expect(c.failed, isTrue);
      expect(c.cards, isEmpty);
    });

    test('showOthers excludes what was shown and swaps the cards', () async {
      final calls = <List<String>>[];
      final c = StarterChoices(
        loader: ({count = 4, exclude = const []}) async {
          calls.add(List.of(exclude));
          return calls.length == 1 ? [_t(1), _t(2)] : [_t(3), _t(4)];
        },
      );
      await c.load();
      await c.showOthers();
      expect(calls[1], [_id(1), _id(2)]);
      expect(c.cards.map((t) => t.id), [_id(3), _id(4)]);
      expect(c.exhausted, isFalse);
      await c.showOthers();
      expect(calls[2], [_id(1), _id(2), _id(3), _id(4)]);
    });

    test('empty on showOthers keeps the cards and reports exhausted', () async {
      var n = 0;
      final c = StarterChoices(
        loader: ({count = 4, exclude = const []}) async =>
            n++ == 0 ? [_t(1), _t(2)] : [],
      );
      await c.load();
      await c.showOthers();
      expect(c.exhausted, isTrue);
      expect(c.failed, isFalse);
      expect(c.cards.map((t) => t.id), [_id(1), _id(2)]);
    });
  });

  group('StarterChoices covers', () {
    WorldTemplate withCover(int n, {String? thumb}) => WorldTemplate.fromJson({
      '_id': _id(n),
      'title': 'World $n',
      'image_url': 'full$n',
      'image_thumb_url': ?thumb,
    });

    /// A warmer that records each call and holds it until released.
    ({CoverWarmer warmer, List<List<String>> calls, List<Completer<void>> gates})
    fakeWarmer() {
      final calls = <List<String>>[];
      final gates = <Completer<void>>[];
      Future<void> warmer(Iterable<String> urls, {Duration? timeout}) {
        calls.add(urls.toList());
        final g = Completer<void>();
        gates.add(g);
        return g.future;
      }

      return (warmer: warmer, calls: calls, gates: gates);
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('cards are published at once; coversReady waits for the warm', () async {
      final w = fakeWarmer();
      final c = StarterChoices(
        warmer: w.warmer,
        loader: ({count = 4, exclude = const []}) async => [
          for (var i = 1; i <= 4; i++) withCover(i, thumb: 'thumb$i'),
        ],
      );
      final done = c.load();
      await settle();
      expect(c.loading, isFalse);
      expect(c.cards, hasLength(4));
      expect(c.coversReady, isFalse);
      expect(w.calls.single, ['thumb1', 'thumb2', 'thumb3', 'thumb4']);
      w.gates.first.complete();
      await done;
      expect(c.coversReady, isTrue);
    });

    test('the first set warms with a timeout that outlasts the 6 s cap', () async {
      Duration? seen;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async => seen = timeout,
        loader: ({count = 4, exclude = const []}) async => [withCover(1)],
      );
      await c.load();
      expect(seen, firstSetWarmTimeout);
      expect(firstSetWarmTimeout, const Duration(seconds: 8));
    });

    test('later sets keep coversReady true while they swap in', () async {
      final w = fakeWarmer();
      var n = 0;
      final c = StarterChoices(
        warmer: w.warmer,
        loader: ({count = 4, exclude = const []}) async => [withCover(++n)],
      );
      final first = c.load();
      await settle();
      w.gates[0].complete();
      await first;
      await settle();
      w.gates[1].complete();
      await settle();
      final others = c.showOthers();
      await settle();
      expect(c.coversReady, isTrue);
      await others;
      expect(c.coversReady, isTrue);
    });

    test('ensureLoaded: loads once, no-op while loading or with cards', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async {
          n++;
          return n == 1 ? [withCover(1)] : [withCover(n)];
        },
      );
      final a = c.ensureLoaded();
      final b = c.ensureLoaded(); // while loading
      await Future.wait([a, b]);
      await c.ensureLoaded(); // cards present
      expect(n, 1 + 1, reason: 'one load and one prefetch');
      expect(c.cards.single.id, _id(1));
    });

    test('an early empty load is not a failure until the pick step retries it', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async =>
            ++n == 1 ? [] : [withCover(n)],
      );
      await c.load();
      expect(c.failed, isFalse);
      expect(c.cards, isEmpty);
      await c.ensureLoaded();
      expect(c.failed, isFalse);
      expect(c.cards.single.id, _id(2));
    });

    test('empty on the retry too is final', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async {
          n++;
          return [];
        },
      );
      await c.load();
      await c.ensureLoaded();
      expect(n, 2);
      expect(c.failed, isTrue);
    });

    test('an early load still running when the pick opens is retried once', () async {
      var n = 0;
      final gate = Completer<void>();
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async {
          n++;
          if (n == 1) {
            await gate.future;
            return [];
          }
          return [withCover(n)];
        },
      );
      final early = c.load();
      await settle();
      await c.ensureLoaded(); // pick opens mid-load: no-op
      gate.complete();
      await early;
      expect(c.failed, isFalse);
      expect(c.cards.single.id, _id(2));
    });

    test('the warmer timing out is enough: a hung warmer cannot be waited on past it', () async {
      // The real warmer enforces its own timeout; this is its behaviour seen
      // from here: it returns while a download is still running.
      final hang = Completer<void>();
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) =>
            warmCovers(
              urls,
              timeout: const Duration(milliseconds: 50),
              fetch: (_) => hang.future,
            ),
        loader: ({count = 4, exclude = const []}) async => [withCover(1)],
      );
      await c.load();
      expect(c.cards, hasLength(1));
      expect(c.loading, isFalse);
    });

    test('showOthers swaps to the prefetched set without calling the loader', () async {
      final calls = <List<String>>[];
      final w = fakeWarmer();
      final c = StarterChoices(
        warmer: w.warmer,
        loader: ({count = 4, exclude = const []}) async {
          calls.add(List.of(exclude));
          return calls.length == 1
              ? [withCover(1), withCover(2)]
              : [withCover(3), withCover(4)];
        },
      );
      final first = c.load();
      await settle();
      w.gates[0].complete();
      await first;
      await settle();
      // The next set is fetched and warmed while the first is on screen.
      expect(calls, hasLength(2));
      expect(calls[1], [_id(1), _id(2)]);
      expect(w.calls[1], ['full3', 'full4']);
      expect(c.cards.map((t) => t.id), [_id(1), _id(2)]);
      w.gates[1].complete();
      await settle();

      await c.showOthers();
      expect(c.cards.map((t) => t.id), [_id(3), _id(4)]);
      await settle();
      // Only the set after is asked for (excluding what has shown); set two
      // came from the prefetch, so there is no fourth call.
      expect(calls, hasLength(3), reason: 'swapped from the prefetch');
      expect(calls[2], [_id(1), _id(2), _id(3), _id(4)]);
    });

    test('showOthers waits for the prefetch when it is not ready yet', () async {
      final w = fakeWarmer();
      var n = 0;
      final c = StarterChoices(
        warmer: w.warmer,
        loader: ({count = 4, exclude = const []}) async =>
            n++ == 0 ? [withCover(1)] : [withCover(2)],
      );
      final first = c.load();
      await settle();
      w.gates[0].complete();
      await first;
      await settle();
      final others = c.showOthers();
      await settle();
      expect(c.loading, isTrue);
      expect(c.cards.single.id, _id(1), reason: 'old set stays until warmed');
      w.gates[1].complete();
      await others;
      expect(c.cards.single.id, _id(2));
      expect(c.loading, isFalse);
    });

    test('a prefetched empty set means exhausted and keeps the cards', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async =>
            n++ == 0 ? [withCover(1), withCover(2)] : [],
      );
      await c.load();
      await settle();
      expect(c.exhausted, isFalse, reason: 'prefetch alone says nothing');
      await c.showOthers();
      expect(c.exhausted, isTrue);
      expect(c.cards.map((t) => t.id), [_id(1), _id(2)]);
    });

    test('a failed prefetch is retried by showOthers as a plain call', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async {
          n++;
          if (n == 2) throw StateError('prefetch failed');
          return n == 1 ? [withCover(1)] : [withCover(2)];
        },
      );
      await c.load();
      await settle();
      await c.showOthers();
      // load, the failed prefetch, the retry, then the next prefetch.
      expect(n, 4);
      expect(c.cards.single.id, _id(2));
    });

    test('a prefetched set counts as seen only once shown', () async {
      final excludes = <List<String>>[];
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async {
          excludes.add(List.of(exclude));
          return [withCover(excludes.length)];
        },
      );
      await c.load();
      await settle();
      // The prefetch of set 2 was asked excluding only set 1.
      expect(excludes[1], [_id(1)]);
      await c.showOthers();
      await settle();
      expect(excludes[2], [_id(1), _id(2)]);
    });

    test('a double tap on show others never skips a set', () async {
      var n = 0;
      final c = StarterChoices(
        warmer: (urls, {timeout = coverWarmTimeout}) async {},
        loader: ({count = 4, exclude = const []}) async => [withCover(++n)],
      );
      await c.load();
      await settle();
      final a = c.showOthers();
      final b = c.showOthers();
      await Future.wait([a, b]);
      expect(c.cards.single.id, _id(2), reason: 'one swap, not two');
    });
  });
}

User _user(String name) => User(
  id: 'u1',
  email: 'a@b.c',
  username: 'u',
  tier: 'free',
  preferences: UserPreferences(playerName: name),
);
