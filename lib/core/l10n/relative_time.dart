import '../../l10n/gen/app_localizations.dart';

/// Formats [dateTime] relative to [now] (defaults to `DateTime.now()`) using
/// localized short labels from [l10n].
///
/// Pure function: returns `''` when [dateTime] is null.
/// - [includeWeeks]: when true (default), durations strictly over 7 days use
///   weeks (`1w ago` at 8+ days); when false, all multi-day durations stay in
///   days (`8d ago`).
/// - [shortNow]: when false (default), sub-minute durations return "just now";
///   when true, they return "now".
String formatRelativeTime(
  AppLocalizations l10n,
  DateTime? dateTime, {
  DateTime? now,
  bool includeWeeks = true,
  bool shortNow = false,
}) {
  if (dateTime == null) return '';
  final diff = (now ?? DateTime.now()).difference(dateTime);
  if (includeWeeks && diff.inDays > 7) {
    return l10n.relativeTimeWeeksAgo(diff.inDays ~/ 7);
  }
  if (diff.inDays > 0) {
    return l10n.relativeTimeDaysAgo(diff.inDays);
  }
  if (diff.inHours > 0) {
    return l10n.relativeTimeHoursAgo(diff.inHours);
  }
  if (diff.inMinutes > 0) {
    return l10n.relativeTimeMinutesAgo(diff.inMinutes);
  }
  return shortNow ? l10n.relativeTimeNow : l10n.relativeTimeJustNow;
}
