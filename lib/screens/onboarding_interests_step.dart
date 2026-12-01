import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme/nexus_theme.dart';
import '../core/l10n/l10n.dart';
import '../core/onboarding/interest_tiles.dart';
import '../shared/widgets/everlore_ring.dart';

/// Which grid the step gets in the room it has, decided in this order.
enum InterestGridMode {
  /// 3 columns x 4 rows, everything on screen.
  threeByFour,

  /// 4 columns x 3 rows, when 3x4 would make tiles too short.
  fourByThree,

  /// 3 columns that scroll inside the panel; the counter stays above and the
  /// buttons below.
  scrolling,
}

class InterestGridPlan {
  final InterestGridMode mode;
  final int columns;
  final double tileWidth;
  final double tileHeight;

  const InterestGridPlan(
    this.mode,
    this.columns,
    this.tileWidth,
    this.tileHeight,
  );

  int get rows => (kInterestTiles.length / columns).ceil();
  double get height => rows * tileHeight + (rows - 1) * interestGridGap;

  @override
  String toString() =>
      '$mode ${tileWidth.toStringAsFixed(1)}x${tileHeight.toStringAsFixed(1)}';
}

const double interestGridGap = 8;

/// A 3x4 tile shorter than this is not worth having; go to 4x3.
const double interestMinTile3 = 60;

/// The floor for the 4x3 fallback, about a touch target.
const double interestMinTile4 = 44;

/// Picks the grid for a [width] x [height] area (height may be infinite).
/// A tile is 4:3 from its width, shrunk to fit the height; the image crops,
/// the label stays.
InterestGridPlan planInterestGrid({
  required double width,
  required double height,
}) {
  const gap = interestGridGap;
  final w3 = (width - 2 * gap) / 3;
  final t3 = math.min(w3 * 3 / 4, (height - 3 * gap) / 4);
  if (t3 >= interestMinTile3) {
    return InterestGridPlan(InterestGridMode.threeByFour, 3, w3, t3);
  }
  final w4 = (width - 3 * gap) / 4;
  final t4 = math.min(w4 * 3 / 4, (height - 2 * gap) / 3);
  if (t4 >= interestMinTile4) {
    return InterestGridPlan(InterestGridMode.fourByThree, 4, w4, t4);
  }
  return InterestGridPlan(
    InterestGridMode.scrolling,
    3,
    w3,
    math.max(interestMinTile3, w3 * 3 / 4),
  );
}

/// "What pulls you in": up to five of twelve tiles.
///
/// It is built to sit in the answer panel with a bounded height: the panel
/// hands it what is left under Noa's bubble, and the grid picks the layout
/// that fits ([planInterestGrid]).
class OnboardingInterestsStep extends StatefulWidget {
  final InterestPicks picks;
  final ValueChanged<String> onToggle;
  final VoidCallback onContinue;
  final VoidCallback onSurprise;
  final bool saving;

  const OnboardingInterestsStep({
    super.key,
    required this.picks,
    required this.onToggle,
    required this.onContinue,
    required this.onSurprise,
    this.saving = false,
  });

  @override
  State<OnboardingInterestsStep> createState() =>
      _OnboardingInterestsStepState();
}

class _OnboardingInterestsStepState extends State<OnboardingInterestsStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTileTap(String id) {
    if (widget.saving) return;
    final atLimit =
        !widget.picks.isPicked(id) && widget.picks.count >= InterestPicks.max;
    widget.onToggle(id);
    if (atLimit) {
      final disableAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!disableAnimations) {
        _shakeController.forward(from: 0.0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.picks,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final shakingGrid = AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) {
              final offset = _shakeController.isAnimating
                  ? math.sin(_shakeController.value * 4 * math.pi) * 4.0
                  : 0.0;
              return Transform.translate(
                key: const ValueKey('interests.grid.shake'),
                offset: Offset(offset, 0),
                child: child,
              );
            },
            child: _Grid(
              picks: widget.picks,
              onToggle: _handleTileTap,
            ),
          );

