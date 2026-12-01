import 'package:flutter/foundation.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// One "what pulls you in" tile: a plain-words taste that stands for one or
/// more narrative styles. The player sees the translated label; the id and
/// style keys are what the server and the recommender read.
class InterestTile {
  final String id;
  final List<String> styleKeys;
  final String asset;

  const InterestTile(this.id, this.styleKeys)
    : asset = 'assets/onboarding/interests/$id.webp';

  /// Translated label for [l10n].
  String labelFor(AppLocalizations l10n) => interestTileLabel(id, l10n);

  /// English label from the ARB.
  String get label => interestTileLabel(id, _en);
}

/// The single mapping from tile [id] to its translated label.
String interestTileLabel(String id, AppLocalizations l10n) => switch (id) {
  'epic' => l10n.onboardingInterestEpic,
  'battle' => l10n.onboardingInterestBattle,
  'romance' => l10n.onboardingInterestRomance,
  'flirty' => l10n.onboardingInterestFlirty,
  'darkrom' => l10n.onboardingInterestDarkrom,
  'noir' => l10n.onboardingInterestNoir,
  'cyber' => l10n.onboardingInterestCyber,
  'academia' => l10n.onboardingInterestAcademia,
  'horror' => l10n.onboardingInterestHorror,
  'everyday' => l10n.onboardingInterestEveryday,
  'comedy' => l10n.onboardingInterestComedy,
  'cozy' => l10n.onboardingInterestCozy,
  _ => id,
};

/// In display order. Together they cover every real style key in
/// `lib/shared/narrative_styles.dart` exactly once (asserted in a test).
const List<InterestTile> kInterestTiles = [
  InterestTile('epic', ['epic_fantasy']),
  InterestTile('battle', ['shonen', 'litrpg', 'anime']),
  InterestTile('romance', ['regency', 'kdrama']),
  InterestTile('flirty', ['flirty', 'tsundere']),
  InterestTile('darkrom', ['dark_romance', 'yandere']),
  InterestTile('noir', ['noir']),
  InterestTile('cyber', ['cyberpunk']),
  InterestTile('academia', ['dark_academia']),
  InterestTile('horror', ['horror', 'grimdark']),
  InterestTile('everyday', ['slice_of_life', 'modern_casual']),
  InterestTile('comedy', ['romcom', 'chaotic_comedy']),
  InterestTile('cozy', ['cozy_comfort', 'whimsical']),
];

enum InterestToggle { added, removed, atLimit }

/// What the player has picked so far, at most [max].
class InterestPicks extends ChangeNotifier {
  static const int max = 5;

  final List<String> _picked = [];

  /// Tile ids, in the order they were tapped.
  List<String> get picked => List.unmodifiable(_picked);
  int get count => _picked.length;
  bool isPicked(String id) => _picked.contains(id);

  /// The style keys of the picked tiles: tile order, each key once.
  List<String> get styleKeys {
    final keys = <String>[];
    for (final tile in kInterestTiles) {
      if (!_picked.contains(tile.id)) continue;
      for (final k in tile.styleKeys) {
        if (!keys.contains(k)) keys.add(k);
      }
    }
    return keys;
  }

  /// A sixth add changes nothing and says so.
  InterestToggle toggle(String id) {
    if (_picked.remove(id)) {
      notifyListeners();
      return InterestToggle.removed;
    }
    if (_picked.length >= max) return InterestToggle.atLimit;
    _picked.add(id);
    notifyListeners();
    return InterestToggle.added;
  }
}

/// How many tiles a stored list of style keys stands for (a tile counts when
/// any of its keys is stored). Used for telemetry when the step ran in an
/// earlier session.
int interestTilesFor(Iterable<String> styleKeys) {
  final keys = styleKeys.toSet();
  return kInterestTiles.where((t) => t.styleKeys.any(keys.contains)).length;
}
