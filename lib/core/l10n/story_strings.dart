import 'dart:ui';

import '../../l10n/gen/app_localizations.dart';
import 'app_language.dart';

/// The app's words in a **story's** language, which is not always the App
/// language: a Portuguese app can hold an English story. Anything the app puts
/// into a story (a drafted line in the message box) is read from here, never
/// from `context.l10n`. A code the app has no file for gets English, the source
/// language, so a story in some other language is never sent a half-translation.
AppLocalizations storyStrings(String? storyCode) {
  final base = (storyCode ?? '')
      .toLowerCase()
      .split(RegExp('[-_]'))
      .first
      .trim();
  final code = kAppLanguageCodes.contains(base) ? base : kDefaultAppLanguage;
  return lookupAppLocalizations(Locale(code));
}

/// The three lines a bond action drafts into the message box.
enum BondDraft { approach, checkIn, seekOut }

/// A bond action's draft for [name], in the language of the story it is sent
/// into (`reply_language`), keeping the `*action*` form and trailing space.
String bondDraft(BondDraft kind, String name, {required String? storyCode}) {
  final story = storyStrings(storyCode);
  switch (kind) {
    case BondDraft.approach:
      return story.bondDraftApproach(name);
    case BondDraft.checkIn:
      return story.bondDraftCheckIn(name);
    case BondDraft.seekOut:
      return story.bondDraftSeekOut(name);
  }
}
