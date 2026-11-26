import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme/nexus_theme.dart';
import '../core/onboarding/interest_tiles.dart';
import '../shared/widgets/neu.dart';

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

/// "What pulls you in": up to five of twelve tiles. Plain and working; the
/// look is a later pass.
///
/// It is built to sit in the answer panel with a bounded height: the panel
/// hands it what is left under Noa's bubble, and the grid picks the layout
/// that fits ([planInterestGrid]).
class OnboardingInterestsStep extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: picks,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final grid = _Grid(
            picks: picks,
            onToggle: saving ? (_) {} : onToggle,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                label: '${picks.count} of ${InterestPicks.max} picked',
                child: ExcludeSemantics(
                  child: Text(
                    '${picks.count} of ${InterestPicks.max}',
                    textAlign: TextAlign.center,
                    style: EverloreTheme.ui(
                      size: 13,
                      weight: FontWeight.w500,
                      color: EverloreTheme.ash,
                      spacing: 0.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (constraints.hasBoundedHeight) Flexible(child: grid) else grid,
              const SizedBox(height: 10),
              NeuButton(
                label: 'Continue',
                loading: saving,
                onTap: picks.count >= 1 && !saving ? onContinue : null,
              ),
              const SizedBox(height: 2),
              TextButton(
                onPressed: saving ? null : onSurprise,
                style: TextButton.styleFrom(
                  foregroundColor: EverloreTheme.ash,
                  minimumSize: const Size.fromHeight(44),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                ),
                child: Text(
                  'Surprise me',
                  style: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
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
  final VoidCallback onTap;
  const _Tile({
    required this.tile,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: tile.label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                tile.asset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: EverloreTheme.void3),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 3,
                  ),
                  color: Colors.black.withValues(alpha: 0.62),
                  child: Text(
                    tile.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: EverloreTheme.ui(
                      size: 12,
                      weight: FontWeight.w600,
                      color: EverloreTheme.parchment,
                    ).copyWith(height: 1.15),
                  ),
                ),
              ),
              if (selected)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: EverloreTheme.gold,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
