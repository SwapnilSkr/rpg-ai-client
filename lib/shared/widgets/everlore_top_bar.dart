import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../app/theme/nexus_theme.dart';
import '../../core/auth/auth_service.dart';
import '../../core/l10n/l10n.dart';
import '../../features/billing/data/billing_repository.dart';
import 'ink_mark.dart';
import 'everlore_ring.dart';
import '../../app/layout/responsive.dart';
import '../../features/notifications/presentation/widgets/notifications_bell_button.dart';

class EverloreTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showProfile;
  final double backgroundOpacity;
  final bool showBack;
  final bool showNotifications;

  const EverloreTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showProfile = true,
    this.backgroundOpacity = 0.98,
    this.showBack = false,
    this.showNotifications = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final canPop = showBack && Navigator.canPop(context);
    return Container(
      padding: EdgeInsets.fromLTRB(canPop ? 6 : 20, topInset + 10, 14, 10),
      decoration: BoxDecoration(
        color: EverloreTheme.void0.withValues(alpha: backgroundOpacity),
        border: Border(
          bottom: BorderSide(
            color: EverloreTheme.goldDim.withValues(alpha: 0.14),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // Two weights only: the page name, and the controls. The wordmark used
      // to sit above every title, which made the left side three stacked lines
      // saying the same thing the tab bar already says, and pushed the title
      // down to the size of a label. The app is named on its icon, its splash
      // and its sign-in; it does not need to introduce itself on every tab.
      child: Row(
        children: [
          if (canPop) ...[
            IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: EverloreTheme.ash,
                size: 18,
              ),
              onPressed: () => Navigator.of(context).pop(),
              tooltip: l10n.groupChatBackLabel,
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // A page title is two or three words and must never be cut:
                // at 1.3 system text on a 320pt phone the balance chip and
                // the two round controls left "Your Realms" reading
                // "Your Re...". Shrink the words rather than lose them.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: EverloreTheme.ui(
                      size: 21,
                      color: EverloreTheme.parchment,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  // "Find worlds and characters" does not fit beside the
                  // balance and the two controls on a 320pt phone, and read
                  // as "Find worlds and ...". Give it the second line rather
                  // than the ellipsis; the bar grows by one small line.
                  Text(
                    subtitle!,
                    maxLines: EvLayout.of(context).isCompact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: EverloreTheme.ui(size: 11, color: EverloreTheme.ash),
                  ),
                ],
              ],
            ),
          ),
          // Reading order, and only one thing at a time: the balance is a
          // readout and carries no chrome, then a clear gap, then the round
          // controls. Giving all three the same bordered treatment is what
          // made the corner read as a clump rather than as one number and two
          // buttons.
          const SizedBox(width: 12),
          const EverloreInkBalanceChip(),
          const SizedBox(width: 14),
          for (final action in actions) ...[action, const SizedBox(width: 8)],
          if (showNotifications) ...[
            const NotificationsBellButton(),
            if (showProfile) const SizedBox(width: 8),
          ],
          if (showProfile)
            EverloreTopBarIcon(
              icon: Icons.person_outline_rounded,
              tooltip: l10n.sharedTopBarProfileTooltip,
              onTap: () => context.push('/profile'),
            ),
        ],
      ),
    );
  }
}

/// Short form for the top bar, which has room for four glyphs and no more.
///
/// A granted reserve runs to eight digits, and printing it in full would eat
/// the space the page title needs.
@visibleForTesting
String compactInk(int? balance, [String locale = 'en']) {
  if (balance == null) return '\u2014';
  final value = balance.abs();
  if (value < 10000) return '$balance';
  if (value < 1000000) return '${(balance / 1000).toStringAsFixed(0)}K';
  final millions = balance / 1000000;
  return millions.abs() < 10
      ? '${NumberFormat('0.0', locale).format(millions)}M'
      : '${millions.toStringAsFixed(0)}M';
}

/// Compact, live Story Ink balance shown on every authenticated top bar.
/// The repository broadcasts ledger changes after turns and purchases, while
/// resume/open refreshes cover grants made from another device or admin panel.
class EverloreInkBalanceChip extends StatefulWidget {
  final BillingWallet? previewWallet;

  const EverloreInkBalanceChip({super.key, this.previewWallet});

  @override
  State<EverloreInkBalanceChip> createState() => _InkBalanceChipState();
}

