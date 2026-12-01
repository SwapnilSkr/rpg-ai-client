import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/l10n/relation_labels.dart';
import '../../../../core/telemetry/telemetry.dart';
import 'package:flutter/services.dart';
import '../../../../../app/theme/nexus_theme.dart';
import '../../../../../shared/models/character_profile.dart';
import '../../../../../shared/models/relation_candidate.dart';
import '../../../../shared/widgets/everlore_notice.dart';

/// A deliberate, structured alternative to asking the player to phrase state
/// changes perfectly in prose. Time, travel, party, and kinship all originate
/// here as explicit commands.
class WorldActionsButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onContinue;
  final ValueChanged<String> onAdvance;
  final void Function(
    String destination,
    List<String> companions,
    String? advance,
  )
  onTravel;
  final Future<bool> Function(
    String character,
    String relation,
    bool correction,
    String? replacesRelation,
  )
  onRelationship;
  final List<CharacterProfile> characters;
  final List<String> presentCharacters;
  final Future<List<String>> Function()? loadKnownDestinations;
  final Future<List<RelationCandidate>> Function()? loadRelationCandidates;
  final Future<Map<String, String>> Function()? loadConfirmedKinship;
  final Future<bool> Function(
    String candidateId,
    String action,
    String? relation,
  )?
  onResolveRelationCandidate;
  final Future<bool> Function(CharacterProfile character, String newName)?
  onRenameCharacter;

  const WorldActionsButton({
    super.key,
    required this.enabled,
    required this.onContinue,
    required this.onAdvance,
    required this.onTravel,
    required this.onRelationship,
    required this.characters,
    this.presentCharacters = const [],
    this.loadKnownDestinations,
    this.loadRelationCandidates,
    this.loadConfirmedKinship,
    this.onResolveRelationCandidate,
    this.onRenameCharacter,
  });

  void _open(BuildContext context) {
    HapticFeedback.mediumImpact();
    var candidatesLoaded = false;
    var candidates = const <RelationCandidate>[];
    Telemetry.instance.sheet('world_actions');
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (modalContext, setSheetState) {
          if (!candidatesLoaded && loadRelationCandidates != null) {
            candidatesLoaded = true;
            loadRelationCandidates!()
                .then((loaded) {
                  if (modalContext.mounted) {
                    setSheetState(() => candidates = loaded);
                  }
                })
                .catchError((_) {});
          }
          final l10n = modalContext.l10n;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.worldActionsTitle,
                      style: EverloreTheme.ui(
                        size: 11,
                        weight: FontWeight.w700,
                        color: EverloreTheme.gold.withValues(alpha: 0.82),
                        spacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.worldActionsSubtitle,
                      style: EverloreTheme.ui(
                        size: 12,
                        color: EverloreTheme.ash,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ActionTile(
                      icon: Icons.play_arrow_rounded,
                      title: l10n.worldActionsContinueTitle,
                      subtitle: l10n.worldActionsContinueSubtitle,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        onContinue();
                      },
                    ),
                    _SheetLabel(l10n.worldActionsLetTimePass),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          [
                                _TimeChoice(
                                  'hours',
                                  l10n.worldActionsTimeLaterToday,
                                  Icons.wb_twilight_outlined,
                                ),
                                _TimeChoice(
                                  'day',
                                  l10n.worldActionsTimeTomorrow,
                                  Icons.wb_sunny_outlined,
                                ),
                                _TimeChoice(
                                  'days',
                                  l10n.worldActionsTimeFewDays,
                                  Icons.calendar_today_outlined,
                                ),
                                _TimeChoice(
                                  'season',
                                  l10n.worldActionsTimeNextSeason,
                                  Icons.ac_unit,
                                ),
                              ]
                              .map(
                                (choice) => _TimePill(
                                  choice: choice,
                                  onTap: () {
                                    Navigator.of(sheetContext).pop();
                                    onAdvance(choice.key!);
                                  },
                                ),
                              )
                              .toList(),
                    ),
                    if (candidates.isNotEmpty) ...[
                      _SheetLabel(l10n.worldActionsReviewDetailsHeading),
                      _ActionTile(
                        icon: Icons.fact_check_outlined,
                        title: l10n.worldActionsReviewDetailsTitle(
                          candidates.length,
                        ),
                        subtitle: candidates.length == 1
                            ? _candidateSummary(modalContext, candidates.first)
                            : l10n.worldActionsDetailsAwait(candidates.length),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _showRelationCandidates(context, candidates);
                        },
                      ),
                    ],
                    _SheetLabel(l10n.worldActionsMakeChangeHeading),
                    _ActionTile(
                      icon: Icons.explore_outlined,
                      title: l10n.worldActionsTravelTitle,
                      subtitle: l10n.worldActionsTravelSubtitle,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _showTravelSheet(context);
                      },
                    ),
                    _ActionTile(
                      icon: Icons.account_tree_outlined,
                      title: l10n.worldActionsRelationshipTitle,
                      subtitle: l10n.worldActionsRelationshipSubtitle,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _showRelationshipSheet(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRelationCandidates(
    BuildContext context,
    List<RelationCandidate> candidates,
  ) {
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetHeader(
                    icon: Icons.fact_check_outlined,
                    title: l10n.worldActionsReviewDetailsHeading,
                    subtitle: l10n.worldActionsReviewSubtitle,
                    onBack: () {
                      Navigator.of(sheetContext).pop();
                      _open(context);
                    },
                  ),
                  ...candidates.map(
                    (candidate) => _ActionTile(
                      icon: Icons.account_tree_outlined,
                      title: _candidateTitle(sheetContext, candidate),
                      subtitle: candidate.evidence,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _showRelationCandidateDetail(context, candidate);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRelationCandidateDetail(
    BuildContext context,
    RelationCandidate candidate,
  ) {
    if (candidate.kind == 'identity_rename' ||
        candidate.kind == 'identity_merge') {
      _showIdentityCandidateDetail(context, candidate);
      return;
    }
    if (candidate.kind == 'kinship_revision') {
      _showKinshipRevisionDetail(context, candidate);
      return;
    }
    String relation = candidate.relation;
    const relations = [
      'mother',
      'father',
      'sister',
      'brother',
      'daughter',
      'son',
      'aunt',
      'uncle',
      'grandmother',
      'grandfather',
      'niece',
      'nephew',
      'cousin',
      'wife',
      'husband',
      'fiance',
      'fiancee',
      'partner',
    ];
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (modalContext, setSheetState) {
          final l10n = modalContext.l10n;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHeader(
                  icon: Icons.account_tree_outlined,
                  title: l10n.worldActionsPossibleRelationshipTitle,
                  subtitle: l10n.worldActionsMayBeRelationSentence(
                    candidate.characterName,
                    _relationLabel(modalContext, relation),
                  ),
                  onBack: () {
                    Navigator.of(sheetContext).pop();
                    _showRelationCandidates(context, [candidate]);
                  },
                ),
                _FieldLabel(l10n.worldActionsStoryEvidence),
                Text(
                  candidate.evidence,
                  style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                ),
                _FieldLabel(l10n.worldActionsRelationToYou),
                DropdownButtonFormField<String>(
                  initialValue: relation,
                  dropdownColor: EverloreTheme.void3,
                  style: EverloreTheme.ui(
                    size: 14,
                    color: EverloreTheme.parchment,
                  ),
                  decoration: _inputDecoration(
                    l10n.worldActionsChooseRelationshipHint,
                  ),
                  items: relations
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(_relationLabel(context, item)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setSheetState(() => relation = value!),
                ),
                const SizedBox(height: 14),
                _PrimaryAction(
                  label: l10n.worldActionsConfirmRelationship,
                  enabled: onResolveRelationCandidate != null,
                  onTap: () async {
                    final resolve = onResolveRelationCandidate;
                    if (resolve == null ||
                        !await resolve(candidate.id, 'accept', relation)) {
                      return;
                    }
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      _showRelationshipToast(
                        context,
                        character: candidate.characterName,
                        relation: relation,
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'reject',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsNotRelated),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'defer',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsNotNow),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showIdentityCandidateDetail(
    BuildContext context,
    RelationCandidate candidate,
  ) {
    final isMerge = candidate.kind == 'identity_merge';
    final revealedName =
        candidate.proposedName ??
        candidate.counterpartCharacterName ??
        context.l10n.worldActionsThisIdentityFallback;
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHeader(
                  icon: Icons.person_search_outlined,
                  title: isMerge
                      ? l10n.worldActionsPossibleSamePersonTitle
                      : l10n.worldActionsPossibleNameRevealTitle,
                  subtitle: isMerge
                      ? l10n.worldActionsPossibleSamePersonSubtitle
                      : l10n.worldActionsPossibleNameRevealSubtitle,
                  onBack: () {
                    Navigator.of(sheetContext).pop();
                    _showRelationCandidates(context, [candidate]);
                  },
                ),
                Text(
                  isMerge
                      ? l10n.worldActionsSamePersonSentence(
                          candidate.characterName,
                          revealedName,
                        )
                      : l10n.worldActionsNameRevealSentence(
                          candidate.characterName,
                          revealedName,
                        ),
                  style: EverloreTheme.ui(
                    size: 15,
                    color: EverloreTheme.parchment,
                  ),
                ),
                _FieldLabel(l10n.worldActionsStoryEvidence),
                Text(
                  candidate.evidence,
                  style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                ),
                const SizedBox(height: 16),
                _PrimaryAction(
                  label: isMerge
                      ? l10n.worldActionsMergeIdentities
                      : l10n.worldActionsConfirmNameReveal,
                  enabled: onResolveRelationCandidate != null,
                  onTap: () async {
                    final resolve = onResolveRelationCandidate;
                    if (resolve == null ||
                        !await resolve(candidate.id, 'accept', null)) {
                      return;
                    }
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      final noticeL10n = context.l10n;
                      showEverloreNotice(
                        context,
                        isMerge
                            ? noticeL10n.worldActionsIdentityMergedNotice(
                                candidate.characterName,
                                revealedName,
                              )
                            : noticeL10n.worldActionsNameRevealedNotice(
                                candidate.characterName,
                                revealedName,
                              ),
                        tone: NoticeTone.success,
                        icon: Icons.verified_user_outlined,
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'reject',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsKeepSeparate),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'defer',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsNotNow),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showKinshipRevisionDetail(
    BuildContext context,
    RelationCandidate candidate,
  ) {
    final relation = candidate.replacesRelation ?? candidate.relation;
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHeader(
                  icon: Icons.history_toggle_off_outlined,
                  title: l10n.worldActionsPossibleRetconTitle,
                  subtitle: l10n.worldActionsPossibleRetconSubtitle,
                  onBack: () {
                    Navigator.of(sheetContext).pop();
                    _showRelationCandidates(context, [candidate]);
                  },
                ),
                Text(
                  l10n.worldActionsRetconQuestion(
                    candidate.characterName,
                    _relationLabel(sheetContext, relation).toLowerCase(),
                  ),
                  style: EverloreTheme.ui(
                    size: 15,
                    color: EverloreTheme.parchment,
                  ),
                ),
                _FieldLabel(l10n.worldActionsStoryEvidence),
                Text(
                  candidate.evidence,
                  style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
                ),
                const SizedBox(height: 16),
                _PrimaryAction(
                  label: l10n.worldActionsConfirmRetcon,
                  enabled: onResolveRelationCandidate != null,
                  onTap: () async {
                    final resolve = onResolveRelationCandidate;
                    if (resolve == null ||
                        !await resolve(candidate.id, 'accept', null)) {
                      return;
                    }
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      showEverloreNotice(
                        context,
                        context.l10n.worldActionsRetconNotice(
                          candidate.characterName,
                          _relationLabel(context, relation).toLowerCase(),
                        ),
                        tone: NoticeTone.success,
                        icon: Icons.history_toggle_off_outlined,
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'reject',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsKeepCanon),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onResolveRelationCandidate == null
                            ? null
                            : () async {
                                if (await onResolveRelationCandidate!(
                                      candidate.id,
                                      'defer',
                                      null,
                                    ) &&
                                    sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(l10n.worldActionsNotNow),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTravelSheet(BuildContext context) {
    final companions = <String>{};
    String? advance;
    var destinationsLoaded = false;
    var knownDestinations = const <String>[];
    final available = _presentTravelCompanions();
    Telemetry.instance.sheet('travel');
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _OwnedTextController(
        builder: (controllerContext, destination) => StatefulBuilder(
          builder: (modalContext, setSheetState) {
            if (!destinationsLoaded) {
              destinationsLoaded = true;
              loadKnownDestinations
                  ?.call()
                  .then((loaded) {
                    if (!modalContext.mounted) return;
                    final seen = <String>{};
                    setSheetState(() {
                      knownDestinations = loaded
                          .map((name) => name.trim())
                          .where((name) => name.isNotEmpty)
                          .where((name) => seen.add(name.toLowerCase()))
                          .take(12)
                          .toList();
                    });
                  })
                  .catchError((_) {});
            }
            final l10n = modalContext.l10n;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                16 + MediaQuery.viewInsetsOf(modalContext).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetHeader(
                      icon: Icons.explore_outlined,
                      title: l10n.worldActionsPlanJourneyTitle,
                      subtitle: l10n.worldActionsPlanJourneySubtitle,
                      onBack: () {
                        Navigator.of(sheetContext).pop();
                        _open(context);
                      },
                    ),
                    _FieldLabel(l10n.worldActionsWhereGoing),
                    TextField(
                      controller: destination,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 80,
                      onChanged: (_) => setSheetState(() {}),
                      style: EverloreTheme.ui(
                        size: 15,
                        color: EverloreTheme.parchment,
                      ),
                      decoration: _inputDecoration(
                        l10n.worldActionsDestinationHint,
                      ),
                    ),
                    if (knownDestinations.isNotEmpty) ...[
                      _FieldLabel(l10n.worldActionsKnownDestinations),
                      Text(
                        l10n.worldActionsKnownDestinationsHint,
                        style: EverloreTheme.ui(
                          size: 12,
                          color: EverloreTheme.ash,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: knownDestinations.map((place) {
                          final selected =
                              destination.text.trim().toLowerCase() ==
                              place.toLowerCase();
                          return ChoiceChip(
                            selected: selected,
                            label: Text(place),
                            onSelected: (_) => setSheetState(() {
                              destination.value = TextEditingValue(
                                text: place,
                                selection: TextSelection.collapsed(
                                  offset: place.length,
                                ),
                              );
                            }),
                            selectedColor: EverloreTheme.gold.withValues(
                              alpha: 0.16,
                            ),
                            backgroundColor: EverloreTheme.void3,
                            side: BorderSide(
                              color: EverloreTheme.gold.withValues(
                                alpha: selected ? 0.55 : 0.18,
                              ),
                            ),
                            labelStyle: EverloreTheme.ui(
                              size: 12,
                              color: selected
                                  ? EverloreTheme.parchment
                                  : EverloreTheme.ash,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    _FieldLabel(l10n.worldActionsWhoTravels),
                    Text(
                      companions.isEmpty
                          ? l10n.worldActionsTravelSolo
                          : l10n.worldActionsTravelCompanions(
                              companions.join(', '),
                            ),
                      style: EverloreTheme.ui(
                        size: 12,
                        color: EverloreTheme.ash,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (available.isEmpty)
                      Text(
                        l10n.worldActionsNoOneInScene,
                        style: EverloreTheme.ui(
                          size: 12,
                          color: EverloreTheme.ash,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: available.map((characterName) {
                          final selected = companions.contains(characterName);
                          return FilterChip(
                            selected: selected,
                            label: Text(characterName),
                            onSelected: (value) => setSheetState(() {
                              if (value) {
                                companions.add(characterName);
                              } else {
                                companions.remove(characterName);
                              }
                            }),
                            selectedColor: EverloreTheme.gold.withValues(
                              alpha: 0.16,
                            ),
                            backgroundColor: EverloreTheme.void3,
                            side: BorderSide(
                              color: EverloreTheme.gold.withValues(
                                alpha: selected ? 0.55 : 0.18,
                              ),
                            ),
                            labelStyle: EverloreTheme.ui(
                              size: 12,
                              color: selected
                                  ? EverloreTheme.parchment
                                  : EverloreTheme.ash,
                            ),
                          );
                        }).toList(),
                      ),
                    _FieldLabel(l10n.worldActionsHowMuchTime),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          [
                                _TimeChoice(
                                  null,
                                  l10n.worldActionsNoStatedSkip,
                                  Icons.timelapse_outlined,
                                ),
                                _TimeChoice(
                                  'hours',
                                  l10n.worldActionsTimeLaterToday,
                                  Icons.wb_twilight_outlined,
                                ),
                                _TimeChoice(
                                  'day',
                                  l10n.worldActionsTimeTomorrow,
                                  Icons.wb_sunny_outlined,
                                ),
                                _TimeChoice(
                                  'days',
                                  l10n.worldActionsTimeFewDays,
                                  Icons.calendar_today_outlined,
                                ),
                              ]
                              .map(
                                (choice) => ChoiceChip(
                                  selected: advance == choice.key,
                                  label: Text(choice.label),
                                  onSelected: (_) =>
                                      setSheetState(() => advance = choice.key),
                                  selectedColor: EverloreTheme.gold.withValues(
                                    alpha: 0.16,
                                  ),
                                  backgroundColor: EverloreTheme.void3,
                                  side: BorderSide(
                                    color: EverloreTheme.gold.withValues(
                                      alpha: advance == choice.key
                                          ? 0.55
                                          : 0.18,
                                    ),
                                  ),
                                  labelStyle: EverloreTheme.ui(
                                    size: 12,
                                    color: advance == choice.key
                                        ? EverloreTheme.parchment
                                        : EverloreTheme.ash,
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 20),
                    _PrimaryAction(
                      label: destination.text.trim().isEmpty
                          ? l10n.worldActionsChooseDestinationCta
                          : l10n.worldActionsBeginJourneyCta,
                      enabled: destination.text.trim().length >= 2,
                      onTap: () {
                        if (destination.text.trim().length < 2) return;
                        Navigator.of(sheetContext).pop();
                        onTravel(
                          destination.text.trim(),
                          companions.toList(),
                          advance,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The codex is global; the journey party is local to this exact scene.
  /// A companion must be both present *and* an established character card.  Do
  /// not fall back to the raw presence label: the state extractor can observe a
  /// capitalized place name in prose, but a place must never become a traveller.
  List<String> _presentTravelCompanions() {
    final out = <String>[];
    final seen = <String>{};
    for (final raw in presentCharacters) {
      final key = raw.trim().toLowerCase();
      if (key.isEmpty || !seen.add(key)) continue;
      CharacterProfile? match;
      for (final character in characters) {
        final sameCanonical =
            character.canonicalName.trim().toLowerCase() == key;
        final sameAlias = character.aliases.any(
          (alias) => alias.trim().toLowerCase() == key,
        );
        if (sameCanonical || sameAlias) {
          match = character;
          break;
        }
      }
      if (match == null || match.isProtagonist) continue;
      // Defensive client-side seam for older/bad cards produced before the
      // backend presence guard. A location card is not a person to travel with.
      if (match.role.trim().toLowerCase() == 'location') continue;
      final display = match.canonicalName.trim();
      if (display.isNotEmpty) out.add(display);
      if (out.length >= 8) break;
    }
    return out;
  }

  void _showRelationshipSheet(BuildContext context) {
    final candidates = characters
        .where((c) => !c.isProtagonist)
        .take(20)
        .toList();
    CharacterProfile? character = candidates.isNotEmpty
        ? candidates.first
        : null;
    String? relation;
    var kinshipLoaded = false;
    var confirmedKinship = const <String, String>{};
    var correction = false;
    String? replacesRelation;
    const relations = [
      'mother',
      'father',
      'sister',
      'brother',
      'daughter',
      'son',
      'aunt',
      'uncle',
      'grandmother',
      'grandfather',
      'niece',
      'nephew',
      'cousin',
      'wife',
      'husband',
      'fiance',
      'fiancee',
      'partner',
    ];
    Telemetry.instance.sheet('relationships');
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _OwnedTextController(
        initialText: character?.canonicalName ?? '',
        builder: (controllerContext, name) => StatefulBuilder(
          builder: (modalContext, setSheetState) {
            if (!kinshipLoaded && loadConfirmedKinship != null) {
              kinshipLoaded = true;
              loadConfirmedKinship!()
                  .then((loaded) {
                    if (modalContext.mounted) {
                      setSheetState(() {
                        confirmedKinship = loaded;
                        final known =
                            confirmedKinship[character?.canonicalName
                                .toLowerCase()];
                        if (known != null && relations.contains(known)) {
                          relation = known;
                        }
                      });
                    }
                  })
                  .catchError((_) {});
            }
            final l10n = modalContext.l10n;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                16 + MediaQuery.viewInsetsOf(modalContext).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetHeader(
                      icon: Icons.account_tree_outlined,
                      title: l10n.worldActionsSetRelationshipHeading,
                      subtitle: l10n.worldActionsSetRelationshipSubtitle,
                      onBack: () {
                        Navigator.of(sheetContext).pop();
                        _open(context);
                      },
                    ),
                    if (candidates.isEmpty)
                      Text(
                        l10n.worldActionsNoCharactersForRelation,
                        style: EverloreTheme.ui(
                          size: 13,
                          color: EverloreTheme.ash,
                        ),
                      )
                    else ...[
                      _FieldLabel(l10n.worldActionsCharacterLabel),
                      TextField(
                        controller: name,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 80,
                        onChanged: (value) => setSheetState(() {
                          final normalized = value.trim().toLowerCase();
                          final matchingCharacter = candidates
                              .where(
                                (candidate) =>
                                    candidate.canonicalName.toLowerCase() ==
                                    normalized,
                              )
                              .cast<CharacterProfile?>()
                              .firstOrNull;
                          if (matchingCharacter != null &&
                              matchingCharacter.id != character?.id) {
                            character = matchingCharacter;
                            relation =
                                confirmedKinship[matchingCharacter.canonicalName
                                    .toLowerCase()];
                            replacesRelation = null;
                          }
                        }),
                        style: EverloreTheme.ui(
                          size: 15,
                          color: EverloreTheme.parchment,
                        ),
                        decoration: _inputDecoration(
                              l10n.worldActionsNameCharacterHint,
                            )
                            .copyWith(
                              suffixIcon: PopupMenuButton<CharacterProfile>(
                                tooltip:
                                    l10n.worldActionsChooseCharacterTooltip,
                                color: EverloreTheme.void3,
                                icon: Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: EverloreTheme.ash,
                                ),
                                onSelected: (selected) => setSheetState(() {
                                  character = selected;
                                  name.text = selected.canonicalName;
                                  relation =
                                      confirmedKinship[selected.canonicalName
                                          .toLowerCase()];
                                  replacesRelation = null;
                                }),
                                itemBuilder: (context) => candidates
                                    .map(
                                      (candidate) => PopupMenuItem(
                                        value: candidate,
                                        child: Text(
                                          candidate.canonicalName,
                                          style: EverloreTheme.ui(
                                            size: 14,
                                            color: EverloreTheme.parchment,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                      ),
                      Text(
                        name.text.trim().toLowerCase() ==
                                character?.canonicalName.toLowerCase()
                            ? l10n.worldActionsRenameCharacterHint
                            : l10n.worldActionsRenameCharacterNotice(
                                character?.canonicalName ?? '',
                              ),
                        style: EverloreTheme.ui(
                          size: 11,
                          color: EverloreTheme.ash,
                        ),
                      ),
                      _FieldLabel(l10n.worldActionsRelationToYou),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: relations
                            .map(
                              (item) => ChoiceChip(
                                label: Text(_relationLabel(modalContext, item)),
                                selected: relation == item,
                                onSelected: (_) => setSheetState(() {
                                  relation = item;
                                  replacesRelation = null;
                                }),
                                selectedColor: EverloreTheme.gold.withValues(
                                  alpha: 0.16,
                                ),
                                backgroundColor: EverloreTheme.void3,
                                side: BorderSide(
                                  color: EverloreTheme.gold.withValues(
                                    alpha: relation == item ? 0.55 : 0.18,
                                  ),
                                ),
                                labelStyle: EverloreTheme.ui(
                                  size: 12,
                                  color: relation == item
                                      ? EverloreTheme.parchment
                                      : EverloreTheme.ash,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: correction,
                        onChanged: relation == null
                            ? null
                            : (value) => setSheetState(() {
                                correction = value;
                                replacesRelation = null;
                              }),
                        title: Text(
                          l10n.worldActionsReplaceRelationTitle,
                          style: EverloreTheme.ui(
                            size: 13,
                            color: EverloreTheme.parchment,
                          ),
                        ),
                        subtitle: Text(
                          l10n.worldActionsReplaceRelationSubtitle,
                          style: EverloreTheme.ui(
                            size: 11,
                            color: EverloreTheme.ash,
                          ),
                        ),
                        activeTrackColor: EverloreTheme.gold.withValues(
                          alpha: 0.55,
                        ),
                      ),
                      if (correction) ...[
                        _FieldLabel(l10n.worldActionsReplaceLabel),
                        DropdownButtonFormField<String>(
                          initialValue: replacesRelation,
                          dropdownColor: EverloreTheme.void3,
                          style: EverloreTheme.ui(
                            size: 14,
                            color: EverloreTheme.parchment,
                          ),
                          decoration: _inputDecoration(
                            l10n.worldActionsChooseEarlierRelationHint,
                          ),
                          items: relations
                              .where((item) => item != relation)
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(_relationLabel(context, item)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setSheetState(() => replacesRelation = value),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _PrimaryAction(
                        label: correction
                            ? l10n.worldActionsCorrectRelationship
                            : l10n.worldActionsConfirmRelationship,
                        enabled:
                            character != null &&
                            relation != null &&
                            name.text.trim().length >= 2 &&
                            (!correction || replacesRelation != null),
                        onTap: () async {
                          if (character == null) return;
                          final selected = character!;
                          final typedName = name.text.trim();
                          final nextName =
                              typedName.toLowerCase() ==
                                  selected.canonicalName.toLowerCase()
                              ? selected.canonicalName
                              : typedName;
                          if (nextName.length < 2) return;
                          if (nextName != selected.canonicalName) {
                            final rename = onRenameCharacter;
                            if (rename == null ||
                                !await rename(selected, nextName)) {
                              return;
                            }
                            if (!sheetContext.mounted) return;
                          }
                          final saved = await onRelationship(
                            nextName,
                            relation!,
                            correction,
                            replacesRelation,
                          );
                          if (!saved || !sheetContext.mounted) return;
                          Navigator.of(sheetContext).pop();
                          if (context.mounted) {
                            _showRelationshipToast(
                              context,
                              character: nextName,
                              relation: relation!,
                              correction: correction,
                            );
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _candidateTitle(BuildContext context, RelationCandidate candidate) {
    final l10n = context.l10n;
    switch (candidate.kind) {
      case 'identity_rename':
        return l10n.worldActionsCandidateRenameTitle(
          candidate.characterName,
          candidate.proposedName ?? l10n.worldActionsSomeoneElseFallback,
        );
      case 'identity_merge':
        return l10n.worldActionsCandidateMergeTitle(
          candidate.characterName,
          candidate.counterpartCharacterName ??
              candidate.proposedName ??
              l10n.worldActionsAnotherCharacterFallback,
        );
      case 'kinship_revision':
        return l10n.worldActionsCandidateRetconTitle(
          candidate.characterName,
          _relationLabel(
            context,
            candidate.replacesRelation ?? candidate.relation,
          ).toLowerCase(),
        );
      default:
        return l10n.worldActionsCandidateRelationTitle(
          candidate.characterName,
          _relationLabel(context, candidate.relation),
        );
    }
  }

  String _candidateSummary(BuildContext context, RelationCandidate candidate) =>
      _candidateTitle(context, candidate);

  /// The shown label for a relationship key, in the App language. The key is
  /// what is sent; see [relationLabel].
  String _relationLabel(BuildContext context, String relation) =>
      relationLabel(context.l10n, relation);

  /// A short, top-aligned acknowledgement that leaves the composer and its
  /// actions unobscured. Both relationship confirmation paths use this rather
  /// than the bottom-anchored [SnackBar].
  void _showRelationshipToast(
    BuildContext context, {
    required String character,
    required String relation,
    bool correction = false,
  }) {
    final l10n = context.l10n;
    final label = _relationLabel(context, relation).toLowerCase();
    showEverloreNotice(
      context,
      correction
          ? l10n.worldActionsRelationUpdatedNotice(character, label)
          : l10n.worldActionsRelationConfirmedNotice(character, label),
      tone: NoticeTone.success,
      icon: Icons.account_tree_outlined,
    );
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.worldActionsTooltip,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? () => _open(context) : null,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EverloreTheme.void3,
              border: Border.all(
                color: enabled
                    ? EverloreTheme.gold.withValues(alpha: 0.4)
                    : EverloreTheme.goldDim.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              Icons.tune_rounded,
              size: 19,
              color: enabled
                  ? EverloreTheme.gold.withValues(alpha: 0.9)
                  : EverloreTheme.ash.withValues(alpha: 0.3),
            ),
          ),
        ),
      ),
    ),
  );
}

class _TimeChoice {
  final String? key;
  final String label;
  final IconData icon;
  const _TimeChoice(this.key, this.label, this.icon);
}

class _TimePill extends StatelessWidget {
  final _TimeChoice choice;
  final VoidCallback onTap;
  const _TimePill({required this.choice, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: EverloreTheme.void3,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EverloreTheme.gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            choice.icon,
            size: 14,
            color: EverloreTheme.gold.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 6),
          Text(
            choice.label,
            style: EverloreTheme.ui(size: 11, color: EverloreTheme.parchment),
          ),
        ],
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: EverloreTheme.gold.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: EverloreTheme.gold.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EverloreTheme.ui(
                    size: 14,
                    color: EverloreTheme.parchment,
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
          Icon(
            Icons.chevron_right_rounded,
            color: EverloreTheme.ash.withValues(alpha: 0.55),
          ),
        ],
      ),
    ),
  );
}

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      text,
      style: EverloreTheme.ui(
        size: 10,
        weight: FontWeight.w700,
        color: EverloreTheme.gold.withValues(alpha: 0.65),
        spacing: 1.5,
      ),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      text,
      style: EverloreTheme.ui(
        size: 10,
        weight: FontWeight.w700,
        color: EverloreTheme.gold.withValues(alpha: 0.65),
        spacing: 1.4,
      ),
    ),
  );
}

/// Owns a field controller for exactly as long as its modal route is mounted.
/// Disposing from a modal's completion Future is too early: the route can still
/// rebuild its reverse-transition subtree after that Future has completed.
class _OwnedTextController extends StatefulWidget {
  final String initialText;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  const _OwnedTextController({this.initialText = '', required this.builder});

  @override
  State<_OwnedTextController> createState() => _OwnedTextControllerState();
}

class _OwnedTextControllerState extends State<_OwnedTextController> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

class _SheetHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  const _SheetHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onBack,
  });
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onBack != null) ...[
        IconButton(
          tooltip: context.l10n.worldActionsBackTooltip,
          onPressed: onBack,
          icon: Icon(
            Icons.arrow_back_rounded,
            color: EverloreTheme.gold.withValues(alpha: 0.86),
          ),
        ),
        const SizedBox(width: 2),
      ],
      Icon(icon, color: EverloreTheme.gold.withValues(alpha: 0.86)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: EverloreTheme.ui(
                size: 11,
                weight: FontWeight.w700,
                color: EverloreTheme.gold.withValues(alpha: 0.82),
                spacing: 1.8,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: EverloreTheme.ui(size: 12, color: EverloreTheme.ash),
            ),
          ],
        ),
      ),
    ],
  );
}

class _PrimaryAction extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _PrimaryAction({
    required this.label,
    required this.enabled,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: enabled ? onTap : null,
      style: FilledButton.styleFrom(
        backgroundColor: EverloreTheme.gold.withValues(alpha: 0.88),
        disabledBackgroundColor: EverloreTheme.void3,
        foregroundColor: EverloreTheme.void2,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: EverloreTheme.ui(
          size: 13,
          weight: FontWeight.w700,
          color: enabled ? EverloreTheme.void2 : EverloreTheme.ash,
        ),
      ),
    ),
  );
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: EverloreTheme.ui(
    size: 13,
    color: EverloreTheme.ash.withValues(alpha: 0.6),
  ),
  counterStyle: EverloreTheme.ui(size: 10, color: EverloreTheme.ash),
  filled: true,
  fillColor: EverloreTheme.void3,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: EverloreTheme.gold.withValues(alpha: 0.2)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: EverloreTheme.gold.withValues(alpha: 0.62)),
  ),
);
