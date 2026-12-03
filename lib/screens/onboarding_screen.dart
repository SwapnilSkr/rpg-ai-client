import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app/theme/nexus_theme.dart';
import '../core/auth/auth_service.dart';
import '../core/errors/user_message.dart';
import '../core/guide/character/guide_bubble.dart';
import '../core/guide/character/guide_figure.dart';
import '../core/l10n/app_language.dart';
import '../core/l10n/l10n.dart';
import '../core/onboarding/interest_tiles.dart';
import '../core/onboarding/interests_store.dart';
import '../core/onboarding/onboarding_flow.dart';
import '../core/onboarding/pick_reveal.dart';
import '../core/telemetry/telemetry.dart';
import '../shared/media/cover_warmer.dart';
import '../features/home/presentation/realm_entry_flow.dart';
import '../shared/models/user.dart';
import '../shared/models/world_template.dart';
import '../shared/story_language.dart';
import '../shared/widgets/everlore_ring.dart';
import '../shared/widgets/neu.dart';
import '../shared/widgets/player_avatar.dart';
import 'onboarding_backdrop.dart';
import 'onboarding_interests_step.dart';
import 'onboarding_mature_step.dart';
import 'onboarding_pick_step.dart';

/// Post-auth onboarding rebuilt around the full-body guide (Noa):
/// hello → name → gender → mature → pick, then straight into the chosen story.
///
/// Her full body stands on the right, behind an answer panel docked at the
/// bottom that rides the keyboard. She never moves when the keyboard opens or
/// the step changes. Her comic speech bubble sits on the top-left with a
/// right-pointing tail aimed at her face.
class OnboardingScreen extends StatefulWidget {
  final StarterChoicesLoader? starterChoicesLoader;

  /// Test hook: warms the starter covers; the default fills the disk cache.
  final CoverWarmer? starterCoverWarmer;
  final GuideManifest? guideManifest;
  final Future<String> Function(String id)? startStoryOverride;

  /// Test hook: the account save of the picked style keys.
  final Future<void> Function(List<String> styleKeys)? saveInterestsOverride;

  /// Story language codes supported by the server (used by [noaLanguageLine]).
  /// Defaults to empty until the server sends `reply_languages` on this path.
  final List<String> serverCodes;

