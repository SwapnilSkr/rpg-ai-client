import 'package:flutter/foundation.dart';

import '../../features/templates/data/template_repository.dart';
import '../../shared/media/cover_warmer.dart';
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

/// The url a starter card loads, so its cover can be warmed before the card
/// shows. The screen passes its own if its card is a different width.
typedef StarterCoverUrl = String Function(WorldTemplate template);

/// About the width of a pick card on a phone (dp); the default warm url uses
/// the same width rule as the card ([coverUrlForCard]).
const double _starterCardWidth = 178;

String _defaultStarterCoverUrl(WorldTemplate t) => coverUrlForCard(
  t,
  width: _starterCardWidth,
  devicePixelRatio:
      PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1,
);

/// The four cards on the pick step and "Show me others".
///
/// A set only shows once its covers are warmed (or the warmer's timeout), so
/// the four appear together instead of one by one as each download ends. The
/// next set is fetched and warmed in the background as soon as one shows, so
/// "Show me others" swaps without a wait.
class StarterChoices extends ChangeNotifier {
  StarterChoices({
    StarterChoicesLoader? loader,
    CoverWarmer? warmer,
    StarterCoverUrl? coverUrl,
    this.count = 4,
  }) : _loader = loader ?? TemplateRepository.starterChoices,
       _warmer = warmer ?? defaultCoverWarmer,
       _coverUrl = coverUrl ?? _defaultStarterCoverUrl;

  final StarterChoicesLoader _loader;
  final CoverWarmer _warmer;
  final StarterCoverUrl _coverUrl;
  final int count;

  List<WorldTemplate> _cards = const [];
  final List<String> _seen = [];
  bool _loading = false;
  bool _exhausted = false;
  bool _failed = false;
  bool _disposed = false;

  /// The set after the current one, fetched and warmed ahead. Null when none
  /// is in flight; resolves to null when the fetch failed, so "show others"
  /// retries it as a plain call. Not counted as seen until it is shown.
  Future<List<WorldTemplate>?>? _next;

  /// Bumped by [load] so a prefetch from an earlier run is never used.
  int _run = 0;

  List<WorldTemplate> get cards => _cards;
  bool get loading => _loading;

  /// The last "show others" found nothing new; the current cards stay.
  bool get exhausted => _exhausted;

  /// The first load returned nothing, so the screen falls back to Explore.
  bool get failed => _failed;

  Future<List<WorldTemplate>> _fetchWarmed(List<String> exclude) async {
    final got = await _loader(count: count, exclude: exclude);
    if (got.isNotEmpty) {
      try {
        await _warmer(got.map(_coverUrl));
      } catch (_) {
        // Warming is an optimisation; the cards load their own covers.
      }
    }
    return got;
  }

  void _prefetch() {
    final exclude = List<String>.of(_seen);
    _next = () async {
      try {
        return await _fetchWarmed(exclude);
      } catch (_) {
        return null;
      }
    }();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _failed = false;
    final run = ++_run;
    _next = null;
    notifyListeners();
    try {
      final got = await _fetchWarmed(const []);
      if (run != _run) return;
      if (got.isEmpty) {
        _failed = true;
      } else {
        _cards = got;
        _seen
          ..clear()
          ..addAll(got.map((t) => t.id));
      }
    } finally {
      if (run == _run) _loading = false;
    }
    notifyListeners();
    if (!_failed) _prefetch();
  }

  /// Everything shown so far is excluded, so a card never comes back. A second
  /// call while one is running is ignored, so a double tap cannot skip a set.
  Future<void> showOthers() async {
    if (_loading || _cards.isEmpty) return;
    _loading = true;
    notifyListeners();
    final run = _run;
    try {
      final pending = _next;
      _next = null;
      final prefetched = pending == null ? null : await pending;
      final got = prefetched ?? await _fetchWarmed(List.of(_seen));
      if (run != _run) return;
      if (got.isEmpty) {
        _exhausted = true;
      } else {
        _exhausted = false;
        _cards = got;
        _seen.addAll(got.map((t) => t.id));
      }
      _loading = false;
      notifyListeners();
      if (got.isNotEmpty) _prefetch();
    } finally {
      if (run == _run) _loading = false;
    }
  }
}
