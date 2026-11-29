import 'package:flutter/material.dart';

import '../../../../app/layout/responsive.dart';
import '../../../../app/theme/nexus_theme.dart';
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
    final maxHeight = context.layout.sheetBodyMaxHeight(chrome: 104);
    final hasDescription = state.description.trim().isNotEmpty;
    final buttonLabel = state.intro == GroupIntro.first
        ? 'Join the chat'
        : 'Back to the chat';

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
                        'About this group',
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
                    if (state.members.isNotEmpty) ...[
                      Text(
                        "Who's here",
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
}
