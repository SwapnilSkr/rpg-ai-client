import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/calendar_data.dart';
import '../../state/chronicle_cubit.dart';
import '../../../../shared/widgets/everlore_empty_state.dart';
import '../../../../shared/text_format.dart';

/// The Almanac: surfaces the story-time backend (calendars, timeline branches,
/// the current in-world cursor) that the engine has always tracked but the
/// player never saw. Read-only except for switching the active timeline.
class AlmanacView extends StatelessWidget {
  final CalendarData data;

  const AlmanacView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final calendar = data.primaryCalendar;
    final groups = _groupByDate(
      data.events,
      calendar,
      l10n.tomeAlmanacUnrecordedTime,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        _CurrentTimeCard(
          anchor: data.currentAnchor,
          calendar: calendar,
          l10n: l10n,
        ),
        if (data.timelines.length > 1) ...[
          const SizedBox(height: 20),
          _TimelineSwitcher(timelines: data.timelines, l10n: l10n),
        ],
        const SizedBox(height: 20),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: EverloreEmptyState(
              icon: Icons.event_note_outlined,
              eyebrow: l10n.tomeAlmanacEyebrow,
              title: l10n.tomeAlmanacNoDaysTitle,
              message: l10n.tomeAlmanacNoDaysMessage,
              accent: EverloreTheme.gold,
              compact: true,
            ),
          )
        else
          for (final group in groups) _DateSection(group: group, l10n: l10n),
      ],
    );
  }

  List<_DateGroup> _groupByDate(
    List<CalendarEvent> events,
    StoryCalendar? calendar,
    String unrecordedFallback,
  ) {
    final ordered = [...events]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    final groups = <_DateGroup>[];
    for (final e in ordered) {
      final label =
          calendar?.formatDate(e.anchor?.storyDate) ??
          (e.anchor?.eventTimeLabel ?? unrecordedFallback);
      if (groups.isNotEmpty && groups.last.label == label) {
        groups.last.events.add(e);
      } else {
        groups.add(_DateGroup(label: label, events: [e]));
      }
    }
    return groups;
  }
}

class _DateGroup {
  final String label;
  final List<CalendarEvent> events;
  _DateGroup({required this.label, required this.events});
}

class _CurrentTimeCard extends StatelessWidget {
  final TimeAnchor? anchor;
  final StoryCalendar? calendar;
  final AppLocalizations l10n;

