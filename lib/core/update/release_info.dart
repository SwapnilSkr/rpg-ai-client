import 'package:equatable/equatable.dart';

/// What `GET /app/release` says about the Android build that is live. Words
/// and numbers only; whether Play will actually hand the update to this phone
/// is Play's answer, not this payload's.
class ReleaseInfo extends Equatable {
  final int latestBuild;
  final String latestVersion;

  /// Below this the app is blocked until it updates; 0 means no floor.
  final int minBuild;

  /// Up to three short player-facing lines.
  final List<String> notes;
  final String storeUrl;

  const ReleaseInfo({
    required this.latestBuild,
    required this.latestVersion,
    required this.minBuild,
    required this.notes,
    required this.storeUrl,
  });

  /// Null for anything that is not exactly the contract: a bad payload means
  /// no nudge, never a half-trusted one.
  static ReleaseInfo? tryParse(Object? json) {
    if (json is! Map) return null;
    final latest = json['latest_build'];
    final min = json['min_build'];
    final version = json['latest_version'];
    final notes = json['notes'];
    final store = json['store_url'];
    if (latest is! int || latest < 0) return null;
    if (min is! int || min < 0 || min > latest) return null;
    if (version is! String || version.isEmpty) return null;
    if (store is! String) return null;
    final uri = Uri.tryParse(store);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    if (notes is! List || notes.length > 3) return null;
    if (notes.any((n) => n is! String)) return null;
    return ReleaseInfo(
      latestBuild: latest,
      latestVersion: version,
      minBuild: min,
      notes: List<String>.unmodifiable(notes.cast<String>()),
      storeUrl: store,
    );
  }

  @override
  List<Object?> get props => [
    latestBuild,
    latestVersion,
    minBuild,
    notes,
    storeUrl,
  ];
}
