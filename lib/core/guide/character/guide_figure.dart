import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'guide_figure_controller.dart';
import 'guide_manifest.dart';

export 'guide_figure_controller.dart';
export 'guide_manifest.dart';

/// The onboarding guide: layered body + face patches in one frame, breathing
/// and blinking on their own, cropped from the top and fitted to its width.
///
/// Nothing here names a screen; callers drive it through a
/// [GuideFigureController].
class GuideFigure extends StatefulWidget {
  const GuideFigure({
    super.key,
    this.controller,
    this.crop = 0.67,
    this.manifest,
  }) : assert(crop > 0 && crop <= 1);

  /// Optional; the figure makes and disposes its own when omitted.
  final GuideFigureController? controller;

  /// Fraction of the frame height shown from the top (0.67 = chest-up,
  /// including the pointing and greeting hands).
  final double crop;

  /// Tests may pass one; otherwise read once from the asset bundle.
  final GuideManifest? manifest;

  static const breathPeriod = Duration(milliseconds: 4200);
  static const crossfade = Duration(milliseconds: 160);

  @override
  State<GuideFigure> createState() => _GuideFigureState();
}

class _GuideFigureState extends State<GuideFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: GuideFigure.breathPeriod,
  );
  GuideFigureController? _own;
  GuideManifest? _manifest;
  bool _precached = false;
  bool _reduceMotion = false;

  GuideFigureController get _ctrl =>
      widget.controller ?? (_own ??= GuideFigureController());

  @override
  void initState() {
    super.initState();
    _manifest = widget.manifest;
    if (_manifest == null) {
      GuideManifest.load()
          .then((m) {
            if (!mounted) return;
            setState(() => _manifest = m);
            _precache();
          })
          .catchError((Object _) {
            // Art missing: draw nothing rather than crash an onboarding screen.
          });
    }
    _ctrl.setActive(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // Paused when an ancestor mutes tickers (a covered route, an off-screen tab).
    final on = TickerMode.valuesOf(context).enabled;
    _ctrl.setActive(on);
    if (!on || _reduceMotion) {
      _breath.stop();
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
    _precache();
  }

  @override
  void didUpdateWidget(GuideFigure old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.setActive(false);
      _own?.dispose();
      _own = null;
      _ctrl.setActive(TickerMode.valuesOf(context).enabled);
    }
  }

  void _precache() {
    final m = _manifest;
    if (_precached || m == null) return;
    _precached = true;
    for (final a in m.allAssets) {
      precacheImage(AssetImage(a), context).catchError((Object _) {});
    }
  }

  @override
  void dispose() {
    widget.controller?.setActive(false);
    _own?.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = _manifest;
    final aspect = (m?.width ?? 540) / ((m?.height ?? 720) * widget.crop);
    return AspectRatio(
      aspectRatio: aspect,
      child: m == null
          ? const SizedBox.expand()
          : ClipRect(
              child: FittedBox(
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: m.width,
                  height: m.height,
                  child: ListenableBuilder(
                    listenable: _ctrl,
                    builder: (context, _) => _breathing(_layers(m)),
                  ),
                ),
              ),
            ),
    );
  }

  /// scaleY lifts from the bottom edge; translateY is in frame units.
  Widget _breathing(Widget child) => AnimatedBuilder(
    animation: _breath,
    child: child,
    builder: (context, child) {
      final s = math.sin(_breath.value * 2 * math.pi);
      return Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..translateByDouble(0, -0.6 * s, 0, 1)
          ..scaleByDouble(1, 1 + 0.007 * s, 1, 1),
        child: child,
      );
    },
  );

  Widget _layers(GuideManifest m) {
    final c = _ctrl;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final p in GuidePose.values)
          Positioned.fill(
            child: AnimatedOpacity(
              key: ValueKey('guide.body.${p.name}'),
              opacity: c.currentPose == p ? 1 : 0,
              duration: GuideFigure.crossfade,
              child: _img(m.bodyAsset(p.name), fit: BoxFit.fill),
            ),
          ),
        _patch(m.part('eyes_${c.eyes.name}')),
        _patch(m.part(c.browRaised ? 'brows_raised' : 'brows_level')),
        _patch(m.part('mouth_${c.currentMouth.name}')),
      ],
    );
  }

  Widget _patch(GuidePart p) => Positioned(
    left: p.x,
    top: p.y,
    width: p.w,
    height: p.h,
    child: _img(
      p.asset,
      key: ValueKey('guide.part.${p.file}'),
      fit: BoxFit.fill,
    ),
  );

  // gaplessPlayback: a swap keeps the old frame until the new one decodes.
  Widget _img(String asset, {Key? key, BoxFit? fit}) =>
      Image.asset(asset, key: key, fit: fit, gaplessPlayback: true);
}
