import 'package:flutter/foundation.dart';

import '../../features/templates/data/template_repository.dart';
import '../../shared/media/cover_warmer.dart';
import '../../shared/models/user.dart';
import '../../shared/models/world_template.dart';
import '../guide/character/guide_figure_controller.dart';
import 'interest_tiles.dart';
import 'interests_store.dart';

/// The guide's name, in one place.
const guideName = 'Noa';

// One constant per line so the translation slice can move them as they are.
const guideLineHello =
    "So. You found your way to Everlore. I'm $guideName. I'll have you in a story in under a minute.";
const guideLineName = 'First, what should I call you?';
const guideLineInterests = 'What pulls you in? Pick up to five.';
const guideLineInterestsPicked = 'Good taste. Keep going, or carry on.';
const guideLineInterestsFive = 'Five. Decisive. I like that.';
const guideLineInterestsLimit = 'Five is plenty. Drop one if you must.';
const guideLineGender = 'And how should the story see you?';
const guideLineMature = 'Some stories get… warm. Are you over 18?';
const guideLinePick = "Pick one. I'll know if you're stalling.";

/// Said on the pick step while the cards are dealt and their covers arrive;
/// `guideLinePick` takes over once they turn over.
const guideLineFinding = 'Let me find stories that suit you…';
const guideLineAlmost = 'Almost… these are good ones.';

/// Said once a card is chosen; not a step.
const guideLinePicked = 'Good choice.';

/// The order: hello, name, what pulls you in, gender, mature, pick.
enum OnboardingStep { hello, name, interests, gender, mature, pick }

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
    step: OnboardingStep.interests,
    line: guideLineInterests,
    pose: GuidePose.folded,
    mouth: GuideMouth.smirk,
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

/// Noa's line on the interests step after a tap, from what the tap did and how
/// many tiles are picked now.
String interestsLineFor(InterestToggle result, int count) {
  if (result == InterestToggle.atLimit) return guideLineInterestsLimit;
  if (count == 0) return guideLineInterests;
  if (count == InterestPicks.max) return guideLineInterestsFive;
  return guideLineInterestsPicked;
}

/// The step after interests: the first of gender, mature, pick that is not
/// answered yet. A player who passed gender under the old order, before this
/// step existed, goes on to where they were instead of repeating it.
OnboardingStep stepAfterInterests({
  required bool genderDone,
  required bool matureDone,
}) {
  if (!genderDone) return OnboardingStep.gender;
  if (!matureDone) return OnboardingStep.mature;
  return OnboardingStep.pick;
}

/// Where to resume, from what is already answered. Returns null when the
/// player has finished onboarding (old order: interests done; new order:
/// the flow mark), so nobody is sent through it twice. The hello step is
/// only for a player with nothing answered.
OnboardingStep? resolveOnboardingStep({
  required String playerName,
  required bool interestsDone,
  required bool genderDone,
  required bool matureDone,
  required bool finished,
}) {
  if (finished && playerName.trim().length >= 2 && genderDone && matureDone) {
    return null;
  }
  if (playerName.trim().length < 2) return OnboardingStep.hello;
  if (!interestsDone) return OnboardingStep.interests;
  if (!genderDone) return OnboardingStep.gender;
  if (!matureDone) return OnboardingStep.mature;
  return OnboardingStep.pick;
}

/// Reads the stored progress (syncing from [user] first) and resolves it.
Future<OnboardingStep?> resolveStartStepV2({User? user}) async {
  if (user != null) await InterestsStore.syncFromUser(user);
  // The old order ended with its interests mark. Once a player has been
  // through the interests step of this order that mark no longer means done
  // (it is set mid-way), so only the flow mark does.
  final finished =
      await InterestsStore.isFlowDone() ||
      (await InterestsStore.isInterestsStepDone() &&
          !await InterestsStore.isInterestsStepPassed());
  return resolveOnboardingStep(
    playerName: user?.preferences.playerName ?? '',
    interestsDone: await InterestsStore.isInterestsStepDone(),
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

/// How long the first set's covers may take to warm. It must outlast the pick
/// reveal's 6 s cap, or the warm would give up before the reveal does.
const Duration firstSetWarmTimeout = Duration(seconds: 8);

/// The four cards on the pick step and "Show me others".
///
/// The first set is fetched when onboarding opens and its cards are published
/// as soon as the list arrives; [coversReady] turns true once its covers are
/// on the phone (or [firstSetWarmTimeout]), and the pick step turns the cards
/// over then. A later set only shows once its covers are warmed (or the
/// warmer's timeout), so the four appear together. The next set is fetched and
/// warmed in the background as soon as one shows, so "Show me others" swaps
/// without a wait.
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
  bool _coversReady = false;

  /// The player is on the pick step, so a failure now is final.
  bool _onPick = false;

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

  /// The current cards' covers are on the phone. False from a (re)load until
  /// the first set's warm completes; later sets are warmed before they show,
  /// so it stays true for them.
  bool get coversReady => _coversReady;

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

  /// Called on entering the pick step. Starts a load when there is none to
  /// wait for: nothing loaded yet, or the early one came back empty. A no-op
  /// while loading or once cards are present. From here on a failure is final.
  Future<void> ensureLoaded() async {
    _onPick = true;
    if (_loading || _cards.isNotEmpty) return;
    await load();
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _failed = false;
    _coversReady = false;
    final run = ++_run;
    _next = null;
    notifyListeners();
    var got = const <WorldTemplate>[];
    try {
      final early = !_onPick;
      got = await _loader(count: count, exclude: const []);
      // The pick step opened while this fetch ran; it empty-handed means one
      // retry before the player is sent away.
      if (got.isEmpty && early && _onPick && run == _run) {
        got = await _loader(count: count, exclude: const []);
      }
      if (run != _run) return;
      if (got.isEmpty) {
        // Before the pick step this is not final: ensureLoaded retries it.
        if (_onPick) _failed = true;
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
    if (got.isEmpty) return;
    // Cards are out; now the covers, with a timeout that outlasts the reveal.
    try {
      await _warmer(got.map(_coverUrl), timeout: firstSetWarmTimeout);
    } catch (_) {
      // Warming is an optimisation; the cards load their own covers.
    }
    if (run != _run) return;
    _coversReady = true;
    notifyListeners();
    _prefetch();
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
