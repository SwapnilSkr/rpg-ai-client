import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/nexus_theme.dart';
import '../core/l10n/l10n.dart';
import '../core/onboarding/interests_store.dart';
import '../core/onboarding/onboarding_flow.dart';
import '../core/onboarding/pick_reveal.dart';
import '../shared/models/explore_genre.dart';
import '../shared/models/world_template.dart';
import '../shared/widgets/everlore_network_image.dart';
import 'onboarding_dealt_card.dart';

/// The final onboarding step: 4 starter story cards to choose from.
///
/// Tap a card -> gold outline, Noa smiles and acknowledges, then starts that
/// story. "Show me others" swaps the 4 cards until exhausted. A failed load
/// falls back cleanly to Explore.
class OnboardingPickStep extends StatefulWidget {
  final StarterChoices choices;

  /// When the dealt cards turn over; owned by the screen.
  final PickReveal reveal;
  final ValueChanged<WorldTemplate> onPick;
  final String? selectedCardId;
  final VoidCallback? onFailed;

  const OnboardingPickStep({
    super.key,
    required this.choices,
    required this.reveal,
    required this.onPick,
    this.selectedCardId,
    this.onFailed,
  });

  @override
  State<OnboardingPickStep> createState() => _OnboardingPickStepState();
}

class _OnboardingPickStepState extends State<OnboardingPickStep>
    with TickerProviderStateMixin {
  bool _handledFailed = false;
  final Set<String> _precachedUrls = {};

  @visibleForTesting
  Set<String> get precachedUrls => _precachedUrls;

  late final AnimationController _dealController;
  late final List<Animation<double>> _dealAnimations;

  late final AnimationController _flipController;
  late final Animation<double> _flipCurve;

  @override
  void initState() {
    super.initState();
    _initAnimations();

    widget.choices.addListener(_onChoicesChanged);
    widget.reveal.addListener(_onRevealChanged);

    if (widget.choices.failed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleFailed());
    }

    if (widget.reveal.phase == PickPhase.revealed) {
      _dealController.value = 1.0;
      _flipController.value = 1.0;
    } else {
      _dealController.forward();
    }
  }

  void _initAnimations() {
    // Deal: 4 cards fly in staggered by 120 ms, 560 ms duration, starting at 300 ms.
    // Total duration: 300 + 3 * 120 + 560 = 1220 ms.
    _dealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1220),
    );
    _dealAnimations = List.generate(4, (i) {
      final start = (300.0 + i * 120.0) / 1220.0;
      final end = (300.0 + i * 120.0 + 560.0) / 1220.0;
      return CurvedAnimation(
        parent: _dealController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });

    // Flip: Y-axis flip over 680 ms, Cubic(0.3, 0.7, 0.2, 1.0).
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
    _flipCurve = CurvedAnimation(
      parent: _flipController,
      curve: const Cubic(0.3, 0.7, 0.2, 1.0),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.choices.failed) {
      _precacheFaces();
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
      } else if (!widget.choices.failed) {
        _precacheFaces();
      }
    }
    if (oldWidget.reveal != widget.reveal) {
      oldWidget.reveal.removeListener(_onRevealChanged);
      widget.reveal.addListener(_onRevealChanged);
      if (widget.reveal.phase == PickPhase.revealed &&
          _flipController.status == AnimationStatus.dismissed) {
        _onRevealChanged();
      }
    }
  }

  @override
  void dispose() {
    widget.choices.removeListener(_onChoicesChanged);
    widget.reveal.removeListener(_onRevealChanged);
    _dealController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  void _onChoicesChanged() {
    if (widget.choices.failed && mounted && !_handledFailed) {
      _handledFailed = true;
      _handleFailed();
    } else {
      if (!widget.choices.failed) {
        _precacheFaces();
      }
      setState(() {});
    }
  }

  void _precacheFaces() {
    if (!mounted) return;
    for (final card in widget.choices.cards) {
      final url = card.imageThumbUrl.isNotEmpty
          ? card.imageThumbUrl
          : card.imageUrl;
      if (url.isNotEmpty && _precachedUrls.add(url)) {
        precacheImage(
          CachedNetworkImageProvider(url),
          context,
        ).catchError((Object _) {});
      }
    }
  }

  void _onRevealChanged() {
    if (!mounted) return;
    final phase = widget.reveal.phase;
    if (phase == PickPhase.revealed) {
      final disableAnimations =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (disableAnimations) {
        _flipController.value = 1.0;
        setState(() {});
      } else {
        if (_flipController.status == AnimationStatus.dismissed) {
          _flipController.forward().then((_) {
            if (mounted) setState(() {});
          });
        }
      }
    } else if (phase == PickPhase.dealing) {
      // Re-entry: restart deal from the start
      _flipController.reset();
      final disableAnimations =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (disableAnimations) {
        _dealController.value = 1.0;
      } else {
        _dealController.forward(from: 0.0);
      }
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
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final isRevealed = widget.reveal.phase == PickPhase.revealed;

    Widget content;
    if (disableAnimations) {
      // Reduced motion: no deal or flip; backs appear in place; at revealed
      // the fronts cross-fade in over 220 ms.
      content = AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: isRevealed
            ? _buildFrontsGrid(
                choices.cards,
                disableAnimations: true,
                key: ValueKey(
                  'revealed_${choices.cards.map((c) => c.id).join(',')}',
                ),
              )
            : _buildBacksGrid(
                disableAnimations: true,
                key: const ValueKey('backs_reduced_motion'),
              ),
      );
    } else {
      if (_flipController.isCompleted) {
        // Once flip is done, "Show me others" cross-fades the new set in 220 ms.
        content = AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _buildFrontsGrid(
            choices.cards,
            disableAnimations: false,
            key: ValueKey(choices.cards.map((c) => c.id).join(',')),
          ),
        );
      } else {
        content = _buildDealAndFlipGrid(choices.cards);
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        if (!choices.exhausted) ...[
          const SizedBox(height: 8),
          Center(
            child: Opacity(
              opacity: isRevealed ? 1.0 : 0.35,
              child: TextButton(
                onPressed: (isRevealed && !choices.loading)
                    ? () => choices.showOthers()
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: EverloreTheme.ash,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                ),
                child: Text(
                  context.l10n.onboardingPickShowOthers,
                  style: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBacksGrid({required bool disableAnimations, Key? key}) {
    return GridView.builder(
      key: key,
      // A grid adds the screen's safe-area insets as padding by default; it sits
      // inside the answer panel, not at a screen edge.
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 170 / 158,
      ),
      itemCount: 4,
      itemBuilder: (context, index) =>
          OnboardingDealtCard(key: ValueKey('starter.dealt.card.$index')),
    );
  }

  Widget _buildFrontsGrid(
    List<WorldTemplate> cards, {
    required bool disableAnimations,
    Key? key,
  }) {
    return GridView.builder(
      key: key,
      // A grid adds the screen's safe-area insets as padding by default; it sits
      // inside the answer panel, not at a screen edge.
      padding: EdgeInsets.zero,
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

  Widget _buildDealAndFlipGrid(List<WorldTemplate> cards) {
    return GridView.builder(
      // A grid adds the screen's safe-area insets as padding by default; it sits
      // inside the answer panel, not at a screen edge.
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 170 / 158,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => _buildDealAndFlipSlot(index, cards),
    );
  }

  Widget _buildDealAndFlipSlot(int index, List<WorldTemplate> cards) {
    return AnimatedBuilder(
      animation: Listenable.merge([_dealController, _flipController]),
      builder: (context, _) {
        final dealT = _dealAnimations[index].value;
        final col = index % 2;
        final dealRotation =
            (col == 0 ? -9.0 : 9.0) * math.pi / 180.0 * (1.0 - dealT);
        final dealScale = 0.55 + 0.45 * dealT;
        final dealOpacity = dealT.clamp(0.0, 1.0);
        // Each card leaves Noa's pointing hand, which is above the grid's
        // top-left corner on this step, so the right column travels further.
        final row = index ~/ 2;
        final dx = (col == 0 ? -20.0 : -196.0) * (1.0 - dealT);
        final dy = (row == 0 ? -130.0 : -296.0) * (1.0 - dealT);

        final flipV = _flipCurve.value;
        final flipAngle = flipV * math.pi;

        Widget cardContent;
        if (flipAngle < math.pi / 2.0) {
          cardContent = Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateY(flipAngle),
            child: OnboardingDealtCard(
              key: ValueKey('starter.dealt.card.$index'),
            ),
          );
        } else {
          final card = index < cards.length ? cards[index] : null;
          if (card != null) {
            final isSelected = widget.selectedCardId == card.id;
            final canTap = _flipController.isCompleted;
            cardContent = Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateY(flipAngle - math.pi),
              child: _StarterCard(
                key: ValueKey('starter.card.${card.id}'),
                card: card,
                isSelected: isSelected,
                onTap: canTap ? () => widget.onPick(card) : () {},
              ),
            );
          } else {
            cardContent = const SizedBox.shrink();
          }
        }

        return Opacity(
          opacity: dealOpacity,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.rotate(
              angle: dealRotation,
              child: Transform.scale(scale: dealScale, child: cardContent),
            ),
          ),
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
    final genre = card.genre?.trim() ?? '';
    final shelf = ExploreGenre(key: genre, label: genre).labelIn(context.l10n);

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
                      colors: [Colors.transparent, Color(0xE0000000)],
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
