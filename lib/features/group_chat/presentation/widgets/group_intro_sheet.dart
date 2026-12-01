import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/layout/responsive.dart';
import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../shared/app_icons.dart';
import '../../../../shared/story_language.dart';
import '../../../../shared/widgets/everlore_ring.dart';
import '../../../../shared/widgets/everlore_sheet.dart';
import '../../models/group_chat_models.dart';
import '../../state/group_chat_cubit.dart';
import '../../state/group_chat_state.dart';
import 'member_avatar.dart';

/// Bottom sheet presenting the group's premise and cast on first visit or when
/// reopened from the room header.
class GroupIntroSheet extends StatelessWidget {
  final GroupChatCubit cubit;
  final GroupChatState state;

  const GroupIntroSheet({super.key, required this.cubit, required this.state});

  /// The card on screen, if any; see [closeIfOpen].
  static Route<void>? _route;

  /// Shows the card as a modal bottom sheet.
  ///
  /// However the sheet is closed (button, swipe down, barrier tap, or back),
  /// [cubit.dismissIntro] is called once after dismissal, unless the room has
  /// already closed its cubit (see [closeIfOpen]).
  static Future<void> show(
    BuildContext context, {
    required GroupChatCubit cubit,
    required GroupChatState state,
  }) async {
    // The room screen keeps one open at a time (`_introShowing`).
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = ModalBottomSheetRoute<void>(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      builder: (_) => GroupIntroSheet(cubit: cubit, state: state),
    );
    _route = route;
    try {
      await navigator.push(route);
    } finally {
      if (identical(_route, route)) _route = null;
      if (!cubit.isClosed) await cubit.dismissIntro();
    }
  }

