import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/nexus_theme.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../shared/widgets/everlore_top_bar.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../state/chats_cubit.dart';
import '../../state/chats_state.dart';
import '../widgets/group_cover_card.dart';

/// Screen displaying the full two-column grid of all joinable group chats.
class AllGroupsScreen extends StatelessWidget {
  const AllGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: EverloreTheme.void0,
      body: Column(
        children: [
          EverloreTopBar(
            title: l10n.groupChatJoinGroupTitle,
            showBack: true,
          ),
          Expanded(
            child: BlocBuilder<ChatsCubit, ChatsState>(
              builder: (context, state) {
                if (state.isLoading && !state.hasLoaded) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 2 / 3,
                          ),
                      itemCount: 6,
                      itemBuilder: (_, __) => const LoadingShimmer(
                        width: double.infinity,
                        height: double.infinity,
                        radius: 16,
                      ),
                    ),
                  );
                }

                final joinable = state.joinable;

                return RefreshIndicator(
                  color: EverloreTheme.gold,
                  backgroundColor: EverloreTheme.void2,
                  onRefresh: () => context.read<ChatsCubit>().refresh(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (joinable.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                l10n.groupChatNoGroupsToJoin,
                                textAlign: TextAlign.center,
                                style: EverloreTheme.aiText.copyWith(
                                  fontSize: 16,
                                  color: EverloreTheme.ash,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 2 / 3,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return GroupCoverCard(
                                  template: joinable[index],
                                );
                              },
                              childCount: joinable.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
