import 'package:flutter/material.dart';
import '../../../core/telemetry/telemetry.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../state/forge_world_cubit.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/models/world_template.dart';
import '../data/meaningful_edit_detector.dart';
import 'widgets/voice_picker.dart';
import 'widgets/image_forge.dart';
import 'widgets/autofill_card.dart';
import 'widgets/world_status_chip.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../../../shared/widgets/everlore_sheet.dart';

// ─────────────────────────────────────────────
// Entry point
// ─────────────────────────────────────────────

class ForgeWorldScreen extends StatefulWidget {
  final WorldTemplate? existing;

  const ForgeWorldScreen({super.key, this.existing});

  @override
  State<ForgeWorldScreen> createState() => _ForgeWorldScreenState();
}

class _ForgeWorldScreenState extends State<ForgeWorldScreen> {
  late final ForgeWorldCubit _cubit;

  // Step 0 controllers
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;

  // Step 1 controllers
  late final TextEditingController _seedCtrl;
  late final TextEditingController _openingCtrl;

  // Step 2 controllers
  late final TextEditingController _loreCtrl;
  late final TextEditingController _tagInputCtrl;

  // AI autofill
  int _lastAutofillStamp = 0;

  @override
  void initState() {
    super.initState();
    _cubit = ForgeWorldCubit(existing: widget.existing);
    // Once per opening of the forge; a rebuild does not reach initState.
    Telemetry.instance.track('library_action', {
      'action': 'world_forge_opened',
      'mode': widget.existing == null ? 'new' : 'edit',
    });
    final s = _cubit.state;
    _titleCtrl = TextEditingController(text: s.title);
    _descCtrl = TextEditingController(text: s.description);
    _seedCtrl = TextEditingController(text: s.seedPrompt);
    _openingCtrl = TextEditingController(text: s.openingLine);
    _loreCtrl = TextEditingController(text: s.globalLore);
    _tagInputCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _cubit.close();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _seedCtrl.dispose();
    _openingCtrl.dispose();
    _loreCtrl.dispose();
    _tagInputCtrl.dispose();
    super.dispose();
  }

