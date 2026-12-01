import 'package:flutter/material.dart';

import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../shared/story_language.dart';
import '../../../../shared/widgets/everlore_ring.dart';

/// The one quiet line offered in a phone's own language above the composer.
///
/// Prompts the player if they prefer playing in their device's language.
/// Uses [StoryLanguageOfferText] for authored localized phrasing.
class LanguageOfferLine extends StatelessWidget {
  final StoryLanguage? offer;
  final StoryLanguageOfferText? offerText;
  final bool isSwitching;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const LanguageOfferLine({
    super.key,
    required this.offer,
    this.offerText,
    this.isSwitching = false,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final curOffer = offer;
    if (curOffer == null) return const SizedBox.shrink();
    final texts = offerText ?? storyLanguageOfferText(curOffer.code);
    if (texts == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = (constraints.maxWidth - 32).clamp(
          0.0,
          double.infinity,
        );
        return Semantics(
          container: true,
          label: context.l10n.playLanguageOfferSemantics,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: availableWidth),
                  child: Text(
                    texts.question,
                    style: EverloreTheme.aiText.copyWith(
                      fontSize: 14,
                      height: 1.35,
                      color: EverloreTheme.parchment,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _OfferButton(
                      label: texts.accept,
                      isPrimary: true,
                      isSwitching: isSwitching,
                      onTap: isSwitching ? null : onAccept,
                    ),
                    const SizedBox(width: 4),
                    _OfferButton(
                      label: texts.decline,
                      isPrimary: false,
                      isSwitching: false,
                      onTap: isSwitching ? null : onDecline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OfferButton extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final bool isSwitching;
  final VoidCallback? onTap;

  const _OfferButton({
    required this.label,
    required this.isPrimary,
    required this.isSwitching,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSwitching) ...[
          const EverloreRing(
            size: 14,
            color: EverloreTheme.gold,
            delay: Duration.zero,
          ),
          const SizedBox(width: 6),
        ],
        ExcludeSemantics(
          child: Text(
            label,
            style: EverloreTheme.ui(
              size: 13,
              weight: isPrimary ? FontWeight.w600 : FontWeight.w500,
              color: isPrimary
                  ? (enabled || isSwitching
                      ? EverloreTheme.gold
                      : EverloreTheme.goldDim.withValues(alpha: 0.5))
                  : (enabled
                      ? EverloreTheme.ash
                      : EverloreTheme.ash.withValues(alpha: 0.4)),
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled && !isSwitching,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44.0, minWidth: 44.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated container that handles the fade and size transition when the offer
/// appears or leaves.
class LanguageOfferSlot extends StatelessWidget {
  final StoryLanguage? offer;
  final bool isSwitching;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const LanguageOfferSlot({
    super.key,
    required this.offer,
    this.isSwitching = false,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: offer != null
          ? LanguageOfferLine(
              key: ValueKey(offer!.code),
              offer: offer,
              isSwitching: isSwitching,
              onAccept: onAccept,
              onDecline: onDecline,
            )
          : const SizedBox.shrink(key: ValueKey('empty_language_offer')),
    );
  }
}