class _InkBalanceChipState extends State<EverloreInkBalanceChip>
    with WidgetsBindingObserver {
  BillingWallet? _wallet;
  StreamSubscription<BillingWallet>? _walletSub;
  StreamSubscription<void>? _signedOutSub;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _wallet = widget.previewWallet ?? BillingRepository.instance.cachedWallet;
    if (widget.previewWallet != null) {
      _loading = false;
    } else {
      WidgetsBinding.instance.addObserver(this);
      _walletSub = BillingRepository.instance.walletChanges.listen((wallet) {
        if (mounted) setState(() => _wallet = wallet);
      });
      // The balance is the account's. Signing out empties it (the readout
      // shows a dash, never the last account's number), and the next sign-in
      // reads the new account's.
      _signedOutSub = AuthService.onSignedOut.listen((_) {
        if (!mounted) return;
        setState(() {
          _wallet = null;
          _loading = false;
        });
      });
      AuthService.sessionEpoch.addListener(_onSessionEpoch);
      _loadWallet(forceRefresh: true);
    }
  }

  Future<void> _onSessionEpoch() async {
    // Sign-out bumps this too, with the token already gone: nothing to read.
    if (!await AuthService.isLoggedIn() || !mounted) return;
    await _loadWallet(forceRefresh: true);
  }

  @override
  void didUpdateWidget(EverloreInkBalanceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.previewWallet != oldWidget.previewWallet &&
        widget.previewWallet != null) {
      _wallet = widget.previewWallet;
      _loading = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.previewWallet != null) return;
    if (state == AppLifecycleState.resumed) {
      _loadWallet(forceRefresh: true);
    }
  }

  Future<void> _loadWallet({required bool forceRefresh}) async {
    try {
      final wallet = await BillingRepository.instance.wallet(
        forceRefresh: forceRefresh,
      );
      if (mounted) setState(() => _wallet = wallet);
    } catch (_) {
      // Keep the last known balance visible; the next resume retries.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    if (widget.previewWallet == null) {
      WidgetsBinding.instance.removeObserver(this);
      _walletSub?.cancel();
      _signedOutSub?.cancel();
      AuthService.sessionEpoch.removeListener(_onSessionEpoch);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wallet = _wallet;
    final isUnlimited = wallet?.unlimitedInk == true;
    final balance = wallet?.balance;
    final String semanticsLabel;
    if (isUnlimited) {
      semanticsLabel = l10n.sharedInkUnlimitedSemantic;
    } else if (balance == null) {
      semanticsLabel = l10n.sharedInkBalanceSemantic;
    } else {
      semanticsLabel = l10n.sharedInkCountSemantic(balance);
    }
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.sharedInkMembershipTooltip,
        child: GestureDetector(
          onTap: () => context.push('/membership?source=top_bar'),
          behavior: HitTestBehavior.opaque,
          // A number, not a button. It carries no fill and no border: three
          // bordered objects in a row is what made this corner read as a
          // clump, and of the three this is the one you look at rather than
          // press. The 40pt height is hit area only, so it still answers a
          // thumb aimed anywhere near it.
          //
          // The real mark, not a stand-in. It is one 256px source with no @2x
          // or @3x, which is still four times the pixels this needs — what
          // used to make it look like mud was being 22pt inside a bordered
          // pill wedged against two other bordered controls, not the asset.
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/icons/ink-logo.png',
                  width: 24,
                  height: 24,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) =>
                      const InkMark(size: 19, color: EverloreTheme.gold),
                ),
                const SizedBox(width: 5),
                if (_loading && wallet == null)
                  const EverloreRing(
                    size: 12,
                    color: EverloreTheme.goldDim,
                  )
                else if (isUnlimited)
                  const Icon(
                    Icons.all_inclusive,
                    size: 16,
                    color: EverloreTheme.parchment,
                  )
                else
                  Text(
                    compactInk(balance, context.l10n.localeName),
                    style: EverloreTheme.ui(
                      size: 13,
                      color: EverloreTheme.parchment,
                      weight: FontWeight.w700,
                    ).copyWith(
                      // Tabular figures so the number does not twitch as a
                      // turn spends the balance down.
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EverloreTopBarIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isLoading;

  const EverloreTopBarIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [EverloreTheme.void3, EverloreTheme.void1],
            ),
            border: Border.all(
              color: EverloreTheme.goldDim.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(1, 2),
              ),
            ],
          ),
          child: isLoading
              ? const Center(
                  child: EverloreRing(
                    size: 18,
                    color: EverloreTheme.goldDim,
                  ),
                )
              : Icon(icon, color: EverloreTheme.gold, size: 19),
        ),
      ),
    );
  }
}