  // Push AI-drafted text back into the step controllers so the form shows it.
  void _syncFromState(ForgeWorldState s) {
    _titleCtrl.text = s.title;
    _descCtrl.text = s.description;
    _seedCtrl.text = s.seedPrompt;
    _openingCtrl.text = s.openingLine;
    _loreCtrl.text = s.globalLore;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ForgeWorldCubit, ForgeWorldState>(
        listener: (context, state) {
          if (state.autofillStamp != _lastAutofillStamp) {
            _lastAutofillStamp = state.autofillStamp;
            _syncFromState(state);
          }
          if (state.result != null) {
            context.go('/my-worlds');
          }
        },
        builder: (context, state) {
          return PopScope(
            // Nothing is saved until the world is forged, so the back gesture
            // threw away every step typed so far without a word. Ask first.
            canPop: !state.hasUnsavedWork,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              if (await _confirmDiscard(context) && context.mounted) {
                context.pop();
              }
            },
            child: Scaffold(
              backgroundColor: EverloreTheme.void1,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/art/forge-world-cover.webp',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        // This is a five-step form, not a hero page: field
                        // labels and their helper lines sit directly on the
                        // backdrop the whole way down. At a 0.32 top stop the
                        // cover art read straight through "World Name" and the
                        // line under it. Keep the art behind the title, but
                        // give the form something to be read against.
                        colors: [
                          EverloreTheme.void1.withValues(alpha: 0.62),
                          EverloreTheme.void1.withValues(alpha: 0.82),
                          EverloreTheme.void0.withValues(alpha: 0.92),
                        ],
                        stops: const [0, 0.46, 1],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        _ForgeHeader(
                          step: state.step,
                          isEditing: widget.existing != null,
                          existing: widget.existing,
                          onBack: () async {
                            if (state.step > 0) {
                              _cubit.prevStep();
                              return;
                            }
                            if (await _confirmDiscard(context) &&
                                context.mounted) {
                              context.pop();
                            }
                          },
                        ),
                        _StepProgress(step: state.step),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                            child: _buildStep(context, state),
                          ),
                        ),
                        if (state.error != null)
                          _ErrorBar(
                            message: state.error!,
                            onDismiss: () =>
                                context.read<ForgeWorldCubit>().clearError(),
                          ),
                        _ForgeNavBar(
                          step: state.step,
                          canProceed: state.canProceed,
                          isSubmitting: state.isSubmitting,
                          onNext: () => _cubit.nextStep(),
                          onForge: () => _handleSave(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    final existing = widget.existing;
    if (existing != null &&
        MeaningfulEditDetector.shouldConfirmResubmit(
          existing,
          _cubit.buildPayload(),
        )) {
      final l10n = context.l10n;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: EverloreTheme.void2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: EverloreTheme.goldDim.withValues(alpha: 0.3),
            ),
          ),
          title: Text(
            l10n.forgeResubmitTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          content: Text(
            l10n.forgeResubmitBody,
            style: const TextStyle(
              color: EverloreTheme.ash,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                l10n.groupCreateLeaveCancel,
                style: const TextStyle(color: EverloreTheme.ash),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                l10n.forgeResubmitConfirm,
                style: const TextStyle(color: EverloreTheme.gold),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }
    _cubit.forge();
  }

  /// Shared by the system back gesture and the header arrow, so both routes
  /// out of a half-built world behave the same way.
  Future<bool> _confirmDiscard(BuildContext context) async {
    if (!_cubit.state.hasUnsavedWork) return true;
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EverloreTheme.void2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: EverloreTheme.goldDim.withValues(alpha: 0.3)),
        ),
        title: Text(
          l10n.forgeDiscardWorldTitle,
          style: EverloreTheme.serifDisplay(
            size: 18,
            color: EverloreTheme.parchment,
          ),
        ),
        content: Text(
          l10n.forgeDiscardBody,
          style: const TextStyle(
            color: EverloreTheme.ash,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.forgeDiscardKeepButton,
              style: const TextStyle(color: EverloreTheme.ash),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.forgeDiscardConfirmButton,
              style: const TextStyle(color: EverloreTheme.crimson),
            ),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Widget _buildStep(BuildContext context, ForgeWorldState state) {
    switch (state.step) {
      case 0:
        return _Step0Essence(
          key: const ValueKey(0),
          titleCtrl: _titleCtrl,
          descCtrl: _descCtrl,
          cubit: _cubit,
          state: state,
        );
      case 1:
        return _Step1Voice(
          key: const ValueKey(1),
          seedCtrl: _seedCtrl,
          openingCtrl: _openingCtrl,
          cubit: _cubit,
          state: state,
        );
      case 2:
        return _Step2Lore(
          key: const ValueKey(2),
          loreCtrl: _loreCtrl,
          tagInputCtrl: _tagInputCtrl,
          cubit: _cubit,
          state: state,
        );
      case 3:
        return _Step3Stats(key: const ValueKey(3), cubit: _cubit, state: state);
      case 4:
        return _Step4Portrait(
          key: const ValueKey(4),
          cubit: _cubit,
          state: state,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// ─────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────

const _stepCount = 5;

String _forgeStepName(int step, AppLocalizations l10n) {
  return switch (step) {
    0 => l10n.forgeStepEssence,
    1 => l10n.forgeStepVoice,
    2 => l10n.forgeStepLore,
    3 => l10n.forgeStepForces,
    _ => l10n.forgeStepPortrait,
  };
}

class _ForgeHeader extends StatelessWidget {
  final int step;
  final bool isEditing;
  final WorldTemplate? existing;
  final VoidCallback onBack;

  const _ForgeHeader({
    required this.step,
    required this.isEditing,
    this.existing,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: EverloreTheme.ash,
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.auto_fix_high, color: EverloreTheme.gold, size: 16),
          const SizedBox(width: 6),
          // 2.5 of letter-spacing at large system text is enough to push the
          // step counter off a 320pt screen.
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    isEditing
                        ? l10n.forgeHeaderEditWorld
                        : l10n.forgeHeaderForgeWorld,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EverloreTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.5,
                    ),
                  ),
                ),
                if (isEditing && existing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: WorldStatusChip(template: existing!, showNote: false),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${step + 1} / $_stepCount',
            style: const TextStyle(color: EverloreTheme.ash, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step progress bar
// ─────────────────────────────────────────────

class _StepProgress extends StatelessWidget {
  final int step;
  const _StepProgress({required this.step});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _forgeStepName(step, l10n),
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_stepCount, (i) {
              final filled = i <= step;
              final active = i == step;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: active ? 3 : 2,
                  margin: EdgeInsets.only(right: i < _stepCount - 1 ? 4 : 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: filled
                        ? (active ? EverloreTheme.gold : EverloreTheme.goldDim)
                        : EverloreTheme.void4,
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: EverloreTheme.gold.withValues(alpha: 0.5),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom nav bar
// ─────────────────────────────────────────────

class _ForgeNavBar extends StatelessWidget {
  final int step;
  final bool canProceed;
  final bool isSubmitting;
  final VoidCallback onNext;
  final VoidCallback onForge;

  const _ForgeNavBar({
    required this.step,
    required this.canProceed,
    required this.isSubmitting,
    required this.onNext,
    required this.onForge,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLast = step == _stepCount - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: EverloreTheme.void0.withValues(alpha: 0.86),
        border: Border(
          top: BorderSide(color: EverloreTheme.goldDim.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        children: [
          if (step > 0) ...[
            _NavSecondaryBtn(
              label: l10n.groupChatBackLabel,
              onTap: () => context.read<ForgeWorldCubit>().prevStep(),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: isLast
                ? _ForgeButton(isSubmitting: isSubmitting, onForge: onForge)
                : _NextButton(canProceed: canProceed, onNext: onNext),
          ),
        ],
      ),
    );
  }
}

class _NavSecondaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NavSecondaryBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: EverloreTheme.void3.withValues(alpha: 0.86),
          border: Border.all(
            color: EverloreTheme.goldDim.withValues(alpha: 0.2),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: EverloreTheme.ash,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  final bool canProceed;
  final VoidCallback onNext;
  const _NextButton({required this.canProceed, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: canProceed ? onNext : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: canProceed
              ? const LinearGradient(
                  colors: [EverloreTheme.goldGlow, EverloreTheme.gold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: canProceed ? null : EverloreTheme.void3,
          boxShadow: canProceed
              ? [
                  BoxShadow(
                    color: EverloreTheme.gold.withValues(alpha: 0.3),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    l10n.onboardingContinue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: canProceed ? EverloreTheme.void1 : EverloreTheme.ash,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: canProceed ? EverloreTheme.void1 : EverloreTheme.ash,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ForgeButton extends StatelessWidget {
  final bool isSubmitting;
  final VoidCallback onForge;
  const _ForgeButton({required this.isSubmitting, required this.onForge});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: isSubmitting ? null : onForge,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFFF0C86A), Color(0xFFD4A843), Color(0xFF8A6820)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: EverloreTheme.gold.withValues(alpha: 0.45),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: isSubmitting
              ? const EverloreRing(
                  size: 20,
                  color: EverloreTheme.void0,
                )
              // The label is unconstrained inside a Row that also carries
              // "Back", so at large system text the last word of the whole
              // flow's CTA ran 62px past the button. Shrink it to fit rather
              // than cut it — this is the one control that finishes a world.
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_fix_high,
                        color: EverloreTheme.void1,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.forgeSubmitButton,
                        maxLines: 1,
                        style: const TextStyle(
                          color: EverloreTheme.void1,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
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

// ─────────────────────────────────────────────
// Error bar
// ─────────────────────────────────────────────

class _ErrorBar extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  const _ErrorBar({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: EverloreTheme.crimson.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: EverloreTheme.crimson.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: EverloreTheme.crimson,
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: EverloreTheme.crimson,
                fontSize: 13,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(
              Icons.close,
              color: EverloreTheme.crimson,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Shared form helpers
// ─────────────────────────────────────────────

class _FormLabel extends StatelessWidget {
  final String label;
  final String? hint;
  final bool required;

  /// When both [maxLength] and [counterFor] are provided, a live "n / max"
  /// counter is shown to the right of the label.
  final int? maxLength;
  final TextEditingController? counterFor;

  const _FormLabel({
    required this.label,
    this.hint,
    this.required = false,
    this.maxLength,
    this.counterFor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  if (required) ...[
                    const SizedBox(width: 4),
                    const Text(
                      '*',
                      style: TextStyle(color: EverloreTheme.gold, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            if (maxLength != null && counterFor != null)
              _LiveCount(controller: counterFor!, max: maxLength!),
          ],
        ),
        if (hint != null) ...[
          const SizedBox(height: 3),
          Text(
            hint!,
            style: const TextStyle(
              color: EverloreTheme.ash,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

InputDecoration _fieldDecoration(String placeholder) {
  return InputDecoration(
    hintText: placeholder,
    hintStyle: const TextStyle(color: EverloreTheme.ash, fontSize: 14),
    counterText: '',
    filled: true,
    fillColor: EverloreTheme.void4.withValues(alpha: 0.6),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: EverloreTheme.goldDim.withValues(alpha: 0.2),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: EverloreTheme.goldDim.withValues(alpha: 0.2),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: EverloreTheme.gold, width: 1.2),
    ),
  );
}

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value
              ? activeColor.withValues(alpha: 0.08)
              : EverloreTheme.void2,
          border: Border.all(
            color: value
                ? activeColor.withValues(alpha: 0.45)
                : EverloreTheme.goldDim.withValues(alpha: 0.15),
            width: value ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value
                    ? activeColor.withValues(alpha: 0.12)
                    : EverloreTheme.void3,
              ),
              child: Icon(
                icon,
                color: value ? activeColor : EverloreTheme.ash,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: value
                          ? EverloreTheme.parchment
                          : EverloreTheme.ash,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            // The description is Expanded and the switch is not, so a long
            // subtitle wraps to exactly the switch's left edge and its last
            // word touches the control — at large text "…full world —" ran
            // straight into it.
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: value ? activeColor : EverloreTheme.void4,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: EverloreTheme.parchment,
                    boxShadow: [
                      if (value)
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.4),
                          blurRadius: 6,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step 0 — The Essence
// ─────────────────────────────────────────────

class _Step0Essence extends StatelessWidget {
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final ForgeWorldCubit cubit;
  final ForgeWorldState state;

  const _Step0Essence({
    super.key,
    required this.titleCtrl,
    required this.descCtrl,
    required this.cubit,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepIntro(
            icon: Icons.auto_stories,
            text: l10n.forgeEssenceIntro,
          ),
          const SizedBox(height: 16),
          AutofillLauncher(
            target: 'world',
            busy: state.isAutofilling,
            error: state.autofillError,
            isSentient: state.isSentient,
            isNsfwCapable: state.isNsfwCapable,
            onSetSentient: cubit.setIsSentient,
            onSetNsfw: cubit.setIsNsfwCapable,
            onGenerate: (brief) => cubit.autofillAll(brief: brief),
          ),
          const SizedBox(height: 24),
          _FormLabel(
            label: l10n.forgeWorldNameLabel,
            hint: l10n.forgeWorldNameHint,
            required: true,
            maxLength: 60,
            counterFor: titleCtrl,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: titleCtrl,
            onChanged: cubit.setTitle,
            maxLength: 60,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 15,
            ),
            decoration: _fieldDecoration(l10n.forgeWorldNamePlaceholder),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 20),
          _FormLabel(
            label: l10n.forgeWorldDescLabel,
            hint: l10n.forgeWorldDescHint,
            required: true,
            maxLength: 400,
            counterFor: descCtrl,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: descCtrl,
            onChanged: cubit.setDescription,
            maxLength: 400,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 14,
              height: 1.5,
            ),
            decoration: _fieldDecoration(l10n.forgeWorldDescPlaceholder),
            maxLines: 4,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.forgeWorldTypeHeading,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          _ToggleCard(
            icon: Icons.psychology_alt,
            title: l10n.forgeWorldTypeSentient,
            subtitle: l10n.forgeWorldTypeSentientSubtitle,
            value: state.isSentient,
            activeColor: EverloreTheme.violet,
            onChanged: cubit.setIsSentient,
          ),
          const SizedBox(height: 8),
          _ToggleCard(
            icon: Icons.auto_stories,
            title: l10n.forgeWorldTypeGameMaster,
            subtitle: l10n.forgeWorldTypeGameMasterSubtitle,
            value: !state.isSentient,
            activeColor: EverloreTheme.cyan,
            onChanged: (v) => cubit.setIsSentient(!v),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.forgeContentHeading,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          _ToggleCard(
            icon: Icons.shield_outlined,
            title: l10n.forgeMatureRealmTitle,
            subtitle: l10n.forgeMatureRealmSubtitle,
            value: state.isNsfwCapable,
            activeColor: EverloreTheme.crimson,
            onChanged: cubit.setIsNsfwCapable,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step 4 — Portrait
// ─────────────────────────────────────────────

class _Step4Portrait extends StatelessWidget {
  final ForgeWorldCubit cubit;
  final ForgeWorldState state;

  const _Step4Portrait({super.key, required this.cubit, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepIntro(
            icon: Icons.image_outlined,
            text: l10n.forgePortraitIntro,
          ),
          const SizedBox(height: 24),
          ImageForge(
            imageUrl: state.imageUrl,
            prompt: state.imagePrompt,
            busy: state.isImageBusy,
            error: state.imageError,
            onPromptChanged: cubit.setImagePrompt,
            onGenerate: cubit.generateImage,
            onUpload: cubit.uploadImage,
            promptFieldKey: ValueKey('wimg_${state.autofillStamp}'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step 1 — Oracle's Voice
// ─────────────────────────────────────────────

class _Step1Voice extends StatelessWidget {
  final TextEditingController seedCtrl;
  final TextEditingController openingCtrl;
  final ForgeWorldCubit cubit;
  final ForgeWorldState state;

  const _Step1Voice({
    super.key,
    required this.seedCtrl,
    required this.openingCtrl,
    required this.cubit,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepIntro(
            icon: Icons.record_voice_over,
            text: l10n.forgeVoiceIntro,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: EverloreTheme.violet.withValues(alpha: 0.08),
              border: Border.all(
                color: EverloreTheme.violetDim.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      color: EverloreTheme.violetBright,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.forgeVoiceTipsTitle,
                        style: const TextStyle(
                          color: EverloreTheme.violetBright,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Tip(text: l10n.forgeVoiceTipTone),
                _Tip(text: l10n.forgeVoiceTipGenre),
                _Tip(text: l10n.forgeVoiceTipFocus),
                _Tip(text: l10n.forgeVoiceTipLaw),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _FormLabel(
            label: l10n.forgeOracleVoiceLabel,
            hint: l10n.forgeOracleVoiceHint,
            required: true,
            maxLength: 1500,
            counterFor: seedCtrl,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: seedCtrl,
            onChanged: cubit.setSeedPrompt,
            maxLength: 1500,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 13,
              height: 1.6,
            ),
            decoration: _fieldDecoration(l10n.forgeOracleVoicePlaceholder),
            maxLines: 14,
            minLines: 10,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 24),
          VoicePicker(
            label: l10n.playSettingsVoiceLabel,
            selected: state.narrativeStyle,
            onSelect: cubit.setNarrativeStyle,
            notes: state.styleNotes,
            onNotesChanged: cubit.setStyleNotes,
          ),
          const SizedBox(height: 24),
          _FormLabel(
            label: l10n.forgeOpeningLineLabel,
            hint: l10n.forgeOpeningLineHint,
            maxLength: 400,
            counterFor: openingCtrl,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: openingCtrl,
            onChanged: cubit.setOpeningLine,
            maxLength: 400,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 13,
              height: 1.6,
            ),
            decoration: _fieldDecoration(l10n.forgeOpeningLinePlaceholder),
            maxLines: 5,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  final String text;
  const _Tip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '·  ',
            style: TextStyle(color: EverloreTheme.violetBright, fontSize: 12),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: EverloreTheme.ash,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step 2 — Ancient Lore
// ─────────────────────────────────────────────

class _Step2Lore extends StatefulWidget {
  final TextEditingController loreCtrl;
  final TextEditingController tagInputCtrl;
  final ForgeWorldCubit cubit;
  final ForgeWorldState state;

  const _Step2Lore({
    super.key,
    required this.loreCtrl,
    required this.tagInputCtrl,
    required this.cubit,
    required this.state,
  });

  @override
  State<_Step2Lore> createState() => _Step2LoreState();
}

class _Step2LoreState extends State<_Step2Lore> {
  void _addTag() {
    final text = widget.tagInputCtrl.text.trim();
    if (text.isNotEmpty) {
      widget.cubit.addTag(text);
      widget.tagInputCtrl.clear();
    }
  }

  String _tagLabel(String tag, AppLocalizations l10n) {
    return switch (tag) {
      'combat' => l10n.forgeTagCombat,
      'dialogue' => l10n.forgeTagDialogue,
      'exploration' => l10n.forgeTagExploration,
      'mystery' => l10n.forgeTagMystery,
      'romance' => l10n.forgeTagRomance,
      'horror' => l10n.forgeTagHorror,
      'politics' => l10n.forgeTagPolitics,
      'magic' => l10n.forgeTagMagic,
      'survival' => l10n.forgeTagSurvival,
      'stealth' => l10n.forgeTagStealth,
      _ => tag,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const suggested = [
      'combat',
      'dialogue',
      'exploration',
      'mystery',
      'romance',
      'horror',
      'politics',
      'magic',
      'survival',
      'stealth',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepIntro(
            icon: Icons.history_edu,
            text: l10n.forgeLoreIntro,
          ),
          const SizedBox(height: 20),
          _FormLabel(
            label: l10n.forgeLoreLabel,
            hint: l10n.forgeLoreHint,
            required: true,
            maxLength: 2500,
            counterFor: widget.loreCtrl,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: widget.loreCtrl,
            onChanged: widget.cubit.setGlobalLore,
            maxLength: 2500,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 13,
              height: 1.6,
            ),
            decoration: _fieldDecoration(l10n.forgeLorePlaceholder),
            maxLines: 14,
            minLines: 10,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.forgeStoryThreadsHeading,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.forgeStoryThreadsSubtitle,
            style: const TextStyle(color: EverloreTheme.ash, fontSize: 12),
          ),
          const SizedBox(height: 12),
          // Tag chips
          if (widget.state.sceneTags.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.state.sceneTags
                  .map(
                    (tag) => _TagChip(
                      label: _tagLabel(tag, l10n),
                      onRemove: () => widget.cubit.removeTag(tag),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
          ],
          // Tag input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.tagInputCtrl,
                  maxLength: 24,
                  style: const TextStyle(
                    color: EverloreTheme.parchment,
                    fontSize: 14,
                  ),
                  decoration: _fieldDecoration(l10n.forgeAddThreadPlaceholder),
                  onSubmitted: (_) => _addTag(),
                  textInputAction: TextInputAction.done,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _addTag,
                child: Container(
                  width: 44,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: EverloreTheme.goldDim.withValues(alpha: 0.15),
                    border: Border.all(
                      color: EverloreTheme.goldDim.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: EverloreTheme.gold,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Suggested tags
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: suggested
                .where((t) => !widget.state.sceneTags.contains(t))
                .map(
                  (tag) => GestureDetector(
                    onTap: () => widget.cubit.addTag(tag),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: EverloreTheme.void3,
                        border: Border.all(
                          color: EverloreTheme.void4.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add,
                            size: 11,
                            color: EverloreTheme.ash,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _tagLabel(tag, l10n),
                            style: const TextStyle(
                              color: EverloreTheme.ash,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _TagChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: EverloreTheme.gold.withValues(alpha: 0.1),
        border: Border.all(color: EverloreTheme.goldDim.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: EverloreTheme.gold, fontSize: 12),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 12,
              color: EverloreTheme.goldDim,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Step 3 — Vital Forces (Stats)
// ─────────────────────────────────────────────

class _Step3Stats extends StatelessWidget {
  final ForgeWorldCubit cubit;
  final ForgeWorldState state;

  const _Step3Stats({super.key, required this.cubit, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepIntro(
            icon: Icons.bar_chart,
            text: l10n.forgeForcesIntro,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: EverloreTheme.void2,
              border: Border.all(
                color: EverloreTheme.ember.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.priority_high,
                  size: 14,
                  color: EverloreTheme.ember,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.forgeForcesRequiredNotice,
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Quick-add presets
          Text(
            l10n.forgeQuickAddHeading,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          _PresetButtons(cubit: cubit, existing: state.stats),
          const SizedBox(height: 20),
          // Stat list
          if (state.stats.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  l10n.forgeVitalForcesCount(state.stats.length),
                  style: const TextStyle(
                    color: EverloreTheme.parchment,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...state.stats.asMap().entries.map(
              (e) => StatCard(entry: e.value, index: e.key, cubit: cubit),
            ),
            const SizedBox(height: 12),
          ],
          // Add custom stat
          GestureDetector(
            onTap: () => _showStatEditor(context, cubit, null, null),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
                color: EverloreTheme.void2,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: EverloreTheme.gold, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.forgeAddCustomForce,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: EverloreTheme.gold,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.forgeFlagsHeading,
            style: const TextStyle(
              color: EverloreTheme.gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.forgeFlagsSubtitle,
            style: TextStyle(
              color: EverloreTheme.ash.withValues(alpha: 0.9),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          if (state.flags.isNotEmpty) ...[
            ...state.flags.asMap().entries.map(
              (e) => _FlagRow(entry: e.value, index: e.key, cubit: cubit),
            ),
            const SizedBox(height: 10),
          ],
          GestureDetector(
            onTap: () => _showFlagEditor(context, cubit, null, null),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: EverloreTheme.violet.withValues(alpha: 0.35),
                  style: BorderStyle.solid,
                ),
                color: EverloreTheme.void2,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.flag_outlined,
                    color: EverloreTheme.violet,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.forgeAddFlagButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: EverloreTheme.violet,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          _ForgeSummary(state: state, existing: cubit.existing),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static void _showStatEditor(
    BuildContext context,
    ForgeWorldCubit cubit,
    StatEntry? existing,
    int? index,
  ) {
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatEditorSheet(
        existing: existing,
        onSave: (stat) {
          if (index != null) {
            cubit.updateStat(index, stat);
          } else {
            cubit.addStat(stat);
          }
        },
      ),
    );
  }

  static void _showFlagEditor(
    BuildContext context,
    ForgeWorldCubit cubit,
    FlagEntry? existing,
    int? index,
  ) {
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FlagEditorSheet(
        existing: existing,
        onSave: (flag) {
          if (index != null) {
            cubit.updateFlag(index, flag);
          } else {
            cubit.addFlag(flag);
          }
        },
      ),
    );
  }
}

class _FlagRow extends StatelessWidget {
  final FlagEntry entry;
  final int index;
  final ForgeWorldCubit cubit;

  const _FlagRow({
    required this.entry,
    required this.index,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typeLabel = switch (entry.kind) {
      RealmFlagKind.boolean => l10n.forgeFlagKindBoolShort,
      RealmFlagKind.integer => l10n.forgeFlagKindIntShort,
      RealmFlagKind.string => l10n.forgeFlagKindTextShort,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: EverloreTheme.void2.withValues(alpha: 0.84),
        border: Border.all(color: EverloreTheme.violet.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name.replaceAll('_', ' '),
                  style: const TextStyle(
                    color: EverloreTheme.parchment,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.forgeFlagMeta(typeLabel, switch (entry.defaultValue) {
                    true => l10n.forgeFlagYes,
                    false => l10n.forgeFlagNo,
                    final value => '$value',
                  }),
                  style: const TextStyle(
                    color: EverloreTheme.ash,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () =>
                _Step3Stats._showFlagEditor(context, cubit, entry, index),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.edit_outlined,
                color: EverloreTheme.ash,
                size: 18,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => cubit.removeFlag(index),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.delete_outline,
                color: EverloreTheme.crimson,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagEditorSheet extends StatefulWidget {
  final FlagEntry? existing;
  final void Function(FlagEntry) onSave;

  const _FlagEditorSheet({this.existing, required this.onSave});

  @override
  State<_FlagEditorSheet> createState() => _FlagEditorSheetState();
}

class _FlagEditorSheetState extends State<_FlagEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _defaultCtrl;
  late RealmFlagKind _kind;
  late bool _defaultBool;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _defaultBool = e?.defaultValue == true;
    _kind = e?.kind ?? RealmFlagKind.boolean;
    _nameCtrl = TextEditingController(
      text: (e?.name ?? '').replaceAll('_', ' '),
    );
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _defaultCtrl = TextEditingController(
      text: e == null || e.defaultValue is bool
          ? ''
          : e.defaultValue.toString(),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _defaultCtrl.dispose();
    super.dispose();
  }

  Object _parseDefault() {
    final raw = _defaultCtrl.text.trim();
    switch (_kind) {
      case RealmFlagKind.boolean:
        return _defaultBool;
      case RealmFlagKind.integer:
        return int.tryParse(raw) ?? 0;
      case RealmFlagKind.string:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.forgeFlagSheetTitle,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            maxLength: 32,
            style: const TextStyle(color: EverloreTheme.parchment),
            decoration: InputDecoration(
              labelText: l10n.forgeFlagNameLabel,
              labelStyle: const TextStyle(color: EverloreTheme.ash),
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<RealmFlagKind>(
            initialValue: _kind,
            dropdownColor: EverloreTheme.void2,
            decoration: InputDecoration(
              labelText: l10n.echoesEditTypeLabel,
              labelStyle: const TextStyle(color: EverloreTheme.ash),
            ),
            items: [
              DropdownMenuItem(
                value: RealmFlagKind.boolean,
                child: Text(
                  l10n.forgeFlagTypeBool,
                  style: const TextStyle(color: EverloreTheme.parchment),
                ),
              ),
              DropdownMenuItem(
                value: RealmFlagKind.integer,
                child: Text(
                  l10n.forgeFlagTypeInt,
                  style: const TextStyle(color: EverloreTheme.parchment),
                ),
              ),
              DropdownMenuItem(
                value: RealmFlagKind.string,
                child: Text(
                  l10n.forgeFlagTypeString,
                  style: const TextStyle(color: EverloreTheme.parchment),
                ),
              ),
            ],
            onChanged: (v) =>
                setState(() => _kind = v ?? RealmFlagKind.boolean),
          ),
          const SizedBox(height: 12),
          // A switch, not a typed word: "sim" and "sí" used to save as no.
          if (_kind == RealmFlagKind.boolean)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.forgeFlagDefaultBoolLabel,
                style: const TextStyle(color: EverloreTheme.ash, fontSize: 14),
              ),
              subtitle: Text(
                _defaultBool ? l10n.forgeFlagYes : l10n.forgeFlagNo,
                style: const TextStyle(color: EverloreTheme.parchment),
              ),
              value: _defaultBool,
              onChanged: (v) => setState(() => _defaultBool = v),
            )
          else
            TextField(
              controller: _defaultCtrl,
              maxLength: 80,
              style: const TextStyle(color: EverloreTheme.parchment),
              decoration: InputDecoration(
                labelText: l10n.forgeFlagDefaultLabel,
                labelStyle: const TextStyle(color: EverloreTheme.ash),
                counterText: '',
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLines: 2,
            maxLength: 120,
            style: const TextStyle(color: EverloreTheme.parchment),
            decoration: InputDecoration(
              labelText: l10n.forgeFieldDescriptionLabel,
              labelStyle: const TextStyle(color: EverloreTheme.ash),
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final name = _nameCtrl.text.trim().toLowerCase().replaceAll(
                  ' ',
                  '_',
                );
                if (name.isEmpty) return;
                widget.onSave(
                  FlagEntry(
                    name: name,
                    kind: _kind,
                    defaultValue: _parseDefault(),
                    description: _descCtrl.text.trim(),
                  ),
                );
                Navigator.pop(context);
              },
              child: Text(l10n.forgeFlagKeepButton),
            ),
          ),
        ],
      ),
    );
  }
}

class ForgeStatPreset {
  final String key;
  final String label;
  final IconData icon;
  final num defaultValue;
  final num min;
  final num max;
  final String description;

  const ForgeStatPreset({
    required this.key,
    required this.label,
    required this.icon,
    required this.defaultValue,
    required this.min,
    required this.max,
    required this.description,
  });

  /// The picker label in [l10n]'s language; [label] stays the English source.
  String labelIn(AppLocalizations l10n) => switch (key) {
    'health' => l10n.forgePresetHealth,
    'mana' => l10n.forgePresetMana,
    'sanity' => l10n.forgePresetSanity,
    'honour' => l10n.forgePresetHonour,
    'gold' => l10n.forgePresetGold,
    'strength' => l10n.forgePresetStrength,
    _ => label,
  };

  /// The description in [l10n]'s language; [description] stays the English
  /// source.
  String descriptionIn(AppLocalizations l10n) => switch (key) {
    'health' => l10n.forgePresetHealthDescription,
    'mana' => l10n.forgePresetManaDescription,
    'sanity' => l10n.forgePresetSanityDescription,
    'honour' => l10n.forgePresetHonourDescription,
    'gold' => l10n.forgePresetGoldDescription,
    'strength' => l10n.forgePresetStrengthDescription,
    _ => description,
  };

  /// The entry saved into the world. [name] is the stat's key (a value the
  /// engine tracks, never a label); the description is the one thing a player
  /// reads, so it is written in the creator's App language.
  StatEntry toEntry({AppLocalizations? l10n}) => StatEntry(
    name: key,
    defaultValue: defaultValue,
    min: min,
    max: max,
    description: descriptionIn(l10n ?? appL10n()),
  );
}

class ForgePresets {
  static const List<ForgeStatPreset> stats = [
    ForgeStatPreset(
      key: 'health',
      label: 'Health',
      icon: Icons.favorite_outline,
      defaultValue: 100,
      min: 0,
      max: 100,
      description: 'How much harm you can take before you fall.',
    ),
    ForgeStatPreset(
      key: 'mana',
      label: 'Mana',
      icon: Icons.bolt,
      defaultValue: 100,
      min: 0,
      max: 100,
      description: 'The magic you can still draw on.',
    ),
    ForgeStatPreset(
      key: 'sanity',
      label: 'Sanity',
      icon: Icons.psychology,
      defaultValue: 100,
      min: 0,
      max: 100,
      description: 'How firmly your mind holds together.',
    ),
    ForgeStatPreset(
      key: 'honour',
      label: 'Honour',
      icon: Icons.shield_outlined,
      defaultValue: 50,
      min: 0,
      max: 100,
      description: 'How others judge your word and deeds.',
    ),
    ForgeStatPreset(
      key: 'gold',
      label: 'Gold',
      icon: Icons.monetization_on_outlined,
      defaultValue: 0,
      min: 0,
      max: 999,
      description: 'The coin you carry.',
    ),
    ForgeStatPreset(
      key: 'strength',
      label: 'Strength',
      icon: Icons.fitness_center,
      defaultValue: 10,
      min: 1,
      max: 20,
      description: 'Your raw physical might.',
    ),
  ];
}

class _PresetButtons extends StatelessWidget {
  final ForgeWorldCubit cubit;
  final List<StatEntry> existing;

  const _PresetButtons({required this.cubit, required this.existing});

  static List<ForgeStatPreset> get presets => ForgePresets.stats;

  String _presetLabel(ForgeStatPreset p, AppLocalizations l10n) {
    return switch (p.key) {
      'health' => l10n.forgePresetHealth,
      'mana' => l10n.forgePresetMana,
      'sanity' => l10n.forgePresetSanity,
      'honour' => l10n.forgePresetHonour,
      'gold' => l10n.forgePresetGold,
      'strength' => l10n.forgePresetStrength,
      _ => p.label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existingNames = existing.map((e) => e.name).toSet();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: presets.map((p) {
        final alreadyAdded = existingNames.contains(p.key);
        return GestureDetector(
          onTap: alreadyAdded ? null : () => cubit.addStat(p.toEntry()),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: alreadyAdded
                  ? EverloreTheme.verdant.withValues(alpha: 0.1)
                  : EverloreTheme.void3,
              border: Border.all(
                color: alreadyAdded
                    ? EverloreTheme.verdant.withValues(alpha: 0.4)
                    : EverloreTheme.goldDim.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  alreadyAdded ? Icons.check : p.icon,
                  size: 14,
                  color: alreadyAdded
                      ? EverloreTheme.verdant
                      : EverloreTheme.ash,
                ),
                const SizedBox(width: 6),
                Text(
                  _presetLabel(p, l10n),
                  style: TextStyle(
                    color: alreadyAdded
                        ? EverloreTheme.verdant
                        : EverloreTheme.ash,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class StatCard extends StatelessWidget {
  final StatEntry entry;
  final int index;
  final ForgeWorldCubit cubit;

  const StatCard({
    super.key,
    required this.entry,
    required this.index,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: EverloreTheme.void2,
        border: Border.all(color: EverloreTheme.goldDim.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: EverloreTheme.gold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: const TextStyle(
                    color: EverloreTheme.parchment,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.forgeStatRangeMeta(
                    '${entry.min}',
                    '${entry.max}',
                    '${entry.defaultValue}',
                  ),
                  style: const TextStyle(
                    color: EverloreTheme.ash,
                    fontSize: 11,
                  ),
                ),
                if (entry.description.trim().isNotEmpty)
                  Text(
                    entry.description,
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Text(
                    l10n.forgeStatAddDescription,
                    style: const TextStyle(
                      color: EverloreTheme.ember,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          // Edit
          GestureDetector(
            onTap: () =>
                _Step3Stats._showStatEditor(context, cubit, entry, index),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.edit_outlined,
                size: 16,
                color: EverloreTheme.ash,
              ),
            ),
          ),
          // Delete
          GestureDetector(
            onTap: () => cubit.removeStat(index),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.delete_outline,
                size: 16,
                color: EverloreTheme.crimson,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Stat editor bottom sheet
// ─────────────────────────────────────────────

class StatEditorSheet extends StatefulWidget {
  final StatEntry? existing;
  final ValueChanged<StatEntry> onSave;

  const StatEditorSheet({super.key, this.existing, required this.onSave});

  @override
  State<StatEditorSheet> createState() => _StatEditorSheetState();
}

class _StatEditorSheetState extends State<StatEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _defaultCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final TextEditingController _descCtrl;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _defaultCtrl = TextEditingController(
      text: (e?.defaultValue ?? 50).toString(),
    );
    _minCtrl = TextEditingController(text: (e?.min ?? 0).toString());
    _maxCtrl = TextEditingController(text: (e?.max ?? 100).toString());
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _descCtrl.addListener(_onDescChanged);
  }

  void _onDescChanged() => setState(() {});

  @override
  void dispose() {
    _descCtrl.removeListener(_onDescChanged);
    _nameCtrl.dispose();
    _defaultCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim().toLowerCase().replaceAll(' ', '_');
    if (name.isEmpty) {
      setState(() => _nameError = context.l10n.forgeStatNameRequired);
      return;
    }
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      return;
    }
    final defaultVal = num.tryParse(_defaultCtrl.text) ?? 50;
    final min = num.tryParse(_minCtrl.text) ?? 0;
    final max = num.tryParse(_maxCtrl.text) ?? 100;
    widget.onSave(
      StatEntry(
        name: name,
        defaultValue: defaultVal,
        min: min,
        max: max,
        description: desc,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          const SheetGrabHandle(),
          const SizedBox(height: 16),
          Text(
            widget.existing != null
                ? l10n.forgeStatSheetEditTitle
                : l10n.forgeStatSheetNewTitle,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          // Name
          _FormLabel(
            label: l10n.playEditFieldName,
            required: true,
            maxLength: 32,
            counterFor: _nameCtrl,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() => _nameError = null),
            maxLength: 32,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 14,
            ),
            decoration: _fieldDecoration(l10n.forgeStatNamePlaceholder).copyWith(
              errorText: _nameError,
              errorStyle: const TextStyle(color: EverloreTheme.crimson),
            ),
            textCapitalization: TextCapitalization.none,
          ),
          const SizedBox(height: 16),
          // Range row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormLabel(label: l10n.forgeStatMinLabel),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _minCtrl,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 14,
                      ),
                      decoration: _fieldDecoration('0'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormLabel(label: l10n.forgeStatMaxLabel),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _maxCtrl,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 14,
                      ),
                      decoration: _fieldDecoration('100'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormLabel(label: l10n.forgeStatDefaultLabel),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _defaultCtrl,
                      style: const TextStyle(
                        color: EverloreTheme.parchment,
                        fontSize: 14,
                      ),
                      decoration: _fieldDecoration('50'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FormLabel(
            label: l10n.forgeFieldDescriptionLabel,
            required: true,
            maxLength: 120,
            counterFor: _descCtrl,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _descCtrl,
            maxLength: 120,
            style: const TextStyle(
              color: EverloreTheme.parchment,
              fontSize: 14,
            ),
            decoration: _fieldDecoration(l10n.forgeStatDescPlaceholder),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _descCtrl.text.trim().isNotEmpty ? _save : null,
              child: Text(
                widget.existing != null
                    ? l10n.forgeStatUpdateButton
                    : l10n.forgeStatAddButton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Forge review summary
// ─────────────────────────────────────────────

class _ForgeSummary extends StatelessWidget {
  final ForgeWorldState state;
  final WorldTemplate? existing;
  const _ForgeSummary({required this.state, this.existing});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A38), Color(0xFF0F0F28)],
        ),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: EverloreTheme.gold.withValues(alpha: 0.06),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_fix_high,
                color: EverloreTheme.gold,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.forgeSummaryHeading,
                  style: const TextStyle(
                    color: EverloreTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            label: l10n.exploreKindWorld,
            value: state.title.isNotEmpty ? state.title : '—',
          ),
          if (existing != null)
            _SummaryRow(
              label: l10n.forgeSummaryStatusLabel,
              value: localizedWorldReviewStateLabel(
                existing!.reviewState,
                l10n,
              ),
            ),
          _SummaryRow(
            label: l10n.echoesEditTypeLabel,
            value: state.isSentient
                ? l10n.forgeWorldTypeSentient
                : l10n.forgeWorldTypeGameMaster,
          ),
          _SummaryRow(
            label: l10n.forgeSummaryContentLabel,
            value: state.isNsfwCapable
                ? l10n.forgeMatureLabel
                : l10n.forgeSummaryContentStandard,
          ),
          _SummaryRow(
            label: l10n.forgeSummaryStatsLabel,
            value: state.stats.isEmpty
                ? l10n.forgeSummaryStatsNone
                : l10n.forgeSummaryStatsDefined(state.stats.length),
          ),
          _SummaryRow(
            label: l10n.forgeSummaryThreadsLabel,
            value: state.sceneTags.isEmpty
                ? l10n.forgeSummaryNone
                : state.sceneTags.join(', '),
            isLast: true,
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFF252548), height: 1),
          const SizedBox(height: 10),
          Text(
            existing == null
                ? l10n.forgeSummaryFooterNew
                : l10n.forgeSummaryFooterEdit,
            style: const TextStyle(
              color: EverloreTheme.ash,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: EverloreTheme.ash, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: EverloreTheme.parchment,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Shared helper widgets
// ─────────────────────────────────────────────

class _StepIntro extends StatelessWidget {
  final IconData icon;
  final String text;
  const _StepIntro({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: EverloreTheme.void2.withValues(alpha: 0.84),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: EverloreTheme.goldDim, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: EverloreTheme.ash,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live "n / max" counter that listens to a controller. Shown beside a field's
/// label; turns gold as the value approaches the cap.
class _LiveCount extends StatelessWidget {
  final TextEditingController controller;
  final int max;
  const _LiveCount({required this.controller, required this.max});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (_, value, __) {
        final n = value.text.characters.length;
        final near = n >= max * 0.9;
        return Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            '$n / $max',
            style: TextStyle(
              color: near ? EverloreTheme.gold : EverloreTheme.ash,
              fontSize: 11,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        );
      },
    );
  }
}
