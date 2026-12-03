import 'dart:async';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/story_strings.dart';
import 'package:flutter/material.dart';
import '../../../core/guest/guest_limit.dart';
import '../../../core/notifications/on_screen.dart';
import '../../../core/guest/guest_session.dart';
import '../../../core/guest/keep_story_host.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/ws_manager.dart';
import '../state/play_cubit.dart';
import '../../../shared/widgets/world_opening_loader.dart';
import 'widgets/narrative_bubble.dart';
import 'widgets/player_input.dart';
import 'widgets/world_state_bar.dart';
import 'widgets/choice_chips.dart';
import 'widgets/milestone_toast.dart';
import 'widgets/bond_meters.dart';
import 'widgets/bond_rail.dart';
import 'widgets/story_timeline_sheet.dart';
import 'widgets/the_ink_rests_dialog.dart';
import 'widgets/anchored_menu_popup.dart';
import 'widgets/reminder_ask_sheet.dart';
import 'widgets/starter_story_link.dart';
import 'widgets/language_offer_line.dart';
import '../../../../core/reminders/reminder_ask_gate.dart';
import '../../../../core/reminders/reminder_service.dart';
import '../../../../app/theme/nexus_theme.dart';
import '../../../shared/app_icons.dart';
import '../../../shared/story_language.dart';
import '../../../shared/models/event.dart';
import '../../../shared/models/character_profile.dart';
import '../../../shared/models/persona.dart';
import '../../personas/data/persona_repository.dart';
import '../../../shared/chat_modes.dart';
import '../../../shared/narrative_styles.dart';
import '../../../shared/narration_tones.dart';
import '../../../core/guide/guide_anchor.dart';
import '../../../core/guide/guide_trigger.dart';
import '../../../core/guide/guide_controller.dart';
import '../../../core/guide/guide_flows.dart';
import '../../../core/guide/guide_ids.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../../../shared/widgets/everlore_network_image.dart';
import '../../../shared/widgets/ink_mark.dart';
import '../../billing/data/billing_repository.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/storage/local_db.dart';
import '../../home/data/home_repository.dart';
import '../../chronicle/data/chronicle_repository.dart';
import 'realm_screen.dart';
import '../../../shared/widgets/everlore_sheet.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../media/presentation/floating_mini_player.dart';
import '../../media/presentation/spoken_line_menu.dart';
import '../../moderation/presentation/report_sheet.dart';

/// The name a starter story adopts as the protagonist without asking again, or
/// null when the "Who are you?" sheet should open. The player already typed
/// this name on the onboarding step that promised it travels with them.
@visibleForTesting
String? starterAutoName({required bool starter, String? playerName}) {
  if (!starter) return null;
  final name = playerName?.trim() ?? '';
  return name.isEmpty ? null : name;
}

/// Whether [c] should be treated as in the current scene. [presence] is the set
/// of lowercased names the latest turn reported present, or null when presence
/// is unknown (legacy turns) — in which case we assume present rather than mark
/// everyone absent. Matches against the card's canonical name AND its aliases:
/// the server normalizes `present_characters` to canonical names, but matching
/// aliases too keeps presence correct if an alias/role string slips through
/// (an LLM hiccup, a legacy event, a not-yet-re-seeded world). The protagonist
/// is always present.
bool _scenePresent(CharacterProfile c, Set<String>? presence) {
  if (presence == null) return true;
  if (c.isProtagonist) return true;
  final name = c.canonicalName.trim().toLowerCase();
  if (name.isNotEmpty && presence.contains(name)) return true;
  return c.aliases.any((a) {
    final alias = a.trim().toLowerCase();
    return alias.isNotEmpty && presence.contains(alias);
  });
}

class PlayScreen extends StatelessWidget {
  final String instanceId;
  final String? focusEventId;
  final PlayCubit? cubit;

  /// Opened straight from onboarding (FR-3). The route stack was replaced, so
  /// back goes to Explore instead of closing the app.
  final bool starter;

  /// The world's title and cover, when the player came through the opening
  /// screen. The first load then keeps that picture up and the story fades in
  /// over it; a deep link or a notification has neither and shows the plain
  /// loader.
  final String? openingTitle;
  final String? openingCover;

  const PlayScreen({
    super.key,
    required this.instanceId,
    this.focusEventId,
    this.cubit,
    this.starter = false,
    this.openingTitle,
    this.openingCover,
  });

  @override
  Widget build(BuildContext context) {
    final view = _PlayView(
      focusEventId: focusEventId,
      starter: starter,
      openingTitle: openingTitle,
      openingCover: openingCover,
    );
    final provided = cubit != null
        ? BlocProvider<PlayCubit>.value(value: cubit!, child: view)
        : BlocProvider(
            create: (_) => PlayCubit(instanceId: instanceId),
            child: view,
          );
    if (!starter) return provided;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/discover');
      },
      child: provided,
    );
  }

  @visibleForTesting
  static List<AnchoredMenuItem> buildTurnMenuItems({
    required BuildContext context,
    required PlayCubit cubit,
    required GameEvent event,
    required bool canReplay,
    required VoidCallback onEditResponse,
    required VoidCallback onRewind,
  }) {
    final l10n = context.l10n;
    final hasAiResponse = (event.aiResponse ?? '').trim().isNotEmpty;
    return [
      if (canReplay)
        AnchoredMenuItem(
          icon: const Icon(
            Icons.refresh_rounded,
            color: EverloreTheme.cyanBright,
            size: 16,
          ),
          label: l10n.playTurnMenuReplay,
          onTap: () => cubit.replayAiResponse(event),
        ),
      if (hasAiResponse)
        AnchoredMenuItem(
          icon: const Icon(
            Icons.copy_rounded,
            color: EverloreTheme.ash,
            size: 16,
          ),
          label: l10n.playTurnMenuCopy,
          onTap: () {
            Clipboard.setData(
              ClipboardData(text: event.aiResponse?.trim() ?? ''),
            );
            showEverloreNotice(
              context,
              l10n.playCopiedNotice,
              tone: NoticeTone.info,
            );
          },
        ),
      if (hasAiResponse)
        AnchoredMenuItem(
          icon: const Icon(
            Icons.edit_outlined,
            color: EverloreTheme.violetBright,
            size: 16,
          ),
          label: l10n.playTurnMenuEdit,
          onTap: onEditResponse,
        ),
      if (hasAiResponse)
        AnchoredMenuItem(
          icon: const Icon(
            Icons.flag_outlined,
            color: EverloreTheme.crimson,
            size: 16,
          ),
          label: l10n.playTurnMenuReport,
          onTap: () {
            if (!context.mounted) return;
            showReportChatTurnSheet(
              context,
              eventId: event.id,
              text: event.aiResponse?.trim() ?? '',
            );
          },
        ),
      AnchoredMenuItem(
        icon: const Icon(
          Icons.history_toggle_off,
          color: EverloreTheme.crimson,
          size: 16,
        ),
        label: l10n.playTurnMenuRewind,
        onTap: onRewind,
      ),
    ];
  }
}

class _PlayView extends StatefulWidget {
  final String? focusEventId;
  final bool starter;
  final String? openingTitle;
  final String? openingCover;

  const _PlayView({
    this.focusEventId,
    this.starter = false,
    this.openingTitle,
    this.openingCover,
  });

  bool get hasOpening =>
      (openingTitle ?? '').trim().isNotEmpty ||
      (openingCover ?? '').trim().isNotEmpty;

