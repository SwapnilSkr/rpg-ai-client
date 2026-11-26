import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum GuidePose { folded, point, greet }

enum GuideMouth { smirk, neutral, smile }

enum GuideEyes { open, half, closed }

/// Drives the guide's pose, expression and blinking. Owns the timers, so the
/// widget holds no per-frame state. Timers only run while [setActive] is true.
class GuideFigureController extends ChangeNotifier {
  GuideFigureController({Random? random}) : _random = random ?? Random();

  /// One blink: each frame is held for [blinkStep].
  static const blinkFrames = [
    GuideEyes.half,
    GuideEyes.closed,
    GuideEyes.closed,
    GuideEyes.half,
    GuideEyes.open,
  ];
  static const blinkStep = Duration(milliseconds: 50);
  static const doubleBlinkGap = Duration(milliseconds: 180);
  static const doubleBlinkChance = 0.25;
  static const _blinkMinMs = 3000;
  static const _blinkSpanMs = 3000;

  final Random _random;

  GuidePose _pose = GuidePose.folded;
  GuideMouth _mouth = GuideMouth.smirk;
  GuideEyes _eyes = GuideEyes.open;
  bool _browRaised = false;

  Timer? _nextBlink;
  Timer? _blinkStepTimer;
  Timer? _browTimer;
  bool _active = false;
  bool _blinking = false;
  bool _disposed = false;

  GuidePose get currentPose => _pose;
  GuideMouth get currentMouth => _mouth;
  GuideEyes get eyes => _eyes;
  bool get browRaised => _browRaised;

  void pose(GuidePose p) {
    if (p == _pose) return;
    _pose = p;
    notifyListeners();
  }

  void mouth(GuideMouth m) {
    if (m == _mouth) return;
    _mouth = m;
    notifyListeners();
  }

  /// Lifts the brow, then lowers it after [hold]. A second call restarts the hold.
  void raiseBrow({Duration hold = const Duration(milliseconds: 1100)}) {
    _browTimer?.cancel();
    if (!_browRaised) {
      _browRaised = true;
      notifyListeners();
    }
    _browTimer = Timer(hold, () {
      _browTimer = null;
      _browRaised = false;
      notifyListeners();
    });
  }

  /// One blink now (never a double). Ignored while one is already running.
  void blinkNow() => _runBlink(allowDouble: false);

  /// Starts or stops the automatic blinking (stopped when the widget is
  /// off-screen or disposed). A blink already running finishes its frames.
  void setActive(bool active) {
    if (_disposed || active == _active) return;
    _active = active;
    if (active) {
      _scheduleNext();
    } else {
      _nextBlink?.cancel();
      _nextBlink = null;
      _blinkStepTimer?.cancel();
      _blinkStepTimer = null;
      _blinking = false;
      if (_eyes != GuideEyes.open) {
        _eyes = GuideEyes.open;
        notifyListeners();
      }
    }
  }

  void _scheduleNext() {
    _nextBlink?.cancel();
    final ms = _blinkMinMs + _random.nextInt(_blinkSpanMs + 1);
    _nextBlink = Timer(Duration(milliseconds: ms), () {
      _nextBlink = null;
      _runBlink(allowDouble: true);
    });
  }

  void _runBlink({required bool allowDouble}) {
    if (_disposed || _blinking) {
      // A scheduled blink landing on a running one just reschedules.
      if (allowDouble && _active && !_disposed) _scheduleNext();
      return;
    }
    _blinking = true;
    var i = 0;
    void frame() {
      _eyes = blinkFrames[i];
      notifyListeners();
      if (++i < blinkFrames.length) {
        _blinkStepTimer = Timer(blinkStep, frame);
        return;
      }
      _blinkStepTimer = null;
      _blinking = false;
      if (!_active && allowDouble) return;
      if (allowDouble && _random.nextDouble() < doubleBlinkChance) {
        _blinkStepTimer = Timer(doubleBlinkGap, () {
          _blinkStepTimer = null;
          _runBlink(allowDouble: false);
          _afterSecond();
        });
      } else if (allowDouble) {
        _scheduleNext();
      }
    }

    frame();
  }

  // The second blink of a pair is followed by the normal wait.
  void _afterSecond() {
    if (!_active || _disposed) return;
    // Wait for the second blink's frames, then schedule from its end.
    final total = blinkStep * (blinkFrames.length - 1);
    _nextBlink?.cancel();
    final ms = _blinkMinMs + _random.nextInt(_blinkSpanMs + 1);
    _nextBlink = Timer(total + Duration(milliseconds: ms), () {
      _nextBlink = null;
      _runBlink(allowDouble: true);
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _nextBlink?.cancel();
    _blinkStepTimer?.cancel();
    _browTimer?.cancel();
    super.dispose();
  }
}
