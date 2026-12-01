import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/nexus_theme.dart';
import '../../l10n/l10n.dart';
import '../update_cubit.dart';

/// Small, non-blocking bar under the status bar that announces a completed
/// background update download and offers "Restart" to apply it.
///
/// It sits at the top because the bottom belongs to the tab bar and the story
/// composer, and it stays until tapped; [onClose] hides it for this session
/// (the update still applies the next time the app starts).
class UpdateReadyNotice extends StatelessWidget {
  final UpdateCubit? cubit;
  final VoidCallback? onClose;

  const UpdateReadyNotice({super.key, this.cubit, this.onClose});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final effectiveCubit = cubit ?? context.read<UpdateCubit>();
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.only(left: 16, right: 4),
                    decoration: BoxDecoration(
                      color: EverloreTheme.void2.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: EverloreTheme.goldDim.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.system_update_rounded,
                          size: 18,
                          color: EverloreTheme.gold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.updateReadyLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EverloreTheme.ui(
                              size: 14,
                              weight: FontWeight.w600,
                              color: EverloreTheme.parchment,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => unawaited(effectiveCubit.restart()),
                          style: TextButton.styleFrom(
                            foregroundColor: EverloreTheme.gold,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            l10n.updateRestart,
                            style: EverloreTheme.ui(
                              size: 14,
                              weight: FontWeight.w700,
                              color: EverloreTheme.gold,
                            ),
                          ),
                        ),
                        if (onClose != null)
                          // No tooltip: this bar sits above the navigator,
                          // where there is no Overlay for one to draw on.
                          Semantics(
                            button: true,
                            label: l10n.exploreFilterCloseTooltip,
                            child: InkResponse(
                              onTap: onClose,
                              radius: 20,
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: EverloreTheme.ash,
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
          ),
        ),
      ),
    );
  }
}
