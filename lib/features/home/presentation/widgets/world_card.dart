import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/l10n/relative_time.dart';
import '../../../../core/telemetry/telemetry.dart';
import '../../../../../shared/models/world_instance.dart';
import '../../../../../app/theme/nexus_theme.dart';
import '../../../../../shared/app_icons.dart';
import '../../../../../shared/widgets/everlore_network_image.dart';
import '../../../../shared/widgets/everlore_sheet.dart';

// Warm-obsidian bases for realm cards — pick by hash of instanceId. Subtle
// variation only; the brand stays the forged shell, the accent is the tint.
const List<List<Color>> _realmGradients = [
  [Color(0xFF231A12), Color(0xFF0D0A07)],
  [Color(0xFF1F1A13), Color(0xFF0C0908)],
  [Color(0xFF1B1814), Color(0xFF0A0908)],
  [Color(0xFF211710), Color(0xFF100B08)],
  [Color(0xFF181510), Color(0xFF0A0907)],
];

const List<Color> _accentColors = [
  EverloreTheme.violet,
  EverloreTheme.gold,
  EverloreTheme.cyanBright,
  Color(0xFFEC4899), // rose
  Color(0xFF34D399), // emerald
];

class WorldCard extends StatelessWidget {
  final WorldInstance instance;
  final VoidCallback onTap;
  final VoidCallback? onArchive;
  final VoidCallback? onDelete;

  const WorldCard({
    super.key,
    required this.instance,
    required this.onTap,
    this.onArchive,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = instance.template?['title'] as String? ?? l10n.realmUntitled;
    final description = instance.template?['description'] as String? ?? '';
    final isSentient = instance.template?['is_sentient'] as bool? ?? false;
    final imageUrl = instance.template?['image_url'] as String? ?? '';
    final thumbUrl = instance.template?['image_thumb_url'] as String?;
    final sceneTag = instance.currentScene.tag;

    final colorIdx = instance.id.hashCode.abs() % _realmGradients.length;
    final gradColors = _realmGradients[colorIdx];
    final accentColor = _accentColors[colorIdx];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradColors,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.25),
              width: 1,
            ),
            // Forged 3D: deep bottom-right shadow + faint accent light top-left.
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(3, 5),
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(-2, -3),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl.isNotEmpty)
                Positioned.fill(
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.black.withValues(alpha: 0.5),
                      BlendMode.darken,
                    ),
                    child: EverloreNetworkImage(
                      imageUrl: imageUrl,
                      thumbUrl: thumbUrl,
                      memCacheWidth: 1080,
                      errorWidget: const SizedBox.shrink(),
                      semanticLabel: title,
                    ),
                  ),
                ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  splashColor: accentColor.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row: icon + title + archive
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // World type icon
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accentColor.withValues(alpha: 0.12),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Icon(
                                isSentient
                                    ? Icons.psychology_alt
                                    : Icons.auto_stories,
                                color: accentColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      color: EverloreTheme.parchment,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isSentient
                                        ? l10n.realmKindSentient
                                        : l10n.realmKindGameMaster,
                                    style: TextStyle(
                                      color: accentColor.withValues(alpha: 0.8),
                                      fontSize: 11,
                                      letterSpacing: 0.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (onArchive != null || onDelete != null)
                              GestureDetector(
                                onTap: () => _showOptions(context),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: EverloreTheme.white10,
                                  ),
                                  child: const Icon(
                                    Icons.more_horiz,
                                    color: EverloreTheme.ash,
                                    size: 18,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: EverloreTheme.ash,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // Divider
                        Container(
                          height: 1,
                          color: accentColor.withValues(alpha: 0.1),
                        ),

                        const SizedBox(height: 14),

                        // Stats row
                        Row(
                          children: [
                            _Stat(
                              icon: AppIcons.event,
                              label: '${instance.meta.totalEvents}',
                              tooltip: l10n.realmEventsTooltip,
                              color: accentColor,
                            ),
                            const SizedBox(width: 16),
                            _Stat(
                              icon: AppIcons.echo,
                              label: '${instance.meta.totalMemories}',
                              tooltip: l10n.realmEchoesTooltip,
                              color: accentColor,
                            ),
                            const SizedBox(width: 12),
                            _SceneTag(tag: sceneTag, color: accentColor),
                            const Spacer(),
                            _TimeAgo(
                              dateTime: instance.meta.lastActiveAt,
                              color: accentColor,
                              l10n: l10n,
                            ),
                          ],
                        ),
                      ],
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

  void _showOptions(BuildContext context) {
    final l10n = context.l10n;
    Telemetry.instance.sheet('world_options');
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabHandle(),
              const SizedBox(height: 20),
              if (onArchive != null)
                _OptionTile(
                  icon: AppIcons.seal,
                  label: l10n.realmSealOptionTitle,
                  subtitle: l10n.realmSealOptionSubtitle,
                  onTap: () {
                    Navigator.pop(ctx);
                    onArchive!();
                  },
                ),
              if (onDelete != null)
                _OptionTile(
                  icon: AppIcons.destroy,
                  label: l10n.realmDestroyOptionTitle,
                  subtitle: l10n.realmDestroyOptionSubtitle,
                  isDestructive: true,
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDelete(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EverloreTheme.void2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: EverloreTheme.crimson.withValues(alpha: 0.3)),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber,
              color: EverloreTheme.crimson,
              size: 24,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l10n.realmDestroyDialogTitle,
                style: const TextStyle(
                  color: EverloreTheme.parchment,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.realmDestroyDialogBody,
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
              l10n.realmDestroyDialogKeep,
              style: const TextStyle(color: EverloreTheme.ash),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
            },
            child: Text(
              l10n.realmDestroyDialogConfirm,
              style: const TextStyle(color: EverloreTheme.crimson),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String icon;
  final String label;
  final String subtitle;
  final bool isDestructive;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? EverloreTheme.crimson
        : EverloreTheme.parchment;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDestructive
              ? EverloreTheme.crimson.withValues(alpha: 0.1)
              : EverloreTheme.void3,
        ),
        child: Opacity(
          opacity: isDestructive ? 0.82 : 1,
          child: EvIcon(icon, size: 22),
        ),
      ),
      title: Text(label, style: TextStyle(color: color, fontSize: 15)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: EverloreTheme.ash, fontSize: 12),
      ),
      onTap: onTap,
    );
  }
}

class _Stat extends StatelessWidget {
  final String icon;
  final String label;
  final String tooltip;
  final Color color;

  const _Stat({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(opacity: 0.82, child: EvIcon(icon, size: 14)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: EverloreTheme.ash, fontSize: 12),
        ),
      ],
    );
  }
}

class _SceneTag extends StatelessWidget {
  final String tag;
  final Color color;

  const _SceneTag({required this.tag, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EvIcon(AppIcons.scene(tag), size: 14),
          const SizedBox(width: 4),
          Text(
            tag,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeAgo extends StatelessWidget {
  final DateTime? dateTime;
  final Color color;
  final AppLocalizations l10n;

  const _TimeAgo({
    this.dateTime,
    required this.color,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      formatRelativeTime(l10n, dateTime),
      style: TextStyle(
        color: EverloreTheme.ash.withValues(alpha: 0.6),
        fontSize: 11,
      ),
    );
  }
}