  @override
  State<_PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<_PlayView> {
  final _scrollController = ScrollController();
  bool _statsExpanded = false;
  bool _onboardingShown = false;

  /// True while the protagonist sheet is up.
  ///
  /// It arrives a beat after the screen does — its reusable-protagonist lookup
  /// is a round trip — and an arc that starts in that gap is buried by it and
  /// spent without ever having been read.
  bool _onboardingOpen = false;
  int? _lastSeenEventCount;
  bool? _lastSeenLoading;
  Object? _lastSeenTemplate;
  bool _followLatest = true;
  double? _olderLoadAnchorPixels;
  double? _olderLoadAnchorExtent;
  bool _inkModalVisible = false;
  bool _restModalVisible = false;
  bool _reminderSheetOpen = false;
  final _reminderGate = ReminderAskGate();
  Timer? _reminderRecheck;
  bool _playerTurnSent = false;

  // The first connection of a screen is not a drop: the composer says
  // "Reconnecting…" only once the socket has been up, or after the same
  // grace [PlayConnectionStatus] gives it.
  bool _everConnected = false;
  bool _connectGraceOver = false;
  Timer? _connectGraceTimer;

  // The opening screen stays until there is story to show. It is let go for
  // good once it has gone, or after [_openingPatience] so a world that never
  // produces a line cannot hold the player behind it.
  bool _openingReleased = false;

  // Opening a saved story. The cached turns are on screen before the snapshot
  // that carries the title, choices and cast, so drawing them at once meant a
  // bare list that jumped when the real screen landed. The story waits for the
  // snapshot ([playStoryHeld]) and, once built, stays invisible for the frames
  // it takes to reach its resting place ([_storyPlaced]) so it appears there.
  bool _storyGaveUp = false;
  bool _storyPlaced = false;
  bool _storyPlaceScheduled = false;
  // The newest turn has choices that are not in the list yet.
  bool _choicesPending = false;
  Timer? _storyTimer;
  static const _storyPatience = Duration(seconds: 4);
  bool _openingGaveUp = false;
  Timer? _openingTimer;
  static const _openingPatience = Duration(seconds: 20);

  bool _hasSentFirstTurn(PlayState state) {
    if (_playerTurnSent) return true;
    if (state.totalEvents > 1) {
      _playerTurnSent = true;
      return true;
    }
    for (final event in state.events) {
      if (event.isOptimistic) {
        _playerTurnSent = true;
        return true;
      }
      if (event.playerInput != null && event.playerInput!.trim().isNotEmpty) {
        _playerTurnSent = true;
        return true;
      }
      final isSeedGreeting = event.modelUsed == 'seed' ||
          (event.modelUsed.isEmpty &&
              event.sequence <= 1 &&
              (event.playerInput?.trim().isEmpty ?? true));
      if (!isSeedGreeting) {
        _playerTurnSent = true;
        return true;
      }
    }
    return false;
  }

  void _handleBack() {
    if (widget.starter) {
      context.go('/discover');
    } else {
      context.pop();
    }
  }


  /// One-shot composer prefill consumed by [PlayerInput] (bond actions).
  final _composerDraft = ValueNotifier<String?>(null);
  final GlobalKey _composerKey = GlobalKey();

  double? get _composerTop => globalRectOf(_composerKey.currentContext)?.top;

  Rect? _getEventBubbleRect(String eventId, BuildContext fallbackContext) {
    return globalRectOf(_eventBubbleKeys[eventId]?.currentContext) ??
        globalRectOf(fallbackContext);
  }

  /// The draft last handed back after an authored refusal, so the listener
  /// restores it once rather than overwriting the player's edits every rebuild.
  String? _lastRestoredDraft;

  /// The held next line restored after the in-flight turn failed.
  String? _lastRestoredQueued;

  /// Set when the player opens Chronicle / Thoughts / Settings from the realm
  /// menu. Cleared if they dismiss the menu outright or finish an in-sheet action.
  bool _pendingRealmMenuReturn = false;

  bool _focusInitiated = false;
  bool _focusCompleted = false;
  String? _glowingEventId;
  Timer? _glowTimer;
  final Map<String, GlobalKey> _eventBubbleKeys = {};

  @override
  void initState() {
    super.initState();
    OnScreen.instance.enter(
      this,
      Place.play(context.read<PlayCubit>().instanceId),
    );
    _scrollController.addListener(_updateFollowLatest);
    _everConnected = context.read<PlayCubit>().state.isConnected;
    if (!_everConnected) {
      _connectGraceTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _connectGraceOver = true);
      });
    }
    _storyTimer = Timer(_storyPatience, () {
      if (mounted) setState(() => _storyGaveUp = true);
    });
    if (widget.hasOpening) {
      _openingTimer = Timer(_openingPatience, () {
        if (mounted) setState(() => _openingGaveUp = true);
      });
    }
    ReminderService.instance.askNow.addListener(_onReminderAskNowChanged);
    _reminderGate.attach();
    // The arcs are otherwise driven entirely by state *changes*, and a
    // listener never sees the state it was mounted with. A story whose turns
    // are already loaded when the screen opens therefore produced no change
    // to react to and no walkthrough at all. Evaluating once after the first
    // frame closes that hole; `maybeStart` still decides eligibility, so this
    // only ever offers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _maybeGuide(context.read<PlayCubit>().state);
        _maybeShowReminderSheet();
      }
    });

    if (widget.focusEventId != null && widget.focusEventId!.isNotEmpty) {
      _followLatest = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = context.read<PlayCubit>().state;
        if (!state.isLoading && !_focusInitiated) {
          _focusInitiated = true;
          _initiateFocus(widget.focusEventId!);
        }
      });
    }
  }

  Future<void> _initiateFocus(String eventId) async {
    if (!mounted) return;
    final cubit = context.read<PlayCubit>();
    int pagesChecked = 0;
    const int maxPages = 20;

    while (mounted) {
      final state = cubit.state;
      final foundIndex = state.events.indexWhere((e) => e.id == eventId);
      if (foundIndex != -1) {
        _focusCompleted = true;
        _scrollAndGlowEvent(eventId, foundIndex, state.events.length);
        return;
      }

      if (!state.hasOlderEvents || pagesChecked >= maxPages) {
        _focusCompleted = true;
        _followLatest = true;
        _scrollToBottom(force: true, animated: false);
        if (!mounted) return;
        showEverloreNotice(
          context,
          context.l10n.playMomentRewrittenNotice,
        );
        return;
      }

      pagesChecked++;
      await cubit.loadOlderEvents();
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void _scrollAndGlowEvent(String eventId, int eventIndex, int totalEvents) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _eventBubbleKeys[eventId];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(
          key!.currentContext!,
          alignment: 0.5,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
        _triggerGlow(eventId);
      } else if (_scrollController.hasClients) {
        final pos = _scrollController.position;
        final frac = totalEvents > 1
            ? (eventIndex / (totalEvents - 1)).clamp(0.0, 1.0)
            : 0.0;
        final target = (pos.maxScrollExtent * frac)
            .clamp(pos.minScrollExtent, pos.maxScrollExtent);
        _scrollController.jumpTo(target);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final k = _eventBubbleKeys[eventId];
          if (k?.currentContext != null) {
            Scrollable.ensureVisible(
              k!.currentContext!,
              alignment: 0.5,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            );
          }
          _triggerGlow(eventId);
        });
      }
    });
  }

  void _triggerGlow(String eventId) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return;
    setState(() => _glowingEventId = eventId);
    _glowTimer?.cancel();
    _glowTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted && _glowingEventId == eventId) {
        setState(() => _glowingEventId = null);
      }
    });
  }

  void _updateFollowLatest() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Readers can inspect earlier turns without new tokens pulling them back.
    // Reaching the tail automatically resumes follow mode.
    _followLatest = position.maxScrollExtent - position.pixels < 96;
    if (!_followLatest &&
        position.maxScrollExtent > 0 &&
        position.pixels <= position.minScrollExtent + 140) {
      _loadOlderHistoryIfNeeded();
    }
  }

  void _loadOlderHistoryIfNeeded() {
    if (!mounted || !_scrollController.hasClients) return;
    final cubit = context.read<PlayCubit>();
    final state = cubit.state;
    if (!state.hasOlderEvents || state.isLoadingOlder) return;
    final position = _scrollController.position;
    _olderLoadAnchorPixels = position.pixels;
    _olderLoadAnchorExtent = position.maxScrollExtent;
    cubit.loadOlderEvents();
  }

  void _showInkReserve(BuildContext context) {
    if (_inkModalVisible || !mounted) return;
    _inkModalVisible = true;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: context.l10n.inkReserveBarrierLabel,
      barrierColor: Colors.black.withValues(alpha: 0.76),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (dialogContext, _, __) => _InkReserveDialog(
        onDismiss: () {
          context.read<PlayCubit>().clearError();
          Navigator.of(dialogContext).pop();
        },
        onRestore: () {
          context.read<PlayCubit>().clearError();
          Navigator.of(dialogContext).pop();
          context.push('/membership?source=ink');
        },
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    ).whenComplete(() {
      if (mounted) _inkModalVisible = false;
    });
  }

  void _showTheInkRests(BuildContext context, String? resetsAt) {
    if (_restModalVisible || !mounted) return;
    _restModalVisible = true;
    final cubit = context.read<PlayCubit>();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: context.l10n.inkRestsTitle,
      barrierColor: Colors.black.withValues(alpha: 0.76),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (dialogContext, _, __) => TheInkRestsDialog(
        resetsAt: resetsAt,
        onBackToWorlds: () {
          cubit.clearResting();
          Navigator.of(dialogContext).pop();
          if (mounted && context.mounted) {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          }
        },
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    ).whenComplete(() {
      _restModalVisible = false;
      cubit.clearResting();
    });
  }

  @override
  void dispose() {
    _connectGraceTimer?.cancel();
    _openingTimer?.cancel();
    _storyTimer?.cancel();
    OnScreen.instance.leave(this);
    ReminderService.instance.askNow.removeListener(_onReminderAskNowChanged);
    _reminderRecheck?.cancel();
    _reminderGate.detach();
    _glowTimer?.cancel();
    _scrollController.removeListener(_updateFollowLatest);
    _composerDraft.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Contextual bond actions for [character] — every action becomes a normal,
  /// canonical player turn (prefilled composer) or a memory lens. "Ask about"
  /// topics are grounded in the character's
  /// current state so the prompts are specific, not a dangling quote. The
  /// server owns that display copy; raw current-state strings remain internal
  /// continuity data and are never rendered as action labels.
  void _showBondActions(BuildContext context, CharacterProfile character) {
    final cubit = context.read<PlayCubit>();
    final name = character.canonicalName;
    // Scene-aware: when the latest turn reports who is present, a character not
    // in it is "elsewhere" — you seek them out rather than turning to thin air.
    final presence = _presentNames(cubit.state);
    final isPresent = _scenePresent(character, presence);
    // What the player sends is in the story's language, not the app's.
    final storyCode = cubit.state.instance?.replyLanguage;
    Telemetry.instance.sheet('bond_actions');
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final l10n = sheetCtx.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: EverloreTheme.serifDisplay(
                    size: 18,
                    color: EverloreTheme.parchment,
                  ),
                ),
                if (character.relationship != null) ...[
                  const SizedBox(height: 8),
                  BondMeters(
                    meters: character.relationship!,
                    moments: character.relationshipMoments,
                  ),
                ],
                if (character.relationshipState?.summary.trim().isNotEmpty ??
                    false) ...[
                  const SizedBox(height: 10),
                  Text(
                    character.relationshipState!.summary,
                    style: EverloreTheme.ui(
                      size: 12,
                      color: EverloreTheme.ash,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  l10n.playBondChoicePlaysOut,
                  style: EverloreTheme.ui(
                    size: 11,
                    color: EverloreTheme.goldDim,
                    height: 1.35,
                  ),
                ),
                // Tell the player where this character stands relative to the
                // scene, so "Seek out" vs "Approach" reads as intentional.
                if (presence != null) ...[
                  const SizedBox(height: 10),
                  _PresenceTag(present: isPresent),
                ],
                const SizedBox(height: 12),
                if (isPresent) ...[
                  _BondActionTile(
                    icon: Icons.record_voice_over_outlined,
                    label: l10n.playBondApproach(name),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _composerDraft.value = bondDraft(
                        BondDraft.approach,
                        name,
                        storyCode: storyCode,
                      );
                    },
                  ),
                  // These are server-authored and validated alongside the
                  // character's canonical state. Never turn raw mutable_state
                  // strings into UI copy here: values like "irritated" are
                  // continuity facts, not necessarily grammatical topics.
                  ...(() {
                    final hints = character.interactionHints;
                    if (hints.isEmpty) {
                      return [
                        _BondActionTile(
                          icon: Icons.help_outline,
                          label: l10n.playBondCheckIn(name),
                          onTap: () {
                            Navigator.pop(sheetCtx);
                            _composerDraft.value = bondDraft(
                              BondDraft.checkIn,
                              name,
                              storyCode: storyCode,
                            );
                          },
                        ),
                      ];
                    }
                    return [
                      for (final hint in hints)
                        _BondActionTile(
                          icon: Icons.help_outline,
                          label: hint.label,
                          onTap: () {
                            Navigator.pop(sheetCtx);
                            _composerDraft.value = hint.draft;
                          },
                        ),
                    ];
                  })(),
                ] else
                  // Elsewhere — the move is to go find them, not address the room.
                  _BondActionTile(
                    icon: Icons.directions_walk_outlined,
                    label: l10n.playBondSeekOut(name),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _composerDraft.value = bondDraft(
                        BondDraft.seekOut,
                        name,
                        storyCode: storyCode,
                      );
                    },
                  ),
                _BondActionTile(
                  icon: Icons.history_edu_outlined,
                  label: l10n.playBondWhatRemembersOfYou(name),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showEntityMemories(
                      context,
                      cubit,
                      name,
                      title: l10n.playBondWhatRemembersTitle(name),
                      emptyText: l10n.playBondMemoriesEmpty,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Non-character world entities (places, things, factions) tagged on memory
  /// atoms, deduped case-insensitively and bounded. These become the tappable
  /// lore links in the prose; character names are handled separately.
  List<String> _loreEntities(PlayState state) {
    final charLower = {
      for (final c in state.characters) c.canonicalName.toLowerCase(),
    };
    final seen = <String>{};
    final out = <String>[];
    for (final m in state.memories) {
      for (final e in m.entities) {
        final t = e.trim();
        if (t.length < 4) continue;
        final l = t.toLowerCase();
        if (charLower.contains(l) || seen.contains(l)) continue;
        seen.add(l);
        out.add(t);
        if (out.length >= 40) return out;
      }
    }
    return out;
  }

  /// Who is in the scene right now, lowercased — read from the latest settled
  /// turn's `present_characters`. Returns null only when presence is unknown
  /// (legacy events that predate the projection). A known empty list means the
  /// player is alone, so the roster correctly shows everyone else as elsewhere.
  Set<String>? _presentNames(PlayState state) {
    for (var i = state.events.length - 1; i >= 0; i--) {
      final e = state.events[i];
      if (e.isOptimistic) continue;
      if (!e.presenceKnown) return null;
      return e.presentCharacters.map((n) => n.trim().toLowerCase()).toSet();
    }
    return null;
  }

  /// Preserve the original display names for the journey sheet. This is kept
  /// separate from [_presentNames], whose normalized values are for matching.
  List<String> _presentCharacterNames(PlayState state) {
    for (var i = state.events.length - 1; i >= 0; i--) {
      final event = state.events[i];
      if (event.isOptimistic) continue;
      return event.presentCharacters;
    }
    return const [];
  }

  /// A memory lens for any entity (character, place, thing) — the rich-atom
  /// memories that concern [name], titled by the caller.
  void _showEntityMemories(
    BuildContext context,
    PlayCubit cubit,
    String name, {
    required String title,
    required String emptyText,
  }) {
    final relevant =
        cubit.state.memories.where((m) => m.concerns(name)).toList()
          ..sort((a, b) => b.importance.compareTo(a.importance));
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: EverloreTheme.serifDisplay(
                  size: 18,
                  color: EverloreTheme.parchment,
                ),
              ),
              const SizedBox(height: 12),
              if (relevant.isEmpty)
                Text(
                  emptyText,
                  style: EverloreTheme.ui(
                    size: 13,
                    color: EverloreTheme.ash,
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 380),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: relevant.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final m = relevant[i];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            m.unresolvedThread
                                ? Icons.pending_outlined
                                : Icons.bookmark_border,
                            size: 14,
                            color: m.unresolvedThread
                                ? EverloreTheme.ember
                                : EverloreTheme.goldDim,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              m.text,
                              style: EverloreTheme.ui(
                                size: 13,
                                color: EverloreTheme.parchment.withValues(
                                  alpha: 0.9,
                                ),
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Stagger the play-screen arcs against the story's own progress.
  ///
  /// Nothing fires while prose is streaming — a spotlight over a moving target
  /// is worse than no spotlight. The essentials come at the first told turn;
  /// Ink is explained only once some has actually been spent, which is the
  /// moment it means anything; the wider toolset waits until the player has
  /// settled in.
  void _maybeGuide(PlayState state) {
    if (state.isGenerating || state.isRewinding || state.isLoading) return;
    // Never while the player is still being asked who they are.
    if (_onboardingOpen) return;
    if (!_guideMayOpen()) return;
    final turns = state.events.length;
    if (turns == 0) return;

    if (guide.canAutoStart(GuideFlows.playFirst)) {
      guide.maybeStart(
        GuideFlows.playFirst,
        delay: const Duration(milliseconds: 900),
      );
      return;
    }
    // Only the newest passage carries the anchor, so the coachmark waits for a
    // newest turn that has something to tap.
    final hasSpokenLines = state.events.isNotEmpty &&
        state.events.last.spokenLines.any((l) =>
            !l.unvoiceable &&
            !state.unvoiceableLines.contains('${state.events.last.id}:${l.lineId}'));
    if (hasSpokenLines && guide.canAutoStart(GuideFlows.spokenLine)) {
      guide.maybeStart(
        GuideFlows.spokenLine,
        delay: const Duration(milliseconds: 600),
      );
      return;
    }
    final hasMedia = state.isMediaAvailable &&
        state.events.isNotEmpty &&
        (state.events.last.aiResponse?.trim().isNotEmpty ?? false) &&
        !state.events.last.isOptimistic;
    if (hasMedia && guide.canAutoStart(GuideFlows.playMedia)) {
      guide.maybeStart(
        GuideFlows.playMedia,
        delay: const Duration(milliseconds: 600),
      );
      return;
    }
    // While the launch promo makes Ink unlimited, "every turn costs Ink"
    // would be untrue, so the beat waits for a wallet that is actually spent.
    final unlimitedInk =
        BillingRepository.instance.cachedWallet?.unlimitedInk ?? false;
    if (turns >= 3 && !unlimitedInk && guide.canAutoStart(GuideFlows.ink)) {
      guide.maybeStart(GuideFlows.ink);
      return;
    }
    // A guest's turns run out at five: the tools wait until they have an
    // account, rather than landing one turn before the sign-in sheet.
    if (turns >= 5 && !GuestSession.instance.isGuest) {
      guide.maybeStart(GuideFlows.playTools);
    }
  }

  /// Holds auto-started arcs back while a guest's last reply is about to bring
  /// up (or has brought up) the sign-in sheet, and while the player is typing:
  /// a card over the box in use is the failure, and the arc will be offered
  /// again on a later state change.
  bool _guideMayOpen() {
    final focus = FocusManager.instance.primaryFocus;
    final field = focus?.context?.findAncestorWidgetOfExactType<EditableText>();
    final guest = GuestSession.instance;
    return mayAutoStartGuide(
      isGuest: guest.isGuest,
      used: guest.turnsUsed,
      limit: kGuestTurnLimit,
      inputFocused: field != null,
      draftEmpty:
          (field?.controller.text.trim().isEmpty ?? true) &&
          (_composerDraft.value?.trim().isEmpty ?? true),
      keepStoryShowing: KeepStoryHost.sheetShowing.value,
    );
  }

  void _maybeShowOnboarding(BuildContext context) {
    final cubit = context.read<PlayCubit>();
    if (_onboardingShown || !cubit.shouldOnboardProtagonist) return;
    _onboardingShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showProtagonistOnboarding(context, cubit);
    });
  }

  Future<void> _showProtagonistOnboarding(
    BuildContext context,
    PlayCubit cubit,
  ) async {
    if (widget.starter) {
      String? autoName;
      try {
        final user = await AuthService.getCachedUser();
        autoName = starterAutoName(
          starter: true,
          playerName: user?.preferences.playerName,
        );
      } catch (_) {
        // No name to reuse: fall through to the sheet.
      }
      if (!mounted) return;
      if (autoName != null) {
        cubit.setPlayerProtagonist(autoName);
        _maybeGuide(cubit.state);
        _maybeShowReminderSheet();
        return;
      }
    }
    List<ReusableProtagonist> reusable = const [];
    try {
      reusable = await cubit.loadReusableProtagonists();
    } catch (_) {
      // A new protagonist must remain possible if this optional convenience
      // lookup is unavailable.
    }
    if (!mounted || !context.mounted) return;
    _onboardingOpen = true;
    Telemetry.instance.sheet('protagonist');
    await showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => _ProtagonistOnboardingSheet(
        reusable: reusable,
        onBegin: (name, identity) {
          cubit.setPlayerProtagonist(name, identity: identity);
          Navigator.pop(sheetCtx);
        },
        onReuse: (source) async {
          final reused = await cubit.reusePlayerProtagonist(source);
          if (reused && sheetCtx.mounted) Navigator.pop(sheetCtx);
        },
        onSkip: () {
          cubit.skipProtagonistOnboarding();
          Navigator.pop(sheetCtx);
        },
      ),
    );
    _onboardingOpen = false;
    // The way is clear: offer the arc that was held back, rather than leaving
    // it to whenever the next turn happens to change the state.
    if (mounted) {
      _maybeGuide(cubit.state);
      _maybeShowReminderSheet();
    }
  }

  void _onReminderAskNowChanged() {
    _maybeShowReminderSheet();
  }

  void _maybeShowReminderSheet() {
    if (!mounted) return;
    if (!ReminderService.instance.askNow.value) return;
    if (_reminderSheetOpen) return;
    if (_onboardingOpen || _restModalVisible || _inkModalVisible) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!ReminderService.instance.askNow.value) return;
      if (_reminderSheetOpen) return;
      if (_onboardingOpen || _restModalVisible || _inkModalVisible) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;

      final cubit = context.read<PlayCubit>();
      final state = cubit.state;
      if (state.isGenerating ||
          state.narrativeStreaming ||
          state.isLoading ||
          state.isRewinding) {
        return;
      }

      // The player has to have had time to read. Held, not dropped: ask again
      // when the window should have passed.
      final wait = _reminderGate.waitFor(composerInUse: _composerInUse());
      if (wait == null || wait > Duration.zero) {
        _reminderRecheck?.cancel();
        _reminderRecheck = Timer(wait ?? const Duration(seconds: 1), () {
          _reminderRecheck = null;
          _maybeShowReminderSheet();
        });
        return;
      }

      _showReminderSheet();
    });
  }

  /// The composer has words in it or the keyboard is up on it.
  bool _composerInUse() {
    var inUse = false;
    void visit(Element e) {
      if (inUse) return;
      final w = e.widget;
      if (w is EditableText) {
        inUse = w.focusNode.hasFocus || w.controller.text.trim().isNotEmpty;
        return;
      }
      e.visitChildren(visit);
    }

    _composerKey.currentContext?.visitChildElements(visit);
    return inUse || (_composerDraft.value?.trim().isNotEmpty ?? false);
  }

  Future<void> _showReminderSheet() async {
    if (_reminderSheetOpen || !mounted) return;
    _reminderSheetOpen = true;
    try {
      await ReminderAskSheet.show(context);
    } finally {
      if (mounted) {
        _reminderSheetOpen = false;
      }
    }
  }

  void _showRealmMenu(BuildContext context) {
    var navigatingFromMenu = false;
    Telemetry.instance.sheet('realm_menu');
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _RealmMenuSheet(
        onChronicle: () {
          navigatingFromMenu = true;
          _pendingRealmMenuReturn = true;
          Navigator.pop(sheetCtx);
          _openChronicleFromMenu(context);
        },
        onTimeline: () {
          navigatingFromMenu = true;
          _pendingRealmMenuReturn = true;
          Navigator.pop(sheetCtx);
          _showTimelineSheet(context);
        },
        onThoughts: () {
          navigatingFromMenu = true;
          _pendingRealmMenuReturn = true;
          Navigator.pop(sheetCtx);
          _showThoughtsSheet(context);
        },
        onSettings: () {
          navigatingFromMenu = true;
          _pendingRealmMenuReturn = true;
          Navigator.pop(sheetCtx);
          _showChatMenu(context);
        },
      ),
    ).then((_) {
      if (!navigatingFromMenu) _pendingRealmMenuReturn = false;
    });
  }

  /// Re-open the realm menu after the route / sheet the player backed out of.
  void _maybeRestoreRealmMenu(BuildContext context) {
    if (!mounted || !_pendingRealmMenuReturn) return;
    _pendingRealmMenuReturn = false;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (!mounted || !context.mounted) return;
      _showRealmMenu(context);
    });
  }

  Future<void> _openChronicleFromMenu(BuildContext context) async {
    final instanceId = context.read<PlayCubit>().instanceId;
    await context.push('/chronicle/$instanceId');
    if (!mounted || !context.mounted) return;
    _maybeRestoreRealmMenu(context);
  }

  Future<void> _showChatMenu(BuildContext context) async {
    final cubit = context.read<PlayCubit>();
    final instance = cubit.state.instance;
    List<Persona> personas = const [];
    try {
      personas = await PersonaRepository.list();
    } catch (_) {
      personas = const [];
    }
    if (!mounted || !context.mounted) return;
    Telemetry.instance.sheet('chat_menu');
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.playCloseSceneSettingsLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (dialogContext, _, __) => Align(
        alignment: MediaQuery.sizeOf(dialogContext).width < 600
            ? Alignment.center
            : Alignment.centerRight,
        child: _DraggableSettingsDrawer(
          onDismiss: () => Navigator.of(dialogContext).pop(),
          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: MediaQuery.sizeOf(dialogContext).width < 600
                  ? MediaQuery.sizeOf(dialogContext).width
                  : MediaQuery.sizeOf(dialogContext).width.clamp(320.0, 430.0),
              height: double.infinity,
              // Every knob in this sheet gets named the first time it is
              // opened — the player asked to be here, so the arc is welcome.
              child: GuideOnEnter(
                flow: GuideFlows.sceneSettings,
                child: SettingsSheet(
                  artAsset: 'assets/art/forge-muse.webp',
                  initialPov: instance?.narrationPov ?? 'third',
                  initialMode: instance?.mode ?? kDefaultChatMode,
                  initialVoiceOverride: instance?.narrativeStyleOverride,
                  worldVoice: cubit.state.template?.narrativeStyle ?? '',
                  initialTone: instance?.narrationTone ?? kDefaultNarrationTone,
                  initialLength: instance?.messageLength ?? 'medium',
                  initialPersonaId: instance?.personaId,
                  // Global personas describe the player in sentient worlds. GM worlds use
                  // template-scoped protagonist cards from the first-entry sheet instead.
                  isGmWorld: !(cubit.state.template?.isSentient ?? false),
                  personas: personas,
                  initialReplyLanguage: instance?.replyLanguage ?? 'en',
                  replyLanguages: instance?.replyLanguages ?? const [],
                  onClose: () => Navigator.of(dialogContext).pop(),
                  onApply:
                      (
                        pov,
                        mode,
                        voiceOverride,
                        tone,
                        length,
                        personaId,
                        replyLanguage,
                      ) async {
                        final saved = await cubit.updateSettings(
                          narrationPov: pov,
                          mode: mode,
                          narrativeStyleOverride: voiceOverride,
                          clearNarrativeStyleOverride: voiceOverride == null,
                          narrationTone: tone,
                          messageLength: length,
                          personaId: personaId,
                          clearPersona: personaId == null,
                          replyLanguage: replyLanguage,
                        );
                        if (!saved || !mounted || !context.mounted) {
                          return false;
                        }
                        _pendingRealmMenuReturn = false;
                        Navigator.of(dialogContext).pop();
                        _showSettingsSnack(
                          context,
                          pov: pov,
                          mode: mode,
                          voiceOverride: voiceOverride,
                          worldVoice:
                              cubit.state.template?.narrativeStyle ?? '',
                          tone: tone,
                          length: length,
                        );
                        return true;
                      },
                  onReset: () {
                    _pendingRealmMenuReturn = false;
                    Navigator.of(dialogContext).pop();
                    _confirmResetChat(context, cubit);
                  },
                  onDelete: () {
                    _pendingRealmMenuReturn = false;
                    Navigator.of(dialogContext).pop();
                    _confirmDeleteChat(context, cubit.instanceId);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (_, animation, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
        child: child,
      ),
    ).then((_) {
      if (mounted && context.mounted) _maybeRestoreRealmMenu(context);
    });
  }

  /// Friendly confirmation that staged scene settings were saved and when they
  /// take effect (settings only shape future turns, never past narration).
  void _showSettingsSnack(
    BuildContext context, {
    required String pov,
    required String mode,
    required String? voiceOverride,
    required String worldVoice,
    required String tone,
    required String length,
  }) {
    final l10n = context.l10n;
    final povLabel = pov == 'first'
        ? l10n.playPovFirstPerson
        : l10n.playPovThirdPerson;
    final modeLabel = chatModeLabelIn(mode, l10n);
    final voiceLabel = narrativeStyleLabelIn(voiceOverride ?? worldVoice, l10n);
    final lenLabel = messageLengthLabelIn(length, l10n);
    _showSceneSnack(
      context,
      l10n.playSettingsAppliedNotice(
        '$povLabel · $modeLabel · $voiceLabel · ${narrationToneLabelIn(tone, l10n)} · $lenLabel',
      ),
    );
  }

  /// Shared top confirmation for scene-setting changes; it stays clear of the
  /// composer and uses the same presentation as relationship confirmations.
  void _showSceneSnack(BuildContext context, String message) {
    showEverloreNotice(
      context,
      message,
      tone: NoticeTone.success,
      icon: Icons.auto_awesome,
    );
  }

  void _showTimelineSheet(BuildContext context) {
    final cubit = context.read<PlayCubit>();
    Telemetry.instance.sheet('timeline');
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<PlayCubit, PlayState>(
          builder: (ctx, state) => StoryTimelineSheet(
            milestones: state.milestones,
            onOpenChronicle: () {
              _pendingRealmMenuReturn = false;
              Navigator.pop(sheetCtx);
              context.push('/chronicle/${cubit.instanceId}');
            },
          ),
        ),
      ),
    ).then((_) {
      if (mounted && context.mounted) _maybeRestoreRealmMenu(context);
    });
  }

  void _showThoughtsSheet(BuildContext context) {
    final cubit = context.read<PlayCubit>();
    Telemetry.instance.sheet('thoughts');
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<PlayCubit, PlayState>(
          builder: (ctx, state) => _ThoughtsSheet(
            characters: state.characters,
            presentNames: _presentNames(state),
            focusedCharacterId: state.instance?.focusCharacterId,
            // In sentient/character worlds the protagonist is the creator's
            // locked main character — not player-editable. (GM worlds: the
            // protagonist is the player's own character, so it stays editable.)
            isSentientWorld: state.template?.isSentient ?? false,
            onFocus: (id) {
              _pendingRealmMenuReturn = false;
              cubit.updateSettings(focusCharacterId: id);
              Navigator.pop(sheetCtx);
              String? name;
              for (final c in state.characters) {
                if (c.id == id) {
                  name = c.canonicalName;
                  break;
                }
              }
              final l10n = context.l10n;
              _showSceneSnack(
                context,
                name != null
                    ? l10n.playFocusOnNotice(name)
                    : l10n.playFocusUpdatedNotice,
              );
            },
            onClearFocus: () {
              _pendingRealmMenuReturn = false;
              cubit.updateSettings(clearFocusCharacter: true);
              Navigator.pop(sheetCtx);
              _showSceneSnack(
                context,
                context.l10n.playFocusClearedNotice,
              );
            },
            onEdit: (c) => _showCharacterEdit(ctx, cubit, c),
            onAct: (c) {
              _pendingRealmMenuReturn = false;
              Navigator.pop(sheetCtx);
              _showBondActions(context, c);
            },
          ),
        ),
      ),
    ).then((_) {
      if (mounted && context.mounted) _maybeRestoreRealmMenu(context);
    });
  }

  void _showCharacterEdit(
    BuildContext context,
    PlayCubit cubit,
    CharacterProfile character,
  ) {
    showModalBottomSheet(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (editCtx) => _CharacterEditSheet(
        character: character,
        onSave: (updates) {
          cubit.editCharacter(character.id, updates);
          Navigator.pop(editCtx);
        },
      ),
    );
  }

  void _confirmResetChat(BuildContext context, PlayCubit cubit) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final l10n = dialogCtx.l10n;
        return AlertDialog(
          backgroundColor: EverloreTheme.void2,
          title: Text(
            l10n.playResetDialogTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          content: Text(
            l10n.playResetDialogBody,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                l10n.playCancel,
                style: EverloreTheme.ui(color: EverloreTheme.ash),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                cubit.resetChat();
                showEverloreNotice(
                  context,
                  context.l10n.playResetSuccessNotice,
                  tone: NoticeTone.success,
                );
              },
              child: Text(
                l10n.playResetConfirm,
                style: EverloreTheme.ui(color: EverloreTheme.gold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteChat(BuildContext context, String instanceId) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final l10n = dialogCtx.l10n;
        return AlertDialog(
          backgroundColor: EverloreTheme.void2,
          title: Text(
            l10n.playDeleteDialogTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          content: Text(
            l10n.playDeleteDialogBody,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                l10n.playCancel,
                style: EverloreTheme.ui(color: EverloreTheme.ash),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogCtx);
                final router = GoRouter.of(context);
                try {
                  await HomeRepository.deleteInstance(instanceId);
                  Telemetry.instance.track('story_action', {'action': 'delete'});
                  await LocalDb.clearInstanceCache(instanceId);
                  router.go('/'); // home route is '/', not '/home'
                } catch (_) {
                  if (context.mounted) {
                    showEverloreNotice(
                      context,
                      context.l10n.playDeleteErrorNotice,
                      tone: NoticeTone.error,
                    );
                  }
                }
              },
              child: Text(
                l10n.playDeleteConfirm,
                style: EverloreTheme.ui(
                  color: EverloreTheme.crimson,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTurnMenu(
    BuildContext context,
    GameEvent event,
    bool canReplay, {
    Rect? anchorRect,
  }) {
    final cubit = context.read<PlayCubit>();
    final rect = anchorRect ?? _getEventBubbleRect(event.id, context);

    showAnchoredMenu<void>(
      context: context,
      anchorRect: rect,
      composerTop: _composerTop,
      items: PlayScreen.buildTurnMenuItems(
        context: context,
        cubit: cubit,
        event: event,
        canReplay: canReplay,
        onEditResponse: () => _showEditResponseDialog(context, cubit, event),
        onRewind: () => _confirmRewind(context, cubit, event.sequence),
      ),
    );
  }

  void _showMediaMenu(
    BuildContext context,
    GameEvent event, {
    Rect? anchorRect,
  }) {
    final cubit = context.read<PlayCubit>();
    final rect = anchorRect ?? _getEventBubbleRect(event.id, context);

    showTurnMediaMenu(
      context: context,
      cubit: cubit,
      eventId: event.id,
      anchorRect: rect,
      composerTop: _composerTop,
    );
  }

  void _showEditResponseDialog(
    BuildContext context,
    PlayCubit cubit,
    GameEvent event,
  ) {
    final controller = TextEditingController(text: event.aiResponse ?? '');
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final l10n = dialogCtx.l10n;
        return AlertDialog(
          backgroundColor: EverloreTheme.void2,
          title: Text(
            l10n.playEditTurnTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          content: SizedBox(
            width: 560,
            child: TextField(
              controller: controller,
              autofocus: true,
              maxLines: 14,
              minLines: 6,
              maxLength: 10000,
              style: EverloreTheme.aiText.copyWith(
                color: EverloreTheme.parchment,
                height: 1.45,
              ),
              decoration: InputDecoration(
                hintText: l10n.playEditTurnHint,
                hintStyle: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                filled: true,
                fillColor: EverloreTheme.void3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: EverloreTheme.goldDim.withValues(alpha: 0.2),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: EverloreTheme.goldDim.withValues(alpha: 0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: EverloreTheme.violet.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                l10n.playCancel,
                style: EverloreTheme.ui(color: EverloreTheme.ash),
              ),
            ),
            TextButton(
              onPressed: () {
                final edited = controller.text.trim();
                Navigator.pop(dialogCtx);
                cubit.editAiResponse(event, edited);
              },
              child: Text(
                l10n.playEditTurnSave,
                style: EverloreTheme.ui(
                  color: EverloreTheme.violetBright,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmRewind(BuildContext context, PlayCubit cubit, int sequence) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final l10n = dialogCtx.l10n;
        return AlertDialog(
          backgroundColor: EverloreTheme.void2,
          title: Text(
            l10n.playRewindDialogTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          content: Text(
            l10n.playRewindDialogBody,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.ash,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                l10n.playCancel,
                style: EverloreTheme.ui(color: EverloreTheme.ash),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                cubit.rewind(sequence);
              },
              child: Text(
                l10n.playRewindConfirm,
                style: EverloreTheme.ui(
                  color: EverloreTheme.crimson,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The story column while it waits for its snapshot. Forgets the placement,
  /// so a story that comes back (a reset) is placed again before it is shown.
  Widget _holdStory() {
    _storyPlaced = false;
    _storyPlaceScheduled = false;
    return const _LoadingNarrative();
  }

  void _scrollToBottom({bool force = false, bool animated = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final isNearBottom = pos.maxScrollExtent - pos.pixels < 120;
      if (!force && !_followLatest && !isNearBottom) return;

      _followLatest = true;

      if (animated) {
        _scrollController.animateTo(
          pos.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(pos.maxScrollExtent);
      }

      _settleAtBottom();
    });
  }

  /// Chase the true bottom across however many frames it takes to find it.
  ///
  /// `maxScrollExtent` is an *estimate* while a `ListView.builder` is lazy: it
  /// is derived from the children built so far. Jumping to it builds more of
  /// them, which grows the extent again. One correcting pass was not enough —
  /// opening a long story landed a couple of turns above the newest and left
  /// the reader to drag down for the passage they came back for. Each pass
  /// builds another screenful, so the count is bounded and small.
  void _settleAtBottom({int remaining = 8, VoidCallback? onDone}) {
    if (remaining <= 0) {
      onDone?.call();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || !_followLatest) {
        onDone?.call();
        return;
      }
      final position = _scrollController.position;
      if (position.maxScrollExtent - position.pixels <= 1) {
        onDone?.call();
        return;
      }
      _scrollController.jumpTo(position.maxScrollExtent);
      _settleAtBottom(remaining: remaining - 1, onDone: onDone);
    });
  }

  /// First placement of a freshly built story list: go to the bottom (unless a
  /// moment is being focused) and only then let it be seen.
  void _placeStory() {
    if (_storyPlaceScheduled) return;
    _storyPlaceScheduled = true;
    void reveal() {
      if (mounted && !_storyPlaced) setState(() => _storyPlaced = true);
    }

    // `maxScrollExtent` is an estimate until the tail (the choices row) has been
    // built, and it only is once the list reaches it. So a frame that finds us
    // at the bottom proves nothing: wait until the extent has held still for
    // [playRevealStableFrames] frames and the newest turn's choices are in.
    var stable = 0;
    var frames = 0;
    double? lastExtent;
    void step() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!_followLatest || !_scrollController.hasClients) {
          reveal();
          return;
        }
        frames++;
        final pos = _scrollController.position;
        final atBottom = (pos.maxScrollExtent - pos.pixels).abs() <= 1;
        if (atBottom && lastExtent == pos.maxScrollExtent) {
          stable++;
        } else {
          stable = 0;
          if (!atBottom) _scrollController.jumpTo(pos.maxScrollExtent);
        }
        lastExtent = pos.maxScrollExtent;
        if (playRevealReady(
          stableFrames: stable,
          choicesPending: _choicesPending,
          framesWaited: frames,
        )) {
          reveal();
        } else {
          step();
        }
      });
    }

    step();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlayCubit, PlayState>(
      listenWhen: (prev, curr) =>
          curr.mediaNotice != null &&
          curr.mediaNotice?.sequence != prev.mediaNotice?.sequence,
      listener: (context, state) {
        final notice = state.mediaNotice;
        if (notice != null) {
          showEverloreNotice(
            context,
            notice.message,
            tone: notice.tone,
          );
        }
      },
      child: BlocConsumer<PlayCubit, PlayState>(
      listenWhen: (prev, curr) {
        final lastResponseChanged =
            curr.events.isNotEmpty &&
            (prev.events.isNotEmpty ? prev.events.last.aiResponse : null) !=
                curr.events.last.aiResponse;
        final previousChoices = prev.events.isEmpty
            ? ''
            : prev.events.last.choices
                  .map(
                    (choice) =>
                        '${choice.label}\u0000${choice.kind}\u0000${choice.send}',
                  )
                  .join('\u0001');
        final currentChoices = curr.events.isEmpty
            ? ''
            : curr.events.last.choices
                  .map(
                    (choice) =>
                        '${choice.label}\u0000${choice.kind}\u0000${choice.send}',
                  )
                  .join('\u0001');
        return prev.events.length != curr.events.length ||
            prev.isLoading != curr.isLoading ||
            // The moment the telling stops is the one the guide waits for:
            // nothing fires while prose is streaming, and every other signal
            // here — the new event, its choices, its text — lands *during*
            // the stream. Without this the arcs after the first were left to
            // a race, firing a turn or three late, or not at all.
            prev.isGenerating != curr.isGenerating ||
            prev.isLoadingOlder != curr.isLoadingOlder ||
            prev.template != curr.template ||
            prev.characters.length != curr.characters.length ||
            previousChoices != currentChoices ||
            lastResponseChanged ||
            // Spoken lines and media availability land after the turn
            // itself; the spoken-line and media arcs wait on them.
            (prev.events.isEmpty ? 0 : prev.events.last.spokenLines.length) !=
                (curr.events.isEmpty ? 0 : curr.events.last.spokenLines.length) ||
            prev.isMediaAvailable != curr.isMediaAvailable ||
            prev.error != curr.error;
      },
      listener: (ctx, state) {
        final preserveOlderAnchor =
            _olderLoadAnchorExtent != null && !state.isLoadingOlder;
        if (preserveOlderAnchor) {
          final oldPixels = _olderLoadAnchorPixels!;
          final oldExtent = _olderLoadAnchorExtent!;
          _olderLoadAnchorPixels = null;
          _olderLoadAnchorExtent = null;
          // Prepending rows changes maxScrollExtent. Offset by that exact growth
          // so the paragraph under the reader's eye remains there.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_scrollController.hasClients) return;
            final position = _scrollController.position;
            final target = (oldPixels + position.maxScrollExtent - oldExtent)
                .clamp(position.minScrollExtent, position.maxScrollExtent);
            _scrollController.jumpTo(target);
          });
        }
        // This listener receives the new state from BlocConsumer, but the cubit
        // already holds it too. Track the previous values locally so entering a
        // realm or sending a message always reveals the latest beat.
        final hasFocusTarget =
            widget.focusEventId != null && widget.focusEventId!.isNotEmpty;
        if (hasFocusTarget && !state.isLoading && !_focusInitiated) {
          _focusInitiated = true;
          _initiateFocus(widget.focusEventId!);
        }

        final structuralChange =
            _lastSeenEventCount != state.events.length ||
            _lastSeenLoading != state.isLoading ||
            _lastSeenTemplate != state.template;
        if (!preserveOlderAnchor) {
          if (!hasFocusTarget || _focusCompleted) {
            _scrollToBottom(
              // New windows/turns belong at the tail. Token and choice updates only
              // follow when the reader remains at that tail.
              force: structuralChange,
              animated: structuralChange,
            );
          }
        }
        _lastSeenEventCount = state.events.length;
        _lastSeenLoading = state.isLoading;
        _lastSeenTemplate = state.template;
        if (state.restingResetAt != null) {
          _showTheInkRests(ctx, state.restingResetAt);
        } else if (isInkLimitError(state.error, code: state.errorCode)) {
          _showInkReserve(ctx);
        }
        // An authored failure told the player what to change. Give their words
        // back so they can change them, rather than making them retype from
        // memory a line the server just rejected.
        final blockedDraft = state.lastFailedInput?.trim() ?? '';
        if (state.error != null &&
            !state.canRetry &&
            blockedDraft.isNotEmpty &&
            blockedDraft != _lastRestoredDraft) {
          _lastRestoredDraft = blockedDraft;
          _composerDraft.value = state.lastFailedInput;
        } else if (state.error == null) {
          _lastRestoredDraft = null;
        }
        final heldDraft = state.restoreComposerText?.trim() ?? '';
        if (heldDraft.isNotEmpty && heldDraft != _lastRestoredQueued) {
          _lastRestoredQueued = heldDraft;
          // An authored refusal already put the failed turn back in the field.
          // Don't overwrite it with the held next line.
          if (_composerDraft.value == null) {
            _composerDraft.value = state.restoreComposerText;
          }
        } else if (state.restoreComposerText == null) {
          _lastRestoredQueued = null;
        }
        _maybeShowOnboarding(ctx);
        _maybeGuide(state);
        _reminderGate.noteRevealing(
          state.isGenerating || state.narrativeStreaming,
        );
        _maybeShowReminderSheet();
      },
      builder: (context, state) {
        final title = state.template?.title ?? '';
        final bgUrl = state.template?.imageUrl ?? '';
        final latestTag = state.events.isNotEmpty
            ? state.events.last.sceneTag
            : null;
        final accent = EverloreTheme.sceneAccent(latestTag);
        final showStarterLink = widget.starter && !_hasSentFirstTurn(state);
        if (state.isConnected && !_everConnected) {
          _everConnected = true;
          _connectGraceTimer?.cancel();
        }
        final firstConnect =
            !state.isConnected && !_everConnected && !_connectGraceOver;
        if (!_openingReleased &&
            !playOpeningHeld(
              hasOpening: widget.hasOpening,
              hasEvents: state.events.isNotEmpty,
              hasError: state.error != null,
              gaveUp: _openingGaveUp,
            )) {
          // Latched: a later reset or an empty window never brings it back.
          _openingReleased = true;
          _openingTimer?.cancel();
        }
        final showOpening = widget.hasOpening && !_openingReleased;

        return Scaffold(
          backgroundColor: EverloreTheme.void0,
          body: Stack(
            children: [
              // Full-bleed backdrop: the world's generated image (with a dark
              // readability scrim) when present, else the scene-tinted gradient.
              if (bgUrl.isNotEmpty) ...[
                Positioned.fill(
                  child: EverloreNetworkImage(
                    imageUrl: bgUrl,
                    fit: BoxFit.cover,
                    memCacheWidth: 1440,
                    errorWidget: _AtmosphereBackground(accent: accent),
                    semanticLabel: title,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          EverloreTheme.void0.withValues(alpha: 0.82),
                          EverloreTheme.void0.withValues(alpha: 0.62),
                          EverloreTheme.void0.withValues(alpha: 0.88),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ] else
                // Scene tone shifts (combat reddens, romance warms) ease in
                // over a beat instead of snapping with the new scene tag.
                Positioned.fill(
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: accent),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOut,
                    builder: (context, c, _) =>
                        _AtmosphereBackground(accent: c ?? accent),
                  ),
                ),

              // Content
              Column(
                children: [
                  _PlayHeader(
                    title: title,
                    accent: accent,
                    isConnected: state.isConnected,
                    onBack: _handleBack,
                    onOpenRealm:
                        state.instance != null && state.template != null
                        ? () => context.push(
                            '/realm/${state.instance!.id}',
                            extra: RealmScreenArgs(
                              instance: state.instance!,
                              template: state.template!,
                              characters: state.characters,
                              liveTotalEvents: state.totalEvents,
                              // The in-memory list is capped, so it is a FLOOR,
                              // not a total — take whichever is larger so the
                              // count can only ever grow toward the truth, never
                              // shrink below what the server last reported.
                              liveTotalMemories: state.memories.length >
                                      (state.instance?.meta.totalMemories ?? 0)
                                  ? state.memories.length
                                  : null,
                              onReset: () => _confirmResetChat(
                                context,
                                context.read<PlayCubit>(),
                              ),
                              onDelete: () => _confirmDeleteChat(
                                context,
                                context.read<PlayCubit>().instanceId,
                              ),
                            ),
                          )
                        : null,
                    onOpenSettings: state.instance != null
                        ? () => _showChatMenu(context)
                        : null,
                  ),

                  if (showStarterLink) const StarterStoryLink(),

                  if (state.instance != null &&
                      state.instance!.worldState.isNotEmpty)
                    GuideAnchor(
                      id: GuideIds.playWorldState,
                      child: WorldStateBar(
                        worldState: state.instance!.worldState,
                        definitions:
                            state.template?.baseStatsTemplate ?? const {},
                        labels: state.template?.statLabels ?? const {},
                        expanded: _statsExpanded,
                        onToggle: () =>
                            setState(() => _statsExpanded = !_statsExpanded),
                        deltas: state.lastStatDeltas,
                      ),
                    ),

                  // Always-on relationship presence — the active cast with live
                  // bond rings. Renders nothing until a bond actually exists.
                  GuideAnchor(
                    id: GuideIds.playBondRail,
                    child: BondRail(
                      characters: state.characters,
                      presentNames: _presentNames(state),
                      onTapCharacter: (c) => _showBondActions(context, c),
                    ),
                  ),

                  if (state.error != null)
                    _ErrorBar(
                      message: state.error!,
                      // Retry is offered only where resending the same words
                      // could actually succeed — an internal or transport
                      // failure. An authored refusal needs an edit, not a
                      // repeat, and its draft is returned to the composer.
                      onRetry:
                          (state.canRetry &&
                              (state.lastFailedInput?.trim().isNotEmpty ??
                                  false))
                          ? () => context.read<PlayCubit>().retryLastFailed()
                          : null,
                      onDismiss: () => context.read<PlayCubit>().clearError(),
                    ),

                  Expanded(
                    // The story column is the guide's fallback target for the
                    // narrator beat: the newest passage lives inside a lazy
                    // list and is not built until the reader reaches it, but
                    // the column it scrolls in always exists.
                    child: GuideAnchor(
                      id: GuideIds.playNarrativeArea,
                      child: playStoryHeld(
                                isLoading: state.isLoading,
                                hasEvents: state.events.isNotEmpty,
                                gaveUp: _storyGaveUp,
                              )
                          ? _holdStory()
                          : state.events.isEmpty
                          ? const _EmptyNarrative()
                          : Builder(
                              builder: (context) {
                                // Tap-to-play chips bloom under the latest settled
                                // turn — a list row so they scroll with the story.
                                final latest = state.events.isNotEmpty
                                    ? state.events.last
                                    : null;
                                // Settled turn: the finalized event carries choices.
                                final settledChoices =
                                    latest != null &&
                                    !latest.isOptimistic &&
                                    latest.choices.isNotEmpty &&
                                    !state.isGenerating;
                                // Early path: the narrator's choices arrived ahead of
                                // generation_complete (choices_ready) and are attached
                                // to the still-in-flight optimistic turn — show them
                                // with the settled prose. Guards on isGenerating +
                                // isOptimistic so a stale flag can never misfire.
                                final previewChoices =
                                    latest != null &&
                                    latest.isOptimistic &&
                                    state.isGenerating &&
                                    state.choicesPreview &&
                                    latest.choices.isNotEmpty;
                                final showChoices =
                                    (settledChoices || previewChoices) &&
                                    state.replayingEventId == null &&
                                    state.isConnected &&
                                    !state.hasQueuedSend;
                                // Fallback window: prose has settled but no choices yet
                                // (narrator emitted none → they come with the metadata
                                // pass at generation_complete). Show a quiet "preparing
                                // options" hint so the wait reads as intentional, not a
                                // frozen finished bubble.
                                final showChoicesLoading =
                                    !showChoices &&
                                    latest != null &&
                                    latest.isOptimistic &&
                                    state.isGenerating &&
                                    !state.narrativeStreaming &&
                                    state.replayingEventId == null &&
                                    state.isConnected &&
                                    !state.hasQueuedSend;
                                final showTrailingSlot =
                                    showChoices || showChoicesLoading;
                                final itemCount =
                                    state.events.length +
                                    (state.hasOlderEvents ? 1 : 0) +
                                    (showTrailingSlot ? 1 : 0);
                                // World entities (places/things) harvested from
                                // memory atoms — computed once for all bubbles.
                                final loreEnglish = _loreEntities(state);
                                final loreEntities = withShownNames(
                                  loreEnglish,
                                  state.entityShownNames,
                                  {
                                    for (final c in state.characters)
                                      c.canonicalName.toLowerCase(),
                                  },
                                );
                                final entityShown = state.entityShownNames;
                                _choicesPending =
                                    latest != null &&
                                    latest.choices.isNotEmpty &&
                                    !latest.isOptimistic &&
                                    !showTrailingSlot &&
                                    !state.isGenerating;
                                if (!_storyPlaced) _placeStory();
                                return Opacity(
                                  opacity: _storyPlaced ? 1 : 0,
                                  child: ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    2,
                                    16,
                                    2,
                                    20,
                                  ),
                                  itemCount: itemCount,
                                  itemBuilder: (context, index) {
                                    if (state.hasOlderEvents && index == 0) {
                                      return _OlderHistoryLoader(
                                        totalEvents: state.totalEvents,
                                        isLoading: state.isLoadingOlder,
                                        onTap: _loadOlderHistoryIfNeeded,
                                      );
                                    }
                                    if (showTrailingSlot &&
                                        index == itemCount - 1) {
                                      if (showChoices) {
                                        return GuideAnchor(
                                          id: GuideIds.playChoices,
                                          child: ChoiceChips(
                                            choices: latest.choices,
                                            enabled: !state.hasQueuedSend,
                                            // Drop the pre-formatted move into the composer
                                            // (fills + focuses) so the player can edit the
                                            // narration/dialogue before sending it.
                                            onChoose: (choice) {
                                              if (state.hasQueuedSend) return;
                                              context
                                                  .read<PlayCubit>()
                                                  .noteChoiceTapped(choice);
                                              _composerDraft.value = choice;
                                            },
                                          ),
                                        );
                                      }
                                      return const _ChoicesPreparingHint();
                                    }

                                    final eventIndex = state.hasOlderEvents
                                        ? index - 1
                                        : index;
                                    final event = state.events[eventIndex];
                                    // Replay is valid for the latest generated AI
                                    // turn, including Continue turns. The seed
                                    // greeting is not generated, so keep it excluded.
                                    final isLatest =
                                        eventIndex == state.events.length - 1;
                                    final isReplaying =
                                        state.replayingEventId == event.id;
                                    // Tie the in-bubble "writing" treatment to the
                                    // PROSE stream, not the whole turn: it clears the
                                    // moment the narrative is fully revealed, even
                                    // while post-prose bookkeeping (choices, codex)
                                    // still runs under isGenerating.
                                    final isStreaming =
                                        isReplaying ||
                                        (event.isOptimistic &&
                                            state.narrativeStreaming);
                                    final hasAiResponse =
                                        (event.aiResponse ?? '')
                                            .trim()
                                            .isNotEmpty;
                                    final isSeedGreeting =
                                        event.modelUsed == 'seed' ||
                                        (event.modelUsed.isEmpty &&
                                            event.sequence == 1 &&
                                            (event.playerInput
                                                    ?.trim()
                                                    .isEmpty ??
                                                true));
                                    final canReplay =
                                        !event.isOptimistic &&
                                        isLatest &&
                                        state.replayingEventId == null &&
                                        !state.isGenerating &&
                                        hasAiResponse &&
                                        !isSeedGreeting;
                                    final canContinue =
                                        !event.isOptimistic &&
                                        isLatest &&
                                        state.replayingEventId == null &&
                                        !state.isGenerating &&
                                        state.isConnected &&
                                        ((event.aiResponse ?? '')
                                            .trim()
                                            .isNotEmpty);
                                    final bubble = NarrativeBubble(
                                      event: event,
                                      isReplaying: isReplaying,
                                      isStreaming: isStreaming,
                                      characterNames: [
                                        for (final c in state.characters)
                                          if (!(c.isProtagonist &&
                                              !(state.template?.isSentient ??
                                                  false)))
                                            c.canonicalName,
                                      ],
                                      onCharacterTap: (name) {
                                        final lower = name.toLowerCase();
                                        for (final c in state.characters) {
                                          if (c.canonicalName.toLowerCase() ==
                                              lower) {
                                            _showBondActions(context, c);
                                            return;
                                          }
                                        }
                                      },
                                      loreEntities: loreEntities,
                                      onEntityTap: (name) => _showEntityMemories(
                                        context,
                                        context.read<PlayCubit>(),
                                        entityTagFor(name, entityShown),
                                        title: name,
                                        emptyText: context.l10n
                                            .playEntityMemoriesEmpty(name),
                                      ),
                                      // Tracking unnamed people, naming them later, and
                                      // resolving their kinship is now done ENTIRELY in
                                      // the backend (stubs + presence tiers + the kinship
                                      // graph) — the player no longer taps prose names to
                                      // "track" them. The inline affordance is removed;
                                      // correction still lives behind the turn long-press.
                                      onLongPress:
                                          (!event.isOptimistic &&
                                              event.sequence > 0 &&
                                              state.replayingEventId == null)
                                          ? (rect) => _showTurnMenu(
                                              context,
                                              event,
                                              canReplay,
                                              anchorRect: rect,
                                            )
                                          : null,
                                      onMedia: (state.isMediaAvailable &&
                                              !event.isOptimistic &&
                                              event.sequence > 0 &&
                                              (event.aiResponse ?? '')
                                                  .trim()
                                                  .isNotEmpty)
                                          ? (rect) => _showMediaMenu(
                                              context,
                                              event,
                                              anchorRect: rect,
                                            )
                                          : null,
                                      mediaAnchorId:
                                          isLatest ? GuideIds.playMedia : null,
                                      // Only the newest passage is a guide
                                      // target, outlined without the player's
                                      // own line: playNarrative always (the
                                      // Unwriting beat), playSpokenLine when it
                                      // has dialogue.
                                      passageAnchorIds: !isLatest
                                          ? const []
                                          : [
                                              GuideIds.playNarrative,
                                              if (event.spokenLines.isNotEmpty)
                                                GuideIds.playSpokenLine,
                                            ],
                                      onReplay: canReplay
                                          ? () => context
                                                .read<PlayCubit>()
                                                .replayAiResponse(event)
                                          : null,
                                      onContinue: canContinue
                                          ? () => context
                                                .read<PlayCubit>()
                                                .continueStory()
                                          : null,
                                      // Only the latest turn's version can
                                      // still change the story.
                                      onSelectReplayVariant: isLatest
                                          ? (index) => context
                                                .read<PlayCubit>()
                                                .selectReplayVariant(
                                                  event,
                                                  index,
                                                )
                                          : null,
                                      loadingVoiceLineId: state.loadingVoiceEventId == event.id
                                          ? state.loadingVoiceLineId
                                          : null,
                                      playingVoiceLineId: state.playingVoiceEventId == event.id
                                          ? state.playingVoiceLineId
                                          : null,
                                      unvoiceableLines: {
                                        for (final key in state.unvoiceableLines)
                                          if (key.startsWith('${event.id}:'))
                                            key.substring('${event.id}:'.length),
                                      },
                                      onSpokenLineTap: (line) {
                                        context.read<PlayCubit>().playVoiceLine(event.id, line.lineId);
                                      },
                                      onSpokenLineLongPress: (line, lineRect) {
                                        showSpokenLineMenu(
                                          context: context,
                                          anchorRect: lineRect,
                                          composerTop: _composerTop,
                                          onHearIt: () {
                                            context.read<PlayCubit>().playVoiceLine(event.id, line.lineId);
                                          },
                                          onSeeThemSayIt: () {
                                            context.read<PlayCubit>().requestVideo(event.id, line.lineId);
                                          },
                                        );
                                      },
                                    );
                                    final childWidget = bubble;
                                    return KeyedSubtree(
                                      key: _eventBubbleKeys.putIfAbsent(
                                        event.id,
                                        () => GlobalKey(),
                                      ),
                                      child: _FocusBrassGlow(
                                        isGlowing: _glowingEventId == event.id,
                                        child: childWidget,
                                      ),
                                    );
                                  },
                                  ),
                                );
                              },
                            ),
                    ),
                  ),

                  LanguageOfferSlot(
                    offer: state.storyLanguageOffer,
                    isSwitching: state.isSwitchingLanguage,
                    onAccept: () =>
                        context.read<PlayCubit>().acceptLanguageOffer(),
                    onDecline: () =>
                        context.read<PlayCubit>().dismissLanguageOffer(),
                  ),

                  PlayerInput(
                    key: _composerKey,
                    composerLocked: state.composerLocked,
                    worldActionsLocked: state.worldActionsLocked,
                    hasQueuedSend: state.hasQueuedSend,
                    isConnected: state.isConnected,
                    connecting: firstConnect,
                    notice: state.notice,
                    onSend: (msg) => context.read<PlayCubit>().sendMessage(msg),
                    // Same string `sendMessage` hands to `sendChatMessage`
                    // (the composer trims once; the cubit adds nothing).
                    onDraft: (text) => WsManager().sendDraft(
                      context.read<PlayCubit>().instanceId,
                      text,
                    ),
                    onContinue: () => context.read<PlayCubit>().continueStory(),
                    onAdvance: (span) =>
                        context.read<PlayCubit>().continueStory(advance: span),
                    onTravel: (destination, companions, advance) =>
                        context.read<PlayCubit>().travelTo(
                          destination: destination,
                          companions: companions,
                          advance: advance,
                        ),
                    onRelationship:
                        (character, relation, correction, replacesRelation) =>
                            context.read<PlayCubit>().setRelationship(
                              character: character,
                              relation: relation,
                              correction: correction,
                              replacesRelation: replacesRelation,
                            ),
                    characters: state.characters,
                    presentCharacters: _presentCharacterNames(state),
                    loadKnownDestinations: () async {
                      final locations = await ChronicleRepository.getLocations(
                        context.read<PlayCubit>().instanceId,
                      );
                      final current = locations.currentLocation?.name
                          .trim()
                          .toLowerCase();
                      return locations.places
                          .map((place) => place.name)
                          .where((name) => name.trim().toLowerCase() != current)
                          .toList();
                    },
                    onRenameCharacter: (character, newName) =>
                        context.read<PlayCubit>().editCharacter(character.id, {
                          'canonical_name': newName,
                        }),
                    loadRelationCandidates: () =>
                        context.read<PlayCubit>().loadRelationCandidates(),
                    loadConfirmedKinship: () =>
                        context.read<PlayCubit>().loadConfirmedKinship(),
                    onResolveRelationCandidate:
                        (candidateId, action, relation) =>
                            context.read<PlayCubit>().resolveRelationCandidate(
                              candidateId,
                              action,
                              relation,
                            ),
                    draft: _composerDraft,
                  ),
                ],
              ),

              // The opening screen covers the whole play screen, header
              // included, exactly as the dialog before it did, so nothing on
              // it moves at the hand-over. It fades away over the story once
              // there is some, rather than a loader being swapped inside the
              // story column.
              Positioned.fill(
                child: PlayOpeningOverlay(
                  show: showOpening,
                  title: widget.openingTitle ?? '',
                  coverUrl: widget.openingCover,
                ),
              ),

              if (state.isRewinding)
                const Positioned.fill(child: _RewindVeil()),

              // Floating mini-player for currently playing voice line
              FloatingMiniPlayer(
                controller: context.read<PlayCubit>().audioController,
              ),

              // Brass-seal milestone toast — one-shot, auto-dismissing.
              if (state.lastMilestone != null)
                MilestoneToast(
                  label: state.lastMilestone!,
                  stamp: state.milestoneStamp,
                  onDismissed: () => context.read<PlayCubit>().clearMilestone(),
                ),
            ],
          ),
        );
      },
    ),
  );
}
}

class _FocusBrassGlow extends StatefulWidget {
  final Widget child;
  final bool isGlowing;

  const _FocusBrassGlow({
    required this.child,
    required this.isGlowing,
  });

  @override
  State<_FocusBrassGlow> createState() => _FocusBrassGlowState();
}

class _FocusBrassGlowState extends State<_FocusBrassGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isGlowing) {
      _startGlow();
    }
  }

  @override
  void didUpdateWidget(covariant _FocusBrassGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isGlowing && !oldWidget.isGlowing) {
      _startGlow();
    }
  }

  void _startGlow() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.value == 0.0 || _controller.isCompleted) {
          return child!;
        }
        final glowFactor = 1.0 - Curves.easeOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: EverloreTheme.goldGlow
                    .withValues(alpha: 0.45 * glowFactor),
                blurRadius: 24 * glowFactor,
                spreadRadius: 2 * glowFactor,
              ),
              BoxShadow(
                color: EverloreTheme.gold
                    .withValues(alpha: 0.25 * glowFactor),
                blurRadius: 10 * glowFactor,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Full-bleed atmospheric background whose hue follows the active scene.
class _AtmosphereBackground extends StatelessWidget {
  final Color accent;
  const _AtmosphereBackground({required this.accent});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              accent.withValues(alpha: 0.16),
              EverloreTheme.void0,
            ),
            EverloreTheme.void1,
            EverloreTheme.void0,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Soft halo of scene colour bleeding down from the top
          Positioned(
            top: -140,
            left: -60,
            right: -60,
            height: 420,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 0.95,
                  colors: [accent.withValues(alpha: 0.20), Colors.transparent],
                ),
              ),
            ),
          ),
          // Deep vignette anchoring the bottom
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.3,
                  colors: [Colors.transparent, Color(0xCC06060D)],
                  stops: [0.55, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayHeader extends StatelessWidget {
  final String title;
  final Color accent;
  final bool isConnected;
  final VoidCallback onBack;
  final VoidCallback? onOpenRealm;
  final VoidCallback? onOpenSettings;

  const _PlayHeader({
    required this.title,
    required this.accent,
    required this.isConnected,
    required this.onBack,
    this.onOpenRealm,
    this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    // Translucent scrim so the backdrop bleeds through (full-bleed feel)
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF206060D), Color(0x0006060D)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 10, 10),
          child: Row(
            children: [
              _RuneButton(
                icon: Icons.arrow_back_ios_new,
                onTap: onBack,
                accent: accent,
                subtle: true,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: GuideAnchor(
                  id: GuideIds.playRealm,
                  child: InkWell(
                    onTap: onOpenRealm,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The title line keeps its height before the story's
                          // snapshot names it, so the header never grows.
                          Text(
                              playHeaderTitleText(title),
                              style: EverloreTheme.serifDisplay(
                                size: 18,
                                color: EverloreTheme.parchment,
                                weight: FontWeight.w600,
                                spacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 3),
                          PlayConnectionStatus(isConnected: isConnected),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // No Ink readout here on purpose. The play header is the one
              // surface the player is meant to be inside rather than looking
              // at, and a live balance ticking down beside the story is the
              // wrong thing to draw the eye. It stays on the shell's top bar,
              // one tap away on every other tab.
              if (onOpenSettings != null)
                GuideAnchor(
                  id: GuideIds.playMenu,
                  child: _RuneButton(
                    icon: Icons.menu_rounded,
                    onTap: onOpenSettings!,
                    accent: EverloreTheme.gold,
                    tooltip: context.l10n.playSceneSettingsTooltip,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet placeholder shown after the prose has settled but before the choices
/// arrive (the fallback path, where the narrator emitted no tail and the options
/// come from the metadata pass at generation_complete). Reads as "still preparing"
/// so the finished bubble never looks frozen with a locked composer and no moves.
class _ChoicesPreparingHint extends StatefulWidget {
  const _ChoicesPreparingHint();

  @override
  State<_ChoicesPreparingHint> createState() => _ChoicesPreparingHintState();
}

class _ChoicesPreparingHintState extends State<_ChoicesPreparingHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = Text(
      context.l10n.playWeavingOptions,
      style: EverloreTheme.ui(
        size: 13,
        color: EverloreTheme.ash,
        fontStyle: FontStyle.italic,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 0.95).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: label,
      ),
    );
  }
}

class _OlderHistoryLoader extends StatelessWidget {
  final int totalEvents;
  final bool isLoading;
  final VoidCallback onTap;

  const _OlderHistoryLoader({
    required this.totalEvents,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Center(
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: EverloreTheme.void2.withValues(alpha: 0.74),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: EverloreTheme.gold.withValues(alpha: 0.26),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  const EverloreRing(size: 18)
                else
                  const EvIcon(AppIcons.chronicle, size: 18),
                const SizedBox(width: 8),
                Text(
                  isLoading
                      ? l10n.playUnfurlingChapters
                      : totalEvents > 0
                      ? l10n.playLoadEarlierChaptersCount(totalEvents)
                      : l10n.playLoadEarlierChapters,
                  style: EverloreTheme.ui(
                    size: 12,
                    weight: FontWeight.w700,
                    color: EverloreTheme.parchment,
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

/// Forged bottom sheet — Chronicle, Thoughts, and Scene Settings in one place.
class _RealmMenuSheet extends StatelessWidget {
  final VoidCallback onChronicle;
  final VoidCallback onTimeline;
  final VoidCallback onThoughts;
  final VoidCallback onSettings;

  const _RealmMenuSheet({
    required this.onChronicle,
    required this.onTimeline,
    required this.onThoughts,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0x33D8B878))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetGrabHandle(),
                const SizedBox(height: 18),
                Text(
                  l10n.playRealmMenuTitle,
                  style: EverloreTheme.serifDisplay(
                    size: 17,
                    color: EverloreTheme.parchment,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.playRealmMenuSubtitle,
                  style: EverloreTheme.ui(size: 12, color: EverloreTheme.ash),
                ),
                const SizedBox(height: 18),
                _RealmMenuChoice(
                  icon: AppIcons.chronicle,
                  title: l10n.playRealmMenuChronicleTitle,
                  subtitle: l10n.playRealmMenuChronicleSubtitle,
                  onTap: onChronicle,
                ),
                const SizedBox(height: 12),
                _RealmMenuChoice(
                  materialIcon: Icons.timeline_outlined,
                  title: l10n.timelineTitle,
                  subtitle: l10n.timelineSubtitle,
                  onTap: onTimeline,
                ),
                const SizedBox(height: 12),
                _RealmMenuChoice(
                  materialIcon: Icons.psychology_alt_outlined,
                  title: l10n.playRealmMenuCastTitle,
                  subtitle: l10n.playRealmMenuCastSubtitle,
                  onTap: onThoughts,
                ),
                const SizedBox(height: 12),
                _RealmMenuChoice(
                  icon: AppIcons.voice,
                  title: l10n.playSceneSettingsTitle,
                  subtitle: l10n.playRealmMenuSettingsSubtitle,
                  onTap: onSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RealmMenuChoice extends StatelessWidget {
  final String? icon;
  final IconData? materialIcon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RealmMenuChoice({
    this.icon,
    this.materialIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  }) : assert(icon != null || materialIcon != null);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [EverloreTheme.void3, EverloreTheme.void2],
          ),
          border: Border.all(
            color: EverloreTheme.goldDim.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.4),
                  colors: [
                    EverloreTheme.gold.withValues(alpha: 0.22),
                    EverloreTheme.void2,
                  ],
                ),
                border: Border.all(
                  color: EverloreTheme.gold.withValues(alpha: 0.4),
                ),
              ),
              child: icon != null
                  ? EvIcon(icon!, size: 24)
                  : Icon(materialIcon, color: EverloreTheme.gold, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: EverloreTheme.parchment,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: EverloreTheme.uiFamily,
                      color: EverloreTheme.ash,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: EverloreTheme.ash, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Small glowing icon button used in the header chrome.
class _RuneButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color accent;
  final String? tooltip;
  final bool subtle;

  const _RuneButton({
    required this.icon,
    required this.onTap,
    required this.accent,
    this.tooltip,
    this.subtle = false,
  });

  @override
  Widget build(BuildContext context) {
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: subtle
              ? Colors.transparent
              : EverloreTheme.void2.withValues(alpha: 0.6),
          border: Border.all(
            color: subtle ? Colors.transparent : accent.withValues(alpha: 0.25),
          ),
        ),
        child: Icon(
          icon,
          color: subtle ? EverloreTheme.ash : accent,
          size: subtle ? 18 : 19,
        ),
      ),
    );
    if (tooltip != null) return Tooltip(message: tooltip!, child: btn);
    return btn;
  }
}

/// Whether the story column waits for the snapshot that names the story
/// (title, cast, choices) instead of drawing cached turns bare. The cached
/// turns show early only once [gaveUp] says the snapshot is not coming.
@visibleForTesting
bool playStoryHeld({
  required bool isLoading,
  required bool hasEvents,
  required bool gaveUp,
}) {
  if (!isLoading) return false;
  return !(hasEvents && gaveUp);
}

/// Frames the extent must hold still before a freshly placed story is shown.
const playRevealStableFrames = 3;
const playRevealMaxFrames = 40;

/// Whether the story list may be revealed: its extent has held still at the
/// bottom, and the newest turn's choices are in the list. [framesWaited] caps
/// the wait so a story whose choices never come is still shown.
@visibleForTesting
bool playRevealReady({
  required int stableFrames,
  required bool choicesPending,
  required int framesWaited,
}) {
  if (framesWaited >= playRevealMaxFrames) return true;
  return stableFrames >= playRevealStableFrames && !choicesPending;
}

/// The header's title text: a blank line of the same height until the title
/// is known (a non-breaking space keeps the line's metrics).
@visibleForTesting
String playHeaderTitleText(String title) => title.isEmpty ? '\u00A0' : title;

/// Whether the opening screen must still be up: until the first story content
/// exists, loaded or not. A new world's
/// opening line arrives after the snapshot, and dropping the screen at "loaded"
/// left the story area dark and empty for that wait. An error, or having
/// waited long enough ([gaveUp]), lets it go so the player can see why.
@visibleForTesting
bool playOpeningHeld({
  required bool hasOpening,
  required bool hasEvents,
  required bool hasError,
  required bool gaveUp,
}) {
  if (!hasOpening || hasEvents || hasError || gaveUp) return false;
  return true;
}

/// The opening screen drawn over the whole play screen, faded out over the
/// story when [show] turns false. Same view, same full-screen frame as the
/// dialog it follows, so the title and line stay where they were.
@visibleForTesting
class PlayOpeningOverlay extends StatelessWidget {
  final bool show;
  final String title;
  final String? coverUrl;

  const PlayOpeningOverlay({
    super.key,
    required this.show,
    required this.title,
    this.coverUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: show,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: show
            ? WorldOpeningView(
                key: const ValueKey('opening'),
                title: title,
                coverUrl: coverUrl,
                startVisible: true,
              )
            : const SizedBox.shrink(key: ValueKey('story')),
      ),
    );
  }
}

/// The "Connected" / "Reconnecting…" line under the title.
///
/// The first connection of a screen is not a drop, so it shows nothing (at the
/// same height, so nothing jumps) unless it takes longer than [grace]. After
/// the socket has been up once, any loss shows "Reconnecting…" at once.
@visibleForTesting
class PlayConnectionStatus extends StatefulWidget {
  final bool isConnected;
  final Duration grace;

  const PlayConnectionStatus({
    super.key,
    required this.isConnected,
    this.grace = const Duration(seconds: 4),
  });

  @override
  State<PlayConnectionStatus> createState() => _PlayConnectionStatusState();
}

class _PlayConnectionStatusState extends State<PlayConnectionStatus> {
  bool _everConnected = false;
  bool _graceOver = false;
  Timer? _graceTimer;

  @override
  void initState() {
    super.initState();
    _everConnected = widget.isConnected;
    if (!_everConnected) {
      _graceTimer = Timer(widget.grace, () {
        if (mounted) setState(() => _graceOver = true);
      });
    }
  }

  @override
  void didUpdateWidget(PlayConnectionStatus old) {
    super.didUpdateWidget(old);
    if (widget.isConnected && !_everConnected) {
      _everConnected = true;
      _graceTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _graceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connected = widget.isConnected;
    // Hidden only while the very first connection is still in its grace.
    final hidden = !connected && !_everConnected && !_graceOver;
    return Visibility(
      visible: !hidden,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: EvIcon(
              connected ? AppIcons.realmActive : AppIcons.reconnecting,
              key: ValueKey(connected),
              size: 18,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            connected ? context.l10n.playConnected : context.l10n.playReconnecting,
            style: EverloreTheme.ui(
              size: 11,
              spacing: 0.5,
              color: connected
                  ? EverloreTheme.ash.withValues(alpha: 0.75)
                  : EverloreTheme.crimson.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingNarrative extends StatelessWidget {
  const _LoadingNarrative();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EverloreRing(size: 26),
          const SizedBox(height: 18),
          Text(
            context.l10n.playOpeningTome,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.ash,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// A rewind rebuilds several server-side projections. The old chat remains as
/// visual context, but this opaque barrier prevents it being read as settled or
/// interacted with until the authoritative replacement window is loaded.
class _RewindVeil extends StatelessWidget {
  const _RewindVeil();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: EverloreTheme.void0.withValues(alpha: 0.66),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EverloreRing(size: 26),
            const SizedBox(height: 18),
            Text(
              context.l10n.playRewindingToTurn,
              style: EverloreTheme.ui(
                size: 14,
                color: EverloreTheme.ash,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNarrative extends StatelessWidget {
  const _EmptyNarrative();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.35),
                ),
                gradient: RadialGradient(
                  colors: [
                    EverloreTheme.gold.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Icon(
                Icons.auto_stories,
                color: EverloreTheme.gold.withValues(alpha: 0.6),
                size: 34,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.playEmptyTitle,
              textAlign: TextAlign.center,
              style: EverloreTheme.serifDisplay(
                size: 20,
                color: EverloreTheme.parchment,
                spacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.playEmptySubtitle,
              textAlign: TextAlign.center,
              style: EverloreTheme.ui(
                size: 14,
                color: EverloreTheme.ash,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Right-side drawer that visibly follows a horizontal gesture. A small pull
/// left is treated as resistance; pulling/flicking right closes the sheet.
class _DraggableSettingsDrawer extends StatefulWidget {
  final Widget child;
  final VoidCallback onDismiss;

  const _DraggableSettingsDrawer({
    required this.child,
    required this.onDismiss,
  });

  @override
  State<_DraggableSettingsDrawer> createState() =>
      _DraggableSettingsDrawerState();
}

class _DraggableSettingsDrawerState extends State<_DraggableSettingsDrawer> {
  double _offset = 0;
  bool _settling = false;

  void _update(DragUpdateDetails details) {
    // The panel is already fully open at x=0. Let a leftward pull show only a
    // little elastic resistance, while a rightward pull tracks the finger.
    final next = _offset + details.delta.dx;
    setState(() {
      _settling = false;
      _offset = next < 0 ? (next * 0.22).clamp(-16.0, 0.0) : next;
    });
  }

  void _end(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_offset > 88 || velocity > 700) {
      widget.onDismiss();
      return;
    }
    setState(() {
      _settling = true;
      _offset = 0;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      child: AnimatedSlide(
        duration: _settling ? const Duration(milliseconds: 180) : Duration.zero,
        curve: Curves.easeOut,
        offset: Offset(_offset / constraints.maxWidth, 0),
        child: widget.child,
      ),
    ),
  );
}

/// In-chat scene settings: narration POV, mode, voice, tone, and reply length.
///
/// Changes are STAGED locally and only committed when the player taps "Apply".
/// The button stays disabled until something actually differs from the saved
/// values, so the player gets a clear, deliberate save action plus feedback.
@visibleForTesting
class SettingsSheet extends StatefulWidget {
  final String artAsset;
  final String initialPov;
  final String initialMode;
  final String? initialVoiceOverride;
  final String worldVoice;
  final String initialTone;
  final String initialLength;
  final String? initialPersonaId;
  final bool isGmWorld;
  final List<Persona> personas;
  final String initialReplyLanguage;
  final List<StoryLanguage> replyLanguages;
  final Future<bool> Function(
    String pov,
    String mode,
    String? voiceOverride,
    String tone,
    String length,
    String? personaId,
    String replyLanguage,
  )
  onApply;
  final VoidCallback? onClose;
  final VoidCallback onReset;
  final VoidCallback onDelete;

  const SettingsSheet({
    super.key,
    required this.artAsset,
    required this.initialPov,
    required this.initialMode,
    required this.initialVoiceOverride,
    required this.worldVoice,
    required this.initialTone,
    required this.initialLength,
    required this.initialPersonaId,
    required this.isGmWorld,
    required this.personas,
    this.initialReplyLanguage = 'en',
    this.replyLanguages = const [],
    required this.onApply,
    required this.onReset,
    required this.onDelete,
    this.onClose,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late String _pov;
  late String _mode;
  String? _voiceOverride;
  late String _tone;
  late String _length;
  String? _personaId;
  late String _replyLanguage;
  bool _isApplying = false;

  bool get _dirty =>
      _pov != widget.initialPov ||
      _mode != widget.initialMode ||
      _voiceOverride != widget.initialVoiceOverride ||
      _tone != widget.initialTone ||
      _length != widget.initialLength ||
      (!widget.isGmWorld && _personaId != widget.initialPersonaId) ||
      (widget.replyLanguages.isNotEmpty &&
          _replyLanguage != widget.initialReplyLanguage);

  @override
  void initState() {
    super.initState();
    _pov = widget.initialPov;
    _mode = widget.initialMode;
    _voiceOverride = widget.initialVoiceOverride;
    _tone = widget.initialTone;
    _length = widget.initialLength;
    _replyLanguage = widget.initialReplyLanguage;
    // Clamp to a selectable value: the saved persona may have been deleted, or
    // the list may have failed to load. A non-null DropdownButton value that is
    // absent from the items asserts at build time.
    _personaId = widget.personas.any((p) => p.id == widget.initialPersonaId)
        ? widget.initialPersonaId
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final topInset = MediaQuery.paddingOf(context).top;
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              widget.artAsset,
              fit: BoxFit.cover,
              alignment: const Alignment(0.2, -0.5),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    EverloreTheme.void0.withValues(alpha: 0.48),
                    EverloreTheme.void0.withValues(alpha: 0.84),
                    EverloreTheme.void0.withValues(alpha: 0.96),
                  ],
                  stops: const [0, 0.4, 1],
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, safeConstraints) => SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: safeConstraints.maxWidth,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 56),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.playSceneSettingsEyebrow,
                                    style: EverloreTheme.ui(
                                      size: 10,
                                      color: EverloreTheme.gold,
                                      weight: FontWeight.w700,
                                      spacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.playSceneSettingsTitle,
                                    style: EverloreTheme.serifDisplay(
                                      size: 22,
                                      color: EverloreTheme.parchment,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Narration POV
                            GuideAnchor(
                              id: GuideIds.settingsNarration,
                              child: _SettingsLabel(
                                icon: AppIcons.pov,
                                label: l10n.playSettingsNarrationLabel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GuideAnchor(
                              id: GuideIds.settingsNarrationControl,
                              child: Row(
                                children: [
                                  _SegOption(
                                    label: l10n.playPovThirdPerson,
                                    selected: _pov == 'third',
                                    onTap: () => setState(() => _pov = 'third'),
                                  ),
                                  const SizedBox(width: 8),
                                  _SegOption(
                                    label: l10n.playPovFirstPerson,
                                    selected: _pov == 'first',
                                    onTap: () => setState(() => _pov = 'first'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Chat Mode — how the chat flows (pacing/intent). It does not
                            // control prose register; that is the Narration Tone below.
                            GuideAnchor(
                              id: GuideIds.settingsMode,
                              child: _SettingsLabel(
                                icon: AppIcons.voice,
                                label: l10n.playSettingsModeLabel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GuideAnchor(
                              id: GuideIds.settingsModeControl,
                              // The blurb belongs to the control: the span that lights this beat
                              // runs from the heading to whatever this anchor covers, so leaving
                              // the sentence outside it left the sentence half-lit.
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: kChatModes.map((m) {
                                      final selected = _mode == m.key;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _mode = m.key),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            color: selected
                                                ? EverloreTheme.gold.withValues(
                                                    alpha: 0.12,
                                                  )
                                                : EverloreTheme.void3,
                                            border: Border.all(
                                              color: selected
                                                  ? EverloreTheme.gold
                                                        .withValues(alpha: 0.5)
                                                  : EverloreTheme.goldDim
                                                        .withValues(alpha: 0.2),
                                            ),
                                          ),
                                          child: Text(
                                            m.labelIn(l10n),
                                            style: EverloreTheme.ui(
                                              size: 13,
                                              color: selected
                                                  ? EverloreTheme.gold
                                                  : EverloreTheme.ash,
                                              weight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _mode == 'ardent'
                                        ? l10n.playSettingsArdentBlurb
                                        : kChatModes
                                              .firstWhere(
                                                (m) => m.key == _mode,
                                                orElse: () => kChatModes.first,
                                              )
                                              .blurbIn(l10n),
                                    style: EverloreTheme.ui(
                                      size: 11,
                                      color: EverloreTheme.ash,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Voice is the broad authored style; unlike Tone, it can move a
                            // save from Noir to Romance, for example. Null keeps the creator's
                            // world default without mutating that template for anyone else.
                            GuideAnchor(
                              id: GuideIds.settingsVoice,
                              child: _SettingsLabel(
                                icon: AppIcons.voice,
                                label: l10n.playSettingsVoiceLabel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GuideAnchor(
                              id: GuideIds.settingsVoiceControl,
                              // The blurb belongs to the control: the span that lights this beat
                              // runs from the heading to whatever this anchor covers, so leaving
                              // the sentence outside it left the sentence half-lit.
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DropdownButtonFormField<String?>(
                                    initialValue: _voiceOverride,
                                    isExpanded: true,
                                    dropdownColor: EverloreTheme.void2,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: EverloreTheme.void3,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    items: [
                                      DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text(
                                          l10n.playSettingsWorldDefaultVoice(
                                            narrativeStyleLabelIn(
                                              widget.worldVoice,
                                              l10n,
                                            ),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          style: EverloreTheme.ui(
                                            size: 13,
                                            color: EverloreTheme.parchment,
                                          ),
                                        ),
                                      ),
                                      for (final voice in kNarrativeStyles)
                                        DropdownMenuItem<String?>(
                                          value: voice.key,
                                          child: Text(
                                            voice.key.isEmpty
                                                ? l10n.playSettingsNeutralVoice
                                                : voice.labelIn(l10n),
                                            overflow: TextOverflow.ellipsis,
                                            style: EverloreTheme.ui(
                                              size: 13,
                                              color: EverloreTheme.parchment,
                                            ),
                                          ),
                                        ),
                                    ],
                                    onChanged: (voice) =>
                                        setState(() => _voiceOverride = voice),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _voiceOverride == null
                                        ? l10n.playSettingsWorldDefaultBlurb
                                        : kNarrativeStyles
                                              .firstWhere(
                                                (voice) =>
                                                    voice.key == _voiceOverride,
                                                orElse: () =>
                                                    kNarrativeStyles.first,
                                              )
                                              .blurbIn(l10n),
                                    style: EverloreTheme.ui(
                                      size: 11,
                                      color: EverloreTheme.ash,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Narration tone is intentionally independent from Mode: Mode
                            // controls pacing/initiative, while tone controls the actual
                            // wording and literary register of future turns.
                            GuideAnchor(
                              id: GuideIds.settingsTone,
                              child: _SettingsLabel(
                                icon: AppIcons.voice,
                                label: l10n.playSettingsToneLabel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GuideAnchor(
                              id: GuideIds.settingsToneControl,
                              // The blurb belongs to the control: the span that lights this beat
                              // runs from the heading to whatever this anchor covers, so leaving
                              // the sentence outside it left the sentence half-lit.
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: kNarrationTones.map((tone) {
                                      final selected = _tone == tone.key;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _tone = tone.key),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            color: selected
                                                ? EverloreTheme.gold.withValues(
                                                    alpha: 0.12,
                                                  )
                                                : EverloreTheme.void3,
                                            border: Border.all(
                                              color: selected
                                                  ? EverloreTheme.gold
                                                        .withValues(alpha: 0.5)
                                                  : EverloreTheme.goldDim
                                                        .withValues(alpha: 0.2),
                                            ),
                                          ),
                                          child: Text(
                                            tone.labelIn(l10n),
                                            style: EverloreTheme.ui(
                                              size: 13,
                                              color: selected
                                                  ? EverloreTheme.gold
                                                  : EverloreTheme.ash,
                                              weight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    kNarrationTones
                                        .firstWhere(
                                          (tone) => tone.key == _tone,
                                          orElse: () => kNarrationTones.first,
                                        )
                                        .blurbIn(l10n),
                                    style: EverloreTheme.ui(
                                      size: 11,
                                      color: EverloreTheme.ash,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            if (!widget.isGmWorld) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GuideAnchor(
                                    id: GuideIds.settingsPersona,
                                    child: _SettingsLabel(
                                      icon: AppIcons.createCharacter,
                                      label: l10n.playSettingsPersonaLabel,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      final existingIds = {
                                        for (final p in widget.personas) p.id,
                                      };
                                      await context.push('/personas?from=in_story_settings');
                                      try {
                                        final updated =
                                            await PersonaRepository.list();
                                        final created = updated
                                            .where((p) =>
                                                !existingIds.contains(p.id))
                                            .lastOrNull;
                                        if (created != null) {
                                          if (mounted) {
                                            setState(() =>
                                                _personaId = created.id);
                                          }
                                        }
                                      } catch (_) {}
                                    },
                                    behavior: HitTestBehavior.opaque,
                                    child: Text(
                                      l10n.playSettingsManage,
                                      style: EverloreTheme.ui(
                                        size: 12,
                                        weight: FontWeight.w600,
                                        color: EverloreTheme.gold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              GuideAnchor(
                                id: GuideIds.settingsPersonaControl,
                                child: DropdownButtonFormField<String?>(
                                  initialValue: _personaId,
                                  isExpanded: true,
                                  dropdownColor: EverloreTheme.void2,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: EverloreTheme.void3,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  items: [
                                    DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text(
                                        l10n.playSettingsPersonaNone,
                                        style: EverloreTheme.ui(
                                          size: 13,
                                          color: EverloreTheme.ash,
                                        ),
                                      ),
                                    ),
                                    for (final p in widget.personas)
                                      DropdownMenuItem<String?>(
                                        value: p.id,
                                        child: Text(
                                          p.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: EverloreTheme.ui(
                                            size: 13,
                                            color: EverloreTheme.parchment,
                                          ),
                                        ),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _personaId = v),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.playSettingsPersonaBlurb,
                                style: EverloreTheme.ui(
                                  size: 11,
                                  color: EverloreTheme.ash,
                                  height: 1.4,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),

                            // Message length — drives both the prompt directive and max tokens.
                            GuideAnchor(
                              id: GuideIds.settingsLength,
                              child: _SettingsLabel(
                                icon: AppIcons.length,
                                label: l10n.playSettingsReplyLengthLabel,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GuideAnchor(
                              id: GuideIds.settingsLengthControl,
                              child: Row(
                                children: [
                                  for (final l in kMessageLengths) ...[
                                    _SegOption(
                                      label: messageLengthLabelIn(l.$1, l10n),
                                      selected: _length == l.$1,
                                      onTap: () =>
                                          setState(() => _length = l.$1),
                                    ),
                                    if (l != kMessageLengths.last)
                                      const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                            ),
                            if (widget.replyLanguages.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _SettingsLabel(
                                icon: AppIcons.voice,
                                label: l10n.playSettingsStoryLanguageLabel,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  for (
                                    int i = 0;
                                    i < widget.replyLanguages.length;
                                    i++
                                  ) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    _SegOption(
                                      label: widget.replyLanguages[i].label,
                                      selected:
                                          _replyLanguage ==
                                          widget.replyLanguages[i].code,
                                      onTap: () => setState(
                                        () => _replyLanguage =
                                            widget.replyLanguages[i].code,
                                      ),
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
                            ],
                            const SizedBox(height: 22),

                            // Deliberate save: disabled until a setting actually changes, so the
                            // player always knows the apply took effect (snackbar confirms when).
                            SizedBox(
                              width: double.infinity,
                              child: GestureDetector(
                                onTap: _dirty && !_isApplying
                                    ? () async {
                                        setState(() => _isApplying = true);
                                        await widget.onApply(
                                          _pov,
                                          _mode,
                                          _voiceOverride,
                                          _tone,
                                          _length,
                                          widget.isGmWorld
                                              ? widget.initialPersonaId
                                              : _personaId,
                                          _replyLanguage,
                                        );
                                        if (mounted) {
                                          setState(() => _isApplying = false);
                                        }
                                      }
                                    : null,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: _dirty
                                        ? EverloreTheme.gold.withValues(
                                            alpha: 0.16,
                                          )
                                        : EverloreTheme.void3,
                                    border: Border.all(
                                      color: _dirty
                                          ? EverloreTheme.gold.withValues(
                                              alpha: 0.6,
                                            )
                                          : EverloreTheme.goldDim.withValues(
                                              alpha: 0.15,
                                            ),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _isApplying
                                          ? l10n.playSettingsSaving
                                          : _dirty
                                          ? l10n.playSettingsApplyChanges
                                          : l10n.playSettingsNoChanges,
                                      style: EverloreTheme.ui(
                                        size: 14,
                                        weight: FontWeight.w600,
                                        color: _dirty
                                            ? EverloreTheme.gold
                                            : EverloreTheme.ash.withValues(
                                                alpha: 0.5,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _PlaythroughManagement(
                              onReset: widget.onReset,
                              onDelete: widget.onDelete,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: topInset + 10,
              right: 16,
              child: Material(
                color: EverloreTheme.void0.withValues(alpha: 0.7),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onClose,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.close_rounded,
                      color: EverloreTheme.parchment,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Destructive playthrough actions stay available from settings without being
/// presented as ordinary fields. This row opens a separate decision modal.
class _PlaythroughManagement extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onDelete;

  const _PlaythroughManagement({required this.onReset, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openManagementModal(context),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                EverloreTheme.void4.withValues(alpha: 0.76),
                EverloreTheme.void2.withValues(alpha: 0.92),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: EverloreTheme.goldDim.withValues(alpha: 0.22),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.more_horiz_rounded, color: EverloreTheme.ash),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.playManagePlaythroughTitle,
                      style: EverloreTheme.ui(
                        size: 13,
                        color: EverloreTheme.ash,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.playManagePlaythroughSubtitle,
                      style: EverloreTheme.ui(
                        size: 11,
                        color: EverloreTheme.ash.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openManagementModal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (modalContext) {
        final l10n = modalContext.l10n;
        return AlertDialog(
          backgroundColor: EverloreTheme.void2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: EverloreTheme.goldDim.withValues(alpha: 0.32),
            ),
          ),
          title: Text(
            l10n.playManagePlaythroughTitle,
            style: EverloreTheme.serifDisplay(
              size: 19,
              color: EverloreTheme.parchment,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _managementAction(
                modalContext,
                Icons.restart_alt_rounded,
                l10n.realmScreenResetTitle,
                l10n.playManageResetSubtitle,
                EverloreTheme.gold,
                onReset,
              ),
              const SizedBox(height: 8),
              _managementAction(
                modalContext,
                Icons.delete_outline,
                l10n.realmScreenDeleteTitle,
                l10n.playManageDeleteSubtitle,
                EverloreTheme.crimson,
                onDelete,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(modalContext).pop(),
              child: Text(
                l10n.playCancel,
                style: EverloreTheme.ui(color: EverloreTheme.ash),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _managementAction(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback action,
  ) => Material(
    color: EverloreTheme.void3,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).pop();
        action();
      },
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EverloreTheme.ui(
                      size: 14,
                      color: color,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: EverloreTheme.ui(size: 11, color: EverloreTheme.ash),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SegOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        // The subtree is excluded so the label isn't read twice, so the tap has
        // to be declared here for screen readers.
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
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EverloreTheme.ui(
                  size: 13,
                  color: selected ? EverloreTheme.parchment : EverloreTheme.ash,
                  weight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  final String icon;
  final String label;

  const _SettingsLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        EvIcon(icon, size: 18),
        const SizedBox(width: 7),
        Text(
          label,
          style: EverloreTheme.ui(
            size: 11,
            weight: FontWeight.w700,
            spacing: 1.5,
            color: EverloreTheme.gold,
          ),
        ),
      ],
    );
  }
}

class _ThoughtsSheet extends StatelessWidget {
  final List<CharacterProfile> characters;
  final String? focusedCharacterId;
  final ValueChanged<String> onFocus;
  final VoidCallback onClearFocus;
  final ValueChanged<CharacterProfile> onEdit;
  final ValueChanged<CharacterProfile> onAct;
  final bool isSentientWorld;

  /// Lowercased names present in the current scene, or null when presence is
  /// unknown (older worlds). Drives the Here-now / Elsewhere sectioning.
  final Set<String>? presentNames;

  const _ThoughtsSheet({
    required this.characters,
    required this.focusedCharacterId,
    required this.onFocus,
    required this.onClearFocus,
    required this.onEdit,
    required this.onAct,
    required this.isSentientWorld,
    required this.presentNames,
  });

  bool _isPresent(CharacterProfile c) => _scenePresent(c, presentNames);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetGrabHandle(),
            const SizedBox(height: 16),
            Text(
              l10n.playThoughtsTitle,
              style: EverloreTheme.serifDisplay(
                size: 18,
                color: EverloreTheme.parchment,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSentientWorld
                  ? l10n.playThoughtsSentientSubtitle
                  : l10n.playThoughtsGmSubtitle,
              style: EverloreTheme.ui(
                size: 12,
                color: EverloreTheme.ash,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            if (focusedCharacterId != null)
              TextButton.icon(
                onPressed: onClearFocus,
                icon: const Icon(
                  Icons.clear,
                  size: 16,
                  color: EverloreTheme.ash,
                ),
                label: Text(
                  l10n.playThoughtsClearFocus,
                  style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                ),
              ),
            if (characters.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.playThoughtsEmpty,
                  style: EverloreTheme.ui(
                    size: 13,
                    color: EverloreTheme.ash,
                    height: 1.5,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _rosterChildren(l10n),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The player protagonist is a continuity card, not a member of the NPC
  /// roster. Keep it visibly separate so a GM world's "People" never counts
  /// or presents the player as someone they met.
  List<Widget> _rosterChildren(AppLocalizations l10n) {
    const divider = Divider(color: EverloreTheme.white10, height: 1);
    Widget header(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 6),
      child: Text(
        label.toUpperCase(),
        style: EverloreTheme.ui(
          size: 10,
          color: EverloreTheme.goldDim,
          weight: FontWeight.w700,
          spacing: 1.4,
        ),
      ),
    );
    List<Widget> section(List<CharacterProfile> list) {
      final out = <Widget>[];
      for (var i = 0; i < list.length; i++) {
        if (i > 0) out.add(divider);
        out.add(_characterTile(l10n, list[i], list[i].id == focusedCharacterId));
      }
      return out;
    }

    final protagonists = characters
        .where((c) => c.isProtagonist)
        .toList(growable: false);
    final cast = characters
        .where((c) => !c.isProtagonist)
        .toList(growable: false);
    final selfLabel = isSentientWorld
        ? l10n.playThoughtsMainCharacter
        : l10n.playThoughtsYourProtagonist;

    if (presentNames == null) {
      return [
        if (protagonists.isNotEmpty) ...[
          header(selfLabel),
          ...section(protagonists),
        ],
        if (cast.isNotEmpty) ...[header(l10n.playThoughtsPeople), ...section(cast)],
      ];
    }

    final here = cast.where(_isPresent).toList(growable: false);
    final away = cast.where((c) => !_isPresent(c)).toList(growable: false);
    return [
      if (protagonists.isNotEmpty) ...[
        header(selfLabel),
        ...section(protagonists),
      ],
      if (here.isNotEmpty) ...[header(l10n.playPresenceHereNow), ...section(here)],
      if (away.isNotEmpty) ...[header(l10n.playPresenceElsewhere), ...section(away)],
    ];
  }

  Widget _characterTile(
    AppLocalizations l10n,
    CharacterProfile c,
    bool isFocused,
  ) {
    final isPlayerProtagonist = c.isProtagonist && !isSentientWorld;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Row(
        children: [
          Flexible(
            child: Text(
              c.canonicalName,
              style: EverloreTheme.ui(
                size: 15,
                color: EverloreTheme.parchment,
                weight: FontWeight.w600,
              ),
            ),
          ),
          if (c.isProtagonist) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: EverloreTheme.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                isSentientWorld
                    ? l10n.playThoughtsMainCharacterBadge
                    : l10n.playThoughtsYouBadge,
                style: EverloreTheme.ui(
                  size: 9,
                  color: EverloreTheme.gold,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isPlayerProtagonist && c.dispositionToPlayer.trim().isNotEmpty)
              Text(
                l10n.playThoughtsTowardYou(c.dispositionToPlayer),
                style: EverloreTheme.ui(size: 12, color: EverloreTheme.goldDim),
              ),
            if (!isPlayerProtagonist && c.hiddenThought.trim().isNotEmpty)
              Text(
                '"${c.hiddenThought}"',
                style: EverloreTheme.ui(
                  size: 13,
                  color: EverloreTheme.ash,
                  height: 1.45,
                  fontStyle: FontStyle.italic,
                ),
              ),
            // The bond ledger: how this character stands with
            // the player, made inspectable and playable.
            if (!isPlayerProtagonist && c.relationship != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: BondMeters(
                  meters: c.relationship!,
                  moments: c.relationshipMoments,
                  dense: true,
                ),
              ),
          ],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isPlayerProtagonist)
            IconButton(
              onPressed: () => onAct(c),
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.handshake_outlined,
                size: 17,
                color: EverloreTheme.gold,
              ),
              tooltip: l10n.playThoughtsActTooltip,
            ),
          // The creator's locked protagonist (sentient/character
          // worlds) can't be edited; everything else can.
          if (!(c.isProtagonist && isSentientWorld))
            IconButton(
              onPressed: () => onEdit(c),
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.edit_outlined,
                size: 17,
                color: EverloreTheme.ash,
              ),
              tooltip: l10n.playThoughtsEditTooltip,
            ),
          if (!c.isProtagonist)
            TextButton(
              onPressed: isFocused ? null : () => onFocus(c.id),
              child: Text(
                isFocused ? l10n.playThoughtsFocused : l10n.playThoughtsFocus,
                style: EverloreTheme.ui(
                  size: 12,
                  color: isFocused
                      ? EverloreTheme.gold
                      : EverloreTheme.violetBright,
                  weight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row in the bond-actions sheet.
class _BondActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BondActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: EverloreTheme.gold.withValues(alpha: 0.75),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: EverloreTheme.ui(
                  size: 14,
                  color: EverloreTheme.parchment,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 16,
              color: EverloreTheme.ash.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small status pill telling the player whether a character is in the scene
/// ("Here now") or away from it ("Elsewhere"), so the action below reads right.
class _PresenceTag extends StatelessWidget {
  final bool present;

  const _PresenceTag({required this.present});

  @override
  Widget build(BuildContext context) {
    final color = present ? EverloreTheme.verdant : EverloreTheme.ash;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color.withValues(alpha: present ? 0.9 : 0.5),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          present
              ? context.l10n.playPresenceHereNow
              : context.l10n.playPresenceElsewhere,
          style: EverloreTheme.ui(
            size: 11,
            color: color.withValues(alpha: 0.85),
            weight: FontWeight.w700,
            spacing: 0.6,
          ),
        ),
      ],
    );
  }
}

class _ErrorBar extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  final VoidCallback? onRetry;

  const _ErrorBar({
    required this.message,
    required this.onDismiss,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: EverloreTheme.crimson.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EverloreTheme.crimson.withValues(alpha: 0.3)),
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
              style: EverloreTheme.ui(
                size: 13,
                color: EverloreTheme.crimson,
                height: 1.4,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: EverloreTheme.crimson,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                context.l10n.playRetry,
                style: EverloreTheme.ui(size: 13, color: EverloreTheme.crimson),
              ),
            ),
          IconButton(
            icon: const Icon(
              Icons.close,
              color: EverloreTheme.crimson,
              size: 16,
            ),
            onPressed: onDismiss,
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    );
  }
}

/// Full-screen recovery surface for the one generation failure that should not
/// read like an error: the player has simply run out of Story Ink.
class _InkReserveDialog extends StatelessWidget {
  final VoidCallback onDismiss;
  final VoidCallback onRestore;

  const _InkReserveDialog({required this.onDismiss, required this.onRestore});

  /// What is actually left, when it is already known.
  ///
  /// Read from the cache only — this screen appears the moment a reservation
  /// fails, so the balance was refreshed on the way here, and a paywall must
  /// never make the player wait on a request to tell them where they stand.
  String? _reserveLine(AppLocalizations l10n) {
    final balance = BillingRepository.instance.cachedWallet?.balance;
    // Only ever states that the reserve is spent, never a count. This screen
    // exists *because* the reserve could not cover a turn, so a positive
    // balance here means the cache had not caught up with the failure yet —
    // and "179 measures remain" under "The Ink Runs Low" reads as a bug.
    // Saying nothing is the honest answer when the number cannot be trusted.
    if (balance == null || balance > 0) return null;
    return l10n.inkReserveEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reserve = _reserveLine(l10n);
    return Material(
      color: EverloreTheme.void0,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/art/ink-muse.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          // One continuous fall from the art into the ground the words sit on.
          // The old scrim reached near-black by 58% and the panel began at 72%,
          // so the middle of the screen was a dead band with the art already
          // smothered and nothing yet to read.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  EverloreTheme.void0.withValues(alpha: 0.06),
                  EverloreTheme.void0.withValues(alpha: 0.18),
                  EverloreTheme.void0.withValues(alpha: 0.68),
                  EverloreTheme.void0.withValues(alpha: 0.96),
                  EverloreTheme.void0,
                ],
                stops: const [0, 0.34, 0.6, 0.78, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
              child: Column(
                children: [
                  // Every spare pixel goes to the art, so the words and the
                  // controls stay one block. Splitting the slack above and
                  // below the copy left a dead band across the middle of the
                  // screen with the art already faded out and the buttons not
                  // yet begun.
                  const Spacer(),
                  // The mark, lit. A paywall is the one place the thing being
                  // sold should be visible as an object rather than announced
                  // by a stock sparkle.
                  Container(
                    width: 108,
                    height: 108,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          EverloreTheme.gold.withValues(alpha: 0.20),
                          EverloreTheme.gold.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.45, 1],
                      ),
                    ),
                    child: const InkMark(size: 50, color: EverloreTheme.gold),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.inkReserveTitle,
                    textAlign: TextAlign.center,
                    style: EverloreTheme.serifDisplay(
                      size: 30,
                      color: EverloreTheme.parchment,
                      weight: FontWeight.w600,
                      spacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // A drawn rule instead of a border: the panel is gone, so
                  // this is what separates the title from what follows.
                  Container(
                    width: 54,
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          EverloreTheme.goldDim.withValues(alpha: 0.85),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 330),
                    child: Text(
                      l10n.inkReserveBody,
                      textAlign: TextAlign.center,
                      style: EverloreTheme.ui(
                        size: 13.5,
                        color: EverloreTheme.ash,
                        height: 1.55,
                      ),
                    ),
                  ),
                  if (reserve != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      reserve.toUpperCase(),
                      style: EverloreTheme.ui(
                        size: 10.5,
                        color: EverloreTheme.goldDim,
                        weight: FontWeight.w700,
                        spacing: 1.6,
                      ),
                    ),
                  ],
                  const SizedBox(height: 34),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onRestore,
                      icon: const InkMark(
                        size: 19,
                        color: EverloreTheme.void0,
                      ),
                      label: Text(
                        l10n.inkReserveRestoreCta,
                        style: EverloreTheme.ui(
                          size: 13,
                          color: EverloreTheme.void0,
                          weight: FontWeight.w700,
                          spacing: 0.7,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: EverloreTheme.gold,
                        foregroundColor: EverloreTheme.void0,
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // The only way out, and it is labelled. There used to be a
                  // bare X up in the corner as well; two ways to decline, one
                  // of them unlabelled, is clutter on a screen that is asking
                  // the player for money.
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onDismiss,
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(
                        l10n.inkReserveReturnCta,
                        style: EverloreTheme.ui(
                          size: 12.5,
                          color: EverloreTheme.ash,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// GM onboarding: the player names their own character (the protagonist) on
/// first entry into a Game Master world. Minimal + skippable.
class _ProtagonistOnboardingSheet extends StatefulWidget {
  final void Function(String name, String? identity) onBegin;
  final Future<void> Function(ReusableProtagonist source) onReuse;
  final List<ReusableProtagonist> reusable;
  final VoidCallback onSkip;

  const _ProtagonistOnboardingSheet({
    required this.onBegin,
    required this.onReuse,
    required this.reusable,
    required this.onSkip,
  });

  @override
  State<_ProtagonistOnboardingSheet> createState() =>
      _ProtagonistOnboardingSheetState();
}

class _ProtagonistOnboardingSheetState
    extends State<_ProtagonistOnboardingSheet> {
  final _nameCtrl = TextEditingController();
  final _identityCtrl = TextEditingController();
  bool _isReusing = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _identityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _nameCtrl.text.trim().length >= 2;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetGrabHandle(),
          const SizedBox(height: 16),
          Text(
            l10n.playProtagonistTitle,
            style: EverloreTheme.serifDisplay(
              size: 18,
              color: EverloreTheme.parchment,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.playProtagonistSubtitle,
            style: EverloreTheme.ui(
              size: 12.5,
              color: EverloreTheme.ash,
              height: 1.45,
            ),
          ),
          if (widget.reusable.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              l10n.playProtagonistReturnAs,
              style: EverloreTheme.ui(
                size: 11,
                color: EverloreTheme.gold,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.playProtagonistReturnAsSubtitle,
              style: EverloreTheme.ui(
                size: 12,
                color: EverloreTheme.ash,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.reusable.map((source) {
                final label = source.identity.trim().isEmpty
                    ? source.name
                    : '${source.name} · ${source.identity.trim()}';
                return GestureDetector(
                  onTap: _isReusing
                      ? null
                      : () async {
                          setState(() => _isReusing = true);
                          await widget.onReuse(source);
                          if (mounted) setState(() => _isReusing = false);
                        },
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: EverloreTheme.gold.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: EverloreTheme.gold.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Text(
                      _isReusing ? l10n.playProtagonistBringingForward : label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EverloreTheme.ui(
                        size: 13,
                        color: EverloreTheme.parchment,
                        height: 1.3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.playProtagonistOrCreateNew,
              style: EverloreTheme.ui(
                size: 11,
                color: EverloreTheme.gold,
                weight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 18),
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: EverloreTheme.ui(size: 15, color: EverloreTheme.parchment),
            onChanged: (_) => setState(() {}),
            decoration: _dec(l10n.playProtagonistNameHint),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _identityCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            minLines: 1,
            style: EverloreTheme.ui(size: 14, color: EverloreTheme.parchment),
            decoration: _dec(l10n.playProtagonistIdentityHint),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              TextButton(
                onPressed: widget.onSkip,
                child: Text(
                  l10n.playProtagonistSkip,
                  style: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: ready
                    ? () => widget.onBegin(
                        _nameCtrl.text.trim(),
                        _identityCtrl.text.trim().isEmpty
                            ? null
                            : _identityCtrl.text.trim(),
                      )
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: ready
                        ? const LinearGradient(
                            colors: [
                              EverloreTheme.goldGlow,
                              EverloreTheme.gold,
                            ],
                          )
                        : null,
                    color: ready ? null : EverloreTheme.void3,
                  ),
                  child: Text(
                    l10n.playProtagonistBegin,
                    style: EverloreTheme.ui(
                      size: 14,
                      color: ready ? EverloreTheme.void1 : EverloreTheme.ash,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
    filled: true,
    fillColor: EverloreTheme.void4.withValues(alpha: 0.5),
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

/// Player edit of a character/protagonist card. Facts & current-state are edited
/// as one-per-line text. Removing a fact triggers server-side memory
/// supersession so stale memories can't resurface and fight the edit.
class _CharacterEditSheet extends StatefulWidget {
  final CharacterProfile character;
  final ValueChanged<Map<String, dynamic>> onSave;

  const _CharacterEditSheet({required this.character, required this.onSave});

  @override
  State<_CharacterEditSheet> createState() => _CharacterEditSheetState();
}

class _CharacterEditSheetState extends State<_CharacterEditSheet> {
  late final TextEditingController _name;
  late final TextEditingController _role;
  late final TextEditingController _appearance;
  late final TextEditingController _persona;
  late final TextEditingController _facts;
  late final TextEditingController _state;
  late final TextEditingController _disposition;
  late final TextEditingController _thought;

  @override
  void initState() {
    super.initState();
    final c = widget.character;
    _name = TextEditingController(text: c.canonicalName);
    _role = TextEditingController(text: c.role);
    _appearance = TextEditingController(text: c.appearance);
    _persona = TextEditingController(text: c.persona);
    _facts = TextEditingController(text: c.immutableFacts.join('\n'));
    _state = TextEditingController(text: c.mutableState.join('\n'));
    _disposition = TextEditingController(text: c.dispositionToPlayer);
    _thought = TextEditingController(text: c.hiddenThought);
  }

  @override
  void dispose() {
    for (final ctrl in [
      _name,
      _role,
      _appearance,
      _persona,
      _facts,
      _state,
      _disposition,
      _thought,
    ]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  List<String> _lines(String raw) =>
      raw.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  void _save() {
    final updates = <String, dynamic>{
      'canonical_name': _name.text.trim(),
      'role': _role.text.trim(),
      'appearance': _appearance.text.trim(),
      'persona': _persona.text.trim(),
      'immutable_facts': _lines(_facts.text),
      'mutable_state': _lines(_state.text),
      'disposition_to_player': _disposition.text.trim(),
      'hidden_thought': _thought.text.trim(),
    };
    widget.onSave(updates);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isProtagonist = widget.character.isProtagonist;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetGrabHandle(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    isProtagonist
                        ? l10n.playEditProtagonistTitle
                        : l10n.playEditCharacterTitle,
                    style: EverloreTheme.serifDisplay(
                      size: 18,
                      color: EverloreTheme.parchment,
                    ),
                  ),
                  if (isProtagonist) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.star, size: 14, color: EverloreTheme.gold),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.playEditCharacterSubtitle,
                style: EverloreTheme.ui(
                  size: 12,
                  color: EverloreTheme.ash,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              _field(l10n.playEditFieldName, _name),
              _field(l10n.playEditFieldRole, _role),
              _field(l10n.playEditFieldAppearance, _appearance, maxLines: 2),
              _field(l10n.playEditFieldPersona, _persona, maxLines: 3),
              _field(l10n.playEditFieldFacts, _facts, maxLines: 5),
              _field(l10n.playEditFieldCurrentState, _state, maxLines: 3),
              if (!isProtagonist) ...[
                _field(l10n.playEditFieldTowardYou, _disposition, maxLines: 2),
                _field(l10n.playEditFieldHiddenThought, _thought, maxLines: 2),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      l10n.playCancel,
                      style: EverloreTheme.ui(
                        size: 14,
                        color: EverloreTheme.ash,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _name.text.trim().length >= 2 ? _save : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [EverloreTheme.goldGlow, EverloreTheme.gold],
                        ),
                      ),
                      child: Text(
                        l10n.playSave,
                        style: EverloreTheme.ui(
                          size: 14,
                          color: EverloreTheme.void1,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: EverloreTheme.ui(
              size: 12,
              color: EverloreTheme.parchment,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            maxLines: maxLines,
            minLines: 1,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.parchment,
              height: 1.4,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: EverloreTheme.void4.withValues(alpha: 0.5),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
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

/// The English tagged name behind a name the player tapped: the key whose
/// shown name matches, else [tapped] itself (English saves, English names).
String entityTagFor(String tapped, Map<String, String> shown) {
  for (final e in shown.entries) {
    if (e.value == tapped) return e.key;
  }
  return tapped;
}

/// [lore] plus, after it, the shown name of each entity that has one, so the
/// prose links match what a pt/es player reads. A shown name equal to a
/// character's name is skipped (characters are linked separately).
List<String> withShownNames(
  List<String> lore,
  Map<String, String> shown,
  Set<String> characterLower,
) {
  if (shown.isEmpty) return lore;
  final extra = <String>[];
  for (final name in lore) {
    final s = shown[name];
    if (s == null) continue;
    if (characterLower.contains(s.toLowerCase())) continue;
    extra.add(s);
  }
  return [...lore, ...extra];
}
