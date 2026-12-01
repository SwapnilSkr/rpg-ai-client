import 'dart:ui' as ui;

import '../core/l10n/app_language_codes.dart';
import '../l10n/gen/app_localizations.dart';

/// A language the server can write a story in, as it lists them.
class StoryLanguage {
  final String code;
  final String label;

  const StoryLanguage({required this.code, required this.label});

  /// Null for anything that is not a usable row; a bad row never breaks the
  /// rest of the list.
  static StoryLanguage? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final code = raw['code'];
    final label = raw['label'];
    if (code is! String || label is! String) return null;
    final c = code.trim().toLowerCase();
    final l = label.trim();
    if (c.isEmpty || l.isEmpty) return null;
    return StoryLanguage(code: c, label: l);
  }

  /// An absent or malformed list is an empty one (an older server).
  static List<StoryLanguage> parseList(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final row in raw)
        if (tryParse(row) case final lang?) lang,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is StoryLanguage && other.code == code && other.label == label;

  @override
  int get hashCode => Object.hash(code, label);
}

/// The one quiet line offered in a phone's own language, and its two answers.
class StoryLanguageOfferText {
  final String question;
  final String accept;
  final String decline;

  const StoryLanguageOfferText({
    required this.question,
    required this.accept,
    required this.decline,
  });
}

/// The offer's wording for [code], or null: [kDefaultAppLanguage] and any code
/// outside [kAppLanguageCodes] are never offered.
StoryLanguageOfferText? storyLanguageOfferText(String code) {
  if (code == kDefaultAppLanguage || !kAppLanguageCodes.contains(code)) {
    return null;
  }
  final l10n = lookupAppLocalizations(ui.Locale(code));
  return StoryLanguageOfferText(
    question: l10n.storyLanguageOfferQuestion,
    accept: l10n.storyLanguageOfferAccept,
    decline: l10n.storyLanguageOfferDecline,
  );
}

/// The phone's first language code, lowercase, or empty when it reports none.
/// The one reading for the app-language default; the story offers keep their
/// own copies in the play and group cubits.
String devicePrimaryLanguage([List<ui.Locale>? locales]) {
  final list = locales ?? ui.PlatformDispatcher.instance.locales;
  return list.isEmpty ? '' : list.first.languageCode.toLowerCase();
}
