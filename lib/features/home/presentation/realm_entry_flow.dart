import 'package:flutter/material.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/guide/guide_anchor.dart';
import '../../../core/guide/guide_flows.dart';
import '../../../core/guide/guide_ids.dart';
import '../../../core/guide/guide_trigger.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/realm_play_status.dart';
import '../../../shared/models/world_instance.dart';
import '../../../shared/models/world_template.dart';
import '../../templates/data/template_repository.dart';
import '../../../core/telemetry/telemetry_vocabulary.dart';
import '../../../shared/models/persona.dart';
import '../../../shared/widgets/neu.dart';
import '../data/home_repository.dart';
import '../../personas/data/persona_repository.dart';
import '../../../core/errors/user_message.dart';
import '../../../shared/widgets/everlore_sheet.dart';
import '../../../shared/widgets/world_opening_loader.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../../shared/text_format.dart';

enum RealmEntryChoice { continueStory, beginAnew }

class RealmEntryResult {
  final RealmEntryChoice choice;
  final String? instanceId;

  const RealmEntryResult({required this.choice, this.instanceId});
}

/// The calls the entry flow makes, so a test can stand in for the network and
/// the continue sheet. Production uses the defaults.
class RealmEntryApi {
  final Future<RealmPlayStatus> Function(String templateId)? getPlayStatus;
  final Future<WorldInstance> Function(String templateId, {String? personaId})?
  createInstance;
  final Future<RealmEntryResult?> Function(
    BuildContext context, {
    required String worldTitle,
    required RealmPlayStatus status,
  })?
  continueSheet;

  /// Ends a session the server has refused. Defaults to the real sign-out;
  /// a test swaps it so secure storage is never touched.
  final Future<void> Function()? signOutHook;

  const RealmEntryApi({
    this.getPlayStatus,
    this.createInstance,
    this.continueSheet,
    this.signOutHook,
  });

  Future<void> signOut() => (signOutHook ?? AuthService.logout)();

  Future<RealmPlayStatus> status(String id) =>
      (getPlayStatus ?? HomeRepository.getPlayStatus)(id);

  Future<WorldInstance> create(String id, {String? personaId}) =>
      createInstance != null
      ? createInstance!(id, personaId: personaId)
      : HomeRepository.createInstance(id, personaId: personaId);

  Future<RealmEntryResult?> askContinue(
    BuildContext context, {
    required String worldTitle,
    required RealmPlayStatus status,
  }) => (continueSheet ?? showRealmContinueSheet)(
    context,
    worldTitle: worldTitle,
    status: status,
  );
}

