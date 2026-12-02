import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/guide/guide_anchor.dart';
import '../../../core/guide/guide_flows.dart';
import '../../../core/guide/guide_ids.dart';
import '../../../core/guide/guide_trigger.dart';
import '../../../core/l10n/l10n.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../shared/models/character_profile.dart';
import '../../../shared/models/world_instance.dart';
import '../../../shared/models/world_template.dart';
import '../../../shared/widgets/everlore_network_image.dart';
import '../../../shared/widgets/everlore_empty_state.dart';
import '../../../shared/widgets/realm_backdrop.dart';
import '../../../shared/chat_modes.dart';
import '../../../shared/text_format.dart';
import '../../../shared/widgets/status_bar_scrim.dart';

/// Snapshot passed from Play. This is deliberately presentation-only: the Realm
/// is a calm map of an already-open playthrough, not a second game state owner.
class RealmScreenArgs {
  final WorldInstance instance;
  final WorldTemplate template;
  final List<CharacterProfile> characters;
  final VoidCallback? onReset;
  final VoidCallback? onDelete;

  /// Live turn count from the open playthrough. `instance.meta` is a snapshot
  /// taken when the realm was first loaded, so after a few turns it reads
  /// "3 TURNS" on a story that is twenty deep. The play screen always knows the
  /// true number, so it hands it over rather than letting this screen guess.
  final int? liveTotalEvents;

  /// Live echo count, same reasoning as [liveTotalEvents].
  final int? liveTotalMemories;

  const RealmScreenArgs({
    required this.instance,
    required this.template,
    required this.characters,
    this.onReset,
    this.onDelete,
    this.liveTotalEvents,
    this.liveTotalMemories,
  });
}

class RealmScreen extends StatelessWidget {
  final String instanceId;
  final RealmScreenArgs? args;

  const RealmScreen({super.key, required this.instanceId, this.args});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final realm = args;
    if (realm == null) {
      return Scaffold(
        backgroundColor: EverloreTheme.void1,
        appBar: AppBar(backgroundColor: EverloreTheme.void1),
        body: EverloreEmptyState(
          icon: Icons.auto_stories_outlined,
          eyebrow: l10n.realmScreenEmptyEyebrow,
          title: l10n.realmScreenEmptyTitle,
          message: l10n.realmScreenEmptyMessage,
          accent: EverloreTheme.gold,
          compact: true,
          artAsset: 'assets/art/forge-muse.webp',
          fullBleedArt: true,
        ),
      );
    }
    final template = realm.template;
    final instance = realm.instance;
    final characters = realm.characters.where((c) => !c.isProtagonist).toList();
    // The tag is an internal word ("DIALOGUE"); say it the way the world would,
    // in the app's language, as the realm group card does.
    final sceneLabel = sceneMomentLabel(instance.currentScene.tag, '', l10n: l10n);