  /// Takes the card away with its room. It sits on the root navigator, so a
  /// room popped from under it (a sign-in finishing, a deep link) would leave
  /// it over whatever screen is next. Removed this way it isn't marked seen,
  /// so it opens again on the next real visit.
  static void closeIfOpen() {
    final route = _route;
    _route = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxHeight = context.layout.sheetBodyMaxHeight(chrome: 104);
    final hasDescription = state.description.trim().isNotEmpty;
    final buttonLabel = state.intro == GroupIntro.first
        ? l10n.groupRoomIntroJoinCta
        : l10n.groupRoomIntroBackCta;

    return Container(
      decoration: const BoxDecoration(
        color: EverloreTheme.void1,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(color: EverloreTheme.goldDim, width: 1.2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle matching MembersSheet
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EverloreTheme.ash.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasDescription) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.groupRoomAboutTooltip,
                        style: EverloreTheme.caption.copyWith(
                          color: EverloreTheme.gold,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.description,
                        style: EverloreTheme.aiText.copyWith(
                          fontSize: 16,
                          height: 1.5,
                          color: EverloreTheme.parchment,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    BlocBuilder<GroupChatCubit, GroupChatState>(
                      bloc: cubit,
                      builder: (context, liveState) {
                        if (liveState.replyLanguages.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return _buildChatLanguageRow(
                          context,
                          l10n,
                          replyLanguages: liveState.replyLanguages,
                          replyLanguage: liveState.replyLanguage,
                          changingLanguage: liveState.changingLanguage,
                          languageError: liveState.languageError,
                        );
                      },
                    ),
                    if (state.members.isNotEmpty) ...[
                      Text(
                        l10n.groupRoomIntroWhosHere,
                        style: EverloreTheme.caption.copyWith(
                          color: EverloreTheme.gold,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (var i = 0; i < state.members.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            color: EverloreTheme.white10,
                            height: 1,
                          ),
                        _buildMemberRow(state.members[i]),
                      ],
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: EverloreTheme.gold,
                    foregroundColor: EverloreTheme.void0,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    style: EverloreTheme.ui(
                      size: 15,
                      weight: FontWeight.w700,
                      color: EverloreTheme.void0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberRow(GroupMember member) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          MemberAvatar(member: member, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  member.name,
                  style: EverloreTheme.ui(
                    size: 15,
                    weight: FontWeight.w600,
                    color: EverloreTheme.parchment,
                  ),
                ),
                if (member.role.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    member.role,
                    style: EverloreTheme.caption.copyWith(
                      color: EverloreTheme.ash,
                      fontSize: 12,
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

  Widget _buildChatLanguageRow(
    BuildContext context,
    AppLocalizations l10n, {
    required List<StoryLanguage> replyLanguages,
    required String replyLanguage,
    required bool changingLanguage,
    required GroupChatError? languageError,
  }) {
    final currentLang = replyLanguages.firstWhere(
      (l) => l.code == replyLanguage,
      orElse: () => StoryLanguage(
        code: replyLanguage,
        label: replyLanguage.toUpperCase(),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: changingLanguage
                  ? null
                  : () => _openLanguagePicker(context),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.groupRoomChatLanguage,
                        style: EverloreTheme.caption.copyWith(
                          color: EverloreTheme.gold,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    if (changingLanguage) ...[
                      const EverloreRing(
                        size: 14,
                        color: EverloreTheme.gold,
                        delay: Duration.zero,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      currentLang.label,
                      style: EverloreTheme.ui(
                        size: 14,
                        color: EverloreTheme.parchment,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: EverloreTheme.ash,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (languageError != null) ...[
            const SizedBox(height: 6),
            Text(
              _languageErrorMessage(l10n, languageError),
              style: EverloreTheme.ui(
                size: 12,
                color: EverloreTheme.crimson,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openLanguagePicker(BuildContext context) {
    showEverloreSheet<void>(
      context: context,
      builder: (sheetContext) => BlocBuilder<GroupChatCubit, GroupChatState>(
        bloc: cubit,
        builder: (context, liveState) {
          final l10n = context.l10n;
          final activeLanguages = liveState.replyLanguages;
          final activeCode = liveState.replyLanguage;
          final isChanging = liveState.changingLanguage;
          final error = liveState.languageError;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SheetGrabHandle(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const EvIcon(AppIcons.voice, size: 18),
                      const SizedBox(width: 7),
                      Text(
                        l10n.groupRoomChatLanguageHeading,
                        style: EverloreTheme.ui(
                          size: 11,
                          weight: FontWeight.w700,
                          spacing: 1.5,
                          color: EverloreTheme.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 0; i < activeLanguages.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _LanguageSegOption(
                          label: activeLanguages[i].label,
                          selected: activeCode == activeLanguages[i].code,
                          isSwitching:
                              isChanging &&
                              activeCode == activeLanguages[i].code,
                          onTap: isChanging
                              ? () {}
                              : () {
                                  Navigator.of(sheetContext).pop();
                                  cubit.setReplyLanguage(
                                    activeLanguages[i].code,
                                  );
                                },
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.playSettingsStoryLanguageBlurb,
                    style: EverloreTheme.ui(
                      size: 11,
                      color: EverloreTheme.ash,
                      height: 1.4,
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _languageErrorMessage(l10n, error),
                      style: EverloreTheme.ui(
                        size: 12,
                        color: EverloreTheme.crimson,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String _languageErrorMessage(AppLocalizations l10n, GroupChatError error) {
  return switch (error) {
    GroupChatError.offline => l10n.groupRoomErrorOffline,
    GroupChatError.rateLimited => l10n.groupRoomErrorRateLimited,
    GroupChatError.signInRequired => l10n.groupRoomErrorSignInRequired,
    GroupChatError.busy => l10n.groupRoomErrorBusy,
    _ => l10n.groupRoomErrorFailed,
  };
}

class _LanguageSegOption extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isSwitching;
  final VoidCallback onTap;

  const _LanguageSegOption({
    required this.label,
    required this.selected,
    this.isSwitching = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            constraints: const BoxConstraints(minHeight: 44.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: selected
                  ? EverloreTheme.violet.withValues(alpha: 0.15)
                  : EverloreTheme.void3,
              border: Border.all(
                color: selected
                    ? EverloreTheme.violet.withValues(alpha: 0.5)
                    : EverloreTheme.goldDim.withValues(alpha: 0.2),
              ),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected && isSwitching) ...[
                    const EverloreRing(
                      size: 14,
                      color: EverloreTheme.gold,
                      delay: Duration.zero,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EverloreTheme.ui(
                        size: 13,
                        color: selected
                            ? EverloreTheme.parchment
                            : EverloreTheme.ash,
                        weight: selected ? FontWeight.w600 : FontWeight.w400,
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
