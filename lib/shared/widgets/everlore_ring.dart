import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/nexus_theme.dart';

/// One gold ring that replaces every Flutter spinner in the app.
///
/// Drawn with a [CustomPainter] (stroke width clamped to 1.4–2.0 logical px).
/// The arc rotates 1 full turn per 1.0 s linear.
class EverloreRing extends StatefulWidget {
  const EverloreRing({
    super.key,
    this.size = 20,
    this.color,
    this.delay = const Duration(milliseconds: 250),
  });

  final double size;
  final Color? color;
  final Duration delay;

  @override
  State<EverloreRing> createState() => _EverloreRingState();
}

class _EverloreRingState extends State<EverloreRing>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  AnimationController? _fadeController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    if (widget.delay > Duration.zero) {
      final totalMs = widget.delay.inMilliseconds + 150;
      _fadeController = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: totalMs),
      )..forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      }
    } else {
      if (!_rotationController.isAnimating) {
        _rotationController.repeat();
      }
    }
  }

  @override
  void didUpdateWidget(EverloreRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.delay != oldWidget.delay) {
      _fadeController?.dispose();
      _fadeController = null;
      if (widget.delay > Duration.zero) {
        final totalMs = widget.delay.inMilliseconds + 150;
        _fadeController = AnimationController(
          vsync: this,
          duration: Duration(milliseconds: totalMs),
        )..forward();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _fadeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ringColor = widget.color ?? EverloreTheme.gold;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final animation = _fadeController != null
        ? Listenable.merge([_rotationController, _fadeController!])
        : _rotationController;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          double opacity;
          if (_fadeController == null) {
            opacity = 1.0;
          } else {
            final totalMs = widget.delay.inMilliseconds + 150;
            final elapsedMs = _fadeController!.value * totalMs;
            if (elapsedMs < widget.delay.inMilliseconds) {
              opacity = 0.0;
            } else {
              opacity = ((elapsedMs - widget.delay.inMilliseconds) / 150.0)
                  .clamp(0.01, 1.0);
            }
          }

          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _EverloreRingPainter(
              color: ringColor,
              rotation: disableAnimations ? 0.0 : _rotationController.value,
              opacity: opacity,
              disableAnimations: disableAnimations,
            ),
          );
        },
      ),
    );
  }
}

class _EverloreRingPainter extends CustomPainter {
  final Color color;
  final double rotation;
  final double opacity;
  final bool disableAnimations;

  _EverloreRingPainter({
    required this.color,
    required this.rotation,
    required this.opacity,
    required this.disableAnimations,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.0) {
      return;
    }

    final strokeWidth = (size.width * 0.08).clamp(1.4, 2.0);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(0.0, (size.width - strokeWidth) / 2);

    // Faint full circle (the track): stroke = color at 18% alpha
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.18 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Over it, one arc ≈ 70° long, same color at full alpha, StrokeCap.round
    final arcPaint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    const sweepAngle = 70.0 * (math.pi / 180.0);
    final startAngle = disableAnimations
        ? -math.pi / 2
        : (rotation * 2 * math.pi) - (math.pi / 2);

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(_EverloreRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.rotation != rotation ||
        oldDelegate.opacity != opacity ||
        oldDelegate.disableAnimations != disableAnimations;
  }
}
