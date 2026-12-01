import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../state/create_character_cubit.dart';
import '../../home/presentation/realm_entry_flow.dart';
import 'widgets/voice_picker.dart';
import 'widgets/image_forge.dart';
import 'widgets/autofill_card.dart';

/// Character.AI-style creation, broken into three light steps so no single
/// screen overloads the creator: who they are → voice & story → portrait.
class CreateCharacterScreen extends StatelessWidget {
  const CreateCharacterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateCharacterCubit(),
      child: const _CreateCharacterView(),
    );
  }
}

const _charStepCount = 3;

String _charStepName(int step, AppLocalizations l10n) {
  return switch (step) {
    0 => l10n.createCharacterStepWho,
    1 => l10n.createCharacterStepVoice,
    _ => l10n.forgeStepPortrait,
  };
}

class _CreateCharacterView extends StatefulWidget {
  const _CreateCharacterView();

  @override
  State<_CreateCharacterView> createState() => _CreateCharacterViewState();
}

class _CreateCharacterViewState extends State<_CreateCharacterView> {
  final _nameCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _personaCtrl = TextEditingController();
  final _greetingCtrl = TextEditingController();
  final _backstoryCtrl = TextEditingController();
  int _step = 0;
  int _lastAutofillStamp = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _personaCtrl.dispose();
    _greetingCtrl.dispose();
    _backstoryCtrl.dispose();
    super.dispose();
  }

  // Push AI-drafted field values back into the controllers so the form shows them.
  // Controllers live at the screen level, so values persist across step changes.
  void _syncFromState(CreateCharacterState s) {
    _nameCtrl.text = s.name;
    _taglineCtrl.text = s.tagline;
    _personaCtrl.text = s.persona;
    _greetingCtrl.text = s.greeting;
    _backstoryCtrl.text = s.backstory;
  }

  void _next() {
    if (_step < _charStepCount - 1) setState(() => _step += 1);
  }

  void _back() {
    if (_step > 0) setState(() => _step -= 1);
  }

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  /// Shared by the system back gesture and the header arrow, so both routes
  /// out of a half-built character behave the same way.
  Future<bool> _confirmDiscard(BuildContext context) async {
    if (!context.read<CreateCharacterCubit>().state.hasUnsavedWork) return true;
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
          l10n.createCharacterDiscardTitle,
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
    return leave == true;
  }

  Future<void> _handleBack(BuildContext context) async {
    if (_step > 0) {
      _back();
      return;
    }
    if (await _confirmDiscard(context) && context.mounted) {
      _leave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateCharacterCubit, CreateCharacterState>(
      listener: (context, state) {
        if (state.autofillStamp != _lastAutofillStamp) {
          _lastAutofillStamp = state.autofillStamp;
          _syncFromState(state);
        }
        if (state.instanceId != null) {
          context.go('/play/${state.instanceId}');
        }
      },
      builder: (context, state) {
        final cubit = context.read<CreateCharacterCubit>();
        return PopScope(
          canPop: _step == 0 && !state.hasUnsavedWork,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _handleBack(context);
          },
          child: Scaffold(
            backgroundColor: EverloreTheme.void1,
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/art/forge-character-cover.webp',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        EverloreTheme.void1.withValues(alpha: 0.32),
                        EverloreTheme.void1.withValues(alpha: 0.7),
                        EverloreTheme.void0.withValues(alpha: 0.88),
                      ],
                      stops: const [0, 0.46, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      _Header(onBack: () => _handleBack(context)),
                      _CharStepProgress(step: _step),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: _buildStep(context, cubit, state),
                        ),
                      ),
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: _ErrorText(state.error!),
                        ),
                      _CharNavBar(
                        step: _step,
                        canProceed: _step != 0 || state.canCreate,
                        canCreate: state.canCreate,
                        busy: state.isSubmitting,
                        onBack: _back,
                        onNext: _next,
                        onCreate: () async {
                          final personaId =
                              await choosePersonaForNewSentientStory(context);
                          if (!context.mounted) return;
                          cubit.create(personaId: personaId);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep(
    BuildContext context,
    CreateCharacterCubit cubit,
    CreateCharacterState state,
  ) {
    final l10n = context.l10n;
    switch (_step) {
      case 0:
        return _stepWhoTheyAre(l10n, cubit, state);
      case 1:
        return _stepVoiceStory(l10n, cubit, state);
      default:
        return _stepPortrait(l10n, cubit, state);
    }
  }

  Widget _stepWhoTheyAre(
    AppLocalizations l10n,
    CreateCharacterCubit cubit,
    CreateCharacterState state,
  ) {
    return SingleChildScrollView(
      key: const ValueKey(0),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.createCharacterWhoIntro,
            style: EverloreTheme.ui(
              size: 13,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          AutofillLauncher(
            target: 'character',
            busy: state.isAutofilling,
            error: state.autofillError,
            isNsfwCapable: state.isNsfwCapable,
            onSetNsfw: cubit.setNsfw,
            onGenerate: (brief) => cubit.autofillAll(brief: brief),
          ),
          _field(
            label: l10n.playEditFieldName,
            hint: l10n.createCharacterNameHint,
            controller: _nameCtrl,
            required: true,
            maxLength: 60,
            onChanged: cubit.setName,
            textCapitalization: TextCapitalization.words,
          ),
          _field(
            label: l10n.createCharacterTaglineLabel,
            hint: l10n.createCharacterTaglineHint,
            controller: _taglineCtrl,
            required: true,
            maxLength: 120,
            onChanged: cubit.setTagline,
            textCapitalization: TextCapitalization.sentences,
          ),
          _field(
            label: l10n.createCharacterPersonalityLabel,
            hint: l10n.createCharacterPersonalityHint,
            controller: _personaCtrl,
            required: true,
            maxLines: 6,
            minLines: 4,
            maxLength: 1500,
            onChanged: cubit.setPersona,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 8),
          _MatureToggle(value: state.isNsfwCapable, onChanged: cubit.setNsfw),
        ],
      ),
    );
  }

  Widget _stepVoiceStory(
    AppLocalizations l10n,
    CreateCharacterCubit cubit,
    CreateCharacterState state,
  ) {
    return SingleChildScrollView(
      key: const ValueKey(1),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.createCharacterVoiceIntro,
            style: EverloreTheme.ui(
              size: 13,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          VoicePicker(
            selected: state.narrativeStyle,
            onSelect: cubit.setNarrativeStyle,
            notes: state.styleNotes,
            onNotesChanged: cubit.setStyleNotes,
          ),
          _field(
            label: l10n.createCharacterGreetingLabel,
            hint: l10n.createCharacterGreetingHint,
            controller: _greetingCtrl,
            onChanged: cubit.setGreeting,
            maxLines: 3,
            minLines: 2,
            maxLength: 400,
            textCapitalization: TextCapitalization.sentences,
          ),
          _field(
            label: l10n.createCharacterBackstoryLabel,
            hint: l10n.createCharacterBackstoryHint,
            controller: _backstoryCtrl,
            onChanged: cubit.setBackstory,
            maxLines: 5,
            minLines: 3,
            maxLength: 2500,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }

  Widget _stepPortrait(
    AppLocalizations l10n,
    CreateCharacterCubit cubit,
    CreateCharacterState state,
  ) {
    return SingleChildScrollView(
      key: const ValueKey(2),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.createCharacterPortraitIntro,
            style: EverloreTheme.ui(
              size: 13,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          ImageForge(
            imageUrl: state.imageUrl,
            prompt: state.imagePrompt,
            busy: state.isImageBusy,
            error: state.imageError,
            onPromptChanged: cubit.setImagePrompt,
            onGenerate: cubit.generateImage,
            onUpload: cubit.uploadImage,
            promptFieldKey: ValueKey('cimg_${state.autofillStamp}'),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
    TextEditingController? controller,
    bool required = false,
    int maxLines = 1,
    int minLines = 1,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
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
                        style: EverloreTheme.ui(
                          size: 13,
                          color: EverloreTheme.parchment,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (required)
                      Text(
                        '  *',
                        style: EverloreTheme.ui(
                          size: 13,
                          color: EverloreTheme.gold,
                        ),
                      ),
                  ],
                ),
              ),
              if (maxLength != null && controller != null)
                _CharLiveCount(controller: controller, max: maxLength),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: maxLines,
            minLines: minLines,
            maxLength: maxLength,
            textCapitalization: textCapitalization,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.parchment,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
              counterText: '',
              filled: true,
              fillColor: EverloreTheme.void4.withValues(alpha: 0.6),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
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
                borderSide: const BorderSide(
                  color: EverloreTheme.gold,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live "n / max" counter shown beside a field label; turns gold near the cap.
class _CharLiveCount extends StatelessWidget {
  final TextEditingController controller;
  final int max;
  const _CharLiveCount({required this.controller, required this.max});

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
            style: EverloreTheme.ui(
              size: 11,
              color: near ? EverloreTheme.gold : EverloreTheme.ash,
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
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
          const Icon(
            Icons.person_add_alt_1,
            color: EverloreTheme.violetBright,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.createCharacterHeaderTitle,
            style: EverloreTheme.ui(
              size: 12,
              color: EverloreTheme.violetBright,
              weight: FontWeight.w800,
              spacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CharStepProgress extends StatelessWidget {
  final int step;
  const _CharStepProgress({required this.step});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _charStepName(step, l10n),
            style: EverloreTheme.ui(
              size: 18,
              color: EverloreTheme.parchment,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_charStepCount, (i) {
              final filled = i <= step;
              final active = i == step;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: active ? 3 : 2,
                  margin: EdgeInsets.only(
                    right: i < _charStepCount - 1 ? 4 : 0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: filled
                        ? (active
                              ? EverloreTheme.violetBright
                              : EverloreTheme.violet)
                        : EverloreTheme.void4,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _MatureToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _MatureToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value
              ? EverloreTheme.crimson.withValues(alpha: 0.08)
              : EverloreTheme.void2.withValues(alpha: 0.84),
          border: Border.all(
            color: value
                ? EverloreTheme.crimson.withValues(alpha: 0.4)
                : EverloreTheme.goldDim.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.shield_outlined,
              size: 18,
              color: value ? EverloreTheme.crimson : EverloreTheme.ash,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.createCharacterMatureTitle,
                    style: EverloreTheme.ui(
                      size: 14,
                      color: EverloreTheme.parchment,
                      weight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.createCharacterMatureSubtitle,
                    style: EverloreTheme.ui(size: 12, color: EverloreTheme.ash),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: EverloreTheme.crimson,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String message;
  const _ErrorText(this.message);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: EverloreTheme.crimson.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: EverloreTheme.crimson.withValues(alpha: 0.35)),
    ),
    child: Text(
      message,
      style: EverloreTheme.ui(size: 13, color: EverloreTheme.crimson),
    ),
  );
}

class _CharNavBar extends StatelessWidget {
  final int step;
  final bool canProceed;
  final bool canCreate;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onCreate;

  const _CharNavBar({
    required this.step,
    required this.canProceed,
    required this.canCreate,
    required this.busy,
    required this.onBack,
    required this.onNext,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLast = step == _charStepCount - 1;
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
            GestureDetector(
              onTap: onBack,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: EverloreTheme.void3.withValues(alpha: 0.86),
                  border: Border.all(
                    color: EverloreTheme.goldDim.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    l10n.groupChatBackLabel,
                    style: EverloreTheme.ui(
                      size: 14,
                      color: EverloreTheme.ash,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: isLast
                ? _PrimaryBtn(
                    enabled: canCreate && !busy,
                    busy: busy,
                    icon: Icons.chat_bubble_outline,
                    label: l10n.createCharacterSubmitButton,
                    onTap: onCreate,
                  )
                : _PrimaryBtn(
                    enabled: canProceed,
                    busy: false,
                    icon: Icons.arrow_forward,
                    label: l10n.onboardingContinue,
                    onTap: onNext,
                  ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryBtn extends StatelessWidget {
  final bool enabled;
  final bool busy;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PrimaryBtn({
    required this.enabled,
    required this.busy,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: enabled
              ? const LinearGradient(
                  colors: [EverloreTheme.violetBright, EverloreTheme.violet],
                )
              : null,
          color: enabled ? null : EverloreTheme.void3,
        ),
        child: Center(
          child: busy
              ? const EverloreRing(
                  size: 20,
                  color: EverloreTheme.parchment,
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EverloreTheme.ui(
                            size: 15,
                            color: enabled
                                ? EverloreTheme.parchment
                                : EverloreTheme.ash,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        icon,
                        size: 18,
                        color: enabled
                            ? EverloreTheme.parchment
                            : EverloreTheme.ash,
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