    return GuideOnEnter(
      flow: GuideFlows.realm,
      child: Scaffold(
        backgroundColor: EverloreTheme.void1,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (template.imageUrl.isNotEmpty)
              EverloreNetworkImage(
                imageUrl: template.imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 1080,
                errorWidget: const _RealmFallbackArt(),
                semanticLabel: template.title,
              )
            else
              const _RealmFallbackArt(),
            const EmberOverlay(),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    EverloreTheme.void0.withValues(alpha: 0.2),
                    EverloreTheme.void0.withValues(alpha: 0.56),
                    EverloreTheme.void0.withValues(alpha: 0.82),
                  ],
                  stops: const [0, 0.42, 1],
                ),
              ),
            ),
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: EverloreTheme.parchment,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                EverloreTheme.void0.withValues(alpha: 0.7),
                              ],
                              stops: [0, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 22,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.title,
                                style: EverloreTheme.serifDisplay(
                                  size: 30,
                                  color: EverloreTheme.parchment,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.realmScreenYourRealmScene(
                                  sceneLabel.toUpperCase(),
                                ),
                                style: EverloreTheme.ui(
                                  size: 11,
                                  color: EverloreTheme.gold,
                                  weight: FontWeight.w700,
                                  spacing: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      if (template.description.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            template.description,
                            style: EverloreTheme.ui(
                              size: 14,
                              color: EverloreTheme.ash,
                              height: 1.5,
                            ),
                          ),
                        ),
                      _RealmStatus(
                        turns:
                            realm.liveTotalEvents ?? instance.meta.totalEvents,
                        memories:
                            realm.liveTotalMemories ??
                            instance.meta.totalMemories,
                        characters: characters.length,
                      ),
                      const SizedBox(height: 24),
                      _SectionLabel(l10n.realmScreenEnterTheTomes),
                      const SizedBox(height: 10),
                      GuideAnchor(
                        id: GuideIds.realmTomes,
                        child: Column(
                          children: [
                            _RealmAction(
                              icon: Icons.auto_stories_outlined,
                              title: l10n.realmScreenChronicleOverviewTitle,
                              subtitle:
                                  l10n.realmScreenChronicleOverviewSubtitle,
                              onTap: () =>
                                  context.push('/chronicle/$instanceId'),
                            ),
                            _RealmAction(
                              icon: Icons.timeline_outlined,
                              title: l10n.realmScreenStoryTimelineTitle,
                              subtitle: l10n.realmScreenStoryTimelineSubtitle,
                              onTap: () => context.push(
                                '/chronicle/$instanceId?section=story',
                              ),
                            ),
                            _RealmAction(
                              icon: Icons.people_alt_outlined,
                              title: l10n.realmScreenPeopleBondsTitle,
                              subtitle: characters.isEmpty
                                  ? l10n.realmScreenPeopleBondsEmpty
                                  : l10n.realmScreenPeopleBondsCount(
                                      characters.length,
                                    ),
                              onTap: () => context.push(
                                '/chronicle/$instanceId?section=people',
                              ),
                            ),
                            _RealmAction(
                              icon: Icons.public_outlined,
                              title: l10n.realmScreenWorldAtlasTitle,
                              subtitle: l10n.realmScreenWorldAtlasSubtitle,
                              onTap: () => context.push(
                                '/chronicle/$instanceId?section=world',
                              ),
                            ),
                            // The Chronicle has a fifth tome. Its tab strip
                            // scrolls, so Archive sat off the right edge with
                            // nothing to say it was there, and this list — the
                            // only signposted way in — skipped it entirely.
                            _RealmAction(
                              icon: Icons.bookmark_outline,
                              title: l10n.realmScreenEchoArchiveTitle,
                              subtitle:
                                  (realm.liveTotalMemories ??
                                          instance.meta.totalMemories) ==
                                      0
                                  ? l10n.realmScreenEchoArchiveEmpty
                                  : l10n.realmScreenEchoArchiveSubtitle,
                              onTap: () => context.push(
                                '/chronicle/$instanceId?section=archive',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SectionLabel(l10n.realmScreenThisPlaythrough),
                      const SizedBox(height: 10),
                      GuideAnchor(
                        id: GuideIds.realmPlaythrough,
                        child: Column(
                          children: [
                            _RealmInfo(
                              icon: Icons.visibility_outlined,
                              label: l10n.realmScreenNarrationLabel,
                              value: instance.narrationPov == 'first'
                                  ? l10n.playPovFirstPerson
                                  : l10n.playPovThirdPerson,
                            ),
                            _RealmInfo(
                              icon: Icons.forum_outlined,
                              label: l10n.realmScreenReplyLengthLabel,
                              // English keeps its exact text; pt/es read
                              // the shared length labels for known keys.
                              value:
                                  l10n.localeName != 'en' &&
                                      const [
                                        'short',
                                        'medium',
                                        'long',
                                      ].contains(instance.messageLength)
                                  ? messageLengthLabelIn(
                                      instance.messageLength,
                                      l10n,
                                    )
                                  : instance.messageLength[0].toUpperCase() +
                                        instance.messageLength.substring(1),
                            ),
                            _RealmInfo(
                              icon: Icons.theater_comedy_outlined,
                              label: l10n.realmScreenModeLabel,
                              // `free_play` reads as "free play" without
                              // this — the only lower-case value in a column
                              // of proper ones.
                              value:
                                  l10n.localeName != 'en' &&
                                      kChatModes.any(
                                        (m) => m.key == instance.mode,
                                      )
                                  ? chatModeLabelIn(instance.mode, l10n)
                                  : humanizeTag(instance.mode),
                            ),
                          ],
                        ),
                      ),
                      if (realm.onReset != null || realm.onDelete != null) ...[
                        const SizedBox(height: 22),
                        _SectionLabel(l10n.realmScreenManagePlaythrough),
                        const SizedBox(height: 6),
                        GuideAnchor(
                          id: GuideIds.realmManage,
                          child: Column(
                            children: [
                              if (realm.onReset != null)
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  leading: const Icon(
                                    Icons.restart_alt_rounded,
                                    color: EverloreTheme.gold,
                                  ),
                                  title: Text(
                                    l10n.realmScreenResetTitle,
                                    style: EverloreTheme.ui(
                                      size: 14,
                                      color: EverloreTheme.parchment,
                                    ),
                                  ),
                                  subtitle: Text(
                                    l10n.realmScreenResetSubtitle,
                                    style: EverloreTheme.ui(
                                      size: 12,
                                      color: EverloreTheme.ash,
                                    ),
                                  ),
                                  onTap: () {
                                    context.pop();
                                    realm.onReset!.call();
                                  },
                                ),
                              if (realm.onDelete != null)
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  leading: const Icon(
                                    Icons.delete_outline,
                                    color: EverloreTheme.crimson,
                                  ),
                                  title: Text(
                                    l10n.realmScreenDeleteTitle,
                                    style: EverloreTheme.ui(
                                      size: 14,
                                      color: EverloreTheme.crimson,
                                    ),
                                  ),
                                  onTap: () {
                                    context.pop();
                                    realm.onDelete!.call();
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ]),
                  ),
                ),
              ],
            ),
            const StatusBarScrim(),
          ],
        ),
      ),
    );
  }
}