  const _CurrentTimeCard({
    required this.anchor,
    required this.calendar,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        calendar?.formatDate(anchor?.storyDate) ?? l10n.tomeAlmanacUnrecordedTime;
    final subLabel = anchor?.eventTimeLabel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        // A 0.12-alpha gold is 88% TRANSPARENT, not a 12% tint over the card:
        // the keeper artwork came straight through the top half of this card
        // and swallowed the date under it. Blend the tint into an opaque base
        // so the gradient reads as warmth rather than as a window.
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(
              EverloreTheme.gold.withValues(alpha: 0.12),
              EverloreTheme.void2,
            ),
            EverloreTheme.void2,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: EverloreTheme.goldDim.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.wb_twilight,
                color: EverloreTheme.gold,
                size: 16,
              ),
              const SizedBox(width: 6),
              // Wide letter-spacing plus a large system text size pushed this
              // label past the card on a 320pt phone.
              Expanded(
                child: Text(
                  l10n.tomeAlmanacPresentMoment,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: EverloreTheme.gold.withValues(alpha: 0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dateLabel,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          if (subLabel != null && subLabel.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subLabel,
              style: const TextStyle(
                color: EverloreTheme.ash,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
          if (calendar != null) ...[
            const SizedBox(height: 12),
            Text(
              calendar!.name,
              style: TextStyle(
                color: EverloreTheme.ash.withValues(alpha: 0.7),
                fontSize: 11,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineSwitcher extends StatelessWidget {
  final List<TimelineBranch> timelines;
  final AppLocalizations l10n;

  const _TimelineSwitcher({required this.timelines, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.call_split, color: EverloreTheme.ash, size: 14),
            const SizedBox(width: 6),
            Text(
              l10n.tomeAlmanacRealities,
              style: TextStyle(
                color: EverloreTheme.ash.withValues(alpha: 0.8),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in timelines)
              _TimelineChip(
                branch: t,
                onTap: t.isActive ? null : () => _confirmSwitch(context, t),
              ),
          ],
        ),
      ],
    );
  }

  void _confirmSwitch(BuildContext context, TimelineBranch branch) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EverloreTheme.void2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: EverloreTheme.goldDim.withValues(alpha: 0.3)),
        ),
        title: Text(
          l10n.tomeAlmanacSwitchTitle,
          style: const TextStyle(color: EverloreTheme.parchment, fontSize: 18),
        ),
        content: Text(
          l10n.tomeAlmanacSwitchBody(branch.name),
          style: const TextStyle(
            color: EverloreTheme.ash,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.tomeAlmanacSwitchStay,
              style: const TextStyle(color: EverloreTheme.ash),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ChronicleCubit>().setActiveTimeline(
                branch.timelineId,
              );
            },
            child: Text(
              l10n.tomeAlmanacSwitchConfirm,
              style: const TextStyle(color: EverloreTheme.gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineChip extends StatelessWidget {
  final TimelineBranch branch;
  final VoidCallback? onTap;

  const _TimelineChip({required this.branch, this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = branch.isActive;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active
              ? EverloreTheme.gold.withValues(alpha: 0.14)
              : EverloreTheme.void2,
          border: Border.all(
            color: active
                ? EverloreTheme.goldDim.withValues(alpha: 0.6)
                : EverloreTheme.goldDim.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.check_circle : Icons.circle_outlined,
              size: 13,
              color: active ? EverloreTheme.gold : EverloreTheme.ash,
            ),
            const SizedBox(width: 6),
            Text(
              branch.name,
              style: TextStyle(
                color: active ? EverloreTheme.gold : EverloreTheme.ash,
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateSection extends StatelessWidget {
  final _DateGroup group;
  final AppLocalizations l10n;

  const _DateSection({required this.group, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: EverloreTheme.gold,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  group.label,
                  style: const TextStyle(
                    color: EverloreTheme.parchment,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 3, bottom: 8),
          padding: const EdgeInsets.only(left: 14),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: EverloreTheme.white10, width: 1.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in group.events) _EventRow(event: e, l10n: l10n),
            ],
          ),
        ),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  final CalendarEvent event;
  final AppLocalizations l10n;

  const _EventRow({required this.event, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isMilestone = event.milestone != null && event.milestone!.isNotEmpty;
    final timeJump = event.timeAdvanced;
    final travel = event.travel;
    final label = isMilestone
        ? event.milestone!
        : (travel?.label ??
              (event.anchor?.eventTimeLabel ??
                  sceneMomentLabel(event.sceneTag, event.type, l10n: l10n)));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isMilestone
                ? Icons.auto_awesome
                : (travel != null
                      ? Icons.near_me_outlined
                      : (timeJump != null ? Icons.fast_forward : Icons.circle)),
            size: isMilestone
                ? 14
                : (travel != null || timeJump != null ? 14 : 6),
            color: isMilestone
                ? EverloreTheme.gold
                : (travel != null
                      ? EverloreTheme.aether.withValues(alpha: 0.85)
                      : EverloreTheme.ash.withValues(alpha: 0.6)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isMilestone
                        ? EverloreTheme.parchment
                        : (travel != null
                              ? EverloreTheme.parchment
                              : EverloreTheme.ash),
                    fontSize: 13,
                    fontWeight: isMilestone || travel != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                    height: 1.4,
                  ),
                ),
                if (timeJump != null && timeJump.isNotEmpty)
                  Text(
                    l10n.tomeAlmanacTimePasses(timeJump),
                    style: TextStyle(
                      color: EverloreTheme.gold.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
