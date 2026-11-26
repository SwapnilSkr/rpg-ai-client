import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/nexus_theme.dart';
import '../core/onboarding/interests_store.dart';
import '../core/onboarding/onboarding_flow.dart';
import '../shared/models/world_template.dart';
import '../shared/widgets/everlore_network_image.dart';
import '../shared/widgets/loading_shimmer.dart';

/// The final onboarding step: 4 starter story cards to choose from.
///
/// Tap a card → gold outline, Noa smiles and acknowledges, then starts that
/// story. "Show me others" swaps the 4 cards until exhausted. A failed load
/// falls back cleanly to Explore.
class OnboardingPickStep extends StatefulWidget {
  final StarterChoices choices;
  final ValueChanged<WorldTemplate> onPick;
  final String? selectedCardId;
  final VoidCallback? onFailed;

  const OnboardingPickStep({
    super.key,
    required this.choices,
    required this.onPick,
    this.selectedCardId,
    this.onFailed,
  });

  @override
  State<OnboardingPickStep> createState() => _OnboardingPickStepState();
}

class _OnboardingPickStepState extends State<OnboardingPickStep> {
  bool _handledFailed = false;

  @override
  void initState() {
    super.initState();
    widget.choices.addListener(_onChoicesChanged);
    if (widget.choices.failed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleFailed());
    }
  }

  @override
  void didUpdateWidget(OnboardingPickStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.choices != widget.choices) {
      oldWidget.choices.removeListener(_onChoicesChanged);
      widget.choices.addListener(_onChoicesChanged);
      if (widget.choices.failed && !_handledFailed) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _handleFailed());
      }
    }
  }

  @override
  void dispose() {
    widget.choices.removeListener(_onChoicesChanged);
    super.dispose();
  }

  void _onChoicesChanged() {
    if (widget.choices.failed && mounted && !_handledFailed) {
      _handledFailed = true;
      _handleFailed();
    } else {
      setState(() {});
    }
  }

  Future<void> _handleFailed() async {
    if (widget.onFailed != null) {
      widget.onFailed!();
      return;
    }
    await InterestsStore.markFlowDone();
    if (mounted) {
      context.go('/discover');
    }
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.choices;
    final isLoading = choices.loading && choices.cards.isEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: isLoading
              ? _buildSkeletonGrid()
              : _buildCardsGrid(choices.cards),
        ),
        if (!choices.exhausted && !isLoading && choices.cards.isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: choices.loading ? null : () => choices.showOthers(),
              style: TextButton.styleFrom(
                foregroundColor: EverloreTheme.ash,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
              ),
              child: Text(
                'Show me others',
                style: EverloreTheme.ui(
                  size: 14,
                  color: EverloreTheme.ash,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSkeletonGrid() {
    return GridView.builder(
      // A grid adds the screen's safe-area insets as padding by default; it sits
      // inside the answer panel, not at a screen edge.
      padding: EdgeInsets.zero,
      key: const ValueKey('starter.cards.skeleton'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 170 / 158,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          color: EverloreTheme.void2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EverloreTheme.void4, width: 1),
        ),
        child: const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          child: LoadingShimmer(
            width: double.infinity,
            height: double.infinity,
            radius: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildCardsGrid(List<WorldTemplate> cards) {
    return GridView.builder(
      // A grid adds the screen's safe-area insets as padding by default; it sits
      // inside the answer panel, not at a screen edge.
      padding: EdgeInsets.zero,
      key: ValueKey(cards.map((c) => c.id).join(',')),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 170 / 158,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        final isSelected = widget.selectedCardId == card.id;
        return _StarterCard(
          key: ValueKey('starter.card.${card.id}'),
          card: card,
          isSelected: isSelected,
          onTap: () => widget.onPick(card),
        );
      },
    );
  }
}

class _StarterCard extends StatelessWidget {
  final WorldTemplate card;
  final bool isSelected;
  final VoidCallback onTap;

  const _StarterCard({
    super.key,
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasCover = card.imageUrl.isNotEmpty || card.imageThumbUrl.isNotEmpty;
    final shelf = card.genre?.trim() ?? '';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? EverloreTheme.gold : EverloreTheme.void4,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: EverloreTheme.gold.withValues(alpha: 0.35),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 10 : 11),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasCover)
                EverloreNetworkImage(
                  imageUrl: card.imageUrl,
                  thumbUrl: card.imageThumbUrl,
                  fit: BoxFit.cover,
                  errorWidget: const ColoredBox(color: EverloreTheme.void3),
                  semanticLabel: card.title,
                )
              else
                const ColoredBox(color: EverloreTheme.void3),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 28, 10, 9),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0xE0000000),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EverloreTheme.ui(
                          color: EverloreTheme.parchment,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                      if (card.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          card.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EverloreTheme.aiText.copyWith(
                            color: const Color(0xFFCFC6B8),
                            fontSize: 12,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (shelf.isNotEmpty)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      shelf.toUpperCase(),
                      style: EverloreTheme.ui(
                        color: EverloreTheme.gold,
                        size: 9.5,
                        spacing: 1.0,
                        weight: FontWeight.w600,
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
