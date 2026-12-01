import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/nexus_theme.dart';
import '../../../../shared/widgets/everlore_sheet.dart';
import '../../l10n/l10n.dart';
import '../release_info.dart';
import '../update_cubit.dart';

/// Shows the update bottom sheet through the root navigator.
Future<void> showUpdateSheet({
  required BuildContext context,
  required ReleaseInfo info,
  required UpdateCubit cubit,
}) async {
  await showEverloreSheet<void>(
    context: context,
    builder: (_) => UpdateSheetWidget(
      info: info,
      cubit: cubit,
    ),
  );
  // Swiping it away counts as Later.
  // If updateNow() was tapped, cubit transitioned to UpdateDownloading.
  // If later() was tapped, cubit transitioned to UpdateIdle.
  // If dismissed without either (swipe down, tap outside barrier, back),
  // state remains UpdateSheet.
  if (cubit.state is UpdateSheet) {
    await cubit.later();
  }
}

/// The update bottom sheet: announces a new release, shows up to three short
/// lines of what is new, and lets the player choose "Update now" or "Later".
class UpdateSheetWidget extends StatefulWidget {
  final ReleaseInfo info;
  final UpdateCubit cubit;

  const UpdateSheetWidget({
    super.key,
    required this.info,
    required this.cubit,
  });

  @override
  State<UpdateSheetWidget> createState() => _UpdateSheetWidgetState();
}

class _UpdateSheetWidgetState extends State<UpdateSheetWidget> {
  bool _actionTaken = false;

  List<String> _notesFor(AppLocalizations l10n) {
    if (widget.info.notes.isEmpty) {
      return [l10n.updateFallbackNote];
    }
    return widget.info.notes.take(3).toList();
  }

  Future<void> _onUpdateNow() async {
    if (_actionTaken) return;
    _actionTaken = true;
    await widget.cubit.updateNow();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onLater() async {
    if (_actionTaken) return;
    _actionTaken = true;
    await widget.cubit.later();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notes = _notesFor(l10n);
    return SheetFrame(
      onDismiss: () {
        if (!_actionTaken) {
          _actionTaken = true;
          widget.cubit.later();
        }
        final nav = Navigator.maybeOf(context);
        if (nav != null && nav.canPop()) nav.pop();
      },
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _onUpdateNow,
              style: FilledButton.styleFrom(
                backgroundColor: EverloreTheme.gold,
                foregroundColor: EverloreTheme.void0,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.updateNow,
                style: EverloreTheme.ui(
                  size: 15,
                  weight: FontWeight.w700,
                  color: EverloreTheme.void0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: _onLater,
              style: TextButton.styleFrom(
                foregroundColor: EverloreTheme.ash,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.updateLater,
                style: EverloreTheme.ui(
                  size: 14,
                  weight: FontWeight.w600,
                  color: EverloreTheme.ash,
                ),
              ),
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            l10n.updateSheetTitle,
            style: EverloreTheme.serifDisplay(
              size: 20,
              color: EverloreTheme.parchment,
              weight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                note,
                style: EverloreTheme.aiText.copyWith(
                  fontSize: 15,
                  color: EverloreTheme.ash,
                  height: 1.45,
                ),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