class _RealmFallbackArt extends StatelessWidget {
  const _RealmFallbackArt();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/art/forge-muse.webp',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x3326213A), EverloreTheme.void1],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    ],
  );
}

class _RealmStatus extends StatelessWidget {
  final int turns, memories, characters;
  const _RealmStatus({
    required this.turns,
    required this.memories,
    required this.characters,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EverloreTheme.white10),
      ),
      child: Row(
        children: [
          // Labels agree with their count — a realm one turn old read
          // "1 TURNS", which is the shape of the row, not of the story.
          _RealmStat(value: '$turns', label: l10n.realmScreenStatTurns(turns)),
          _RealmStat(
            value: '$characters',
            label: l10n.realmScreenStatPeople(characters),
          ),
          _RealmStat(
            value: '$memories',
            label: l10n.realmScreenStatEchoes(memories),
          ),
        ],
      ),
    );
  }
}

class _RealmStat extends StatelessWidget {
  final String value, label;
  const _RealmStat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: EverloreTheme.serifDisplay(
            size: 22,
            color: EverloreTheme.parchment,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: EverloreTheme.ui(
            size: 10,
            color: EverloreTheme.ash,
            weight: FontWeight.w700,
            spacing: 1.1,
          ),
        ),
      ],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: EverloreTheme.ui(
      size: 11,
      color: EverloreTheme.gold,
      weight: FontWeight.w700,
      spacing: 1.5,
    ),
  );
}

class _RealmAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _RealmAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: EverloreTheme.void2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: EverloreTheme.gold, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: EverloreTheme.ui(
                        size: 15,
                        color: EverloreTheme.parchment,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: EverloreTheme.ui(
                        size: 12,
                        color: EverloreTheme.ash,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: EverloreTheme.ash),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RealmInfo extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _RealmInfo({
    required this.icon,
    required this.label,
    required this.value,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: EverloreTheme.ash, size: 20),
    title: Text(
      label,
      style: EverloreTheme.ui(size: 13, color: EverloreTheme.parchment),
    ),
    trailing: Text(
      value,
      style: EverloreTheme.ui(size: 12, color: EverloreTheme.ash),
    ),
  );
}
