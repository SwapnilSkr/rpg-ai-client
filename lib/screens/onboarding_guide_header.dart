import 'package:flutter/material.dart';

import '../app/theme/nexus_theme.dart';
import '../core/guide/character/guide_bubble.dart';
import '../core/guide/character/guide_figure.dart';

/// The onboarding header: Noa on the top-left (chest-up, ~46% screen width)
/// with her comic speech bubble to her right holding the step's question.
///
/// Owned and updated by [OnboardingScreen]. Stays fixed while the step body
/// transitions underneath it.
class OnboardingGuideHeader extends StatelessWidget {
  final GuideFigureController controller;
  final String line;
  final GuideManifest? manifest;

  const OnboardingGuideHeader({
    super.key,
    required this.controller,
    required this.line,
    this.manifest,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final figureWidth = constraints.maxWidth * 0.46;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: figureWidth,
                child: Stack(
                  children: [
                    GuideFigure(
                      controller: controller,
                      crop: 0.67,
                      manifest: manifest,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 32,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                EverloreTheme.void0.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: GuideBubble(
                    text: line,
                    tail: GuideBubbleTail.left,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
