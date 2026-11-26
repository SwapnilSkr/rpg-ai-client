import 'package:flutter/material.dart';

import '../app/theme/nexus_theme.dart';
import '../core/onboarding/onboarding_flow.dart';
import '../shared/widgets/realm_backdrop.dart';

/// 70% color saturation matrix (s = 0.70) using standard Rec. 709 luminance weights:
/// r = 0.2126, g = 0.7152, b = 0.0722.
const List<double> _kDesaturationMatrix = <double>[
  0.76378,
  0.21456,
  0.02166,
  0.0,
  0.0,
  0.06378,
  0.91456,
  0.02166,
  0.0,
  0.0,
  0.06378,
  0.21456,
  0.72166,
  0.0,
  0.0,
  0.0,
  0.0,
  0.0,
  1.0,
  0.0,
];

/// The 12 bundled onboarding interest images alternating across two columns.
const List<String> _kLeftColumnAssets = [
  'assets/onboarding/interests/academia.webp',
  'assets/onboarding/interests/comedy.webp',
  'assets/onboarding/interests/cyber.webp',
  'assets/onboarding/interests/epic.webp',
  'assets/onboarding/interests/flirty.webp',
  'assets/onboarding/interests/noir.webp',
];

const List<String> _kRightColumnAssets = [
  'assets/onboarding/interests/battle.webp',
  'assets/onboarding/interests/cozy.webp',
  'assets/onboarding/interests/darkrom.webp',
  'assets/onboarding/interests/everyday.webp',
  'assets/onboarding/interests/horror.webp',
  'assets/onboarding/interests/romance.webp',
];

/// A living background behind Noa during onboarding:
/// - A breathing warm oval radial glow behind her.
/// - Two drifting columns of story cards on the left in the empty space around
///   her bubble, faded top and bottom with a [ShaderMask].
/// - Under them, today's [RealmBackdrop] (vignette and ashes) unchanged.
/// - Existing foreground content on top.
class OnboardingBackdrop extends StatefulWidget {
  final OnboardingStep step;
  final Widget child;

  const OnboardingBackdrop({
    super.key,
    this.step = OnboardingStep.hello,
    required this.child,
  });

  @override
  State<OnboardingBackdrop> createState() => OnboardingBackdropState();
}

