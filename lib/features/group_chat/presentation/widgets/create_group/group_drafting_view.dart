import 'dart:async';

import 'package:flutter/material.dart';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/group_chat/state/create_group_state.dart';
import 'package:everlore/shared/widgets/realm_backdrop.dart';

/// Full-bleed wait screen while the server drafts the group chat.
/// Features forge-group-cover.webp, 3-stop void0 gradient scrim, EmberOverlay,
/// rotating lines using real names from the draft form, and a thin progress indicator.
class GroupDraftingView extends StatefulWidget {
  final CreateGroupState state;

  const GroupDraftingView({super.key, required this.state});

  @override
  State<GroupDraftingView> createState() => _GroupDraftingViewState();
}

class _GroupDraftingViewState extends State<GroupDraftingView> {
  Timer? _rotationTimer;
  int _lineIndex = 0;

  @override
  void initState() {
    super.initState();
    _rotationTimer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (mounted) {
        setState(() {
          _lineIndex++;
        });
      }
    });
  }

  @override
  void dispose() {
    _rotationTimer?.cancel();
    super.dispose();
  }

  List<String> _buildRotatingLines(AppLocalizations l10n) {
    final names = widget.state.form.people
        .map((p) => p.name.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    if (names.isEmpty) {
      return [
        l10n.groupCreateDraftingGenericWants,
        l10n.groupCreateDraftingGenericTalks,
        l10n.groupCreateDraftingGenericLooks,
        l10n.groupCreateDraftingArgue,
      ];
    }

    final lines = <String>[];
    for (var i = 0; i < names.length; i++) {
      final name = names[i];
      lines.add(l10n.groupCreateDraftingPersonWants(name));
      lines.add(l10n.groupCreateDraftingPersonTalks(name));
      lines.add(l10n.groupCreateDraftingPersonLooks(name));
    }
    lines.add(l10n.groupCreateDraftingArgue);
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = _buildRotatingLines(l10n);
    final currentIndex = lines.isNotEmpty ? _lineIndex % lines.length : 0;
    final currentLine = lines.isNotEmpty ? lines[currentIndex] : '';

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Full-bleed cover art
        Image.asset(
          'assets/art/forge-group-cover.webp',
          fit: BoxFit.cover,
          alignment: Alignment.center,
          cacheWidth: 1080,
        ),

        // 2. 3-stop void0 gradient scrim
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  EverloreTheme.void0.withValues(alpha: 0.25),
                  EverloreTheme.void0.withValues(alpha: 0.50),
                  EverloreTheme.void0.withValues(alpha: 0.94),
                ],
                stops: const [0.0, 0.50, 1.0],
              ),
            ),
          ),
        ),

        // 3. Drifting embers
        const EmberOverlay(),

        // 4. Centered text block starting about 62% down with side padding 32
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final topOffset = constraints.maxHeight * 0.62;

              return Padding(
                padding: EdgeInsets.fromLTRB(32, topOffset, 32, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.groupCreateDraftingTitle,
                      textAlign: TextAlign.center,
                      style: EverloreTheme.aiText.copyWith(
                        fontSize: 28,
                        color: EverloreTheme.parchment,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        currentLine,
                        key: ValueKey('line_${currentIndex}_$currentLine'),
                        textAlign: TextAlign.center,
                        style: EverloreTheme.aiText.copyWith(
                          fontSize: 17,
                          color: EverloreTheme.gold,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SizedBox(
                      width: 120,
                      height: 2,
                      child: LinearProgressIndicator(
                        backgroundColor: EverloreTheme.void4,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          EverloreTheme.gold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.groupCreateDraftingEta,
                      textAlign: TextAlign.center,
                      style: EverloreTheme.ui(
                        size: 12,
                        color: EverloreTheme.ash,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
