import 'dart:ui' as ui;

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

const Map<String, StoryLanguageOfferText> _offerTexts = {
  'pt': StoryLanguageOfferText(
    question: 'Prefere jogar em português?',
    accept: 'Sim',
    decline: 'Agora não',
  ),
  'es': StoryLanguageOfferText(
    question: '¿Prefieres jugar en español?',
    accept: 'Sí',
    decline: 'Ahora no',
  ),
};

/// The offer's wording for [code], or null: a language with no text here is
/// never offered.
StoryLanguageOfferText? storyLanguageOfferText(String code) =>
    _offerTexts[code];

/// The phone's first language code, lowercase, or empty when it reports none.
/// The one reading for the app-language default; the story offers keep their
/// own copies in the play and group cubits.
String devicePrimaryLanguage([List<ui.Locale>? locales]) {
  final list = locales ?? ui.PlatformDispatcher.instance.locales;
  return list.isEmpty ? '' : list.first.languageCode.toLowerCase();
}
