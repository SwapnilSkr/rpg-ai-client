import '../../../../l10n/gen/app_localizations.dart';
import '../../../../l10n/gen/app_localizations_en.dart';
import '../../models/keepsake_item.dart';

// Shared wording and routing for a Keepsake, so the feed, grid and viewer
// describe the same piece the same way.

final AppLocalizations _defaultL10n = AppLocalizationsEn();

String formatRelativeTime(
  DateTime dateTime, {
  AppLocalizations? l10n,
  DateTime? now,
}) {
  final t = l10n ?? _defaultL10n;
  final diff = (now ?? DateTime.now()).difference(dateTime);
  if (diff.inSeconds < 60) return t.relativeTimeJustNow;
  if (diff.inMinutes < 60) return t.relativeTimeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return t.relativeTimeHoursAgo(diff.inHours);
  if (diff.inDays == 1) return t.relativeTimeYesterday;
  if (diff.inDays < 7) return t.relativeTimeDaysAgo(diff.inDays);
  if (diff.inDays < 30) return t.relativeTimeWeeksAgo((diff.inDays / 7).floor());
  return t.relativeTimeMonthsAgo((diff.inDays / 30).floor());
}

String formatDuration(int? durationMs) {
  if (durationMs == null || durationMs <= 0) return '';
  final seconds = (durationMs / 1000).round();
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// A piece whose world was deleted still shows, under a title that says so.
String keepsakeWorldTitle(KeepsakeWorld? world, {AppLocalizations? l10n}) {
  final t = l10n ?? _defaultL10n;
  if (world == null) return t.keepsakesStoryNoLongerHere;
  return world.title.isNotEmpty ? world.title : t.keepsakesStoryFallback;
}

/// The play route that lands on the turn this piece came from, or null when
/// the piece has no save to return to.
String? keepsakeMomentRoute(KeepsakeItem item) {
  final instanceId = item.instanceId;
  if (instanceId == null || instanceId.isEmpty) return null;

  final eventId = item.eventId;
  return (eventId != null && eventId.isNotEmpty)
      ? '/play/$instanceId?event=$eventId'
      : '/play/$instanceId';
}
