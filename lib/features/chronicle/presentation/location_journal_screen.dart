import 'package:flutter/material.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/everlore_empty_state.dart';
import '../../../shared/widgets/page_skeletons.dart';
import '../data/chronicle_repository.dart';
import '../data/location_journal.dart';
import '../../../shared/text_format.dart';

/// "What happened here before?" — one place's recorded history, loaded on
/// demand. Events along the top as a faint timeline, then the memories the
/// place holds (highest-importance first, matching the server ordering).
class LocationJournalScreen extends StatefulWidget {
  final String instanceId;
  final String locationEntityId;
  final String placeName;

  const LocationJournalScreen({
    super.key,
    required this.instanceId,
    required this.locationEntityId,
    required this.placeName,
  });

  @override
  State<LocationJournalScreen> createState() => _LocationJournalScreenState();
}

class _LocationJournalScreenState extends State<LocationJournalScreen> {
  late Future<LocationJournal> _future;

  @override
  void initState() {
    super.initState();
    _future = ChronicleRepository.getLocationJournal(
      widget.instanceId,
      widget.locationEntityId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: EverloreTheme.void1,
      body: Column(
        children: [
          _Header(
            placeName: widget.placeName,
            subtitle: l10n.tomeLocationJournalSubtitle,
          ),
          Expanded(
            child: FutureBuilder<LocationJournal>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const ListRowSkeleton(
                    count: 6,
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 80),
                  );
                }
                if (snap.hasError || !snap.hasData) {
                  return _message(l10n, l10n.tomeLocationJournalError);
                }
                final journal = snap.data!;
                if (journal.events.isEmpty &&
                    journal.memories.isEmpty &&
                    journal.permanentFacts.isEmpty &&
                    journal.currentState.isEmpty) {
                  return _message(l10n, l10n.tomeLocationJournalEmpty);
                }
                return _JournalBody(journal: journal, l10n: l10n);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(AppLocalizations l10n, String text) => EverloreEmptyState(
    icon: Icons.place_outlined,
    eyebrow: l10n.tomeLocationJournalEyebrow,
    title: l10n.tomeLocationJournalEmptyTitle,
    message: text,
    accent: EverloreTheme.aether,
    compact: true,
    artAsset: 'assets/art/chronicle-keeper.webp',
  );
}

class _Header extends StatelessWidget {
  final String placeName;
  final String subtitle;
  const _Header({required this.placeName, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: EverloreTheme.void0,
        border: Border(bottom: BorderSide(color: EverloreTheme.white10)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 16, 14),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: EverloreTheme.ash,
                  size: 18,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Icon(Icons.place, color: EverloreTheme.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      placeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: EverloreTheme.ash.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JournalBody extends StatelessWidget {
  final LocationJournal journal;
  final AppLocalizations l10n;
  const _JournalBody({required this.journal, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        if (journal.permanentFacts.isNotEmpty) ...[
          _SectionLabel(
            icon: Icons.menu_book,
            label: l10n.tomeLocationFactsHeading,
          ),
          const SizedBox(height: 12),
          for (final f in journal.permanentFacts)
            _CanonTile(
              text: f,
              icon: Icons.brightness_1,
              accent: EverloreTheme.gold,
            ),
          const SizedBox(height: 24),
        ],
        if (journal.currentState.isNotEmpty) ...[
          _SectionLabel(
            icon: Icons.change_history,
            label: l10n.tomeLocationCurrentStateHeading,
          ),
          const SizedBox(height: 12),
          for (final s in journal.currentState)
            _CanonTile(
              text: s,
              icon: Icons.circle,
              accent: EverloreTheme.aether,
            ),
          const SizedBox(height: 24),
        ],
        if (journal.memories.isNotEmpty) ...[
          _SectionLabel(
            icon: Icons.bookmark,
            label: l10n.tomeLocationMemoriesHeading,
          ),
          const SizedBox(height: 12),
          for (final m in journal.memories) _MemoryTile(memory: m),
          const SizedBox(height: 24),
        ],
        if (journal.events.isNotEmpty) ...[
          _SectionLabel(
            icon: Icons.timeline,
            label: l10n.tomeLocationMomentsHeading,
          ),
          const SizedBox(height: 12),
          for (final e in journal.events) _EventTile(event: e),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: EverloreTheme.ash.withValues(alpha: 0.8), size: 13),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: EverloreTheme.ash.withValues(alpha: 0.8),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _CanonTile extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color accent;
  const _CanonTile({
    required this.text,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Icon(icon, size: 7, color: accent.withValues(alpha: 0.85)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: EverloreTheme.parchment,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final LocationMemoryEntry memory;
  const _MemoryTile({required this.memory});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: EverloreTheme.void2,
        border: Border.all(color: EverloreTheme.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            memory.text,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (memory.emotionalValence != null &&
              memory.emotionalValence!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              memory.emotionalValence!.toLowerCase(),
              style: TextStyle(
                color: EverloreTheme.gold.withValues(alpha: 0.7),
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final LocationEventEntry event;
  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final isMilestone =
        event.milestone != null && event.milestone!.trim().isNotEmpty;
    final hasPreview =
        event.preview != null && event.preview!.trim().isNotEmpty;
    final kind = sceneMomentLabel(event.sceneTag, event.type, l10n: context.l10n);
    final timeLabel = event.anchor?.eventTimeLabel;

    // Lead with what actually happened (player's beat → narration snippet →
    // milestone), and demote the generic type/time to a small caption so the
    // timeline reads with substance instead of a column of "Dialogue".
    final mainLine = isMilestone
        ? event.milestone!
        : (hasPreview ? event.preview! : kind);
    final captionParts = <String>[
      if (!isMilestone && hasPreview) kind,
      if (timeLabel != null && timeLabel.isNotEmpty) timeLabel,
    ];
    final caption = captionParts.isEmpty ? null : captionParts.join('  ·  ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: isMilestone ? 1 : 5),
            child: Icon(
              isMilestone ? Icons.auto_awesome : Icons.circle,
              size: isMilestone ? 13 : 6,
              color: isMilestone
                  ? EverloreTheme.gold
                  : EverloreTheme.ash.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mainLine,
                  style: TextStyle(
                    color: (isMilestone || hasPreview)
                        ? EverloreTheme.parchment
                        : EverloreTheme.ash,
                    fontSize: 14,
                    fontWeight: isMilestone
                        ? FontWeight.w600
                        : FontWeight.normal,
                    height: 1.45,
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    caption,
                    style: TextStyle(
                      color: EverloreTheme.ash.withValues(alpha: 0.7),
                      fontSize: 11,
                      letterSpacing: 0.3,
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
