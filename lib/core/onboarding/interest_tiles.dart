import 'package:flutter/foundation.dart';

/// One "what pulls you in" tile: a plain-words taste that stands for one or
/// more narrative styles. The player sees the label; the styles are what the
/// server and the recommender read.
class InterestTile {
  final String id;
  final String label;
  final List<String> styleKeys;
  final String asset;

  const InterestTile(this.id, this.label, this.styleKeys)
    : asset = 'assets/onboarding/interests/$id.webp';
}

/// In display order. Together they cover every real style key in
/// `lib/shared/narrative_styles.dart` exactly once (asserted in a test).
const List<InterestTile> kInterestTiles = [
  InterestTile('epic', 'Epic fantasy', ['epic_fantasy']),
  InterestTile('battle', 'Anime & battles', ['shonen', 'litrpg', 'anime']),
  InterestTile('romance', 'Slow-burn romance', ['regency', 'kdrama']),
  InterestTile('flirty', 'Flirty & teasing', ['flirty', 'tsundere']),
  InterestTile('darkrom', 'Dark romance', ['dark_romance', 'yandere']),
  InterestTile('noir', 'Mystery & noir', ['noir']),
  InterestTile('cyber', 'Cyberpunk', ['cyberpunk']),
  InterestTile('academia', 'Dark academia', ['dark_academia']),
  InterestTile('horror', 'Horror', ['horror', 'grimdark']),
  InterestTile('everyday', 'Everyday life', ['slice_of_life', 'modern_casual']),
  InterestTile('comedy', 'Comedy', ['romcom', 'chaotic_comedy']),
  InterestTile('cozy', 'Cozy & whimsical', ['cozy_comfort', 'whimsical']),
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
