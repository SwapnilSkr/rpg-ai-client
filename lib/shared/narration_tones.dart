import '../l10n/gen/app_localizations.dart';
import '../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// Player-selected narration register for an individual story. It controls
/// wording and literary density only; world genre, canon, and Scene Mode remain
/// separate. Mirrors `everlore-server/src/utils/narration-tones.ts`.
class NarrationTone {
  final String key;

  const NarrationTone(this.key);

  /// English label (from the ARB). For UI, prefer [labelIn].
  String get label => labelIn(_en);

  /// English blurb (from the ARB). For UI, prefer [blurbIn].
  String get blurb => blurbIn(_en);

  /// Localized label in [l10n]'s language.
  String labelIn(AppLocalizations l10n) => switch (key) {
    'cinematic' => l10n.toneCinematicLabel,
    'literary' => l10n.toneLiteraryLabel,
    'tense' => l10n.toneTenseLabel,
    'warm' => l10n.toneWarmLabel,
    'wry' => l10n.toneWryLabel,
    'formal_period' => l10n.toneFormalPeriodLabel,
    _ => l10n.toneModernLabel,
  };

  /// Localized blurb in [l10n]'s language.
  String blurbIn(AppLocalizations l10n) => switch (key) {
    'cinematic' => l10n.toneCinematicBlurb,
    'literary' => l10n.toneLiteraryBlurb,
    'tense' => l10n.toneTenseBlurb,
    'warm' => l10n.toneWarmBlurb,
    'wry' => l10n.toneWryBlurb,
    'formal_period' => l10n.toneFormalPeriodBlurb,
    _ => l10n.toneModernBlurb,
  };
}

const String kDefaultNarrationTone = 'modern';

const List<NarrationTone> kNarrationTones = [
  NarrationTone('modern'),
  NarrationTone('cinematic'),
  NarrationTone('literary'),
  NarrationTone('tense'),
  NarrationTone('warm'),
  NarrationTone('wry'),
  NarrationTone('formal_period'),
];

String narrationToneLabel(String key) => narrationToneLabelIn(key, _en);

String narrationToneLabelIn(String key, AppLocalizations l10n) {
  for (final tone in kNarrationTones) {
    if (tone.key == key) return tone.labelIn(l10n);
  }
  return kNarrationTones.first.labelIn(l10n);
}
