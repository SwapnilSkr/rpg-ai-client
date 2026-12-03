import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../network/api_client.dart';

/// Test seam: the words [serverErrorText] and friends read, in place of the
/// app's running language. Null outside tests.
@visibleForTesting
AppLocalizations? errorL10nOverride;

AppLocalizations get _l10n => errorL10nOverride ?? appL10n();

/// The words the error helpers use right now (the running language, or the
/// test override).
AppLocalizations errorL10n() => _l10n;

/// True while the app speaks English, the language the server writes its
/// errors in. Only then may a server's text reach the player.
bool get appSpeaksEnglish => _l10n.localeName.startsWith('en');

/// The app's own copy for a server refusal [code], or null when the code is
/// null or unknown. A pt/es app shows this instead of the server's English.
String? playerErrorText(String? code, AppLocalizations l10n) {
  switch (code) {
    case 'story_busy':
    case 'CONFLICT':
    case 'GENERATION_IN_PROGRESS':
    case 'guest_transfer_pending':
      return l10n.errorStoryBusy;
    case 'try_shortly':
    case 'RATE_LIMITED':
      return l10n.errorTryShortly;
    case 'voices_resting':
      return l10n.errorVoicesResting;
    case 'painter_resting':
      return l10n.errorPainterResting;
    case 'world_limit':
      return l10n.errorWorldLimit;
    case 'group_needs_faces':
      return l10n.errorGroupNeedsFaces;
    case 'group_lines_refused':
      return l10n.errorGroupLinesRefused;
    case 'names_must_differ':
      return l10n.errorNamesMustDiffer;
    case 'world_changed':
      return l10n.errorWorldChanged;
    case 'image_invalid':
      return l10n.errorImageInvalid;
    case 'report_needs_detail':
      return l10n.errorReportNeedsDetail;
    case 'report_too_long':
      return l10n.errorReportTooLong;
    case 'action_length':
      return l10n.errorActionLength;
    case 'line_quiet':
      return l10n.errorLineQuiet;
    case 'moment_unseen':
      return l10n.errorMomentUnseen;
    case 'line_minor':
      return l10n.errorLineMinor;
    case 'line_family':
      return l10n.errorLineFamily;
    case 'picture_minor':
      return l10n.errorPictureMinor;
    case 'picture_family':
      return l10n.errorPictureFamily;
    case 'purchase_other_account':
      return l10n.errorPurchaseOtherAccount;
    case 'UNAUTHENTICATED':
      return l10n.errorSessionExpired;
    case 'ACCOUNT_BANNED':
      return l10n.errorAccountBlocked;
    case 'sign_in_required':
    case 'SIGN_IN_REQUIRED':
    case 'guest_session_required':
      return l10n.errorSignInToContinue;
    case 'age_confirmation_required':
      return l10n.errorConfirmAge;
    case 'code_invalid':
      return l10n.errorCodeInvalid;
    case 'code_locked':
      return l10n.errorCodeLocked;
    case 'code_expired':
      return l10n.errorCodeExpired;
    case 'verify_limited':
      return l10n.errorVerifyLimited;
    case 'send_limited':
      return l10n.errorSendLimited;
    case 'phone_invalid':
      return l10n.errorPhoneInvalid;
    case 'verify_unavailable':
      return l10n.errorVerifyUnavailable;
    case 'forge_rate_limited':
      return l10n.forgeRestMessage;
    case 'insufficient_ink':
    case 'INSUFFICIENT_INK':
      return l10n.groupRoomErrorInsufficientInk;
    case 'forge_needs_membership':
      return l10n.forgeMembershipMessage;
  }
  return null;
}

/// What to show for an API refusal: the server's own words in an English app
/// (unchanged), the app's copy for a known code in any other language, and
/// [fallback] otherwise, so a pt/es player never reads server English.
String serverErrorText(ApiException e, {required String fallback}) =>
    appSpeaksEnglish ? e.message : (playerErrorText(e.code, _l10n) ?? fallback);
