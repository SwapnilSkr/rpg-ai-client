import 'dart:ui' show Locale;

import '../../../core/l10n/app_language_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/story_language.dart';

/// The group chat's offer wording for [code] ("chat", where a solo story says
/// "play"), or null: [kDefaultAppLanguage] and any code outside
/// [kAppLanguageCodes] are never offered.
StoryLanguageOfferText? groupLanguageOfferText(String code) {
  if (code == kDefaultAppLanguage || !kAppLanguageCodes.contains(code)) {
    return null;
  }
  final l10n = lookupAppLocalizations(Locale(code));
  return StoryLanguageOfferText(
    question: l10n.groupLanguageOfferQuestion,
    accept: l10n.storyLanguageOfferAccept,
    decline: l10n.storyLanguageOfferDecline,
  );
}
