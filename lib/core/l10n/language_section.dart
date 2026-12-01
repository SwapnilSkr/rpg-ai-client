import 'package:flutter/material.dart';

import '../../app/theme/nexus_theme.dart';
import '../../shared/story_language.dart';
import '../../shared/widgets/everlore_sheet.dart';
import '../../shared/widgets/settings_group.dart';
import '../auth/auth_service.dart';
import '../network/api_client.dart';
import 'app_language.dart';
import 'l10n.dart';

/// What the Story language row needs from the account.
class StoryLanguageChoice {
  final String code;
  final List<StoryLanguage> options;
  const StoryLanguageChoice({required this.code, required this.options});
}

/// Reads and writes the account's Story language (`users.preferences.
/// reply_language`). The list is the server's `reply_languages`, so the app
/// never holds a list of its own; an empty list hides the row.
///
/// The one existing Story language write is per save
/// (`ChronicleRepository.updateSettings`, `PATCH /instances/:id/settings`);
/// there is no account-level call yet, so this default reads and writes the
/// account through `/auth/me` and `/auth/preferences`, which the server has to
/// accept (see the al-1a report).
abstract class StoryLanguageGateway {
  Future<StoryLanguageChoice?> load();
  Future<void> save(String code);
}

class AccountStoryLanguageGateway implements StoryLanguageGateway {
  const AccountStoryLanguageGateway();

  @override
  Future<StoryLanguageChoice?> load() async {
    final me = await ApiClient.get('/auth/me');
    if (me is! Map) return null;
    final options = StoryLanguage.parseList(me['reply_languages']);
    if (options.isEmpty) return null;
    final prefs = me['preferences'];
    final raw = prefs is Map ? prefs['reply_language'] : null;
    final code = raw is String && raw.trim().isNotEmpty
        ? raw.trim().toLowerCase()
        : options.first.code;
    return StoryLanguageChoice(code: code, options: options);
  }

  @override
  Future<void> save(String code) async {
    await AuthService.updatePreferences({'reply_language': code});
  }
}

/// Profile → Language: App language and Story language, one row each. Only
/// built while [kAppLanguageVisible] is on (the caller decides).
class LanguageSection extends StatefulWidget {
  const LanguageSection({
    super.key,
    this.controller,
    this.gateway = const AccountStoryLanguageGateway(),
  });

  /// Seams for tests; production uses the shared [appLanguage] and the
  /// account.
  final AppLanguageController? controller;
  final StoryLanguageGateway gateway;

  @override
  State<LanguageSection> createState() => _LanguageSectionState();
}

class _LanguageSectionState extends State<LanguageSection> {
  StoryLanguageChoice? _story;
  bool _savingStory = false;

  AppLanguageController get _app => widget.controller ?? appLanguage;

  @override
  void initState() {
    super.initState();
    _app.addListener(_changed);
    _loadStory();
  }

  @override
  void dispose() {
    _app.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _loadStory() async {
    try {
      final choice = await widget.gateway.load();
      if (!mounted) return;
      setState(() => _story = choice);
    } catch (_) {
      // The row stays hidden; the next open reads again.
    }
  }

  Future<void> _pickApp() async {
    final code = await _pick(
      title: context.l10n.appLanguageLabel,
      current: _app.value,
      options: [
        for (final c in kAppLanguageCodes)
          (code: c, label: kAppLanguageNames[c]!),
      ],
    );
    if (code != null) await _app.set(code);
  }

  Future<void> _pickStory() async {
    final story = _story;
    if (story == null || _savingStory) return;
    final code = await _pick(
      title: context.l10n.storyLanguageLabel,
      current: story.code,
      options: [for (final o in story.options) (code: o.code, label: o.label)],
    );
    if (code == null || code == story.code || !mounted) return;
    setState(() {
      _story = StoryLanguageChoice(code: code, options: story.options);
      _savingStory = true;
    });
    try {
      await widget.gateway.save(code);
    } catch (_) {
      // Back to what the account still holds.
      if (mounted) setState(() => _story = story);
    }
    if (mounted) setState(() => _savingStory = false);
  }

  Future<String?> _pick({
    required String title,
    required String current,
    required List<({String code, String label})> options,
  }) {
    return showEverloreSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetGrabHandle(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  title,
                  style: EverloreTheme.ui(
                    size: 16,
                    weight: FontWeight.w700,
                    color: EverloreTheme.parchment,
                  ),
                ),
              ),
              SettingsGroup(
                children: [
                  for (final o in options)
                    SettingsNavRow(
                      icon: o.code == current
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      label: o.label,
                      onTap: () => Navigator.of(ctx).pop(o.code),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final story = _story;
    String? storyName;
    if (story != null) {
      for (final o in story.options) {
        if (o.code == story.code) storyName = o.label;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionLabel(context.l10n.languageSectionTitle),
        SettingsGroup(
          children: [
            SettingsNavRow(
              icon: Icons.translate_rounded,
              label: context.l10n.appLanguageLabel,
              detail: kAppLanguageNames[_app.value],
              onTap: _pickApp,
            ),
            if (story != null)
              SettingsNavRow(
                icon: Icons.menu_book_outlined,
                label: context.l10n.storyLanguageLabel,
                detail: storyName,
                busy: _savingStory,
                onTap: _pickStory,
              ),
          ],
        ),
      ],
    );
  }
}
