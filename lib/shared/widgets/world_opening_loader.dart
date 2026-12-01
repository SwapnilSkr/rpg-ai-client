import 'dart:async';
import 'package:flutter/material.dart';

import '../../app/theme/nexus_theme.dart';
import '../../core/l10n/l10n.dart';
import 'everlore_network_image.dart';
import 'everlore_session_loader.dart';
import 'neu.dart';

/// Full-screen world-opening transition loader.
Future<T?> showWorldOpening<T>(
  BuildContext context, {
  required String title,
  String? coverUrl,
  required Future<T> Function() task,

  /// Asked once the task is done. Return false when the next thing on screen
  /// is the story itself opening over the same cover: fading the opening
  /// screen out first would flash the page underneath.
  bool Function()? fadeOutAtEnd,
}) async {
  final key = GlobalKey<WorldOpeningViewState>();

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    useSafeArea: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: WorldOpeningView(
        key: key,
        title: title,
        coverUrl: coverUrl,
      ),
    ),
  );

  try {
    final result = await task();
    if (key.currentState != null && (fadeOutAtEnd?.call() ?? true)) {
      await key.currentState!.fadeOut();
    }
    return result;
  } finally {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
}

/// The full-screen world opening transition widget.
class WorldOpeningView extends StatefulWidget {
  final String title;
  final String? coverUrl;

  /// Skips the fade-in, for when this is shown inline in place of a loader
  /// that follows the dialog version and the picture is already on screen.
  final bool startVisible;

  const WorldOpeningView({
    super.key,
    required this.title,
    this.coverUrl,
    this.startVisible = false,
  });

  @override
  State<WorldOpeningView> createState() => WorldOpeningViewState();
}

class WorldOpeningViewState extends State<WorldOpeningView>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _exitController;
  late final AnimationController _pushController;
  late final Animation<double> _pushAnimation;
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;

  Timer? _stageTimer;
  static const int _stageCount = 3;
  // Inline, the dialog's lines have already played; restarting at the first
  // would flash a line the player has read.
  late int _stageIndex = widget.startVisible ? _stageCount - 1 : 0;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: widget.startVisible ? 1.0 : 0.0,
    )..forward();

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1.0,
    );

    _pushController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..forward();

    _pushAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pushController, curve: Curves.easeOut),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _stageTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (_stageIndex < _stageCount - 1) {
        if (mounted) {
          setState(() {
            _stageIndex++;
          });
        }
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> fadeOut() async {
    if (!mounted) return;
    try {
      await _exitController.reverse().orCancel;
    } catch (_) {
      // In case animation is interrupted or cancelled
    }
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    _entranceController.dispose();
    _exitController.dispose();
    _pushController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stageText = switch (_stageIndex) {
      0 => l10n.sharedOpeningStageGate,
      1 => l10n.sharedOpeningStageStirs,
      _ => l10n.sharedOpeningStageWaiting,
    };
    final hasCover = widget.coverUrl != null && widget.coverUrl!.trim().isNotEmpty;

    return Material(
      type: MaterialType.transparency,
      child: SizedBox.expand(
        child: FadeTransition(
          opacity: _exitController,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Solid barrier ground from frame 1 so page below never flickers
              const ColoredBox(color: EverloreTheme.void0),

              // Title and backdrop fade in over 250 ms
              FadeTransition(
                opacity: _entranceController,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (hasCover) ...[
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _pushAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pushAnimation.value,
                              child: child,
                            );
                          },
                          child: EverloreNetworkImage(
                            imageUrl: widget.coverUrl!,
                            fit: BoxFit.cover,
                            // Same decode width as the world page's hero, so
                            // the picture already on screen is reused at once
                            // instead of decoded again behind a blank frame.
                            memCacheWidth: 1080,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                EverloreTheme.void0.withValues(alpha: 0.35),
                                EverloreTheme.void0.withValues(alpha: 0.65),
                                EverloreTheme.void0.withValues(alpha: 0.92),
                                EverloreTheme.void0,
                              ],
                              stops: const [0.0, 0.4, 0.75, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      // With no cover: ambient orbit painter on void0
                      Positioned.fill(
                        child: Center(
                          child: AnimatedBuilder(
                            animation: Listenable.merge(
                              [_orbitController, _pulseController],
                            ),
                            builder: (context, _) {
                              return Opacity(
                                opacity: 0.35,
                                child: SizedBox(
                                  width: 260,
                                  height: 260,
                                  child: CustomPaint(
                                    painter: SessionOrbitPainter(
                                      orbit: _orbitController.value,
                                      glow:
                                          0.35 + 0.3 * _pulseController.value,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],

                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const Spacer(flex: 5),

                            // ForgeMark orbit (~72 px) above title
                            AnimatedBuilder(
                              animation: Listenable.merge(
                                [_orbitController, _pulseController],
                              ),
                              builder: (context, _) {
                                final glow =
                                    0.35 + 0.3 * _pulseController.value;
                                return SizedBox(
                                  width: 72,
                                  height: 72,
                                  child: CustomPaint(
                                    painter: SessionOrbitPainter(
                                      orbit: _orbitController.value,
                                      glow: glow,
                                    ),
                                    child: Center(
                                      child: Opacity(
                                        opacity:
                                            0.88 + 0.12 * _pulseController.value,
                                        child: const ForgeMark(size: 32),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),

                            // World's title centred in lower third in serifDisplay (gold-tinted parchment)
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EverloreTheme.serifDisplay(
                                size: 22,
                                color: Color.lerp(
                                  EverloreTheme.parchment,
                                  EverloreTheme.gold,
                                  0.35,
                                )!,
                                weight: FontWeight.w700,
                                height: 1.25,
                                spacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Changing stages line in aiText italic
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              switchInCurve: Curves.easeIn,
                              switchOutCurve: Curves.easeOut,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: Text(
                                stageText,
                                key: ValueKey<int>(_stageIndex),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EverloreTheme.aiText.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 15,
                                  color: EverloreTheme.ash.withValues(
                                    alpha: 0.95,
                                  ),
                                ),
                              ),
                            ),

                            const Spacer(flex: 3),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
