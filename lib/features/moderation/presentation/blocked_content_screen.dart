import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/errors/error_codes.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/widgets/everlore_empty_state.dart';
import '../../../shared/widgets/everlore_network_image.dart';
import '../../../shared/widgets/everlore_session_loader.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../../templates/data/template_repository.dart';
import '../data/moderation_repository.dart';

/// Everything this player has hidden, and the way back.
///
/// A block that cannot be undone is a trap, and Play expects the list to be
/// inspectable, so this screen is reachable from Profile rather than buried.
class BlockedContentScreen extends StatefulWidget {
  const BlockedContentScreen({super.key});

  @override
  State<BlockedContentScreen> createState() => _BlockedContentScreenState();
}

class _BlockedContentScreenState extends State<BlockedContentScreen> {
  BlockedContent _blocks = BlockedContent.empty;
  bool _loading = true;
  String? _error;
  final Set<String> _pending = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final blocks = await ModerationRepository.listBlocks();
      if (!mounted) return;
      setState(() {
        _blocks = blocks;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = serverErrorText(
          e,
          fallback: context.l10n.moderationLoadBlocksError,
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.l10n.moderationLoadBlocksError;
      });
    }
  }

  Future<void> _unblock({
    required String id,
    required bool isCreator,
    required String label,
  }) async {
    if (_pending.contains(id)) return;
    setState(() => _pending.add(id));
    try {
      if (isCreator) {
        await ModerationRepository.unblockCreator(id);
      } else {
        await ModerationRepository.unblockWorld(id);
      }
      // Discovery lists are cached per query, so an unblock has to invalidate
      // them or the restored world stays missing until the cache expires.
      TemplateRepository.invalidate();
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _pending.remove(id);
        _blocks = BlockedContent(
          creators: _blocks.creators.where((c) => c.id != id).toList(),
          worlds: _blocks.worlds.where((w) => w.id != id).toList(),
        );
      });
      showEverloreNotice(
        context,
        isCreator
            ? l10n.moderationCreatorUnblockedNotice(label)
            : l10n.moderationWorldUnblockedNotice(label),
        tone: NoticeTone.success,
        icon: Icons.visibility_outlined,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _pending.remove(id));
      showEverloreNotice(
        context,
        context.l10n.moderationUndoError,
        tone: NoticeTone.error,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: EverloreTheme.void1,
      appBar: AppBar(
        backgroundColor: EverloreTheme.void0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: EverloreTheme.ash,
            size: 18,
          ),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(
          l10n.settingsBlockedContentRow,
          style: EverloreTheme.serifDisplay(
            size: 19,
            color: EverloreTheme.parchment,
          ),
        ),
      ),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) {
      return Center(
        child: EverloreSessionLoader(message: l10n.moderationLoadingBlocks),
      );
    }

    if (_error != null) {
      return EverloreEmptyState(
        icon: Icons.cloud_off_rounded,
        eyebrow: l10n.moderationOfflineEyebrow,
        title: l10n.moderationLoadBlocksTitle,
        message: _error!,
        actionLabel: l10n.keepsakesTryAgain,
        actionIcon: Icons.refresh_rounded,
        onAction: _load,
        accent: EverloreTheme.gold,
      );
    }

    if (_blocks.isEmpty) {
      return EverloreEmptyState(
        icon: Icons.shield_outlined,
        eyebrow: l10n.moderationEmptyEyebrow,
        title: l10n.moderationEmptyTitle,
        message: l10n.moderationEmptyMessage,
        accent: EverloreTheme.gold,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      backgroundColor: EverloreTheme.void2,
      color: EverloreTheme.gold,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text(
            l10n.moderationBlocksPrivacyNote,
            style: EverloreTheme.ui(
              size: 12.5,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          if (_blocks.creators.isNotEmpty) ...[
            const SizedBox(height: 26),
            _SectionHeader(
              label: l10n.moderationBlockedCreatorsHeader,
              count: _blocks.creators.length,
            ),
            const SizedBox(height: 12),
            for (final creator in _blocks.creators)
              _BlockRow(
                title: creator.username,
                subtitle: l10n.moderationBlockedCreatorSubtitle,
                undoLabel: l10n.moderationUndoAction,
                busy: _pending.contains(creator.id),
                leading: CircleAvatar(
                  radius: 22,
                  backgroundColor: EverloreTheme.void4,
                  child: Text(
                    creator.username.isNotEmpty
                        ? creator.username[0].toUpperCase()
                        : '?',
                    style: EverloreTheme.ui(
                      size: 16,
                      color: EverloreTheme.gold,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                onUndo: () => _unblock(
                  id: creator.id,
                  isCreator: true,
                  label: creator.username,
                ),
              ),
          ],
          if (_blocks.worlds.isNotEmpty) ...[
            const SizedBox(height: 26),
            _SectionHeader(
              label: l10n.moderationHiddenWorldsHeader,
              count: _blocks.worlds.length,
            ),
            const SizedBox(height: 12),
            for (final world in _blocks.worlds)
              _BlockRow(
                title: world.title,
                subtitle: l10n.moderationHiddenWorldSubtitle,
                undoLabel: l10n.moderationUndoAction,
                busy: _pending.contains(world.id),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: world.imageUrl.isNotEmpty
                        ? EverloreNetworkImage(
                            imageUrl: world.imageUrl,
                            fit: BoxFit.cover,
                            memCacheWidth: 132,
                            semanticLabel: world.title,
                          )
                        : Container(
                            color: EverloreTheme.void4,
                            child: const Icon(
                              Icons.auto_stories_outlined,
                              size: 20,
                              color: EverloreTheme.ash,
                            ),
                          ),
                  ),
                ),
                onUndo: () => _unblock(
                  id: world.id,
                  isCreator: false,
                  label: world.title,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;

  const _SectionHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: (constraints.maxWidth - 44).clamp(0.0, double.infinity),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label, style: EverloreTheme.sectionHeader),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: EverloreTheme.ui(
              size: 11,
              color: EverloreTheme.gold,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              color: EverloreTheme.goldDim.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String undoLabel;
  final Widget leading;
  final bool busy;
  final VoidCallback onUndo;

  const _BlockRow({
    required this.title,
    required this.subtitle,
    required this.undoLabel,
    required this.leading,
    required this.busy,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EverloreTheme.ui(
                    size: 14,
                    color: EverloreTheme.parchment,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EverloreTheme.ui(
                    size: 11.5,
                    color: EverloreTheme.ash,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: busy ? null : onUndo,
            style: TextButton.styleFrom(
              foregroundColor: EverloreTheme.gold,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: busy
                ? const EverloreRing(size: 14)
                : Text(
                    undoLabel,
                    style: EverloreTheme.ui(
                      size: 13,
                      color: EverloreTheme.gold,
                      weight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
