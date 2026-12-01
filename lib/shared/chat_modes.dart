import '../l10n/gen/app_localizations.dart';
import '../l10n/gen/app_localizations_en.dart';

final AppLocalizations _en = AppLocalizationsEn();

/// CHAT MODES — the player's per-conversation lever for HOW THE CHAT FLOWS
/// (pacing, intent, escalation). Orthogonal to template voice and the player's
/// narration tone. Mirrors everlore-server/src/utils/chat-modes.ts — keep keys
/// in sync. `Ardent` is the mature on-ramp (server-side gated).
class ChatMode {
  final String key;

  const ChatMode(this.key);

  /// English label (from the ARB). For UI, prefer [labelIn].
  String get label => labelIn(_en);

  /// English blurb (from the ARB). For UI, prefer [blurbIn].
  String get blurb => blurbIn(_en);

  /// Localized label in [l10n]'s language.
  String labelIn(AppLocalizations l10n) => switch (key) {
    'saga' => l10n.chatModeSagaLabel,
    'slow_burn' => l10n.chatModeSlowBurnLabel,
    'grounded' => l10n.chatModeGroundedLabel,
    'composed' => l10n.chatModeComposedLabel,
    'ardent' => l10n.chatModeArdentLabel,
    _ => l10n.chatModeFreePlayLabel,
  };

  /// Localized blurb in [l10n]'s language.
  String blurbIn(AppLocalizations l10n) => switch (key) {
    'saga' => l10n.chatModeSagaBlurb,
    'slow_burn' => l10n.chatModeSlowBurnBlurb,
    'grounded' => l10n.chatModeGroundedBlurb,
    'composed' => l10n.chatModeComposedBlurb,
    'ardent' => l10n.chatModeArdentBlurb,
    _ => l10n.chatModeFreePlayBlurb,
  };
}

const String kDefaultChatMode = 'free_play';

const List<ChatMode> kChatModes = [
  ChatMode('free_play'),
  ChatMode('saga'),
  ChatMode('slow_burn'),
  ChatMode('grounded'),
  ChatMode('composed'),
  ChatMode('ardent'),
];

String chatModeLabel(String key) => chatModeLabelIn(key, _en);

String chatModeLabelIn(String key, AppLocalizations l10n) {
  for (final m in kChatModes) {
    if (m.key == key) return m.labelIn(l10n);
  }
  return l10n.chatModeFreePlayLabel;
}

/// Reply length presets: (key, label). A conversation setting alongside mode.
final List<(String, String)> kMessageLengths = List.unmodifiable([
  ('short', _en.chatModeLengthShort),
  ('medium', _en.chatModeLengthMedium),
  ('long', _en.chatModeLengthLong),
]);

String messageLengthLabel(String key) => messageLengthLabelIn(key, _en);

String messageLengthLabelIn(String key, AppLocalizations l10n) => switch (key) {
  'short' => l10n.chatModeLengthShort,
  'long' => l10n.chatModeLengthLong,
  _ => l10n.chatModeLengthMedium,
};
