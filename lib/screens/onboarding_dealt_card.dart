import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/theme/nexus_theme.dart';

/// The face-down card back dealt during onboarding.
///
/// Radius 14, radial fill `void4` -> `void3` -> `void2`, 1 px border `gold` at 40%
/// alpha, inner 1 px border inset 7 px at 20% alpha (radius 9).
///
/// In the center, a 4-point star sigil about 46 px drawn with a `CustomPainter`
/// in `gold`, stroke 1.3 (two crossing diamond points, a small circle r~6.5, and
/// a dashed outer circle r~17 in `goldDim`), breathing between 0.55 and 1.0
/// opacity over 1.6 s.
///
/// A soft sheen: a diagonal band 45% of the card's width, `goldGlow` at 13% alpha
/// in the middle and transparent at the edges, sweeping left to right every 1.8 s,
/// clipped to the card.
class OnboardingDealtCard extends StatefulWidget {
  const OnboardingDealtCard({super.key});

  @override
  State<OnboardingDealtCard> createState() => _OnboardingDealtCardState();
}

class _OnboardingDealtCardState extends State<OnboardingDealtCard>
    with TickerProviderStateMixin {
  late final AnimationController _breathingCtrl;
  late final Animation<double> _breathingAnim;

  late final AnimationController _sheenCtrl;
  late final Animation<double> _sheenAnim;

  @override
  void initState() {
    super.initState();
    _breathingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _breathingAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _breathingCtrl, curve: Curves.easeInOut),
    );

    _sheenCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _sheenAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_sheenCtrl);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      if (_breathingCtrl.isAnimating) _breathingCtrl.stop();
      if (_sheenCtrl.isAnimating) _sheenCtrl.stop();
    } else {
      if (!_breathingCtrl.isAnimating) _breathingCtrl.repeat(reverse: true);
      if (!_sheenCtrl.isAnimating) _sheenCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _breathingCtrl.dispose();
    _sheenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: EverloreTheme.gold.withValues(alpha: 0.40),
          width: 1,
        ),
        gradient: const RadialGradient(
          center: Alignment.center,
          radius: 0.85,
          colors: [
            EverloreTheme.void4,
            EverloreTheme.void3,
            EverloreTheme.void2,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Inner 1 px border inset 7 px at 20% alpha (radius 9)
            Padding(
              padding: const EdgeInsets.all(7),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: EverloreTheme.gold.withValues(alpha: 0.20),
                    width: 1,
                  ),
                ),
              ),
            ),
            // Soft sheen sweeping left to right every 1.8 s
            if (!disableAnimations)
              AnimatedBuilder(
                animation: _sheenAnim,
                builder: (context, _) => CustomPaint(
                  painter: _SheenPainter(progress: _sheenAnim.value),
                ),
              ),
            // Centered 4-point star sigil breathing 0.55 <-> 1.0
            Center(
              child: AnimatedBuilder(
                animation: _breathingAnim,
                builder: (context, _) => Opacity(
                  opacity: disableAnimations ? 1.0 : _breathingAnim.value,
                  child: const SizedBox(
                    width: 46,
                    height: 46,
                    child: CustomPaint(
                      painter: _SigilPainter(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SigilPainter extends CustomPainter {
  const _SigilPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2.0;
    final cy = size.height / 2.0;

    final goldPaint = Paint()
      ..color = EverloreTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dimPaint = Paint()
      ..color = EverloreTheme.goldDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    // Two crossing diamond points (vertical and horizontal diamonds)
    const pointRadius = 22.0;
    const waist = 4.5;

    // Vertical diamond point
    final vPath = Path()
      ..moveTo(cx, cy - pointRadius)
      ..lineTo(cx + waist, cy)
      ..lineTo(cx, cy + pointRadius)
      ..lineTo(cx - waist, cy)
      ..close();
    canvas.drawPath(vPath, goldPaint);

    // Horizontal diamond point
    final hPath = Path()
      ..moveTo(cx - pointRadius, cy)
      ..lineTo(cx, cy + waist)
      ..lineTo(cx + pointRadius, cy)
      ..lineTo(cx, cy - waist)
      ..close();
    canvas.drawPath(hPath, goldPaint);

    // Small circle r~6.5 in gold
    canvas.drawCircle(Offset(cx, cy), 6.5, goldPaint);

    // Dashed outer circle r~17 in goldDim
    const radius = 17.0;
    const count = 16;
    const sweep = (2.0 * math.pi / count) * 0.55;
    for (var i = 0; i < count; i++) {
      final startAngle = i * (2.0 * math.pi / count);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        startAngle,
        sweep,
        false,
        dimPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SheenPainter extends CustomPainter {
  final double progress;

  const _SheenPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bandW = w * 0.45;

    // Diagonal tilt: ~25 degrees
    const theta = 25.0 * math.pi / 180.0;
    final slant = h * math.tan(theta);
    final totalDistance = w + bandW + slant;
    final cx = -bandW / 2 - slant / 2 + progress * totalDistance;

    final uX = math.cos(theta);
    final uY = -math.sin(theta);
    final d = bandW / 2.0;
    final midY = h / 2.0;

    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(cx - uX * d, midY - uY * d),
        Offset(cx + uX * d, midY + uY * d),
        [
          Colors.transparent,
          EverloreTheme.goldGlow.withValues(alpha: 0.13),
          Colors.transparent,
        ],
        const [0.0, 0.5, 1.0],
      );

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), paint);
  }

  @override
  bool shouldRepaint(_SheenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
