import 'package:flutter/material.dart';
import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/recap_data.dart';
import '../../../../shared/widgets/everlore_empty_state.dart';
import '../../../../shared/widgets/story_prose.dart';

/// "Story so far" — a memory-aware recap for re-entering a world. The scene
/// summary forms the prose spine; live open threads, bonds, and the current
/// place/time are layered on so the player can pick the thread back up.
class RecapView extends StatelessWidget {
  final RecapData data;

  const RecapView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (data.isEmpty) {
      return EverloreEmptyState(
        icon: Icons.auto_stories_rounded,
        eyebrow: l10n.tomeRecapEyebrow,
        title: l10n.tomeRecapBeginningTitle,
        message: l10n.tomeRecapBeginningMessage,
        accent: EverloreTheme.gold,
        compact: true,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        if ((data.where != null && data.where!.trim().isNotEmpty) ||
            (data.when != null && data.when!.trim().isNotEmpty))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (data.where != null && data.where!.trim().isNotEmpty)
                  _Pill(icon: Icons.place, label: data.where!),
                if (data.when != null && data.when!.trim().isNotEmpty)
                  _Pill(icon: Icons.wb_twilight, label: data.when!),
              ],
            ),
          ),
        if (data.spine != null && data.spine!.trim().isNotEmpty)
          _SpineCard(text: data.spine!, heading: l10n.tomeRecapCardHeading),
        if (data.openThreads.isNotEmpty) ...[
          const SizedBox(height: 20),
          _Label(icon: Icons.flag_outlined, text: l10n.tomeRecapStillHanging),
          const SizedBox(height: 10),
          for (final t in data.openThreads)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: EverloreTheme.gold.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t.text,
                      style: const TextStyle(
                        color: EverloreTheme.ash,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (data.bonds.isNotEmpty) ...[
          const SizedBox(height: 20),
          _Label(
            icon: Icons.favorite_border,
            text: l10n.tomeRecapWhereYouStand,
          ),
          const SizedBox(height: 10),
          for (final b in data.bonds)
            _BondLine(
              bond: b,
              trustLabel: l10n.tomeRecapTrustLabel,
              warmthLabel: l10n.tomeRecapWarmthLabel,
            ),
        ],
      ],
    );
  }
}

class _SpineCard extends StatelessWidget {
  final String text;
  final String heading;
  const _SpineCard({required this.text, required this.heading});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        // The Chronicle's hero art is barely dimmed at the top of the scroll,
        // which is exactly where this card sits. A translucent gold wash let
        // the brightest part of the illustration through the first paragraph.
        // Keep the warm top-left, but blend it into an opaque card so the
        // prose is read against the card and not against the artwork.
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(
              EverloreTheme.gold.withValues(alpha: 0.14),
              EverloreTheme.void2,
            ).withValues(alpha: 0.94),
            EverloreTheme.void2.withValues(alpha: 0.94),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories,
                color: EverloreTheme.gold,
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: EverloreTheme.gold.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // The recap quotes the narration verbatim, so it carries the same
          // `*action*` / `"speech"` markers the play surface renders as prose.
          // Rendered as plain text it showed the player literal asterisks.
          Text.rich(
            TextSpan(
              children: storyProseSpans(
                text,
                narrationStyle: const TextStyle(
                  color: EverloreTheme.parchment,
                  fontSize: 15,
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                ),
                dialogueStyle: const TextStyle(
                  color: EverloreTheme.parchment,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BondLine extends StatelessWidget {
  final RecapBond bond;
  final String trustLabel;
  final String warmthLabel;
  const _BondLine({
    required this.bond,
    required this.trustLabel,
    required this.warmthLabel,
  });

  @override
  Widget build(BuildContext context) {
    final m = bond.meters;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.person_outline, color: EverloreTheme.ash, size: 15),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      bond.name,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (m != null) ...[
                      _Spark(
                        label: trustLabel,
                        value: m.trust,
                        color: EverloreTheme.aether,
                      ),
                      _Spark(
                        label: warmthLabel,
                        value: m.affection,
                        color: EverloreTheme.rose,
                      ),
                    ],
                  ],
                ),
                if (bond.disposition != null &&
                    bond.disposition!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    bond.disposition!,
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 12,
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Spark extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _Spark({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Text(
        '$label $value',
        style: TextStyle(
          color: color.withValues(alpha: 0.85),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Label({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: EverloreTheme.ash.withValues(alpha: 0.8), size: 13),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: EverloreTheme.ash.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: EverloreTheme.void2.withValues(alpha: 0.58),
        border: Border.all(color: EverloreTheme.goldDim.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: EverloreTheme.gold),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
