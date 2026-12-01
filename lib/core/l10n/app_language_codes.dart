/// The languages the app can be shown in, source language first.
const List<String> kAppLanguageCodes = ['en', 'pt', 'es'];

/// The language the app falls back to, and the one every string is written in.
const String kDefaultAppLanguage = 'en';

/// What a player sees in the picker: each language in its own words, never
/// translated, so someone lost in the wrong one can still find theirs.
const Map<String, String> kAppLanguageNames = {
  'en': 'English',
  'pt': 'Português',
  'es': 'Español',
};
