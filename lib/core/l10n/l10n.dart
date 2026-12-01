import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/app_localizations_en.dart';
import 'app_language.dart';

export '../../l10n/gen/app_localizations.dart';

extension AppL10nContext on BuildContext {
  /// The app's own words in the running language. A tree with no localizations
  /// above it (a widget test that mounts a bare `MaterialApp`) reads English,
  /// the source language, instead of throwing.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEn();
}

String? _appL10nCode;
AppLocalizations? _appL10nValue;

/// The app's words for code with no BuildContext (cubits, notices built in
/// state). Follows the App language (`appLanguage.locale`), so English while
/// `kAppLanguageVisible` is false. Cached per language: no lookup per call.
///
/// Call it at the moment a string is emitted, never hold the result in a
/// field, so a language change shows on the next notice. [controller] is a
/// seam for tests.
AppLocalizations appL10n([AppLanguageController? controller]) {
  final code = (controller ?? appLanguage).locale.languageCode;
  final cached = _appL10nValue;
  if (cached != null && _appL10nCode == code) return cached;
  final next = lookupAppLocalizations(Locale(code));
  _appL10nCode = code;
  _appL10nValue = next;
  return next;
}
