import '../l10n/gen/app_localizations.dart';
import '../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// Narrative VOICE / STYLE presets — mirrors the server registry in
/// everlore-server/src/utils/narrative-styles.ts. The `key` is what gets sent
/// to the backend; the label/blurb are for the picker UI. Keep keys in sync.
class NarrativeStyle {
  final String key;

  /// Genre family this style belongs to (see [kStyleFamilies]). `null` only for
  /// `default` (neutral — not a genre, excluded from interests).
  final String? familyKey;

  const NarrativeStyle(this.key, {this.familyKey});

  /// English label (from the ARB). For UI, prefer [labelIn].
  String get label => labelIn(_en);

  /// English blurb (from the ARB). For UI, prefer [blurbIn].
  String get blurb => blurbIn(_en);

  /// Localized label in [l10n]'s language.
  String labelIn(AppLocalizations l10n) => _styleLabel(key, l10n);

  /// Localized blurb in [l10n]'s language.
  String blurbIn(AppLocalizations l10n) => _styleBlurb(key, l10n);
}

/// A genre family — a SHARED grouping of narrative styles. Single source of
/// truth, consumed by three places:
///  • the interests onboarding picker (section headers),
///  • the discovery recommender (same-family = partial match),
///  • (future) Option-A voice accents (an accent must be family-compatible).
/// Mirror this grouping into narrative-styles.ts only when backend ranking
/// (discovery Phase 2) needs it.
class StyleFamily {
  final String key;
  const StyleFamily(this.key);

  /// English label (from the ARB). For UI, prefer [labelIn].
  String get label => labelIn(_en);

  /// Localized label in [l10n]'s language.
  String labelIn(AppLocalizations l10n) => switch (key) {
    'modern_everyday' => l10n.styleFamilyModernEveryday,
    'epic_adventure' => l10n.styleFamilyEpicAdventure,
    'atmospheric_dark' => l10n.styleFamilyAtmosphericDark,
    'romance_charged' => l10n.styleFamilyRomanceCharged,
    'cozy_playful' => l10n.styleFamilyCozyPlayful,
    _ => key,
  };
}

const StyleFamily famModern = StyleFamily('modern_everyday');
const StyleFamily famEpic = StyleFamily('epic_adventure');
const StyleFamily famDark = StyleFamily('atmospheric_dark');
const StyleFamily famRomance = StyleFamily('romance_charged');
const StyleFamily famCozy = StyleFamily('cozy_playful');

/// Ordered for display.
const List<StyleFamily> kStyleFamilies = [
  famModern,
  famEpic,
  famDark,
  famRomance,
  famCozy,
];

const List<NarrativeStyle> kNarrativeStyles = [
  NarrativeStyle(''),
  NarrativeStyle('modern_casual', familyKey: 'modern_everyday'),
  NarrativeStyle('anime', familyKey: 'cozy_playful'),
  NarrativeStyle('tsundere', familyKey: 'romance_charged'),
  NarrativeStyle('romcom', familyKey: 'modern_everyday'),
  NarrativeStyle('flirty', familyKey: 'romance_charged'),
  NarrativeStyle('noir', familyKey: 'atmospheric_dark'),
  NarrativeStyle('slice_of_life', familyKey: 'modern_everyday'),
  NarrativeStyle('whimsical', familyKey: 'cozy_playful'),
  NarrativeStyle('epic_fantasy', familyKey: 'epic_adventure'),
  NarrativeStyle('grimdark', familyKey: 'atmospheric_dark'),
  NarrativeStyle('yandere', familyKey: 'romance_charged'),
  NarrativeStyle('dark_romance', familyKey: 'romance_charged'),
  NarrativeStyle('shonen', familyKey: 'epic_adventure'),
  NarrativeStyle('cyberpunk', familyKey: 'atmospheric_dark'),
  NarrativeStyle('kdrama', familyKey: 'modern_everyday'),
  NarrativeStyle('cozy_comfort', familyKey: 'cozy_playful'),
  NarrativeStyle('dark_academia', familyKey: 'atmospheric_dark'),
  NarrativeStyle('regency', familyKey: 'romance_charged'),
  NarrativeStyle('horror', familyKey: 'atmospheric_dark'),
  NarrativeStyle('litrpg', familyKey: 'epic_adventure'),
  NarrativeStyle('chaotic_comedy', familyKey: 'cozy_playful'),
];