  const OnboardingScreen({
    super.key,
    this.starterChoicesLoader,
    this.starterCoverWarmer,
    this.guideManifest,
    this.startStoryOverride,
    this.saveInterestsOverride,
    this.serverCodes = const [],
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepCount = 6;
  static const _transitionMs = 320;

  OnboardingStep _step = OnboardingStep.hello;
  int _slideDir = 1;
  bool _bootstrapping = true;

  /// The server's story languages: the widget's (tests) or the cached account's.
  List<String> _serverCodes = const [];

  late final GuideFigureController _guideCtrl = GuideFigureController();
  late final StarterChoices _starterChoices = StarterChoices(
    loader: widget.starterChoicesLoader,
    warmer: widget.starterCoverWarmer,
  );

  late final PickReveal _reveal = PickReveal(_starterChoices);

  final InterestPicks _picks = InterestPicks();

  /// How many tiles the player picked this session; null when the step did not
  /// run here (resumed past it), then the stored interests stand in.
  int? _interestsPicked;

  String _bubbleText = '';
  String? _pickedCardId;

  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  PlayerGender? _gender;
  bool _saving = false;

  /// True from the pick until the router leaves. Guards a second tap from
  /// starting a second story.
  bool _starting = false;

  /// Why the last save failed, or null. Shown under the field.
  String? _error;

  @override
  void initState() {
    super.initState();
    _reveal.addListener(_onRevealPhase);
    _bootstrap();
  }

  @override
  void dispose() {
    _guideCtrl.dispose();
    // The reveal listens to the choices, so it goes first.
    _reveal.dispose();
    _starterChoices.dispose();
    _picks.dispose();
    _nameCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final user = await AuthService.getCachedUser();
    _serverCodes = widget.serverCodes.isNotEmpty
        ? widget.serverCodes
        : (user?.replyLanguages ?? const []);
    final start = await resolveStartStepV2(user: user);
    if (!mounted) return;

    if (start == null) {
      final route = await resolveFirstStoryRoute();
      if (!mounted) return;
      context.go(route);
      return;
    }

    if (user != null && user.preferences.playerName.isNotEmpty) {
      _nameCtrl.text = user.preferences.playerName;
      _gender = user.preferences.gender;
    }

    final l10n = context.l10n;
    setState(() {
      _step = start;
      _bubbleText = _lineFor(start, l10n);
      _bootstrapping = false;
    });

    _applyGuideBeat(start);

    // The starter list leans on the interests, so before that step is left
    // there is nothing to fetch. From gender on the answer is already saved:
    // fetch now, so the cards are usually on the phone when the pick opens.
    if (start == OnboardingStep.pick) {
      _enterPick();
    } else if (start == OnboardingStep.gender ||
        start == OnboardingStep.mature) {
      _starterChoices.load();
    }
    if (start == OnboardingStep.name) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
  }

  /// Noa's line on a step. On the pick step it follows the reveal phase.
  String _lineFor(OnboardingStep step, AppLocalizations l10n) {
    if (step == OnboardingStep.pick) return _pickLine(_reveal.phase, l10n);
    final base = beatFor(step).lineFor(l10n);
    if (step == OnboardingStep.hello) {
      final hint = noaLanguageLine(
        l10n: l10n,
        visible: kAppLanguageVisible,
        phone: devicePrimaryLanguage(),
        serverCodes: _serverCodes,
      );
      if (hint != null) return '$base $hint';
    }
    return base;
  }

  String _pickLine(PickPhase phase, AppLocalizations l10n) => switch (phase) {
    PickPhase.dealing || PickPhase.finding => l10n.onboardingPickFinding,
    PickPhase.almost => l10n.onboardingPickAlmost,
    PickPhase.revealed => l10n.onboardingPick,
  };

  void _enterPick() {
    _starterChoices.ensureLoaded();
    _reveal.start();
  }

  void _onRevealPhase() {
    // A pick, once made, keeps its own line.
    if (!mounted || _step != OnboardingStep.pick || _starting) return;
    setState(() => _bubbleText = _pickLine(_reveal.phase, context.l10n));
  }

  /// The tallest Noa's bubble gets on the interests step, from her longest
  /// line at this width and text scale. Fixed per screen, so the grid under it
  /// never changes layout when a longer line comes up. The bubble's own
  /// geometry: 14 + 14 side padding, the 14 tail, 10 + 10 top and bottom.
  double _interestsBubbleHeight(BuildContext context, double bubbleWidth) {
    final l10n = context.l10n;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final style = EverloreTheme.aiText.copyWith(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );
    var tallest = 0.0;
    for (final line in [
      l10n.onboardingInterests,
      l10n.onboardingInterestsPicked,
      l10n.onboardingInterestsFive,
      l10n.onboardingInterestsLimit,
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: line, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout(maxWidth: bubbleWidth - 28 - GuideBubble.tailSize);
      tallest = math.max(tallest, painter.height);
    }
    return tallest + 20 + 2;
  }

  void _applyGuideBeat(OnboardingStep step) {
    final beat = beatFor(step);
    _guideCtrl.pose(beat.pose);
    _guideCtrl.mouth(beat.mouth);
    if (beat.raiseBrow) {
      _guideCtrl.raiseBrow();
    }
  }

  void _goToStep(OnboardingStep next) {
    // The reveal restarts first so the bubble opens on "finding".
    if (next == OnboardingStep.pick) _enterPick();
    final l10n = context.l10n;
    setState(() {
      _slideDir = next.index > _step.index ? 1 : -1;
      _step = next;
      _bubbleText = _lineFor(next, l10n);
    });

    _applyGuideBeat(next);

    if (next == OnboardingStep.name) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AuthService.updatePreferences({'player_name': name});
    } catch (e) {
      // Advancing on failure used to look identical to success: the player
      // moved on believing they were named, and the account kept no name at
      // all. Stay on the step, say so, and let them retry.
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = userFacingError(
          e,
          fallback: context.l10n.onboardingNameSaveError,
        );
      });
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    _goToStep(OnboardingStep.interests);
  }

  void _onInterestTap(String id) {
    final result = _picks.toggle(id);
    setState(
      () => _bubbleText = interestsLineFor(result, _picks.count, context.l10n),
    );
  }

  /// Leaves the interests step. The picks are saved (device, then account)
  /// before anything else, because the starter list reads the saved interests
  /// and is only asked for afterwards.
  Future<void> _finishInterests({required bool skipped}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final keys = skipped ? const <String>[] : _picks.styleKeys;
    if (!skipped) {
      await InterestsStore.saveInterests(keys);
      try {
        await (widget.saveInterestsOverride?.call(keys) ??
            AuthService.updatePreferences({'interests': keys}));
      } catch (e) {
        // Not fatal: the cards fall back to a spread of everything.
        debugPrint('interests not saved to the account: $e');
      }
    }
    await InterestsStore.markInterestsStepPassed();
    if (!mounted) return;
    _interestsPicked = skipped ? 0 : _picks.count;
    _starterChoices.load();
    setState(() => _saving = false);
    _goToStep(
      stepAfterInterests(
        genderDone: await InterestsStore.isGenderStepDone(),
        matureDone: await InterestsStore.isMatureStepDone(),
      ),
    );
  }

  Future<void> _saveGender(PlayerGender? picked) async {
    setState(() {
      _gender = picked;
      _saving = true;
    });
    try {
      if (picked != null) {
        await AuthService.updatePreferences({
          'gender': playerGenderToJson(picked),
        });
      }
      await InterestsStore.markGenderStepDone();
    } catch (_) {
      await InterestsStore.markGenderStepDone();
    }
    if (!mounted) return;
    setState(() => _saving = false);
    _goToStep(OnboardingStep.mature);
  }

  Future<void> _onMatureComplete() async {
    await InterestsStore.markMatureStepDone();
    if (!mounted) return;
    _goToStep(OnboardingStep.pick);
  }

  Future<void> _onPickStory(WorldTemplate card) async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _pickedCardId = card.id;
      _bubbleText = context.l10n.onboardingPicked;
    });

    _guideCtrl.pose(GuidePose.folded);
    _guideCtrl.mouth(GuideMouth.smile);

    await InterestsStore.markFlowDone();
    final interestsCount =
        _interestsPicked ??
        interestTilesFor(await InterestsStore.getInterests());
    Telemetry.instance.track('onboarding_completed', {
      'interests_count': interestsCount,
    });

    final route = await (widget.startStoryOverride != null
        ? widget.startStoryOverride!(card.id)
        : startChosenStory(card.id));

    if (!mounted) return;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    if (_bootstrapping) {
      return const Scaffold(
        backgroundColor: EverloreTheme.void0,
        body: Center(child: EverloreRing(size: 28)),
      );
    }

    return Scaffold(
      backgroundColor: EverloreTheme.void0,
      resizeToAvoidBottomInset: false,
      body: OnboardingBackdrop(
        step: _step,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final scale = width / 390.0;
            final safePadding = MediaQuery.paddingOf(context);
            final keyboard = MediaQuery.viewInsetsOf(context).bottom;

            const dotsTop = 8.0;
            const dotsHeight = 15.0;
            final dotsBottom = safePadding.top + dotsTop + dotsHeight;

            // Her height is the screen's safe-area height minus the dots row.
            // She bleeds slightly off the right edge (-14 at 390 wide, scaled).
            final safeAreaHeight =
                height - safePadding.top - safePadding.bottom;
            final figureHeight = safeAreaHeight - (dotsTop + dotsHeight);
            final figureTop = dotsBottom;

            // High enough that her raised hand on the hello step clears the bubble.
            final bubbleTop = figureTop + 18.0 * scale;
            final bubbleLeft = 18.0 * scale;
            final bubbleWidth = width * 0.50;

            // On the interests step the panel is bounded: it may rise only up
            // to the bubble's measured bottom (plus a gap), so the twelve
            // tiles, Continue and Surprise me always fit under her words.
            final onInterests = _step == OnboardingStep.interests;
            final shortScreen = height < 700;
            final panelTopPad = onInterests && shortScreen ? 14.0 : 22.0;
            final panelBottomPad = keyboard > 0
                ? 16.0
                : (onInterests && shortScreen ? 12.0 : 26.0) +
                      safePadding.bottom;
            final panelMaxContent = onInterests
                ? math.max(
                    0.0,
                    height -
                        keyboard -
                        (bubbleTop +
                            _interestsBubbleHeight(context, bubbleWidth) +
                            12.0) -
                        panelTopPad -
                        panelBottomPad,
                  )
                : double.infinity;

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Faint warm radial halo behind her (gold at ~10% alpha).
                Positioned(
                  top: figureTop,
                  right: -60.0 * scale,
                  width: 340.0 * scale,
                  height: 520.0 * scale,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(
                            340.0 * scale / 2,
                            520.0 * scale / 2,
                          ),
                        ),
                        gradient: RadialGradient(
                          colors: [
                            EverloreTheme.gold.withValues(alpha: 0.10),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Her: full body, standing on the right, crop: 1.0.
                Positioned(
                  top: figureTop,
                  right: -14.0 * scale,
                  height: figureHeight,
                  child: SizedBox(
                    height: figureHeight,
                    child: GuideFigure(
                      controller: _guideCtrl,
                      crop: 1.0,
                      manifest: widget.guideManifest,
                    ),
                  ),
                ),

                // Progress dots: 5 thin bars centred at the top.
                Positioned(
                  top: safePadding.top + dotsTop,
                  left: 0,
                  right: 0,
                  child: _OnboardingProgress(
                    step: _step.index,
                    total: _stepCount,
                  ),
                ),

                // "NOA" name label on the hello step only, above the bubble.
                if (_step == OnboardingStep.hello)
                  Positioned(
                    top: bubbleTop - 22.0,
                    left: 20.0 * scale,
                    child: Text(
                      guideName.toUpperCase(),
                      style: GoogleFonts.cinzel(
                        color: EverloreTheme.gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.16,
                      ),
                    ),
                  ),

                // Comic speech bubble: top left, ~50% width, tail on right.
                Positioned(
                  top: bubbleTop,
                  left: bubbleLeft,
                  width: bubbleWidth,
                  // Decorative typing text: its full line is in the semantics
                  // label, so on the tight interests step it stops growing at
                  // 1.3x and leaves the panel room.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: onInterests ? 1.3 : double.infinity,
                    child: GuideBubble(
                      text: _bubbleText,
                      tail: GuideBubbleTail.right,
                    ),
                  ),
                ),

                // Answer panel: docked at bottom, drawn over her lower body.
                // Rides the keyboard and returns to bottom when it closes.
                AnimatedPositioned(
                  key: const ValueKey('onboarding.panel'),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  left: 0,
                  right: 0,
                  bottom: keyboard,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 40,
                          offset: const Offset(0, -18),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(22),
                            ),
                            border: Border(
                              top: BorderSide(
                                color: EverloreTheme.gold.withValues(
                                  alpha: 0.35,
                                ),
                                width: 1.0,
                              ),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                EverloreTheme.void1.withValues(alpha: 0.86),
                                EverloreTheme.void1,
                              ],
                              stops: const [0.0, 0.25],
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              panelTopPad,
                              20,
                              panelBottomPad,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: panelMaxContent,
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(
                                  milliseconds: _transitionMs,
                                ),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, anim) {
                                  final slide = Tween<Offset>(
                                    begin: Offset(0.06 * _slideDir, 0),
                                    end: Offset.zero,
                                  ).animate(anim);
                                  return FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: slide,
                                      child: child,
                                    ),
                                  );
                                },
                                child: switch (_step) {
                                  OnboardingStep.hello => _HelloStep(
                                    key: const ValueKey('hello'),
                                    onBegin: () =>
                                        _goToStep(OnboardingStep.name),
                                  ),
                                  OnboardingStep.name => _NameStep(
                                    key: const ValueKey('name'),
                                    controller: _nameCtrl,
                                    focusNode: _nameFocus,
                                    saving: _saving,
                                    error: _error,
                                    onContinue: _saveName,
                                  ),
                                  OnboardingStep.interests =>
                                    OnboardingInterestsStep(
                                      key: const ValueKey('interests'),
                                      picks: _picks,
                                      saving: _saving,
                                      onToggle: _onInterestTap,
                                      onContinue: () =>
                                          _finishInterests(skipped: false),
                                      onSurprise: () =>
                                          _finishInterests(skipped: true),
                                    ),
                                  OnboardingStep.gender => _GenderStep(
                                    key: const ValueKey('gender'),
                                    selected: _gender,
                                    saving: _saving,
                                    onSelect: (g) =>
                                        setState(() => _gender = g),
                                    onContinue: () => _saveGender(_gender),
                                    onSkip: () => _saveGender(null),
                                  ),
                                  OnboardingStep.mature => OnboardingMatureStep(
                                    key: const ValueKey('mature'),
                                    onComplete: _onMatureComplete,
                                  ),
                                  OnboardingStep.pick => OnboardingPickStep(
                                    key: const ValueKey('pick'),
                                    choices: _starterChoices,
                                    reveal: _reveal,
                                    selectedCardId: _pickedCardId,
                                    onPick: _onPickStory,
                                  ),
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingProgress extends StatelessWidget {
  final int step;
  final int total;
  const _OnboardingProgress({required this.step, this.total = 5});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(total, (i) {
          final on = i <= step;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 22,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: on ? EverloreTheme.gold : EverloreTheme.void4,
              boxShadow: i == step
                  ? [
                      BoxShadow(
                        color: EverloreTheme.gold.withValues(alpha: 0.35),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }
}

class _HelloStep extends StatelessWidget {
  final VoidCallback onBegin;
  const _HelloStep({super.key, required this.onBegin});

  @override
  Widget build(BuildContext context) {
    return NeuButton(label: context.l10n.onboardingHelloBegin, onTap: onBegin);
  }
}

class _NameStep extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool saving;
  final String? error;
  final VoidCallback onContinue;

  const _NameStep({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.saving,
    required this.error,
    required this.onContinue,
  });

  @override
  State<_NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<_NameStep> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onNameChanged);
    super.dispose();
  }

  void _onNameChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = widget.controller.text.trim().length >= 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingNameLabel,
          style: EverloreTheme.ui(
            size: 13,
            weight: FontWeight.w500,
            color: EverloreTheme.ash,
            spacing: 0.6,
          ),
        ),
        const SizedBox(height: 10),
        NeuField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          hintText: l10n.onboardingNameLabel,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) {},
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.error!,
            textAlign: TextAlign.center,
            style: GoogleFonts.ebGaramond(
              color: EverloreTheme.ember,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 12),
        NeuButton(
          label: l10n.onboardingContinue,
          loadingLabel: l10n.onboardingSaving,
          loading: widget.saving,
          onTap: ready && !widget.saving ? widget.onContinue : null,
        ),
      ],
    );
  }
}

