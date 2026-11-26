import 'package:everlore/core/guide/character/guide_figure_controller.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/features/templates/data/template_repository.dart';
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
    test('order is hello, name, gender, mature, pick', () {
      expect(onboardingBeats.map((b) => b.step).toList(), [
        OnboardingStep.hello,
        OnboardingStep.name,
        OnboardingStep.gender,
        OnboardingStep.mature,
        OnboardingStep.pick,
      ]);
      expect(
        OnboardingStep.values.map((s) => s.name),
        isNot(contains('interests')),
      );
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
      bool gender = false,
      bool mature = false,
      bool finished = false,
    }) => resolveOnboardingStep(
      playerName: name,
      genderDone: gender,
      matureDone: mature,
      finished: finished,
    );

    test('nothing answered starts at hello', () {
      expect(r(), OnboardingStep.hello);
    });
    test('name done goes to gender', () {
      expect(r(name: 'Kael'), OnboardingStep.gender);
    });
    test('gender done goes to mature', () {
      expect(r(name: 'Kael', gender: true), OnboardingStep.mature);
    });
    test('mature done goes to pick', () {
      expect(r(name: 'Kael', gender: true, mature: true), OnboardingStep.pick);
    });
    test('a player who finished the old order is never sent through it', () {
      expect(
        r(name: 'Kael', gender: true, mature: true, finished: true),
        isNull,
      );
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
      await c.load();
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
}

User _user(String name) => User(
  id: 'u1',
  email: 'a@b.c',
  username: 'u',
  tier: 'free',
  preferences: UserPreferences(playerName: name),
);
