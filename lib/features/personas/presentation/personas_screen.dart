import 'dart:async';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/telemetry/telemetry_vocabulary.dart';
import '../../../core/guide/guide_anchor.dart';
import '../../../core/guide/guide_flows.dart';
import '../../../core/guide/guide_ids.dart';
import '../../../core/guide/guide_trigger.dart';
import '../../../core/l10n/l10n.dart';

import 'package:flutter/material.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../shared/models/persona.dart';
import '../../../shared/widgets/everlore_top_bar.dart';
import '../../../shared/widgets/page_skeletons.dart';
import '../../../shared/widgets/everlore_empty_state.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../../../shared/widgets/realm_backdrop.dart';
import '../data/persona_repository.dart';
import '../../../shared/widgets/everlore_sheet.dart';
import '../../../shared/widgets/everlore_network_image.dart';
import '../../../shared/widgets/everlore_notice.dart';
import '../../media/data/media_repository.dart';

const _genderKeys = ['male', 'female', 'non_binary'];

String _genderLabel(AppLocalizations l10n, String key) => switch (key) {
  'male' => l10n.onboardingGenderMale,
  'female' => l10n.onboardingGenderFemale,
  _ => l10n.onboardingGenderNonBinary,
};

class PersonasScreen extends StatefulWidget {
  /// Where the player came from, as the route's `from` query says. Only the
  /// closed list in the telemetry vocabulary is ever reported.
  final String? from;

  const PersonasScreen({super.key, this.from});

  @override
  State<PersonasScreen> createState() => _PersonasScreenState();
}

