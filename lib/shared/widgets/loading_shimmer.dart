import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme/nexus_theme.dart';

class LoadingShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final Duration delay;

  const LoadingShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 4,
    this.delay = const Duration(milliseconds: 250),
  });

  @override
  State<LoadingShimmer> createState() => LoadingShimmerState();
}

class LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  bool _isSweeping = false;

  bool get isSweeping => _isSweeping;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    if (widget.delay <= Duration.zero) {
      _isSweeping = true;
      _controller.repeat();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) {
          setState(() {
            _isSweeping = true;
          });
          _controller.repeat();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    } else if (_isSweeping && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(LoadingShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.delay != oldWidget.delay && !_isSweeping) {
      _timer?.cancel();
      if (widget.delay <= Duration.zero) {
        setState(() {
          _isSweeping = true;
        });
        _controller.repeat();
      } else {
        _timer = Timer(widget.delay, () {
          if (mounted) {
            setState(() {
              _isSweeping = true;
            });
            _controller.repeat();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: CustomPaint(
        painter: _LoadingShimmerPainter(
          animation: _isSweeping ? _controller : null,
          radius: widget.radius,
          isSweeping: _isSweeping,
        ),
      ),
    );
  }
}

class _LoadingShimmerPainter extends CustomPainter {
  final Animation<double>? animation;
  final double radius;
  final bool isSweeping;

  static const Color baseColor = EverloreTheme.void2;
  static final Color highlightColor = Color.alphaBlend(
    EverloreTheme.gold.withValues(alpha: 0.12),
    EverloreTheme.void2,
  );

  _LoadingShimmerPainter({
    required this.animation,
    required this.radius,
    required this.isSweeping,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final paint = Paint();

    if (!isSweeping || animation == null) {
      paint.color = baseColor;
    } else {
      final progress = animation!.value;
      paint.shader = LinearGradient(
        begin: Alignment(-1.5 + 3.0 * progress, 0),
        end: Alignment(0.5 + 3.0 * progress, 0),
        colors: [
          baseColor,
          highlightColor,
          baseColor,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    }

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_LoadingShimmerPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.isSweeping != isSweeping ||
        oldDelegate.animation != animation;
  }
}