String _styleLabel(String key, AppLocalizations l10n) => switch (key) {
  'modern_casual' => l10n.styleModernCasualLabel,
  'anime' => l10n.styleAnimeLabel,
  'tsundere' => l10n.styleTsundereLabel,
  'romcom' => l10n.styleRomcomLabel,
  'flirty' => l10n.styleFlirtyLabel,
  'noir' => l10n.styleNoirLabel,
  'slice_of_life' => l10n.styleSliceOfLifeLabel,
  'whimsical' => l10n.styleWhimsicalLabel,
  'epic_fantasy' => l10n.styleEpicFantasyLabel,
  'grimdark' => l10n.styleGrimdarkLabel,
  'yandere' => l10n.styleYandereLabel,
  'dark_romance' => l10n.styleDarkRomanceLabel,
  'shonen' => l10n.styleShonenLabel,
  'cyberpunk' => l10n.styleCyberpunkLabel,
  'kdrama' => l10n.styleKdramaLabel,
  'cozy_comfort' => l10n.styleCozyComfortLabel,
  'dark_academia' => l10n.styleDarkAcademiaLabel,
  'regency' => l10n.styleRegencyLabel,
  'horror' => l10n.styleHorrorLabel,
  'litrpg' => l10n.styleLitrpgLabel,
  'chaotic_comedy' => l10n.styleChaoticComedyLabel,
  _ => l10n.styleDefaultLabel,
};

String _styleBlurb(String key, AppLocalizations l10n) => switch (key) {
  'modern_casual' => l10n.styleModernCasualBlurb,
  'anime' => l10n.styleAnimeBlurb,
  'tsundere' => l10n.styleTsundereBlurb,
  'romcom' => l10n.styleRomcomBlurb,
  'flirty' => l10n.styleFlirtyBlurb,
  'noir' => l10n.styleNoirBlurb,
  'slice_of_life' => l10n.styleSliceOfLifeBlurb,
  'whimsical' => l10n.styleWhimsicalBlurb,
  'epic_fantasy' => l10n.styleEpicFantasyBlurb,
  'grimdark' => l10n.styleGrimdarkBlurb,
  'yandere' => l10n.styleYandereBlurb,
  'dark_romance' => l10n.styleDarkRomanceBlurb,
  'shonen' => l10n.styleShonenBlurb,
  'cyberpunk' => l10n.styleCyberpunkBlurb,
  'kdrama' => l10n.styleKdramaBlurb,
  'cozy_comfort' => l10n.styleCozyComfortBlurb,
  'dark_academia' => l10n.styleDarkAcademiaBlurb,
  'regency' => l10n.styleRegencyBlurb,
  'horror' => l10n.styleHorrorBlurb,
  'litrpg' => l10n.styleLitrpgBlurb,
  'chaotic_comedy' => l10n.styleChaoticComedyBlurb,
  _ => l10n.styleDefaultBlurb,
};

String narrativeStyleLabel(String key) => narrativeStyleLabelIn(key, _en);

String narrativeStyleLabelIn(String key, AppLocalizations l10n) =>
    _styleLabel(key, l10n);

/// The interest-eligible styles (everything with a family — i.e. excludes
/// `default`). This is the vocabulary the interests picker offers.
List<NarrativeStyle> get kInterestStyles =>
    kNarrativeStyles.where((s) => s.familyKey != null).toList();

/// Styles in a given family, in registry order.
List<NarrativeStyle> stylesInFamily(String familyKey) =>
    kNarrativeStyles.where((s) => s.familyKey == familyKey).toList();

/// The family key for a style key (null for default / unknown).
String? familyOfStyle(String styleKey) {
  for (final s in kNarrativeStyles) {
    if (s.key == styleKey) return s.familyKey;
  }
  return null;
}

/// Whether two style keys share a family — the recommender's "same-family =
/// partial match" signal, and (future) Option-A accent compatibility.
bool sameStyleFamily(String a, String b) {
  final fa = familyOfStyle(a);
  return fa != null && fa == familyOfStyle(b);
}