class _PersonasScreenState extends State<PersonasScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  bool _searchOpen = false;
  bool _loadError = false;
  List<Persona> _personas = const [];
  int _page = 1;
  int _total = 0;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_maybeLoadMore);
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final result = await PersonaRepository.listPage(
        search: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _personas = result.personas;
        _page = result.page;
        _total = result.total;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = true;
        _loading = false;
      });
    }
  }

  void _maybeLoadMore() {
    if (_scrollController.position.extentAfter > 480) return;
    if (_loading || _loadingMore || _personas.length >= _total) return;
    _loadMore();
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final result = await PersonaRepository.listPage(
        page: _page + 1,
        search: _searchController.text,
      );
      if (!mounted) return;
      final known = _personas.map((p) => p.id).toSet();
      setState(() {
        _personas = [
          ..._personas,
          ...result.personas.where((persona) => known.add(persona.id)),
        ];
        _page = result.page;
        _total = result.total;
      });
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _setSearchOpen() {
    setState(() => _searchOpen = !_searchOpen);
    if (!_searchOpen && _searchController.text.isNotEmpty) {
      _searchDebounce?.cancel();
      _searchController.clear();
      _load();
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), _load);
  }

  String? get _entryPoint =>
      personaEntryPoints.contains(widget.from) ? widget.from : null;

  Future<void> _openEditor([Persona? persona]) async {
    Telemetry.instance.sheet('persona_editor');
    final changed = await showModalBottomSheet<bool>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _PersonaEditorSheet(persona: persona, entryPoint: _entryPoint),
    );
    if (changed == true) _load();
  }

  Future<void> _delete(Persona persona) async {
    await PersonaRepository.delete(persona.id);
    if (!mounted) return;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: EverloreTheme.void0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/art/persona-muse.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          const EmberOverlay(),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  EverloreTheme.void0.withValues(alpha: 0.2),
                  EverloreTheme.void0.withValues(alpha: 0.55),
                  EverloreTheme.void0.withValues(alpha: 0.8),
                ],
                stops: const [0, 0.42, 1],
              ),
            ),
          ),
          GuideOnEnter(
            flow: GuideFlows.personas,
            child: Column(
              children: [
                EverloreTopBar(
                  title: l10n.personasTitle,
                  subtitle: _total == 0
                      ? l10n.personasSubtitleEmpty
                      : l10n.personasSavedIdentitiesCount(_total),
                  backgroundOpacity: 0.68,
                  showBack: true,
                  actions: [
                    EverloreTopBarIcon(
                      icon: _searchOpen
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      tooltip: _searchOpen
                          ? l10n.homeCloseSearchTooltip
                          : l10n.personasSearchLabel,
                      onTap: _setSearchOpen,
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: _searchOpen
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: _onSearchChanged,
                            textInputAction: TextInputAction.search,
                            style: EverloreTheme.ui(
                              size: 14,
                              color: EverloreTheme.parchment,
                            ),
                            decoration: _searchDecoration(
                              l10n.personasSearchLabel,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                // Creation lives here only once the vault has entries — the
                // empty state's central "Create persona" button owns first-run.
                if (!_loading && !_loadError && _personas.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.realmPersonaSheetHeading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EverloreTheme.sectionHeader,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GuideAnchor(
                          id: GuideIds.personasAdd,
                          child: Semantics(
                            button: true,
                            child: GestureDetector(
                              onTap: () => _openEditor(),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                // 14pt vertical padding keeps the pill at the
                                // 48pt minimum tap target.
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      EverloreTheme.goldGlow,
                                      EverloreTheme.gold,
                                    ],
                                  ),
                                  border: Border.all(
                                    color: EverloreTheme.goldHot.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: EverloreTheme.gold.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                      color: EverloreTheme.void0,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      l10n.personasNewButton,
                                      style: TextStyle(
                                        fontFamily: EverloreTheme.uiFamily,
                                        color: EverloreTheme.void0,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    color: EverloreTheme.gold,
                    backgroundColor: EverloreTheme.void2,
                    child: ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      children: [
                        if (_loading)
                          for (var i = 0; i < 6; i++)
                            const ListRowItemSkeleton(leadingSquare: true)
                        else if (_loadError)
                          _EmptyPersonaState(
                            text: l10n.personasLoadError,
                            action: _load,
                            actionLabel: l10n.playRetry,
                            isInitial: false,
                            l10n: l10n,
                          )
                        else if (_personas.isEmpty)
                          _EmptyPersonaState(
                            text: _searchController.text.isNotEmpty
                                ? l10n.personasEmptySearch
                                : l10n.personasEmpty,
                            action: _searchController.text.isNotEmpty
                                ? () {
                                    _searchController.clear();
                                    _load();
                                  }
                                : () => _openEditor(),
                            actionLabel: _searchController.text.isNotEmpty
                                ? l10n.homeClearSearch
                                : l10n.personasCreateButton,
                            isInitial: _searchController.text.isEmpty,
                            l10n: l10n,
                          )
                        else ...[
                          for (final p in _personas)
                            _PersonaCard(
                              persona: p,
                              l10n: l10n,
                              onTap: () => _openEditor(p),
                              onDelete: () => _delete(p),
                            ),
                          if (_loadingMore)
                            const Padding(
                              padding: EdgeInsets.all(18),
                              child: Center(
                                child: EverloreRing(size: 20),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _searchDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
  prefixIcon: const Icon(Icons.search_rounded, color: EverloreTheme.goldDim),
  filled: true,
  fillColor: EverloreTheme.void2,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: EverloreTheme.goldDim.withValues(alpha: 0.22),
    ),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: EverloreTheme.goldDim.withValues(alpha: 0.22),
    ),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EverloreTheme.gold, width: 1.2),
  ),
);

class _PersonaCard extends StatelessWidget {
  final Persona persona;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PersonaCard({
    required this.persona,
    required this.l10n,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final meta = [
      _genderLabel(l10n, persona.gender),
      if (persona.age != null) '${persona.age}',
    ].join(' • ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: EverloreTheme.void2.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.22),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
        onTap: onTap,
        leading: (persona.portraitUrl != null &&
                persona.portraitUrl!.trim().isNotEmpty)
            ? SizedBox(
                width: 44,
                height: 44,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: EverloreNetworkImage(
                    imageUrl: persona.portraitUrl!,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : null,
        title: Text(
          persona.name,
          style: EverloreTheme.ui(
            size: 16,
            weight: FontWeight.w700,
            color: EverloreTheme.parchment,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              [
                meta,
                if (persona.description.trim().isNotEmpty) persona.description,
              ].join('\n'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: EverloreTheme.ui(
                size: 12,
                color: EverloreTheme.ash,
                height: 1.35,
              ),
            ),
            if (MediaRepository.isMediaEnabledSession &&
                (persona.portraitUrl == null ||
                    persona.portraitUrl!.trim().isEmpty)) ...[
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () async {
                  try {
                    await MediaRepository.instance.paintPersonaPortrait(
                      personaId: persona.id,
                    );
                    if (context.mounted) {
                      showEverloreNotice(context, l10n.mediaTakingShape);
                    }
                  } on MediaRestingException catch (e) {
                    if (context.mounted) {
                      showEverloreNotice(context, e.restingCopy);
                    }
                  } catch (_) {}
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.face_retouching_natural_rounded,
                        size: 14,
                        color: EverloreTheme.goldGlow,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l10n.personasGiveFace,
                        style: EverloreTheme.ui(
                          size: 12,
                          color: EverloreTheme.goldGlow,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: EverloreTheme.crimson),
        ),
        ),
      ),
    );
  }
}

class _EmptyPersonaState extends StatelessWidget {
  final String text;
  final VoidCallback action;
  final String actionLabel;
  final bool isInitial;
  final AppLocalizations l10n;

  const _EmptyPersonaState({
    required this.text,
    required this.action,
    required this.actionLabel,
    required this.isInitial,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return EverloreEmptyState(
      icon: isInitial
          ? Icons.person_add_alt_1_rounded
          : Icons.cloud_off_rounded,
      eyebrow: isInitial
          ? l10n.personasEmptyEyebrow
          : l10n.personasErrorEyebrow,
      title: isInitial
          ? l10n.personasEmptyTitle
          : l10n.personasErrorTitle,
      message: isInitial ? l10n.personasEmptyMessage : text,
      actionLabel: actionLabel,
      actionIcon: isInitial ? Icons.add_rounded : Icons.refresh_rounded,
      accent: isInitial ? EverloreTheme.gold : EverloreTheme.crimson,
      // The walkthrough's "Masks" beat targets the Create persona button
      // itself. It only exists while the vault is empty, so the beat degrades
      // to a floating card once the player has personas — by design.
      anchorId: isInitial ? GuideIds.personasCreate : null,
      onAction: action,
      compact: false,
      artAsset: null,
    );
  }
}

class _PersonaEditorSheet extends StatefulWidget {
  final Persona? persona;
  final String? entryPoint;
  const _PersonaEditorSheet({this.persona, this.entryPoint});

  @override
  State<_PersonaEditorSheet> createState() => _PersonaEditorSheetState();
}

class _PersonaEditorSheetState extends State<_PersonaEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _description;
  late final TextEditingController _other;
  late String _gender;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.persona;
    _name = TextEditingController(text: p?.name ?? '');
    _age = TextEditingController(text: p?.age?.toString() ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _other = TextEditingController(text: p?.otherInfo ?? '');
    _gender = p?.gender ?? 'non_binary';
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _description.dispose();
    _other.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    final ageText = _age.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    setState(() => _saving = true);
    try {
      if (widget.persona == null) {
        await PersonaRepository.create(
          name: name,
          gender: _gender,
          age: age,
          description: _description.text,
          otherInfo: _other.text,
          entryPoint: widget.entryPoint,
        );
      } else {
        await PersonaRepository.update(
          widget.persona!.id,
          name: name,
          gender: _gender,
          age: age,
          clearAge: ageText.isEmpty,
          description: _description.text,
          otherInfo: _other.text,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetFrame(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.persona == null
                ? l10n.personasEditorNewTitle
                : l10n.personasEditorEditTitle,
            style: EverloreTheme.serifDisplay(
              size: 22,
              color: EverloreTheme.parchment,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.persona == null
                ? l10n.personasEditorNewSubtitle
                : l10n.personasEditorEditSubtitle,
            style: EverloreTheme.ui(size: 13, color: EverloreTheme.ash),
          ),
          const SizedBox(height: 22),
          _PersonaField(
            controller: _name,
            label: l10n.playEditFieldName,
            hint: l10n.personasFieldNameHint,
            maxLength: 60,
            required: true,
            l10n: l10n,
          ),
          const SizedBox(height: 18),
          Text(
            l10n.personasFieldIdentityLabel,
            style: EverloreTheme.ui(
              size: 11,
              color: EverloreTheme.goldDim,
              weight: FontWeight.w700,
              spacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final g in _genderKeys)
                ChoiceChip(
                  label: Text(_genderLabel(l10n, g)),
                  selected: _gender == g,
                  onSelected: (_) => setState(() => _gender = g),
                  selectedColor: EverloreTheme.gold.withValues(alpha: 0.18),
                  backgroundColor: EverloreTheme.void3,
                  labelStyle: EverloreTheme.ui(
                    size: 12,
                    color: _gender == g
                        ? EverloreTheme.gold
                        : EverloreTheme.ash,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _PersonaField(
            controller: _age,
            label: l10n.personasFieldAgeLabel,
            hint: l10n.personasFieldAgeHint,
            keyboardType: TextInputType.number,
            optional: true,
            l10n: l10n,
          ),
          const SizedBox(height: 18),
          _PersonaField(
            controller: _description,
            label: l10n.personasFieldEssenceLabel,
            hint: l10n.personasFieldEssenceHint,
            helper: l10n.personasFieldEssenceHelper,
            maxLength: 500,
            maxLines: 3,
            optional: true,
            l10n: l10n,
          ),
          const SizedBox(height: 18),
          _PersonaField(
            controller: _other,
            label: l10n.personasFieldNotesLabel,
            hint: l10n.personasFieldNotesHint,
            helper: l10n.personasFieldNotesHelper,
            maxLength: 500,
            maxLines: 3,
            optional: true,
            l10n: l10n,
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: EverloreTheme.gold,
                foregroundColor: EverloreTheme.void0,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _saving ? l10n.personasEditorSaving : l10n.personasEditorSave,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonaField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? helper;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool required;
  final bool optional;
  final AppLocalizations l10n;

  const _PersonaField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.l10n,
    this.helper,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.required = false,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label.toUpperCase(),
                style: EverloreTheme.ui(
                  size: 11,
                  color: EverloreTheme.goldDim,
                  weight: FontWeight.w700,
                  spacing: 1.1,
                ),
              ),
              if (required) ...[
                const SizedBox(width: 6),
                Text(
                  l10n.personasFieldRequired,
                  style: EverloreTheme.ui(size: 10, color: EverloreTheme.ash),
                ),
              ] else if (optional) ...[
                const SizedBox(width: 6),
                Text(
                  l10n.personasFieldOptional,
                  style: EverloreTheme.ui(size: 10, color: EverloreTheme.ash),
                ),
              ],
              const Spacer(),
              if (maxLength != null)
                Text(
                  '${value.text.characters.length} / $maxLength',
                  style: EverloreTheme.ui(size: 11, color: EverloreTheme.ash),
                ),
            ],
          ),
          if (helper != null) ...[
            const SizedBox(height: 4),
            Text(
              helper!,
              style: EverloreTheme.ui(size: 12, color: EverloreTheme.ash),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLength: maxLength,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: EverloreTheme.ui(size: 14, color: EverloreTheme.parchment),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: EverloreTheme.ui(size: 14, color: EverloreTheme.ash),
              counterText: '',
              filled: true,
              fillColor: EverloreTheme.void3,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: maxLines > 1 ? 14 : 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.26),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: EverloreTheme.goldDim.withValues(alpha: 0.26),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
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