/// Checks whether the player has visited this world before and guides them to
/// continue an existing story or begin a fresh one.
///
/// One opening screen covers the status check and, for a first visit to a
/// world that needs no persona, the save being created too, so the player sees
/// the cover, the title and then the story, never a second loader.
Future<void> enterRealmFromTemplate(
  BuildContext context, {
  required String templateId,
  required String worldTitle,
  String? coverUrl,
  bool isSentient = false,
  RealmEntryApi api = const RealmEntryApi(),
  Future<bool> Function()? isLoggedIn,
  bool retriedAfterSignIn = false,
}) async {
  final loggedIn = await (isLoggedIn ?? AuthService.isLoggedIn)();
  if (!context.mounted) return;

  if (!loggedIn) {
    // The auth screen pops with `true` after a sign-in; back or cancel pops
    // with nothing and leaves the player on the world page.
    final signedIn = await context.push<bool>('/auth?from=world');
    if (signedIn != true || !context.mounted) return;
  }

  RealmPlayStatus? status;
  WorldInstance? created;
  try {
    await showWorldOpening<void>(
      context,
      title: worldTitle,
      coverUrl: coverUrl,
      fadeOutAtEnd: () => created == null,
      task: () async {
        status = await api.status(templateId);
        // A sentient world asks for a persona first, which needs the screen,
        // so only the other worlds are created inside this same task.
        if (!status!.hasPlayed && !isSentient) {
          created = await api.create(templateId);
        }
      },
    );
  } catch (e) {
    if (!context.mounted) return;
    if (_isExpiredSession(e) && !retriedAfterSignIn) {
      if (await _signInAgain(context, api) && context.mounted) {
        await enterRealmFromTemplate(
          context,
          templateId: templateId,
          worldTitle: worldTitle,
          coverUrl: coverUrl,
          isSentient: isSentient,
          api: api,
          isLoggedIn: isLoggedIn,
          retriedAfterSignIn: true,
        );
      }
      return;
    }
    showEverloreNotice(
      context,
      userFacingError(e, fallback: 'Could not enter that realm.'),
      tone: NoticeTone.error,
    );
    return;
  }
  if (!context.mounted || status == null) return;

  if (created != null) {
    _openCreated(context, created!, worldTitle, coverUrl);
    return;
  }

  if (!status!.hasPlayed) {
    await beginNewRealmStory(
      context,
      templateId,
      isSentient: isSentient,
      worldTitle: worldTitle,
      coverUrl: coverUrl,
      api: api,
      isLoggedIn: isLoggedIn,
      retriedAfterSignIn: retriedAfterSignIn,
    );
    return;
  }

  final result = await api.askContinue(
    context,
    worldTitle: worldTitle,
    status: status!,
  );
  if (!context.mounted || result == null) return;

  switch (result.choice) {
    case RealmEntryChoice.continueStory:
      final id = result.instanceId ?? status!.latestInstanceId;
      if (id != null) {
        context.push(
          '/play/$id',
          extra: playOpeningExtra(worldTitle, coverUrl),
        );
      }
      break;
    case RealmEntryChoice.beginAnew:
      await beginNewRealmStory(
        context,
        templateId,
        isSentient: isSentient,
        worldTitle: worldTitle,
        coverUrl: coverUrl,
        api: api,
        isLoggedIn: isLoggedIn,
        retriedAfterSignIn: retriedAfterSignIn,
      );
      break;
  }
}

/// True when the server refused the stored sign-in itself (expired, revoked,
/// or issued by another server), as opposed to any other failure.
bool _isExpiredSession(Object e) => e is ApiException && e.statusCode == 401;

/// Ends the dead session and sends the player to sign in. True only when they
/// signed in and the screen is still there to carry on; back or cancel is a
/// quiet stop on the world page.
Future<bool> _signInAgain(BuildContext context, RealmEntryApi api) async {
  await api.signOut();
  if (!context.mounted) return false;
  final signedIn = await context.push<bool>('/auth?from=world');
  return signedIn == true && context.mounted;
}

/// The title and cover the opening screen hands to `/play/:id`, so the story
/// can fade in over the same picture. Null when there is nothing to show.
Map<String, String>? playOpeningExtra(
  String? title,
  String? coverUrl, {
  bool fromOpening = false,
}) {
  final t = title?.trim() ?? '';
  final c = coverUrl?.trim() ?? '';
  if (t.isEmpty && c.isEmpty) return null;
  return {
    if (t.isNotEmpty) 'title': t,
    if (c.isNotEmpty) 'cover': c,
    // Straight from the opening screen the story cuts in: its first frame is
    // the same cover and title, and a fade would let the world page behind
    // show through while the opening screen closes.
    if (fromOpening) 'cut': '1',
  };
}

void _openCreated(
  BuildContext context,
  WorldInstance instance,
  String? worldTitle,
  String? coverUrl,
) {
  if (instance.template?['kind'] == 'group') {
    context.push('/group/${instance.id}');
    return;
  }
  context.push(
    '/play/${instance.id}',
    extra: playOpeningExtra(worldTitle, coverUrl, fromOpening: true),
  );
}

