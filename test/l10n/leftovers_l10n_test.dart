import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/moderation/data/moderation_repository.dart';
import 'package:everlore/l10n/gen/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = AppLocalizationsEn();

  test('moved English values are pinned', () {
    expect(
      en.membershipStoreUnreachable,
      'The store could not be reached. Try again in a moment.',
    );
    expect(
      en.membershipStoreCouldNotFinish,
      'The store could not finish this purchase.',
    );
    expect(
      en.membershipStoreCouldNotConfirm,
      'We could not confirm this purchase yet. It will be restored safely when you reopen Everlore.',
    );
    expect(
      en.membershipStoreCouldNotStart,
      'The store could not start this purchase.',
    );
    expect(en.moderationUnknownCreator, 'Unknown');
    expect(en.moderationUntitledWorld, 'Untitled world');
  });

  test('blocked-content fallbacks read English while the app is English', () {
    expect(BlockedCreator.fromJson({'id': 'a'}).username, 'Unknown');
    expect(BlockedWorld.fromJson({'id': 'a'}).title, 'Untitled world');
    expect(appL10n().moderationUnknownCreator, 'Unknown');
  });
}
