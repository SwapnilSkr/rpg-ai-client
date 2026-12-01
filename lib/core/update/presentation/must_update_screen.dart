import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/nexus_theme.dart';
import '../../../../shared/widgets/neu.dart';
import '../../l10n/l10n.dart';
import '../release_info.dart';
import '../update_cubit.dart';

/// The must-update screen: full screen with no back and no way past it,
/// drawn when the app's build is below the server's minimum floor.
class MustUpdateScreen extends StatefulWidget {
  final ReleaseInfo info;
  final UpdateCubit? cubit;

  const MustUpdateScreen({
    super.key,
    required this.info,
    this.cubit,
  });

  @override
  State<MustUpdateScreen> createState() => _MustUpdateScreenState();
}

class _MustUpdateScreenState extends State<MustUpdateScreen>
    with WidgetsBindingObserver {
  bool _opening = false;
  bool _openFailed = false;

  UpdateCubit get _cubit => widget.cubit ?? context.read<UpdateCubit>();

  List<String> _notesFor(AppLocalizations l10n) {
    if (widget.info.notes.isEmpty) {
      return [l10n.updateFallbackNote];
    }
    return widget.info.notes.take(3).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// System back does nothing — there is no way past this screen.
  @override
  Future<bool> didPopRoute() async => true;

  Future<void> _onUpdate() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _openFailed = false;
    });

    final ok = await _cubit.openStore();
    if (mounted) {
      setState(() {
        _opening = false;
        if (!ok) {
          _openFailed = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notes = _notesFor(l10n);
    return PopScope(
      canPop: false,
      child: Material(
        color: EverloreTheme.void1,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minH = constraints.hasBoundedHeight
                  ? (constraints.maxHeight - 40).clamp(0.0, double.infinity)
                  : 0.0;
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minH),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        const ForgeMark(size: 76),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Text(
                            'EVERLORE',
                            style: GoogleFonts.cinzel(
                              color: EverloreTheme.gold,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.updateMustTitle,
                          textAlign: TextAlign.center,
                          // Regular weight only: the app bundles EB Garamond
                          // Regular, and a heavier weight falls back to a
                          // system sans with runtime font fetching off.
                          style: EverloreTheme.aiText.copyWith(
                            color: EverloreTheme.parchment,
                            fontSize: 26,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final note in notes)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    note,
                                    textAlign: TextAlign.center,
                                    style: EverloreTheme.aiText.copyWith(
                                      fontSize: 15,
                                      color: EverloreTheme.ash,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: NeuButton(
                            label: l10n.updateAction,
                            loading: _opening,
                            loadingLabel: l10n.updateOpening,
                            onTap: _onUpdate,
                          ),
                        ),
                        if (_openFailed) ...[
                          const SizedBox(height: 14),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Text(
                              l10n.updatePlayStoreFallback,
                              textAlign: TextAlign.center,
                              style: EverloreTheme.aiText.copyWith(
                                fontSize: 14,
                                color: EverloreTheme.ash,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