Future<void> beginNewRealmStory(
  BuildContext context,
  String templateId, {
  bool isSentient = false,
  String? worldTitle,
  String? coverUrl,
  RealmEntryApi api = const RealmEntryApi(),
  Future<bool> Function()? isLoggedIn,
  bool retriedAfterSignIn = false,
}) async {
  try {
    String? personaId;
    if (isSentient) {
      final choice = await _chooseSentientPersona(context);
      if (!context.mounted || choice == null) return;
      personaId = choice.personaId;
    }
    final instance = await showWorldOpening(
      context,
      title: worldTitle ?? '',
      coverUrl: coverUrl,
      fadeOutAtEnd: () => false,
      task: () => api.create(templateId, personaId: personaId),
    );
    if (!context.mounted || instance == null) return;
    _openCreated(context, instance, worldTitle, coverUrl);
  } catch (e) {
    if (!context.mounted) return;
    if (_isExpiredSession(e) && !retriedAfterSignIn) {
      if (await _signInAgain(context, api) && context.mounted) {
        await enterRealmFromTemplate(
          context,
          templateId: templateId,
          worldTitle: worldTitle ?? '',
          coverUrl: coverUrl,
          isSentient: isSentient,
          api: api,
          isLoggedIn: isLoggedIn,
          retriedAfterSignIn: true,
        );
      }
      return;
    }
    final msg = userFacingError(e, fallback: 'Could not enter that realm.');
    showEverloreNotice(
      context,
      msg,
      tone: NoticeTone.error,
    );
  }
}

Future<String>? _firstStoryInFlight;

/// Where a player who just finished onboarding should land: the opening of a
/// story in the world the server picked, or Explore when that cannot happen.
///
/// Always resolves (never throws), so the caller can `context.go` the result
/// and the player is never left on a spinner. A second call while one is
/// running joins it instead of creating a second story. The persona sheet is
/// skipped on purpose: nothing may interrupt the first scene.
///
/// The three loaders are seams for tests; production uses the repositories.
Future<String> resolveFirstStoryRoute({
  Future<List<WorldInstance>> Function()? loadInstances,
  Future<WorldTemplate?> Function()? loadStarter,
  Future<WorldInstance> Function(String templateId)? createStory,
}) {
  return _firstStoryInFlight ??= _resolveFirstStoryRoute(
    loadInstances ??
        () => HomeRepository.getInstances(forceRefresh: true),
    loadStarter ?? TemplateRepository.starter,
    createStory ?? (id) => HomeRepository.createInstance(id),
  ).whenComplete(() => _firstStoryInFlight = null);
}

const _exploreRoute = '/discover';

Future<String>? _chosenStoryInFlight;

/// Starts the story the player picked on the last onboarding step. Same rules
/// as [resolveFirstStoryRoute]: a player with saves keeps Explore, a second
/// call while one runs joins it (a double tap makes one story), and any
/// failure lands on Explore with `starter_fallback`.
Future<String> startChosenStory(
  String templateId, {
  Future<List<WorldInstance>> Function()? loadInstances,
  Future<WorldInstance> Function(String templateId)? createStory,
}) {
  return _chosenStoryInFlight ??= _startChosenStory(
    templateId,
    loadInstances ??
        () => HomeRepository.getInstances(forceRefresh: true),
    createStory ?? (id) => HomeRepository.createInstance(id),
  ).whenComplete(() => _chosenStoryInFlight = null);
}

Future<String> _startChosenStory(
  String templateId,
  Future<List<WorldInstance>> Function() loadInstances,
  Future<WorldInstance> Function(String templateId) createStory,
) async {
  String fallback(String reason) {
    Telemetry.instance.track('starter_fallback', {'reason': reason});
    return _exploreRoute;
  }

  try {
    if (!isWorldId(templateId)) return fallback('error');
    final saves = await loadInstances().timeout(const Duration(seconds: 6));
    if (saves.isNotEmpty) return fallback('has_saves');

    Telemetry.instance.track('starter_started', {'world_id': templateId});
    final instance = await createStory(
      templateId,
    ).timeout(const Duration(seconds: 20));
    if (instance.id.isEmpty) return fallback('error');
    return '/play/${instance.id}?starter=1';
  } catch (_) {
    return fallback('error');
  }
}

