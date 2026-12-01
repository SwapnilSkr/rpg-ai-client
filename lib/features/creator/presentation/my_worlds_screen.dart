import 'dart:async';
import '../../../core/guide/guide_flows.dart';
import '../../../core/guide/guide_trigger.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../state/my_worlds_cubit.dart';
import 'widgets/my_world_card.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/app_icons.dart';
import '../../../shared/models/user.dart';
import '../../../shared/models/world_template.dart';
import '../../../shared/widgets/page_skeletons.dart';
import '../../../shared/widgets/everlore_top_bar.dart';
import '../../../shared/widgets/neu.dart';
import '../../../shared/widgets/everlore_empty_state.dart';
import '../../../shared/widgets/realm_backdrop.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../../../app/layout/responsive.dart';
import '../data/world_review_notice_store.dart';
import 'widgets/publish_world_sheet.dart';
import 'widgets/world_review_notice_card.dart';

class MyWorldsScreen extends StatelessWidget {
  const MyWorldsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyWorldsCubit()..load(),
      child: const _MyWorldsView(),
    );
  }
}

class _MyWorldsView extends StatefulWidget {
  const _MyWorldsView();

  @override
  State<_MyWorldsView> createState() => _MyWorldsViewState();
}

class _MyWorldsViewState extends State<_MyWorldsView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _noticeStore = const WorldReviewNoticeStore();
  List<WorldTemplate> _noticeWorlds = [];
  String _checkedNoticeFingerprint = '';
  Timer? _searchDebounce;
  bool _searchOpen = false;

  // Resolved once, not per build: a fresh Future handed to the FutureBuilder
  // on every setState (e.g. toggling search) resets it to waiting and flashes
  // the whole screen back to the forge loader.
  late final Future<User?> _sessionUser;

  Future<void> _updateNotices(List<WorldTemplate> worlds) async {
    final fingerprint = worlds
        .map((w) => '${w.id}:${w.reviewStatus}')
        .join(',');
    if (fingerprint == _checkedNoticeFingerprint) return;
    _checkedNoticeFingerprint = fingerprint;

    final pending = <WorldTemplate>[];
    for (final w in worlds) {
      if (w.reviewStatus == 'changes_requested') {
        final seen = await _noticeStore.hasSeenNotice(
          w.id,
          'changes_requested',
        );
        if (!seen) pending.add(w);
      } else if (w.isPublished &&
          (w.reviewStatus == 'approved' ||
              (w.visibility == 'public' && w.reviewStatus == null))) {
        final seen = await _noticeStore.hasSeenNotice(w.id, 'approved');
        if (!seen) pending.add(w);
      }
    }
    if (mounted) {
      setState(() => _noticeWorlds = pending);
    }
  }

  void _openPublishSheet(
    BuildContext context,
    WorldTemplate template, {
    String initialVisibility = 'private',
  }) {
    PublishWorldSheet.show(
      context,
      template,
      initialVisibility: initialVisibility,
      onPublish: (visibility) => context.read<MyWorldsCubit>().publish(
        template.id,
        visibility: visibility,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _sessionUser = AuthService.resolveSessionUser();
    _scrollController.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (_scrollController.position.extentAfter > 520) return;
    context.read<MyWorldsCubit>().loadMore();
  }

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (!_searchOpen && _searchController.text.isNotEmpty) {
      _searchDebounce?.cancel();
      _searchController.clear();
      context.read<MyWorldsCubit>().load(forceRefresh: true);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) context.read<MyWorldsCubit>().load(search: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<User?>(
      future: _sessionUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: EverloreTheme.void1,
            body: Column(
              children: [
                EverloreTopBar(
                  title: l10n.exploreFilterWorlds,
                  subtitle: l10n.myWorldsSubtitle,
                  showBack: true,
                ),
                const Expanded(
                  child: ListRowSkeleton(count: 6),
                ),
              ],
            ),
          );
        }
        if (user == null) return _buildGate(context, l10n, _GateType.unauth);
        if (!AuthService.canAccessForge(user)) {
          return _buildGate(context, l10n, _GateType.upgrade);
        }
        return _buildCreatorView(context, l10n);
      },
    );
  }

  Widget _buildGate(
    BuildContext context,
    AppLocalizations l10n,
    _GateType type,
  ) {
    return Scaffold(
      backgroundColor: EverloreTheme.void1,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EverloreTopBar(
            title: l10n.exploreFilterWorlds,
            subtitle: l10n.myWorldsSubtitle,
            showBack: true,
          ),
          Expanded(
            child: type == _GateType.unauth ? _UnauthGate() : _UpgradeGate(),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorView(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: EverloreTheme.void1,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/art/worlds-vault.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          const EmberOverlay(),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  EverloreTheme.void0.withValues(alpha: 0.22),
                  EverloreTheme.void0.withValues(alpha: 0.58),
                  EverloreTheme.void0.withValues(alpha: 0.84),
                ],
                stops: const [0, 0.42, 1],
              ),
            ),
          ),
          BlocConsumer<MyWorldsCubit, MyWorldsState>(
            listener: (context, state) {
              if (state.error != null) {
                showEverloreNotice(
                  context,
                  state.error!,
                  tone: NoticeTone.error,
                );
                context.read<MyWorldsCubit>().clearError();
              }
              _updateNotices(state.worlds);
            },
            builder: (context, state) {
              return GuideOnEnter(
                flow: GuideFlows.myWorlds,
                child: Column(
                  children: [
                    EverloreTopBar(
                      title: l10n.exploreFilterWorlds,
                      subtitle: state.total == 0
                          ? (_searchController.text.isNotEmpty
                                ? l10n.myWorldsNoMatching
                                : l10n.myWorldsNoWorldsYet)
                          : l10n.myWorldsCount(state.total),
                      backgroundOpacity: 0.68,
                      showBack: true,
                      actions: [
                        EverloreTopBarIcon(
                          icon: _searchOpen
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          tooltip: _searchOpen
                              ? l10n.homeCloseSearchTooltip
                              : l10n.myWorldsSearchTooltip,
                          onTap: _toggleSearch,
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: _searchOpen
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                onChanged: _onSearchChanged,
                                textInputAction: TextInputAction.search,
                                style: EverloreTheme.ui(
                                  size: 14,
                                  color: EverloreTheme.parchment,
                                ),
                                decoration: _creatorSearchDecoration(
                                  l10n.myWorldsSearchHint,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        color: EverloreTheme.gold,
                        backgroundColor: EverloreTheme.void2,
                        onRefresh: () => context.read<MyWorldsCubit>().load(
                          forceRefresh: true,
                        ),
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            if (state.isLoading && state.worlds.isEmpty)
                              const ListRowSkeleton.sliver(count: 6)
                            else if (!state.isLoading && state.worlds.isEmpty)
                              SliverFillRemaining(
                                child: _EmptyForgeView(
                                  onForge: _searchController.text.isNotEmpty
                                      ? () {
                                          _searchController.clear();
                                          context.read<MyWorldsCubit>().load();
                                        }
                                      : () => context.push('/my-worlds/forge'),
                                  isSearchEmpty:
                                      _searchController.text.isNotEmpty,
                                ),
                              )
                            else ...[
                              if (_noticeWorlds.isNotEmpty)
                                SliverToBoxAdapter(
                                  child: Column(
                                    children: _noticeWorlds
                                        .map(
                                          (w) => WorldReviewNoticeCard(
                                            template: w,
                                            onDismiss: () async {
                                              final reviewKey =
                                                  w.reviewStatus ==
                                                      'changes_requested'
                                                  ? 'changes_requested'
                                                  : 'approved';
                                              await _noticeStore.markNoticeSeen(
                                                w.id,
                                                reviewKey,
                                              );
                                              setState(() {
                                                _noticeWorlds.removeWhere(
                                                  (item) => item.id == w.id,
                                                );
                                              });
                                            },
                                            onEdit: () async {
                                              final reviewKey =
                                                  w.reviewStatus ==
                                                      'changes_requested'
                                                  ? 'changes_requested'
                                                  : 'approved';
                                              await _noticeStore.markNoticeSeen(
                                                w.id,
                                                reviewKey,
                                              );
                                              setState(() {
                                                _noticeWorlds.removeWhere(
                                                  (item) => item.id == w.id,
                                                );
                                              });
                                              if (context.mounted) {
                                                context.push(
                                                  '/my-worlds/${w.id}/forge',
                                                  extra: w,
                                                );
                                              }
                                            },
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              if (state.drafts.isNotEmpty) ...[
                                _sectionHeader(
                                  l10n.myWorldsDraftsSection(
                                    state.drafts.length,
                                  ),
                                  Icons.edit_note,
                                  EverloreTheme.ember,
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    0,
                                  ),
                                  sliver: SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (ctx, i) => MyWorldCard(
                                        template: state.drafts[i],
                                        isPublishing: state.publishingIds
                                            .contains(state.drafts[i].id),
                                        onEdit: () => context.push(
                                          '/my-worlds/${state.drafts[i].id}/forge',
                                          extra: state.drafts[i],
                                        ),
                                        onPublish: () => _openPublishSheet(
                                          context,
                                          state.drafts[i],
                                          initialVisibility: 'private',
                                        ),
                                        onDelete: () => context
                                            .read<MyWorldsCubit>()
                                            .delete(state.drafts[i].id),
                                      ),
                                      childCount: state.drafts.length,
                                    ),
                                  ),
                                ),
                              ],
                              if (state.published.isNotEmpty) ...[
                                _sectionHeader(
                                  l10n.myWorldsPublishedSection(
                                    state.published.length,
                                  ),
                                  Icons.public,
                                  EverloreTheme.verdant,
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    0,
                                  ),
                                  sliver: SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (ctx, i) => MyWorldCard(
                                        template: state.published[i],
                                        isPublishing: state.publishingIds
                                            .contains(state.published[i].id),
                                        onEdit: () => context.push(
                                          '/my-worlds/${state.published[i].id}/forge',
                                          extra: state.published[i],
                                        ),
                                        onTap: () => context.push(
                                          '/templates/${state.published[i].id}',
                                        ),
                                        onDelete: () => context
                                            .read<MyWorldsCubit>()
                                            .delete(state.published[i].id),
                                        // Only offer the move the world can
                                        // actually make from where it stands.
                                        onMakePrivate:
                                            state.published[i].reviewState ==
                                                WorldReviewState.private
                                            ? null
                                            : () => context
                                                  .read<MyWorldsCubit>()
                                                  .publish(
                                                    state.published[i].id,
                                                    visibility: 'private',
                                                  ),
                                        onShareWithAll:
                                            state.published[i].reviewState ==
                                                    WorldReviewState.private ||
                                                state
                                                        .published[i]
                                                        .reviewState ==
                                                    WorldReviewState
                                                        .changesRequested
                                            ? () => _openPublishSheet(
                                                context,
                                                state.published[i],
                                                initialVisibility: 'public',
                                              )
                                            : null,
                                      ),
                                      childCount: state.published.length,
                                    ),
                                  ),
                                ),
                              ],
                              const SliverPadding(
                                padding: EdgeInsets.only(bottom: 120),
                              ),
                              if (state.isLoadingMore)
                                const SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 130),
                                    child: Center(
                                      child: EverloreRing(),
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label, IconData icon, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(
          children: [
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _GateType { unauth, upgrade }

class _UnauthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EverloreTheme.void2,
                border: Border.all(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.3),
                ),
              ),
              child: const EvIcon(AppIcons.lockedGate, size: 68),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.myWorldsUnauthTitle,
              style: const TextStyle(
                color: EverloreTheme.parchment,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.myWorldsUnauthBody,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EverloreTheme.ash,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: NeuButton(
                label: l10n.homeSignIn,
                icon: Icons.login,
                onTap: () => context.push('/auth'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradeGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Centred when the screen can hold it, scrolled when it cannot: this
    // used to be a plain centred column and ran 68pt off the bottom of a
    // small phone.
    return EvCenteredScroll(
      // Bottom clearance is the floating nav bar's, not decoration: without
      // it the last card sits underneath the bar.
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 112),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  EverloreTheme.gold.withValues(alpha: 0.18),
                  EverloreTheme.void2,
                ],
              ),
              border: Border.all(
                color: EverloreTheme.goldDim.withValues(alpha: 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: EverloreTheme.gold.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: const EvIcon(AppIcons.lockedGate, size: 58),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.myWorldsUpgradeTitle,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.myWorldsUpgradeBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: EverloreTheme.ash,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: EverloreTheme.void2,
              border: Border.all(
                color: EverloreTheme.goldDim.withValues(alpha: 0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(2, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _UpgradeFeature(
                  icon: Icons.public,
                  title: l10n.myWorldsUpgradeFeaturePublishTitle,
                  subtitle: l10n.myWorldsUpgradeFeaturePublishSubtitle,
                ),
                _UpgradeFeature(
                  icon: Icons.psychology_alt,
                  title: l10n.myWorldsUpgradeFeatureVoicesTitle,
                  subtitle: l10n.myWorldsUpgradeFeatureVoicesSubtitle,
                ),
                _UpgradeFeature(
                  icon: Icons.bar_chart,
                  title: l10n.myWorldsUpgradeFeatureStatsTitle,
                  subtitle: l10n.myWorldsUpgradeFeatureStatsSubtitle,
                ),
                _UpgradeFeature(
                  icon: Icons.auto_stories,
                  title: l10n.myWorldsUpgradeFeatureThreadsTitle,
                  subtitle: l10n.myWorldsUpgradeFeatureThreadsSubtitle,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.myWorldsUpgradeFooter,
            style: const TextStyle(color: EverloreTheme.goldDim, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _UpgradeFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLast;

  const _UpgradeFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EverloreTheme.gold.withValues(alpha: 0.1),
              ),
              child: Icon(icon, color: EverloreTheme.gold, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: EverloreTheme.parchment,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 8),
          const Divider(color: EverloreTheme.white10, height: 1, thickness: 1),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _EmptyForgeView extends StatelessWidget {
  final VoidCallback onForge;
  final bool isSearchEmpty;

  const _EmptyForgeView({required this.onForge, this.isSearchEmpty = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EverloreEmptyState(
      icon: isSearchEmpty
          ? Icons.search_off_rounded
          : Icons.auto_awesome_rounded,
      eyebrow: isSearchEmpty
          ? l10n.homeEmptySearchEyebrow
          : l10n.myWorldsEmptyEyebrow,
      title: isSearchEmpty
          ? l10n.myWorldsEmptySearchTitle
          : l10n.myWorldsEmptyTitle,
      message: isSearchEmpty
          ? l10n.myWorldsEmptySearchMessage
          : l10n.myWorldsEmptyMessage,
      actionLabel: isSearchEmpty
          ? l10n.homeClearSearch
          : l10n.myWorldsEmptyAction,
      actionIcon: isSearchEmpty ? Icons.close_rounded : Icons.add_rounded,
      accent: EverloreTheme.gold,
      onAction: onForge,
    );
  }
}


InputDecoration _creatorSearchDecoration(String hintText) => InputDecoration(
  hintText: hintText,
  hintStyle: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
  prefixIcon: const Icon(Icons.search_rounded, color: EverloreTheme.goldDim),
  filled: true,
  fillColor: EverloreTheme.void2,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: EverloreTheme.goldDim.withValues(alpha: 0.22),
    ),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: EverloreTheme.goldDim.withValues(alpha: 0.22),
    ),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EverloreTheme.gold, width: 1.2),
  ),
);