class OnboardingBackdropState extends State<OnboardingBackdrop>
    with TickerProviderStateMixin {
  static const double _cardWidth = 78.0;
  static const double _cardHeight = 104.0;
  static const double _cardGap = 12.0;
  static const double _slotHeight = _cardHeight + _cardGap; // 116.0
  static const double _loopPeriod = 6 * _slotHeight; // 696.0

  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  late final AnimationController _leftController;
  late final AnimationController _rightController;

  late final AnimationController _stepFadeController;
  late Animation<double> _stepFadeAnimation;

  late final Widget _leftColumnWidget;
  late final Widget _rightColumnWidget;

  bool _animationsDisabled = false;

  /// Opacity value of the drifting story cards layer, exposed for tests.
  double get cardLayerOpacity => _stepFadeAnimation.value;

  /// Current translation offset of the left drifting column, exposed for tests.
  Offset get leftColumnOffset =>
      Offset(10.0, -_leftController.value * _loopPeriod);

  /// Current translation offset of the right drifting column, exposed for tests.
  Offset get rightColumnOffset =>
      Offset(100.0, 50.0 - (1.0 - _rightController.value) * _loopPeriod);

  AnimationController get glowController => _glowController;
  AnimationController get leftController => _leftController;
  AnimationController get rightController => _rightController;

  bool _isDim(OnboardingStep step) =>
      step == OnboardingStep.interests || step == OnboardingStep.pick;

  @override
  void initState() {
    super.initState();

    // Warm glow breathing 0.75 <-> 1.0 over a 6s cycle (3s rise, 3s fall).
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _glowAnimation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Left column drifts up over ~70s.
    _leftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 70),
    );

    // Right column drifts down over ~85s.
    _rightController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 85),
    );

    // Step opacity: 20% on default steps, 8% on interests and pick.
    final initialDim = _isDim(widget.step);
    final initialOpacity = initialDim ? 0.08 : 0.20;
    _stepFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _stepFadeAnimation =
        Tween<double>(begin: initialOpacity, end: initialOpacity).animate(
          CurvedAnimation(parent: _stepFadeController, curve: Curves.easeOut),
        );

    // Pre-build column widgets once so animation frames only translate layers.
    _leftColumnWidget = _buildColumnContent(_kLeftColumnAssets);
    _rightColumnWidget = _buildColumnContent(_kRightColumnAssets);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable = MediaQuery.disableAnimationsOf(context);
    if (_animationsDisabled != disable) {
      _animationsDisabled = disable;
      _updateMotionState(disable);
    }
  }

  void _updateMotionState(bool disable) {
    if (disable) {
      _glowController.stop();
      _leftController.stop();
      _rightController.stop();
    } else {
      if (!_glowController.isAnimating) _glowController.repeat(reverse: true);
      if (!_leftController.isAnimating) _leftController.repeat();
      if (!_rightController.isAnimating) _rightController.repeat();
    }
  }

  @override
  void didUpdateWidget(OnboardingBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      final oldDim = _isDim(oldWidget.step);
      final newDim = _isDim(widget.step);
      if (oldDim != newDim) {
        final current = _stepFadeAnimation.value;
        final target = newDim ? 0.08 : 0.20;
        _stepFadeAnimation = Tween<double>(begin: current, end: target).animate(
          CurvedAnimation(parent: _stepFadeController, curve: Curves.easeOut),
        );
        _stepFadeController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    _leftController.dispose();
    _rightController.dispose();
    _stepFadeController.dispose();
    super.dispose();
  }

  Widget _buildColumnContent(List<String> assets) {
    // 3 repetitions of 6 cards = 18 cards (2088 dp), ensuring full seamless
    // coverage on screens up to 1040 dp tall at any loop translation point.
    final items = <Widget>[];
    for (var rep = 0; rep < 3; rep++) {
      for (final asset in assets) {
        items.add(_StoryCard(assetPath: asset));
        items.add(const SizedBox(height: _cardGap));
      }
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // Area above the docked answer panel (~70% of screen height).
        final areaHeight = height * 0.70;

        // Today's backdrop (vignette and ashes, no portrait bands) stays as it
        // is; the glow and the drifting cards sit between it and the content.
        return RealmBackdrop(
          showPortraits: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 2. Breathing oval glow behind Noa.
              Positioned(
                top: 0,
                left: 0,
                width: width,
                height: areaHeight,
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: _glowAnimation,
                    child: const RepaintBoundary(
                      child: CustomPaint(painter: _GlowPainter()),
                    ),
                  ),
                ),
              ),

              // 3. Two columns of story cards drifting on the left.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: areaHeight,
                child: IgnorePointer(
                  child: FadeTransition(
                    key: const ValueKey('onboarding_backdrop.card_layer_fade'),
                    opacity: _stepFadeAnimation,
                    child: ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.22, 0.70, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: ClipRect(
                        child: Stack(
                          children: [
                            // Left column: drifts up from x ≈ 10 dp.
                            Positioned(
                              top: 0,
                              left: 10.0,
                              width: _cardWidth,
                              child: RepaintBoundary(
                                child: AnimatedBuilder(
                                  animation: _leftController,
                                  builder: (context, child) {
                                    final dy =
                                        -_leftController.value * _loopPeriod;
                                    return Transform.translate(
                                      offset: Offset(0, dy),
                                      child: child,
                                    );
                                  },
                                  child: _leftColumnWidget,
                                ),
                              ),
                            ),
                            // Right column: drifts down from x = 100 dp (10 + 78 + 12), starting 50 dp lower.
                            Positioned(
                              top: 0,
                              left: 100.0,
                              width: _cardWidth,
                              child: RepaintBoundary(
                                child: AnimatedBuilder(
                                  animation: _rightController,
                                  builder: (context, child) {
                                    final dy =
                                        50.0 -
                                        (1.0 - _rightController.value) *
                                            _loopPeriod;
                                    return Transform.translate(
                                      offset: Offset(0, dy),
                                      child: child,
                                    );
                                  },
                                  child: _rightColumnWidget,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Existing foreground content on top (Noa, bubble, panel).
              widget.child,
            ],
          ),
        );
      },
    );
  }
}

/// Paints an oval radial gradient centered about 55% across and 40% down the
/// area above the panel: gold at ~16% alpha -> goldDeep at ~8% -> transparent at ~70%.
class _GlowPainter extends CustomPainter {
  const _GlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.55;
    final cy = size.height * 0.40;
    final rx = size.width * 0.46;
    final ry = rx * 1.35;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          EverloreTheme.gold.withValues(alpha: 0.16),
          EverloreTheme.goldDeep.withValues(alpha: 0.08),
          Colors.transparent,
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.70, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: rx));

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(1.0, ry / rx);
    canvas.drawCircle(Offset.zero, rx, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) => false;
}

/// Single drifting story card: 78x104 dp, radius 8, 1 px gold border at 35% alpha,
/// ~70% saturation, decoded at display width.
class _StoryCard extends StatelessWidget {
  final String assetPath;

  const _StoryCard({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78.0,
      height: 104.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: EverloreTheme.gold.withValues(alpha: 0.35),
              width: 1.0,
            ),
          ),
          child: ColorFiltered(
            colorFilter: const ColorFilter.matrix(_kDesaturationMatrix),
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              cacheWidth: 156,
              errorBuilder: (context, _, __) =>
                  const ColoredBox(color: EverloreTheme.void3),
            ),
          ),
        ),
      ),
    );
  }
}