Future<String> _resolveFirstStoryRoute(
  Future<List<WorldInstance>> Function() loadInstances,
  Future<WorldTemplate?> Function() loadStarter,
  Future<WorldInstance> Function(String templateId) createStory,
) async {
  String fallback(String reason) {
    Telemetry.instance.track('starter_fallback', {'reason': reason});
    return _exploreRoute;
  }

  try {
    // A player who already has saves (a resumed onboarding on a returning
    // account) keeps Explore; a surprise new story would bury theirs.
    final saves = await loadInstances().timeout(const Duration(seconds: 6));
    if (saves.isNotEmpty) return fallback('has_saves');

    final template = await loadStarter();
    if (template == null) return fallback('none');
    if (!isWorldId(template.id)) return fallback('error');

    Telemetry.instance.track('starter_started', {'world_id': template.id});
    final instance = await createStory(
      template.id,
    ).timeout(const Duration(seconds: 20));
    if (instance.id.isEmpty) return fallback('error');
    return '/play/${instance.id}?starter=1';
  } catch (_) {
    return fallback('error');
  }
}

class _PersonaStartChoice {
  final String? personaId;
  const _PersonaStartChoice({this.personaId});
}

Future<_PersonaStartChoice?> _chooseSentientPersona(
  BuildContext context,
) async {
  List<Persona> personas = const [];
  try {
    personas = await PersonaRepository.list();
  } catch (_) {
    // New stories must still be playable when the optional account persona
    // library cannot be reached.
  }
  if (!context.mounted) return null;
  Telemetry.instance.sheet('story_intro');
  return showModalBottomSheet<_PersonaStartChoice>(
      useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    backgroundColor: EverloreTheme.void2,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => _SentientPersonaStartSheet(personas: personas),
  );
}

/// Used by the creator's immediate-play flow. A null result means the player
/// chose to start without a saved persona (or dismissed this optional step).
Future<String?> choosePersonaForNewSentientStory(BuildContext context) async {
  final choice = await _chooseSentientPersona(context);
  return choice?.personaId;
}

class _SentientPersonaStartSheet extends StatefulWidget {
  final List<Persona> personas;
  const _SentientPersonaStartSheet({required this.personas});

  @override
  State<_SentientPersonaStartSheet> createState() =>
      _SentientPersonaStartSheetState();
}