          final l10n = context.l10n;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.onboardingInterestsHeading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EverloreTheme.ui(
                          size: 12,
                          weight: FontWeight.w600,
                          spacing: 1.4,
                          color: EverloreTheme.goldDim,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      liveRegion: true,
                      label: l10n.onboardingInterestsPickedSemantics(
                        widget.picks.count,
                        InterestPicks.max,
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          l10n.onboardingInterestsCount(
                            widget.picks.count,
                            InterestPicks.max,
                          ),
                          style: EverloreTheme.ui(
                            size: 13,
                            weight: FontWeight.w600,
                            color: widget.picks.count >= InterestPicks.max
                                ? EverloreTheme.goldGlow
                                : EverloreTheme.ash,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (constraints.hasBoundedHeight)
                Flexible(child: shakingGrid)
              else
                shakingGrid,
              const SizedBox(height: 10),
              _ContinueButton(
                enabled: widget.picks.count >= 1,
                saving: widget.saving,
                onTap: widget.onContinue,
              ),
              const SizedBox(height: 2),
              TextButton(
                onPressed: widget.saving ? null : widget.onSurprise,
                style: TextButton.styleFrom(
                  foregroundColor: EverloreTheme.ash,
                  minimumSize: const Size.fromHeight(40),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                ),
                child: Text(
                  l10n.onboardingInterestsSurprise,
                  style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  final InterestPicks picks;
  final ValueChanged<String> onToggle;

  const _Grid({required this.picks, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final plan = planInterestGrid(
          width: box.maxWidth,
          height: box.hasBoundedHeight ? box.maxHeight : double.infinity,
        );
        final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
        final cacheWidth = (plan.tileWidth * dpr).round();
        final scrolls = plan.mode == InterestGridMode.scrolling;
        final view = GridView.builder(
          key: ValueKey('interests.grid.${plan.mode.name}'),
          padding: EdgeInsets.zero,
          shrinkWrap: !scrolls,
          physics: scrolls
              ? const ClampingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: plan.columns,
            crossAxisSpacing: interestGridGap,
            mainAxisSpacing: interestGridGap,
            mainAxisExtent: plan.tileHeight,
          ),
          itemCount: kInterestTiles.length,
          itemBuilder: (context, i) {
            final tile = kInterestTiles[i];
            return _Tile(
              tile: tile,
              selected: picks.isPicked(tile.id),
              atFive: picks.count >= InterestPicks.max,
              cacheWidth: cacheWidth,
              onTap: () => onToggle(tile.id),
            );
          },
        );
        // Text on the tiles grows with the player's setting, up to 1.3: past
        // that two lines of label no longer fit a tile.
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: view,
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final InterestTile tile;
  final bool selected;
  final bool atFive;
  final int cacheWidth;
  final VoidCallback onTap;

  const _Tile({
    required this.tile,
    required this.selected,
    required this.atFive,
    required this.cacheWidth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 180);

    final border = Border.all(
      color: selected
          ? EverloreTheme.gold
          : EverloreTheme.gold.withValues(alpha: 0.16),
      width: selected ? 2.0 : 1.0,
    );

    final boxShadow = selected
        ? [
            BoxShadow(
              color: EverloreTheme.gold.withValues(alpha: 0.16),
              blurRadius: 3,
              spreadRadius: 3,
            ),
          ]
        : const <BoxShadow>[];

    final tileOpacity = selected ? 1.0 : (atFive ? 0.38 : 1.0);
    final imageOpacity = selected ? 1.0 : 0.78;
    final imageScale = (disableAnimations || !selected) ? 1.0 : 1.06;
    final label = tile.labelFor(context.l10n);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedOpacity(
          key: ValueKey('interest.tile.opacity.${tile.id}'),
          opacity: tileOpacity,
          duration: duration,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            key: ValueKey('interest.tile.container.${tile.id}'),
            duration: duration,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: border,
              boxShadow: boxShadow,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: border,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: imageScale,
                    duration: duration,
                    curve: Curves.easeOut,
                    child: AnimatedOpacity(
                      opacity: imageOpacity,
                      duration: duration,
                      curve: Curves.easeOut,
                      child: Image.asset(
                        tile.asset,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.4),
                        cacheWidth: cacheWidth > 0 ? cacheWidth : null,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: EverloreTheme.void3),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.3, 1.0],
                          colors: [
                            Colors.transparent,
                            EverloreTheme.void0.withValues(alpha: 0.90),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 7,
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                      style: EverloreTheme.ui(
                        size: 12,
                        weight: FontWeight.w700,
                        color: EverloreTheme.parchment,
                      ).copyWith(height: 1.15),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        key: ValueKey('interest.tile.check.${tile.id}'),
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: EverloreTheme.gold,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: EverloreTheme.void3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final bool enabled;
  final bool saving;
  final VoidCallback? onTap;

  const _ContinueButton({
    required this.enabled,
    required this.saving,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && !saving;
    final isSaving = saving;
    final isLit = isEnabled || isSaving;

    final decoration = BoxDecoration(
      color: isLit ? EverloreTheme.void4 : EverloreTheme.void3,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: isLit
            ? EverloreTheme.goldDim
            : EverloreTheme.gold.withValues(alpha: 0.15),
        width: 1,
      ),
    );

    final textStyle = EverloreTheme.ui(
      size: 15,
      weight: FontWeight.w600,
      color: isLit
          ? EverloreTheme.goldGlow
          : EverloreTheme.ash.withValues(alpha: 0.60),
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isEnabled ? onTap : null,
        child: Container(
          key: const ValueKey('interests.continue'),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          decoration: decoration,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: isSaving
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const EverloreRing(
                      size: 16,
                      color: EverloreTheme.goldGlow,
                    ),
                    const SizedBox(width: 10),
                    Text(context.l10n.onboardingSaving, style: textStyle),
                  ],
                )
              : Text(context.l10n.onboardingContinue, style: textStyle),
        ),
      ),
    );
  }
}
