import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/telemetry/telemetry.dart';
import '../../core/guide/guide_anchor.dart';
import '../../core/guide/guide_ids.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/nexus_theme.dart';
import '../../core/l10n/l10n.dart';
import '../../features/group_chat/state/chats_cubit.dart';
import '../app_icons.dart';
import 'everlore_sheet.dart';

/// Persistent shell scaffold: hosts the four nav branches (Explore · Realms ·
/// Chats · Keepsakes) and the single, always-on [EverloreNavBar]. The branches keep
/// their own navigation stacks (state preserved across tab switches); detail
/// screens push over this shell at the root, so back / OS-back behave.
class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell shell;
  const ScaffoldWithNavBar({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final hasUnreadChats = context.select<ChatsCubit, bool>(
      (c) => c.state.unreadCount > 0,
    );

    return Scaffold(
      backgroundColor: EverloreTheme.void0,
      extendBody: true, // content flows under the floating glass bar
      body: shell,
      bottomNavigationBar: EverloreNavBar(
        currentIndex: shell.currentIndex,
        hasUnreadChats: hasUnreadChats,
        onSelect: (i) {
          if (i == 2) {
            context.read<ChatsCubit>().refresh();
          }
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        onCreate: () => showCreateChooser(context),
      ),
    );
  }
}

/// One nav slot (a branch tab). `null` in the layout list = the center Create.
class _Slot {
  final String icon;
  final int branch;
  const _Slot(this.icon, this.branch);

  String labelIn(AppLocalizations l10n) => switch (branch) {
    0 => l10n.exploreTitle,
    1 => l10n.sharedNavRealms,
    2 => l10n.groupChatTitle,
    _ => l10n.keepsakesTitle,
  };
}

/// Floating, glassy bottom nav (iOS-style): detached from the bottom edge,
/// rounded, with a backdrop blur and a forged champagne rim. Shell-driven —
/// the single source of truth for primary navigation.
class EverloreNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;
  final bool hasUnreadChats;
  const EverloreNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onCreate,
    this.hasUnreadChats = false,
  });

  // Visual order: Explore, Realms, +, Chats, Keepsakes.
  static const List<_Slot?> _slots = [
    _Slot(AppIcons.navExplore, 0),
    _Slot(AppIcons.navRealms, 1),
    null,
    _Slot(AppIcons.navChats, 2),
    _Slot(AppIcons.navKeepsakes, 3),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    // On a tablet the bar used to run the full 800pt of the screen, which
    // reads as a stretched phone layout. Cap and centre it instead.
    final width = MediaQuery.sizeOf(context).width;
    final side = width > 560 ? (width - 520) / 2 : 18.0;
    return Padding(
      padding: EdgeInsets.only(
        left: side,
        right: side,
        bottom: bottomInset + 10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              // translucent forged glass
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  EverloreTheme.void3.withValues(alpha: 0.72),
                  EverloreTheme.void1.withValues(alpha: 0.72),
                ],
              ),
              border: Border.all(
                color: EverloreTheme.goldDim.withValues(alpha: 0.28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  for (final slot in _slots)
                    Expanded(
                      child: Center(
                        child: slot == null
                            ? _CreateAction(onTap: onCreate)
                            : guideAnchorIf(
                                slot.branch == 2,
                                GuideIds.navChats,
                                _NavTab(
                                  slot: slot,
                                  label: slot.labelIn(l10n),
                                  active: currentIndex == slot.branch,
                                  showDot: slot.branch == 2 && hasUnreadChats,
                                  onTap: () => onSelect(slot.branch),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final _Slot slot;
  final String label;
  final bool active;
  final bool showDot;
  final VoidCallback onTap;
  const _NavTab({
    required this.slot,
    required this.label,
    required this.active,
    this.showDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? EverloreTheme.gold : EverloreTheme.ash;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
        // The forge button owns the visual weight in this bar. A filled active
        // tab made a second CTA-sized focal point beside it, so selection is an
        // engraved label plus a tiny brass rule instead.
        decoration: const BoxDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Opacity(
                  opacity: active ? 1 : 0.54,
                  child: EvIcon(slot.icon, size: 21),
                ),
                if (showDot)
                  Positioned(
                    top: -1,
                    right: -3,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: EverloreTheme.gold,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: EverloreTheme.goldGlow,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: EverloreTheme.uiFamily,
                  color: color,
                  fontSize: 9.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              width: active ? 16 : 4,
              height: 2,
              decoration: BoxDecoration(
                color: active
                    ? EverloreTheme.gold
                    : EverloreTheme.goldDim.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised forged-brass center action — a skeuomorphic minted disc.
class _CreateAction extends StatelessWidget {
  final VoidCallback onTap;
  const _CreateAction({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GuideAnchor(
      id: GuideIds.navCreate,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [
                EverloreTheme.goldGlow,
                EverloreTheme.gold,
                EverloreTheme.goldDeep,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
            border: Border.all(
              color: EverloreTheme.goldHot.withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: EverloreTheme.gold.withValues(alpha: 0.3),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Icon(Icons.add, color: EverloreTheme.void0, size: 30),
        ),
      ),
    );
  }
}

/// Bottom sheet to choose what to forge — a World or a Character. Resolves the
/// old "+ only made characters" gap.
void showCreateChooser(BuildContext context) {
  Telemetry.instance.sheet('create_chooser');
  showModalBottomSheet<void>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      final l10n = sheetCtx.l10n;
      return Container(
        decoration: const BoxDecoration(
          color: EverloreTheme.void2,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: Color(0x33D8B878))),
        ),
        child: SheetFrame(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CreateChoice(
                icon: AppIcons.navRealms,
                title: l10n.sharedCreateForgeWorldTitle,
                subtitle: l10n.sharedCreateForgeWorldSubtitle,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  context.push('/my-worlds/forge');
                },
              ),
              const SizedBox(height: 12),
              _CreateChoice(
                icon: AppIcons.createCharacter,
                title: l10n.sharedCreateCharacterTitle,
                subtitle: l10n.sharedCreateCharacterSubtitle,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  context.push('/characters/new');
                },
              ),
              const SizedBox(height: 12),
              _CreateChoice(
                icon: AppIcons.createCharacter,
                title: l10n.sharedCreatePersonaTitle,
                subtitle: l10n.sharedCreatePersonaSubtitle,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  context.push('/personas?from=create_menu');
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _CreateChoice extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _CreateChoice({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [EverloreTheme.void3, EverloreTheme.void2],
          ),
          border: Border.all(
            color: EverloreTheme.goldDim.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.4),
                  colors: [
                    EverloreTheme.gold.withValues(alpha: 0.22),
                    EverloreTheme.void2,
                  ],
                ),
                border: Border.all(
                  color: EverloreTheme.gold.withValues(alpha: 0.4),
                ),
              ),
              child: EvIcon(icon, size: 24),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: EverloreTheme.uiFamily,
                      color: EverloreTheme.ash,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: EverloreTheme.ash, size: 18),
          ],
        ),
      ),
    );
  }
}
