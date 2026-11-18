import 'package:flutter/material.dart';
import '../../app/theme/nexus_theme.dart';
import 'loading_shimmer.dart';

/// Shimmering placeholders shaped like incoming page content.
///
/// Kept inside real page chrome (header, tabs, search bar stay visible)
/// while first-load data arrives.

/// Grid of cover card skeletons (for Explore, group discovery, etc.)
class CoverGridSkeleton extends StatelessWidget {
  final int count;
  final int crossAxisCount;
  final double aspect;
  final EdgeInsetsGeometry padding;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const CoverGridSkeleton({
    super.key,
    this.count = 6,
    this.crossAxisCount = 2,
    this.aspect = 2 / 3,
    this.padding = const EdgeInsets.all(16),
    this.mainAxisSpacing = 12,
    this.crossAxisSpacing = 12,
    this.shrinkWrap = false,
    this.physics,
  });

  const factory CoverGridSkeleton.sliver({
    Key? key,
    int count,
    int crossAxisCount,
    double aspect,
    EdgeInsetsGeometry padding,
    double mainAxisSpacing,
    double crossAxisSpacing,
  }) = SliverCoverGridSkeleton;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: physics,
      shrinkWrap: shrinkWrap,
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspect,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
      ),
      itemCount: count,
      itemBuilder: (context, index) => const LoadingShimmer(
        width: double.infinity,
        height: double.infinity,
        radius: 16,
      ),
    );
  }
}

/// Sliver grid version of [CoverGridSkeleton] for [CustomScrollView].
class SliverCoverGridSkeleton extends CoverGridSkeleton {
  const SliverCoverGridSkeleton({
    super.key,
    super.count,
    super.crossAxisCount,
    super.aspect,
    super.padding,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: aspect,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => const LoadingShimmer(
            width: double.infinity,
            height: double.infinity,
            radius: 16,
          ),
          childCount: count,
        ),
      ),
    );
  }
}

/// List of rows with leading image and two lines of text.
class ListRowSkeleton extends StatelessWidget {
  final int count;
  final bool leadingSquare;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const ListRowSkeleton({
    super.key,
    this.count = 6,
    this.leadingSquare = true,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 24),
    this.shrinkWrap = false,
    this.physics,
  });

  const factory ListRowSkeleton.sliver({
    Key? key,
    int count,
    bool leadingSquare,
    EdgeInsetsGeometry padding,
  }) = SliverListRowSkeleton;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: physics,
      shrinkWrap: shrinkWrap,
      padding: padding,
      itemCount: count,
      itemBuilder: (context, index) => ListRowItemSkeleton(
        leadingSquare: leadingSquare,
      ),
    );
  }
}

/// Sliver list version of [ListRowSkeleton] for [CustomScrollView].
class SliverListRowSkeleton extends ListRowSkeleton {
  const SliverListRowSkeleton({
    super.key,
    super.count,
    super.leadingSquare,
    super.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => ListRowItemSkeleton(
            leadingSquare: leadingSquare,
          ),
          childCount: count,
        ),
      ),
    );
  }
}

/// Single row item with a leading image placeholder and two lines of text.
class ListRowItemSkeleton extends StatelessWidget {
  final bool leadingSquare;

  const ListRowItemSkeleton({
    super.key,
    this.leadingSquare = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          LoadingShimmer(
            width: 52,
            height: 52,
            radius: leadingSquare ? 12 : 26,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingShimmer(
                  width: 150,
                  height: 14,
                  radius: 4,
                ),
                SizedBox(height: 8),
                LoadingShimmer(
                  width: double.infinity,
                  height: 12,
                  radius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton for a world detail page: hero image block, title line,
/// two lines of text, and a pinned bottom button block.
class DetailHeroSkeleton extends StatelessWidget {
  final bool showBack;
  final VoidCallback? onBack;

  const DetailHeroSkeleton({
    super.key,
    this.showBack = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        Column(
          children: [
            const Expanded(
              child: SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoadingShimmer(
                      width: double.infinity,
                      height: 260,
                      radius: 0,
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LoadingShimmer(width: 200, height: 26, radius: 6),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              LoadingShimmer(width: 80, height: 22, radius: 11),
                              SizedBox(width: 8),
                              LoadingShimmer(width: 70, height: 22, radius: 11),
                            ],
                          ),
                          SizedBox(height: 20),
                          LoadingShimmer(
                            width: double.infinity,
                            height: 14,
                            radius: 4,
                          ),
                          SizedBox(height: 8),
                          LoadingShimmer(width: 220, height: 14, radius: 4),
                          SizedBox(height: 24),
                          LoadingShimmer(width: 140, height: 12, radius: 3),
                          SizedBox(height: 12),
                          LoadingShimmer(
                            width: double.infinity,
                            height: 13,
                            radius: 4,
                          ),
                          SizedBox(height: 8),
                          LoadingShimmer(width: 180, height: 13, radius: 4),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: LoadingShimmer(
                  width: double.infinity,
                  height: 52,
                  radius: 14,
                ),
              ),
            ),
          ],
        ),
        if (showBack)
          Positioned(
            top: topPadding + 4,
            left: 8,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: EverloreTheme.parchment,
                size: 18,
              ),
              onPressed: onBack ??
                  () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
            ),
          ),
      ],
    );
  }
}

/// Skeletons shaped like billing/membership cards.
class BillingCardsSkeleton extends StatelessWidget {
  final int count;
  final EdgeInsetsGeometry padding;

  const BillingCardsSkeleton({
    super.key,
    this.count = 3,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 32),
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding,
      children: [
        // Ink balance card placeholder
        Container(
          height: 80,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: EverloreTheme.void2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: EverloreTheme.goldDim.withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            children: [
              LoadingShimmer(width: 44, height: 44, radius: 22),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LoadingShimmer(width: 80, height: 12, radius: 4),
                    SizedBox(height: 6),
                    LoadingShimmer(width: 120, height: 18, radius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Section header placeholder
        const LoadingShimmer(width: 120, height: 12, radius: 3),
        const SizedBox(height: 14),
        // Cards
        for (var i = 0; i < count; i++) ...[
          Container(
            height: 72,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: EverloreTheme.void2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: EverloreTheme.goldDim.withValues(alpha: 0.2),
              ),
            ),
            child: const Row(
              children: [
                LoadingShimmer(width: 36, height: 36, radius: 10),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoadingShimmer(width: 110, height: 14, radius: 4),
                      SizedBox(height: 6),
                      LoadingShimmer(width: 170, height: 11, radius: 4),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                LoadingShimmer(width: 48, height: 18, radius: 4),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Helper that fades in content over ~250 ms when replacing a skeleton.
class CrossFadeIn extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const CrossFadeIn({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  State<CrossFadeIn> createState() => _CrossFadeInState();
}

class _CrossFadeInState extends State<CrossFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: widget.child,
    );
  }
}

/// Helper widget that crossfades smoothly between a skeleton and content.
class SkeletonCrossFade extends StatelessWidget {
  final bool loading;
  final Widget skeleton;
  final Widget child;
  final Duration duration;

  const SkeletonCrossFade({
    super.key,
    required this.loading,
    required this.skeleton,
    required this.child,
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return loading ? skeleton : child;
    }
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: loading
          ? KeyedSubtree(key: const ValueKey('skeleton'), child: skeleton)
          : KeyedSubtree(key: const ValueKey('content'), child: child),
    );
  }
}