class _SentientPersonaStartSheetState
    extends State<_SentientPersonaStartSheet> {
  late List<Persona> _personas;

  @override
  void initState() {
    super.initState();
    _personas = widget.personas;
  }

  @override
  Widget build(BuildContext context) {
    return GuideOnEnter(
      flow: GuideFlows.personas,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetGrabHandle(),
              const SizedBox(height: 16),
              Text(
                'Who enters this story?',
                style: EverloreTheme.serifDisplay(
                  size: 19,
                  color: EverloreTheme.parchment,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A persona is who you are when you cross over — a name, a history, a way of being.',
                style: EverloreTheme.ui(
                  size: 12.5,
                  color: EverloreTheme.ash,
                  height: 1.45,
                ),
              ),
              if (_personas.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'YOUR PERSONAS',
                  style: EverloreTheme.ui(
                    size: 11,
                    color: EverloreTheme.gold,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _personas.map((persona) {
                    final subtitle = persona.description.trim();
                    return GestureDetector(
                      onTap: () => Navigator.pop(
                        context,
                        _PersonaStartChoice(personaId: persona.id),
                      ),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: EverloreTheme.gold.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: EverloreTheme.gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          subtitle.isEmpty
                              ? persona.name
                              : '${persona.name} · $subtitle',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: EverloreTheme.ui(
                            size: 13,
                            color: EverloreTheme.parchment,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(context, const _PersonaStartChoice()),
                    child: Text(
                      'Continue without one',
                      style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                    ),
                  ),
                  const Spacer(),
                  GuideAnchor(
                    id: GuideIds.personasCreate,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: EverloreTheme.gold,
                        side: BorderSide(
                          color: EverloreTheme.goldDim.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final existingIds = {for (final p in _personas) p.id};
                        await context.push('/personas?from=story_start');
                        try {
                          final updated = await PersonaRepository.list();
                          if (!context.mounted) return;
                          final created = updated
                              .where((p) => !existingIds.contains(p.id))
                              .lastOrNull;
                          if (created != null) {
                            Navigator.pop(
                              context,
                              _PersonaStartChoice(personaId: created.id),
                            );
                            return;
                          }
                          setState(() => _personas = updated);
                        } catch (_) {}
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        'Create one',
                        style: EverloreTheme.ui(
                          size: 13,
                          weight: FontWeight.w600,
                          color: EverloreTheme.gold,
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
}

Future<RealmEntryResult?> showRealmContinueSheet(
  BuildContext context, {
  required String worldTitle,
  required RealmPlayStatus status,
}) {
  Telemetry.instance.sheet('story_intro');
  return showModalBottomSheet<RealmEntryResult>(
      useRootNavigator: true,
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: status.count > 1,
    builder: (sheetCtx) {
      return _RealmContinueSheet(
        worldTitle: worldTitle,
        status: status,
        onContinueLatest: () => Navigator.pop(
          sheetCtx,
          RealmEntryResult(
            choice: RealmEntryChoice.continueStory,
            instanceId: status.latestInstanceId,
          ),
        ),
        onBeginAnew: () => Navigator.pop(
          sheetCtx,
          const RealmEntryResult(choice: RealmEntryChoice.beginAnew),
        ),
        onPickStory: (id) => Navigator.pop(
          sheetCtx,
          RealmEntryResult(
            choice: RealmEntryChoice.continueStory,
            instanceId: id,
          ),
        ),
      );
    },
  );
}

class _RealmContinueSheet extends StatelessWidget {
  final String worldTitle;
  final RealmPlayStatus status;
  final VoidCallback onContinueLatest;
  final VoidCallback onBeginAnew;
  final void Function(String id) onPickStory;

  const _RealmContinueSheet({
    required this.worldTitle,
    required this.status,
    required this.onContinueLatest,
    required this.onBeginAnew,
    required this.onPickStory,
  });

  @override
  Widget build(BuildContext context) {
    final multiple = status.count > 1;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.72;

    return Container(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      decoration: const BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0x33D8B878))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabHandle(),
              const SizedBox(height: 18),
              Text(
                "You've wandered here before",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: EverloreTheme.uiFamily,
                  color: EverloreTheme.parchment,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                multiple
                    ? 'Your stories in $worldTitle are waiting. Pick one up or begin anew.'
                    : 'Your story in $worldTitle awaits. Continue where you left off, or begin a fresh journey.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: EverloreTheme.ash,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              if (multiple) ...[
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: status.stories.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final story = status.stories[i];
                      return _StoryPickTile(
                        label: 'Story ${status.stories.length - i}',
                        lastActiveAt: story.lastActiveAt,
                        turnCount: story.totalEvents,
                        onTap: () => onPickStory(story.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                NeuButton(
                  label: 'Begin a new story',
                  icon: Icons.auto_stories,
                  primary: false,
                  onTap: onBeginAnew,
                ),
              ] else ...[
                NeuButton(
                  label: 'Continue your story',
                  icon: Icons.play_arrow_rounded,
                  accent: EverloreTheme.aether,
                  onTap: onContinueLatest,
                ),
                const SizedBox(height: 12),
                NeuButton(
                  label: 'Begin anew',
                  icon: Icons.refresh_rounded,
                  primary: false,
                  onTap: onBeginAnew,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryPickTile extends StatelessWidget {
  final String label;
  final DateTime? lastActiveAt;
  final int turnCount;
  final VoidCallback onTap;

  const _StoryPickTile({
    required this.label,
    required this.lastActiveAt,
    required this.turnCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [EverloreTheme.void3, EverloreTheme.void2],
          ),
          border: Border.all(
            color: EverloreTheme.goldDim.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: EverloreTheme.parchment,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _subtitle(),
                    style: const TextStyle(
                      color: EverloreTheme.ash,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: EverloreTheme.goldDim,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle() {
    final ago = _formatAgo(lastActiveAt);
    if (turnCount > 0 && ago.isNotEmpty) return '${countLabel(turnCount, 'turn')} · $ago';
    if (turnCount > 0) return countLabel(turnCount, 'turn');
    if (ago.isNotEmpty) return 'Last visited $ago';
    return 'Ready to continue';
  }

  String _formatAgo(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 7) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}
