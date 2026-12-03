import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/core/errors/error_codes.dart';
import 'package:everlore/core/errors/user_message.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/features/play/state/play_cubit.dart';

const _codes = [
  'story_busy',
  'CONFLICT',
  'GENERATION_IN_PROGRESS',
  'guest_transfer_pending',
  'try_shortly',
  'RATE_LIMITED',
  'voices_resting',
  'painter_resting',
  'world_limit',
  'group_needs_faces',
  'group_lines_refused',
  'names_must_differ',
  'world_changed',
  'image_invalid',
  'report_needs_detail',
  'report_too_long',
  'action_length',
  'line_quiet',
  'moment_unseen',
  'line_minor',
  'line_family',
  'picture_minor',
  'picture_family',
  'purchase_other_account',
  'UNAUTHENTICATED',
  'ACCOUNT_BANNED',
  'sign_in_required',
  'SIGN_IN_REQUIRED',
  'guest_session_required',
  'age_confirmation_required',
  'code_invalid',
  'code_locked',
  'code_expired',
  'verify_limited',
  'send_limited',
  'phone_invalid',
  'verify_unavailable',
  'forge_rate_limited',
  'insufficient_ink',
  'INSUFFICIENT_INK',
  'forge_needs_membership',
];

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final es = lookupAppLocalizations(const Locale('es'));
  final pt = lookupAppLocalizations(const Locale('pt'));

  tearDown(() => errorL10nOverride = null);

  test('every code has pt and es copy', () {
    for (final c in _codes) {
      expect(playerErrorText(c, es), isNotNull, reason: c);
      expect(playerErrorText(c, pt), isNotNull, reason: c);
    }
  });

  test('new pt/es copy differs from en', () {
    for (final c in _codes) {
      final e = playerErrorText(c, en)!;
      expect(playerErrorText(c, es), isNot(e), reason: 'es $c');
      expect(playerErrorText(c, pt), isNot(e), reason: 'pt $c');
    }
  });

  test('unknown or null code is null', () {
    expect(playerErrorText('nope', es), isNull);
    expect(playerErrorText(null, es), isNull);
  });

  test('userFacingError: English keeps the server text', () {
    errorL10nOverride = en;
    final e = ApiException(
      statusCode: 409,
      message: 'Server words',
      code: 'story_busy',
    );
    expect(userFacingError(e, fallback: 'fb'), 'Server words');
  });

  test('userFacingError: es maps a code, else the fallback', () {
    errorL10nOverride = es;
    expect(
      userFacingError(
        ApiException(
          statusCode: 409,
          message: 'Server words',
          code: 'story_busy',
        ),
        fallback: 'fb',
      ),
      es.errorStoryBusy,
    );
    expect(
      userFacingError(
        ApiException(statusCode: 400, message: 'Server words'),
        fallback: 'fb',
      ),
      'fb',
    );
  });

  test('playerErrorMessage: es prefers reason, then code, then fallback', () {
    errorL10nOverride = es;
    expect(
      playerErrorMessage({
        'code': 'CONFLICT',
        'reason': 'story_busy',
        'message': 'x',
      }, 'fb'),
      es.errorStoryBusy,
    );
    expect(
      playerErrorMessage({'code': 'NOT_FOUND', 'message': 'x'}, 'fb'),
      'fb',
    );
  });
}
