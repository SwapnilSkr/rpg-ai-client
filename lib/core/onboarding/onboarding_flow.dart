import 'package:flutter/foundation.dart';

import '../../features/templates/data/template_repository.dart';
import '../../shared/models/user.dart';
import '../../shared/models/world_template.dart';
import '../guide/character/guide_figure_controller.dart';
import 'interests_store.dart';

/// The guide's name, in one place.
const guideName = 'Noa';

// One constant per line so the translation slice can move them as they are.
const guideLineHello =
    "So. You found your way to Everlore. I'm $guideName. I'll have you in a story in under a minute.";
const guideLineName = 'First, what should I call you?';
const guideLineGender = 'And how should the story see you?';
const guideLineMature = 'Some stories get… warm. Are you over 18?';
const guideLinePick = "Pick one. I'll know if you're stalling.";

/// Said once a card is chosen; not a step.
const guideLinePicked = 'Good choice.';

/// The new order. Interests is not in it: stored interests stay, nothing asks.
enum OnboardingStep { hello, name, gender, mature, pick }

/// What the guide does on a step: the line, her pose and mouth, and whether
/// the brow lifts when the step opens.
class OnboardingBeat {
  final OnboardingStep step;
  final String line;
  final GuidePose pose;
  final GuideMouth mouth;
  final bool raiseBrow;

  const OnboardingBeat({
    required this.step,
    required this.line,
    required this.pose,
    required this.mouth,
    this.raiseBrow = false,
  });
}

const onboardingBeats = <OnboardingBeat>[
  OnboardingBeat(
    step: OnboardingStep.hello,
    line: guideLineHello,
    pose: GuidePose.greet,
    mouth: GuideMouth.smirk,
  ),
  OnboardingBeat(
    step: OnboardingStep.name,
    line: guideLineName,
    pose: GuidePose.folded,
    mouth: GuideMouth.smirk,
    raiseBrow: true,
  ),
  OnboardingBeat(
    step: OnboardingStep.gender,
    line: guideLineGender,
    pose: GuidePose.folded,
    mouth: GuideMouth.neutral,
  ),
  OnboardingBeat(
    step: OnboardingStep.mature,
    line: guideLineMature,
    pose: GuidePose.folded,
    mouth: GuideMouth.smirk,
    raiseBrow: true,
  ),
  OnboardingBeat(
    step: OnboardingStep.pick,
    line: guideLinePick,
    pose: GuidePose.point,
    mouth: GuideMouth.smirk,
  ),
];

OnboardingBeat beatFor(OnboardingStep step) =>
    onboardingBeats.firstWhere((b) => b.step == step);

/// Where to resume, from what is already answered. Returns null when the
/// player has finished onboarding (old order: interests done; new order:
/// the flow mark), so nobody is sent through it twice. The hello step is
/// only for a player with nothing answered.
OnboardingStep? resolveOnboardingStep({
  required String playerName,
  required bool genderDone,
  required bool matureDone,
  required bool finished,
}) {
  if (finished && playerName.trim().length >= 2 && genderDone && matureDone) {
    return null;
  }
  if (playerName.trim().length < 2) return OnboardingStep.hello;
  if (!genderDone) return OnboardingStep.gender;
  if (!matureDone) return OnboardingStep.mature;
  return OnboardingStep.pick;
}

/// Reads the stored progress (syncing from [user] first) and resolves it.
Future<OnboardingStep?> resolveStartStepV2({User? user}) async {
  if (user != null) await InterestsStore.syncFromUser(user);
  final finished =
      await InterestsStore.isInterestsStepDone() ||
      await InterestsStore.isFlowDone();
  return resolveOnboardingStep(
    playerName: user?.preferences.playerName ?? '',
    genderDone: await InterestsStore.isGenderStepDone(),
    matureDone: await InterestsStore.isMatureStepDone(),
    finished: finished,
  );
}

typedef StarterChoicesLoader =
    Future<List<WorldTemplate>> Function({int count, List<String> exclude});

/// The four cards on the pick step and "Show me others".
class StarterChoices extends ChangeNotifier {
  StarterChoices({StarterChoicesLoader? loader, this.count = 4})
    : _loader = loader ?? TemplateRepository.starterChoices;

  final StarterChoicesLoader _loader;
  final int count;

  List<WorldTemplate> _cards = const [];
  final List<String> _seen = [];
  bool _loading = false;
  bool _exhausted = false;
  bool _failed = false;

  List<WorldTemplate> get cards => _cards;
  bool get loading => _loading;

  /// The last "show others" found nothing new; the current cards stay.
  bool get exhausted => _exhausted;

  /// The first load returned nothing, so the screen falls back to Explore.
  bool get failed => _failed;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _failed = false;
    notifyListeners();
    final got = await _loader(count: count, exclude: const []);
    _loading = false;
    if (got.isEmpty) {
      _failed = true;
    } else {
      _cards = got;
      _seen
        ..clear()
        ..addAll(got.map((t) => t.id));
    }
    notifyListeners();
  }

  /// Everything shown so far is excluded, so a card never comes back.
  Future<void> showOthers() async {
    if (_loading || _cards.isEmpty) return;
    _loading = true;
    notifyListeners();
    final got = await _loader(count: count, exclude: List.of(_seen));
    _loading = false;
    if (got.isEmpty) {
      _exhausted = true;
    } else {
      _exhausted = false;
      _cards = got;
      _seen.addAll(got.map((t) => t.id));
    }
    notifyListeners();
  }
}
