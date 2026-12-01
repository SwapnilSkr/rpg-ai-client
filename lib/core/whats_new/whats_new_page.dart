import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/nexus_theme.dart';
import '../../shared/widgets/everlore_ring.dart';
import '../l10n/l10n.dart';
import 'presentation/whats_new_card.dart';
import 'presentation/whats_new_skeleton.dart';
import 'release_note.dart';
import 'whats_new_cubit.dart';

/// The "What's new" page at `/whats-new/:build`.
///
/// Shows published release notes formatted like an Everlore tome page:
/// top bar with back control, gold all-caps label, large title, version and
/// formatted date, optional intro, and cards with optional 16:9 images.
/// If the player's own build is behind, offers a pinned "Update to get this" button.
class WhatsNewPage extends StatelessWidget {
  final int releaseBuild;
  final WhatsNewCubit? cubit;

  const WhatsNewPage({
    super.key,
    required this.releaseBuild,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _WhatsNewPageView(),
      );
    }
    return BlocProvider(
      create: (_) => WhatsNewCubit()..load(releaseBuild),
      child: const _WhatsNewPageView(),
    );
  }
}

class _WhatsNewPageView extends StatelessWidget {
  const _WhatsNewPageView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<WhatsNewCubit, WhatsNewState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: EverloreTheme.void1,
          appBar: AppBar(
            backgroundColor: EverloreTheme.void1,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: EverloreTheme.ash,
              ),
              tooltip: l10n.groupChatBackLabel,
              onPressed: () {
                final nav = Navigator.maybeOf(context);
                if (nav != null && nav.canPop()) {
                  nav.pop();
                } else {
                  try {
                    context.go('/');
                  } catch (_) {}
                }
              },
            ),
          ),
          bottomNavigationBar: switch (state) {
            WhatsNewReady(:final behind) when behind => _UpdateToGetBar(
              onUpdate: () => context.read<WhatsNewCubit>().updateToGet(),
            ),
            _ => null,
          },
          body: switch (state) {
            WhatsNewLoading() => const WhatsNewSkeleton(),
            WhatsNewReady(:final note) => _WhatsNewContent(note: note),
            WhatsNewGone() => const _WhatsNewGoneView(),
          },
        );
      },
    );
  }
}

class _WhatsNewContent extends StatelessWidget {
  final ReleaseNote note;

  const _WhatsNewContent({required this.note});

  // The app's localization delegates load the date tables for every app
  // language. A tree without them (a bare MaterialApp in a widget test) has
  // none yet; seeding them is synchronous, so the retry formats normally.
  String _versionLine(AppLocalizations l10n) {
    try {
      return l10n.whatsNewVersionLine(note.version, note.publishedAt);
    } on Exception {
      unawaited(initializeDateFormatting(l10n.localeName));
      return l10n.whatsNewVersionLine(note.version, note.publishedAt);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          l10n.whatsNewEyebrow,
          style: EverloreTheme.serifDisplay(
            size: 11,
            color: EverloreTheme.gold,
            weight: FontWeight.w700,
            spacing: 2.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          note.title,
          style: EverloreTheme.aiText.copyWith(
            fontSize: 30,
            color: EverloreTheme.parchment,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _versionLine(l10n),
          style: EverloreTheme.ui(
            size: 13,
            color: EverloreTheme.ash,
          ),
        ),
        if (note.intro != null && note.intro!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            note.intro!,
            style: EverloreTheme.aiText.copyWith(
              fontSize: 17,
              color: EverloreTheme.parchment.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 24),
        for (int i = 0; i < note.items.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          WhatsNewCard(item: note.items[i]),
        ],
      ],
    );
  }
}

class _WhatsNewGoneView extends StatelessWidget {
  const _WhatsNewGoneView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.whatsNewGoneBody,
              textAlign: TextAlign.center,
              style: EverloreTheme.aiText.copyWith(
                fontSize: 16,
                color: EverloreTheme.ash,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                final nav = Navigator.maybeOf(context);
                if (nav != null && nav.canPop()) {
                  nav.pop();
                } else {
                  try {
                    context.go('/');
                  } catch (_) {}
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: EverloreTheme.gold,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.groupChatBackLabel,
                style: EverloreTheme.ui(
                  size: 14,
                  weight: FontWeight.w600,
                  color: EverloreTheme.gold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateToGetBar extends StatefulWidget {
  final Future<UpdateToGetResult> Function() onUpdate;

  const _UpdateToGetBar({required this.onUpdate});

  @override
  State<_UpdateToGetBar> createState() => _UpdateToGetBarState();
}

class _UpdateToGetBarState extends State<_UpdateToGetBar> {
  bool _opening = false;

  Future<void> _handlePressed() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await widget.onUpdate();
    } finally {
      if (mounted) {
        setState(() => _opening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: EverloreTheme.void1,
        border: Border(
          top: BorderSide(
            color: EverloreTheme.goldDim.withValues(alpha: 0.20),
            width: 0.8,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _opening ? null : _handlePressed,
              style: FilledButton.styleFrom(
                backgroundColor: EverloreTheme.gold,
                foregroundColor: EverloreTheme.void0,
                disabledBackgroundColor:
                    EverloreTheme.gold.withValues(alpha: 0.7),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _opening
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const EverloreRing(
                          size: 18,
                          color: EverloreTheme.void0,
                          delay: Duration.zero,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.updateOpening,
                          style: EverloreTheme.ui(
                            size: 15,
                            weight: FontWeight.w700,
                            color: EverloreTheme.void0,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      l10n.whatsNewUpdateToGet,
                      style: EverloreTheme.ui(
                        size: 15,
                        weight: FontWeight.w700,
                        color: EverloreTheme.void0,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
