import 'package:flutter/material.dart';
import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/relationship_ledger.dart';
import '../character_memory_screen.dart';
import '../../../../shared/widgets/everlore_empty_state.dart';
import '../../../../shared/widgets/everlore_network_image.dart';
import '../../../../shared/widgets/everlore_notice.dart';
import '../../../media/data/media_repository.dart';

/// Relationship Ledger: where each member of the cast stands toward the
/// player. Meters (trust/affection/fear/rivalry, 0-100) come straight from the
/// codex relationship ledger; "moments" are the narrative edges that moved them.
/// Tapping a character opens "what they remember about you".
class BondsView extends StatelessWidget {
  final String instanceId;
  final RelationshipLedger ledger;

  const BondsView({super.key, required this.instanceId, required this.ledger});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ledger.characters;
    if (entries.isEmpty) {
      return EverloreEmptyState(
        icon: Icons.favorite_border_rounded,
        eyebrow: l10n.tomeBondsEyebrow,
        title: l10n.tomeBondsFormingTitle,
        message: l10n.tomeBondsFormingMessage,
        accent: EverloreTheme.rose,
        compact: true,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: entries.length,
      itemBuilder: (context, i) => _BondCard(
        entry: entries[i],
        instanceId: instanceId,
        l10n: l10n,
        onMemories: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CharacterMemoryScreen(
                instanceId: instanceId,
                characterId: entries[i].id,
                characterName: entries[i].name,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BondCard extends StatelessWidget {
  final RelationshipEntry entry;
  final String instanceId;
  final AppLocalizations l10n;
  final VoidCallback onMemories;

  const _BondCard({
    required this.entry,
    required this.instanceId,
    required this.l10n,
    required this.onMemories,
  });

  @override
  Widget build(BuildContext context) {
    final m = entry.meters;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: EverloreTheme.void2,
        border: Border.all(color: EverloreTheme.white10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onMemories,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.portraitUrl != null &&
                        entry.portraitUrl!.trim().isNotEmpty) ...[
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: EverloreNetworkImage(
                            imageUrl: entry.portraitUrl!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.name,
                                  style: const TextStyle(
                                    color: EverloreTheme.parchment,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (MediaRepository.isMediaEnabledSession) ...[
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () async {
                                    try {
                                      await MediaRepository.instance
                                          .repaintCharacterPortrait(
                                            instanceId: instanceId,
                                            characterId: entry.id,
                                          );
                                      if (context.mounted) {
                                        showEverloreNotice(
                                          context,
                                          l10n.mediaTakingShape,
                                        );
                                      }
                                    } on MediaRestingException catch (e) {
                                      if (context.mounted) {
                                        showEverloreNotice(
                                          context,
                                          e.restingCopy,
                                        );
                                      }
                                    } catch (_) {}
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.auto_awesome_rounded,
                                          size: 12,
                                          color: EverloreTheme.goldGlow
                                              .withValues(alpha: 0.85),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          l10n.tomeBondsRepaint,
                                          style: EverloreTheme.ui(
                                            size: 11,
                                            color: EverloreTheme.goldGlow
                                                .withValues(alpha: 0.85),
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (entry.role != null &&
                              entry.role!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              entry.role!,
                              style: const TextStyle(
                                color: EverloreTheme.ash,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (entry.bondContext != null &&
                              entry.bondContext!.trim().isNotEmpty) ...[
                            const SizedBox(height: 7),
                            Text(
                              entry.bondContext!,
                              style: const TextStyle(
                                color: EverloreTheme.ash,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: EverloreTheme.ash,
                      size: 18,
                    ),
                  ],
                ),
                if (entry.disposition != null &&
                    entry.disposition!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    entry.disposition!,
                    style: const TextStyle(
                      color: EverloreTheme.parchment,
                      fontSize: 13,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (m != null) ...[
                  const SizedBox(height: 14),
                  _Meter(
                    label: l10n.playBondTrust,
                    value: m.trust,
                    color: EverloreTheme.aether,
                  ),
                  _Meter(
                    label: l10n.playBondAffection,
                    value: m.affection,
                    color: EverloreTheme.rose,
                  ),
                  _Meter(
                    label: l10n.playBondFear,
                    value: m.fear,
                    color: EverloreTheme.ember,
                  ),
                  _Meter(
                    label: l10n.playBondRivalry,
                    value: m.rivalry,
                    color: EverloreTheme.crimson,
                  ),
                ],
                if (entry.moments.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(color: EverloreTheme.white10, height: 1),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tomeBondsPassedBetween,
                    style: TextStyle(
                      color: EverloreTheme.ash.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final moment in entry.moments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: EverloreTheme.goldDim.withValues(
                                  alpha: 0.7,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              moment.label,
                              style: const TextStyle(
                                color: EverloreTheme.ash,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  final String label;
  final int value; // 0-100
  final Color color;

  const _Meter({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final fraction = (value.clamp(0, 100)) / 100.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: const TextStyle(color: EverloreTheme.ash, fontSize: 12),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(height: 6, color: EverloreTheme.void4),
                  FractionallySizedBox(
                    widthFactor: fraction,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color.withValues(alpha: 0.9),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
