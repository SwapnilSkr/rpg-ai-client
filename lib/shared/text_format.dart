/// Player-facing text helpers.
///
/// Data written by creators (and by the world autofill) arrives as machine
/// tokens — `royal_palace`, `court_intrigue`. Rendering those raw shows the
/// player the shape of the database instead of the shape of the world.
library;

import '../l10n/gen/app_localizations.dart';
import '../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// `royal_palace` → `Royal palace`. Leaves prose that is already written for
/// a reader untouched.
String humanizeTag(String raw) {
  final cleaned = raw.trim().replaceAll(RegExp(r'[_\-]+'), ' ');
  if (cleaned.isEmpty) return '';
  final collapsed = cleaned.replaceAll(RegExp(r'\s+'), ' ');
  // Something already capitalised and spaced is a human phrase; keep it.
  if (raw.trim() == collapsed && collapsed[0] == collapsed[0].toUpperCase()) {
    return collapsed;
  }
  return collapsed[0].toUpperCase() + collapsed.substring(1);
}

/// The badge under a story turn for its scene tag. English reads exactly as
/// [humanizeTag] did ("Dialogue"); an unknown tag still falls back to it.
String sceneTagLabel(String tag, AppLocalizations l10n) =>
    switch (tag.trim().toLowerCase()) {
      'dialogue' => l10n.sceneTagDialogue,
      'combat' => l10n.sceneTagCombat,
      'romantic' => l10n.sceneTagRomantic,
      'intimate' => l10n.sceneTagIntimate,
      'exploration' => l10n.sceneTagExploration,
      'existential' => l10n.sceneTagExistential,
      'cosmic' => l10n.sceneTagCosmic,
      'mundane' => l10n.sceneTagMundane,
      _ => humanizeTag(tag),
    };

/// The span after "TIME PASSES —". The server sends one of four fixed English
/// labels (`TIME_ADVANCE_LABELS` in the generation worker); those are shown in
/// the player's language. Anything else (an older or narrated label) is shown
/// as sent, so English reads exactly as before.
String timeAdvanceLabel(String label, AppLocalizations l10n) =>
    switch (label) {
      'several hours' => l10n.timeAdvanceHours,
      'a day' => l10n.timeAdvanceDay,
      'several days' => l10n.timeAdvanceDays,
      'a season' => l10n.timeAdvanceSeason,
      _ => label,
    };

/// `3 → "3 echoes"`, `1 → "1 echo"`. Counts reach the player constantly —
/// realm cards, turn tallies, pending-decision nudges — and "1 echoes" reads
/// like a database row, not a story.
///
/// Pass [plural] for words English does not pluralise with a bare `s`
/// (`story` → `stories`).
String countLabel(int n, String singular, {String? plural}) {
  final word = n == 1 ? singular : (plural ?? '${singular}s');
  return '$n $word';
}

/// Player-facing name for a turn that has nothing more specific to show.
///
/// The narrator tags every turn with a scene mode — one of a small internal
/// set (`dialogue`, `combat`, `intimate`, …). The Chronicle's almanac and
/// location journal fall back to that tag whenever a turn has no milestone,
/// no travel and no clock reading, so a young story listed itself as
/// "Dialogue / Dialogue / Dialogue": how each turn was filed, not what
/// happened in it. Say it the way the world would instead.
String sceneMomentLabel(
  String? sceneTag,
  String type, {
  AppLocalizations? l10n,
}) {
  final t = l10n ?? _en;
  final raw = (sceneTag != null && sceneTag.isNotEmpty) ? sceneTag : type;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return t.sceneMomentFallback;
  return switch (trimmed.toLowerCase()) {
    'dialogue' => t.sceneMomentDialogue,
    'combat' => t.sceneMomentCombat,
    'romantic' => t.sceneMomentRomantic,
    'intimate' => t.sceneMomentIntimate,
    'exploration' => t.sceneMomentExploration,
    'existential' => t.sceneMomentExistential,
    'cosmic' => t.sceneMomentCosmic,
    'mundane' => t.sceneMomentMundane,
    _ => humanizeTag(raw),
  };
}

/// A stat name for the stat bars. An English key (`peace and quiet`) gets
/// every word capitalised; a name that arrived translated is already written
/// in its language's casing (`Paz y tranquilidad`), so only its first letter
/// is raised.
String statDisplayName(String name, {required bool translated}) {
  if (translated) {
    if (name.isEmpty) return name;
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }
  return name
      .split(' ')
      .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
      .join(' ');
}
