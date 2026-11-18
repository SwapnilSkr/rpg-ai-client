import 'package:flutter/material.dart';

import '../../../app/theme/nexus_theme.dart';
import '../../../shared/widgets/loading_shimmer.dart';

/// Loading skeleton for the What's new page, shaped like the header and two cards.
class WhatsNewSkeleton extends StatelessWidget {
  const WhatsNewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        // Label skeleton
        const LoadingShimmer(width: 80, height: 12, radius: 4),
        const SizedBox(height: 12),
        // Title skeleton
        const LoadingShimmer(width: 240, height: 28, radius: 6),
        const SizedBox(height: 8),
        const LoadingShimmer(width: 170, height: 28, radius: 6),
        const SizedBox(height: 12),
        // Version / date skeleton
        const LoadingShimmer(width: 140, height: 14, radius: 4),
        const SizedBox(height: 24),
        // Two card skeletons
        _buildCardSkeleton(hasImage: true),
        const SizedBox(height: 14),
        _buildCardSkeleton(hasImage: false),
      ],
    );
  }

  Widget _buildCardSkeleton({required bool hasImage}) {
    return Container(
      decoration: BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasImage)
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: LoadingShimmer(
                width: double.infinity,
                height: double.infinity,
                radius: 0,
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingShimmer(width: 160, height: 18, radius: 4),
                SizedBox(height: 10),
                LoadingShimmer(width: double.infinity, height: 14, radius: 4),
                SizedBox(height: 6),
                LoadingShimmer(width: 220, height: 14, radius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
