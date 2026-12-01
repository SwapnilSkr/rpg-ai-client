import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/app_localizations_en.dart';

export '../../l10n/gen/app_localizations.dart';

extension AppL10nContext on BuildContext {
  /// The app's own words in the running language. A tree with no localizations
  /// above it (a widget test that mounts a bare `MaterialApp`) reads English,
  /// the source language, instead of throwing.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEn();
}
