import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../app_routes.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../shared/widgets/everlore_sheet.dart';
import '../../l10n/l10n.dart';
import '../release_note.dart';
import '../whats_new_launcher.dart';

/// Shows the "What's new" bottom sheet through the root navigator.
Future<void> showWhatsNewSheet({
  required BuildContext context,
  required ReleaseNote note,
  required WhatsNewLauncher launcher,
  void Function(int build)? onSeeEverything,
}) async {
  await showEverloreSheet<void>(
    context: context,
    builder: (_) => WhatsNewSheetWidget(
      note: note,
      launcher: launcher,
      onSeeEverything: onSeeEverything,
    ),
  );
  if (launcher.state is WhatsNewSheet) {
    launcher.dismiss();
  }
}

/// The once-per-build "What's new" bottom sheet shown after updating.
///
/// Features a gold all-caps label, the title, up to three compact rows with
/// thumbnails/sparkles, a primary "See everything" button, and a quiet "Got it".
class WhatsNewSheetWidget extends StatefulWidget {
  final ReleaseNote note;
  final WhatsNewLauncher launcher;
  final void Function(int build)? onSeeEverything;

  const WhatsNewSheetWidget({
    super.key,
    required this.note,
    required this.launcher,
    this.onSeeEverything,
  });

  @override
  State<WhatsNewSheetWidget> createState() => _WhatsNewSheetWidgetState();
}

class _WhatsNewSheetWidgetState extends State<WhatsNewSheetWidget> {
  bool _actionTaken = false;

  void _onGotIt() {
    if (_actionTaken) return;
    _actionTaken = true;
    widget.launcher.dismiss();
    final nav = Navigator.maybeOf(context);
    if (nav != null && nav.canPop()) {
      nav.pop();
    }
  }

  void _onSeeEverything() {
    if (_actionTaken) return;
    _actionTaken = true;
    widget.launcher.dismiss();
    final nav = Navigator.maybeOf(context);
    if (nav != null && nav.canPop()) {
      nav.pop();
    }
    if (widget.onSeeEverything != null) {
      widget.onSeeEverything!(widget.note.build);
    } else {
      try {
        router.push('/whats-new/${widget.note.build}');
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = widget.note.items.take(3).toList();

    return SheetFrame(
      onDismiss: () {
        if (!_actionTaken) {
          _actionTaken = true;
          widget.launcher.dismiss();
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
              onPressed: _onSeeEverything,
              style: FilledButton.styleFrom(
                backgroundColor: EverloreTheme.gold,
                foregroundColor: EverloreTheme.void0,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.whatsNewSeeEverything,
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
              onPressed: _onGotIt,
              style: TextButton.styleFrom(
                foregroundColor: EverloreTheme.ash,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.whatsNewGotIt,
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
          const SizedBox(height: 4),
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
            widget.note.title,
            style: EverloreTheme.aiText.copyWith(
              fontSize: 22,
              color: EverloreTheme.parchment,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _SheetItemRow(item: items[i]),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SheetItemRow extends StatelessWidget {
  final ReleaseNoteItem item;

  const _SheetItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLeading(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EverloreTheme.aiText.copyWith(
                  fontSize: 16,
                  color: EverloreTheme.parchment,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EverloreTheme.ui(
                  size: 13,
                  color: EverloreTheme.ash,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeading() {
    final sparkleMark = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.auto_awesome,
        size: 22,
        color: EverloreTheme.gold,
      ),
    );

    final imageUrl = item.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) {
      return sparkleMark;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 56,
        height: 56,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          fadeInDuration: const Duration(milliseconds: 200),
          fadeOutDuration: const Duration(milliseconds: 100),
          placeholder: (context, url) => const ColoredBox(
            color: EverloreTheme.void2,
            child: SizedBox.expand(),
          ),
          errorWidget: (context, url, error) => sparkleMark,
        ),
      ),
    );
  }
}
