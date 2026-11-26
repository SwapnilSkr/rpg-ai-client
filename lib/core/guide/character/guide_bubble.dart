import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../app/theme/nexus_theme.dart';

enum GuideBubbleTail { left, down, right }

/// The guide's comic speech bubble: cream fill, heavy ink outline, a tail on
/// one side, and text that types itself out one grapheme at a time.
class GuideBubble extends StatefulWidget {
  const GuideBubble({
    super.key,
    required this.text,
    this.tail = GuideBubbleTail.left,
    this.onDone,
    this.onSkip,
    this.skipLabel = 'Skip',
  });

  final String text;
  final GuideBubbleTail tail;

  /// Fires once per text, when the whole line is on screen.
  final VoidCallback? onDone;

  /// Shows a small skip label when set.
  final VoidCallback? onSkip;
  final String skipLabel;

  static const fill = Color(0xFFF6EFE2);
  static const ink = Color(0xFF1E1813);
  static const borderWidth = 2.5;
  static const radius = 16.0;
  static const tailSize = 14.0;

  /// About 40 letters a second.
  static const letterInterval = Duration(milliseconds: 25);

  @override
  State<GuideBubble> createState() => _GuideBubbleState();
}

class _GuideBubbleState extends State<GuideBubble> {
  Timer? _timer;
  late List<String> _graphemes;
  int _shown = 0;
  bool _doneFired = false;

  bool get _typing => _shown < _graphemes.length;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(GuideBubble old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start();
  }

  void _start() {
    _timer?.cancel();
    _graphemes = widget.text.characters.toList();
    _shown = 0;
    _doneFired = false;
    if (_graphemes.isEmpty) {
      _timer = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fireDone());
      return;
    }
    _timer = Timer.periodic(GuideBubble.letterInterval, (t) {
      setState(() => _shown++);
      if (!_typing) {
        t.cancel();
        _timer = null;
        _fireDone();
      }
    });
  }

  void _fireDone() {
    if (_doneFired || !mounted) return;
    _doneFired = true;
    widget.onDone?.call();
  }

  void _finish() {
    if (!_typing) return;
    _timer?.cancel();
    _timer = null;
    setState(() => _shown = _graphemes.length);
    _fireDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = EverloreTheme.aiText.copyWith(
      color: GuideBubble.ink,
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );
    final visible = _graphemes.take(_shown).join();
    final rest = _graphemes.skip(_shown).join();
    // The unshown rest is laid out but transparent, so the bubble keeps its
    // final size and wraps from the first letter.
    final text = Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: visible),
          TextSpan(
            text: rest,
            style: const TextStyle(color: Color(0x00000000)),
          ),
        ],
      ),
      key: const ValueKey('guide.bubble.text'),
    );
    const t = GuideBubble.tailSize;
    final padding = EdgeInsets.fromLTRB(
      14 + (widget.tail == GuideBubbleTail.left ? t : 0),
      10,
      14 + (widget.tail == GuideBubbleTail.right ? t : 0),
      10 + (widget.tail == GuideBubbleTail.down ? t : 0),
    );
    return Semantics(
      // The whole line from the first frame, so a screen reader never hears a
      // half-typed sentence.
      label: widget.text,
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: CustomPaint(
          painter: _BubblePainter(widget.tail),
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(child: text),
                if (widget.onSkip != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onSkip,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          widget.skipLabel,
                          style: base.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: GuideBubble.ink.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.tail);
  final GuideBubbleTail tail;

  @override
  void paint(Canvas canvas, Size size) {
    const t = GuideBubble.tailSize;
    final body = tail == GuideBubbleTail.left
        ? Rect.fromLTWH(t, 0, size.width - t, size.height)
        : tail == GuideBubbleTail.right
            ? Rect.fromLTWH(0, 0, size.width - t, size.height)
            : Rect.fromLTWH(0, 0, size.width, size.height - t);
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          body,
          const Radius.circular(GuideBubble.radius),
        ),
      );
    final tailPath = Path();
    if (tail == GuideBubbleTail.left) {
      final y = body.top + GuideBubble.radius + 6;
      tailPath
        ..moveTo(body.left + 2, y)
        ..lineTo(0, y + 6)
        ..lineTo(body.left + 2, y + 16)
        ..close();
    } else if (tail == GuideBubbleTail.right) {
      final y = body.top + GuideBubble.radius + 6;
      tailPath
        ..moveTo(body.right - 2, y)
        ..lineTo(size.width, y + 6)
        ..lineTo(body.right - 2, y + 16)
        ..close();
    } else {
      final x = body.left + GuideBubble.radius + 10;
      tailPath
        ..moveTo(x, body.bottom - 2)
        ..lineTo(x + 6, size.height)
        ..lineTo(x + 16, body.bottom - 2)
        ..close();
    }
    // One union outline, so the tail joins the body without a seam.
    final shape = Path.combine(PathOperation.union, path, tailPath);
    canvas.drawPath(shape, Paint()..color = GuideBubble.fill);
    canvas.drawPath(
      shape,
      Paint()
        ..color = GuideBubble.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = GuideBubble.borderWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.tail != tail;
}