class _GenderStep extends StatelessWidget {
  final PlayerGender? selected;
  final bool saving;
  final ValueChanged<PlayerGender> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const _GenderStep({
    super.key,
    required this.selected,
    required this.saving,
    required this.onSelect,
    required this.onContinue,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.onboardingGenderPrompt,
              style: EverloreTheme.ui(
                size: 13,
                weight: FontWeight.w500,
                color: EverloreTheme.ash,
                spacing: 0.6,
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: saving ? null : onSkip,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                    fontFamily: EverloreTheme.uiFamily,
                    color: EverloreTheme.ash,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _GenderOption(
          label: l10n.onboardingGenderMale,
          gender: PlayerGender.male,
          selected: selected == PlayerGender.male,
          onTap: saving ? null : () => onSelect(PlayerGender.male),
        ),
        const SizedBox(height: 9),
        _GenderOption(
          label: l10n.onboardingGenderFemale,
          gender: PlayerGender.female,
          selected: selected == PlayerGender.female,
          onTap: saving ? null : () => onSelect(PlayerGender.female),
        ),
        const SizedBox(height: 9),
        _GenderOption(
          label: l10n.onboardingGenderNonBinary,
          gender: PlayerGender.nonBinary,
          selected: selected == PlayerGender.nonBinary,
          onTap: saving ? null : () => onSelect(PlayerGender.nonBinary),
        ),
        const SizedBox(height: 12),
        NeuButton(
          label: l10n.onboardingContinue,
          loadingLabel: l10n.onboardingSaving,
          loading: saving,
          onTap: selected != null && !saving ? onContinue : null,
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final PlayerGender gender;
  final bool selected;
  final VoidCallback? onTap;

  const _GenderOption({
    required this.label,
    required this.gender,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: EverloreTheme.void2,
          border: Border.all(
            color: selected ? EverloreTheme.gold : EverloreTheme.void4,
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: EverloreTheme.gold.withValues(alpha: 0.16),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            PlayerAvatar(gender: gender, size: 38, showRim: true),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: EverloreTheme.ui(
                  color: selected
                      ? EverloreTheme.parchment
                      : EverloreTheme.parchment.withValues(alpha: 0.85),
                  size: 16,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                color: EverloreTheme.gold,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
