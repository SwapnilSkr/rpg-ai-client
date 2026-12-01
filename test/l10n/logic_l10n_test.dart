import 'package:everlore/core/errors/user_message.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/storage/secure_storage.dart';
import 'package:everlore/features/creator/presentation/forge_world_screen.dart';
import 'package:everlore/features/play/state/play_cubit.dart';
import 'package:everlore/l10n/gen/app_localizations_en.dart';
import 'package:everlore/l10n/gen/app_localizations_pt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

AppLanguageController _controller(String code, {required bool visible}) =>
    AppLanguageController(
      visible: visible,
      read: () async => code,
      write: (_) async {},
      phoneLanguage: () => 'en',
    );

void main() {
  final en = AppLocalizationsEn();

  group('(a) every moved English value is pinned', () {
    final pinned = <String, String>{
      'Could not load your realms.': en.homeLoadRealmsError,
      'Could not load more realms.': en.homeLoadMoreRealmsError,
      'Could not open that realm.': en.homeOpenRealmError,
      'Could not archive that realm.': en.homeArchiveRealmError,
      'Could not delete that realm.': en.homeDeleteRealmError,
      'Untitled Realm': en.realmUntitled,
      'Rewind still settling — your message is queued.':
          en.playQueuedRewindSettling,
      'Finishing the previous turn — your message is queued.':
          en.playQueuedPreviousTurn,
      'Gathering the scene…': en.playGatheringScene,
      'The world stumbled — trying again…': en.playWorldStumbled,
      'Reconnecting this scene…': en.playReconnectingScene,
      'Could not replay this response.': en.playReplayFailed,
      'This scene could not be saved. Please try again.': en.playSceneNotSaved,
      'The scene could not start. Please try again.': en.playSceneNotStarted,
      'This moment stays unseen.': en.playMomentUnseen,
      'Could not create this picture.': en.playMediaPictureFailed,
      'Could not create this film.': en.playMediaFilmFailed,
      'Could not play this voice.': en.playMediaVoiceFailed,
      'Please sign in to load this world.': en.playSignInToLoad,
      'Could not save the relationship.': en.playSaveRelationshipError,
      'Could not save character changes.': en.playSaveCharacterError,
      'Could not update the story detail.': en.playUpdateDetailError,
      'Could not reuse that protagonist.': en.playReuseProtagonistError,
      'Could not track this character. Please try again.':
          en.playTrackCharacterError,
      'Could not update settings. Please try again.':
          en.playUpdateSettingsError,
      'Could not reset this playthrough. Please try again.': en.playResetError,
      'Rewinding to this turn…': en.playRewindingToTurn,
      'Could not confirm the rewind. Reconnecting to your story…':
          en.playRewindConfirmError,
      'Could not save edit. Please try again.': en.playSaveEditError,
      'The replay timed out. Please try again.': en.playReplayTimedOut,
      'We lost the connection before this scene could be saved. Please try again.':
          en.playLostConnectionUnsaved,
      'Your message is queued until the story reconnects.':
          en.playQueuedUntilReconnect,
      'Sending when this scene settles…': en.playSendingWhenSettles,
      'The forge needs rest — only 5 worlds may be crafted per day.':
          en.forgeRestMessage,
      'Only Premium and Creator wielders may forge worlds.':
          en.forgeMembershipMessage,
      'Your session has faded. Sign in to continue.':
          en.forgeSessionFadedContinue,
      'Your session has faded. Sign in again to continue.':
          en.forgeSessionFadedAgain,
      'This world has already been released to the realm.':
          en.forgeAlreadyReleased,
      'The arcane forge flickered. Please try again.': en.forgeFlickered,
      'Drafting a world for you needs Premium or Creator.':
          en.forgeDraftNeedsPremium,
      'Too many drafts — try again shortly.': en.creatorTooManyDrafts,
      'Could not draft the world. Please try again.': en.forgeDraftFailed,
      'Image uploads and generation need Premium or Creator.':
          en.creatorImageNeedsPremium,
      'Too many image requests — try again shortly.': en.creatorTooManyImages,
      'Could not process the image. Please try again.': en.creatorImageFailed,
      'Define at least one Vital Force — adventurers need measurable attributes.':
          en.forgeNeedsVitalForce,
      'Each Vital Force needs a description.':
          en.forgeVitalForceNeedsDescription,
      'Drafting a character for you needs Premium or Creator.':
          en.characterDraftNeedsPremium,
      'Could not draft the character. Please try again.':
          en.characterDraftFailed,
      'Give your character a name, a tagline, and a personality.':
          en.characterNeedsBasics,
      'Character creation needs a Premium or Creator account.':
          en.characterCreateNeedsPremium,
      'Too many creations for now — please try again later.':
          en.characterCreateTooMany,
      'Something went wrong creating your character. Please try again.':
          en.characterCreateFailed,
      'Could not reach Everlore. Check your connection and try again.':
          en.errorConnectivity,
      'Messages': en.pushChannelName,
      'Messages from the people in your chats.': en.pushChannelDescription,
      'Story reminders': en.settingsStoryRemindersTitle,
      'A gentle nudge when your story is waiting.':
          en.reminderChannelDescription,
      'That film is no longer there.': en.notificationFilmGone,
      'That story is no longer there.': en.notificationStoryGone,
      'Traveled from Oslo to Rome': en.playTravelFromTo('Oslo', 'Rome'),
      'Traveled to Rome': en.playTravelTo('Rome'),
      'Departed Oslo': en.playTravelDeparted('Oslo'),
      'Traveled': en.playTraveledFallback,
      'How much harm you can take before you fall.':
          en.forgePresetHealthDescription,
      'The magic you can still draw on.': en.forgePresetManaDescription,
      'How firmly your mind holds together.': en.forgePresetSanityDescription,
      'How others judge your word and deeds.': en.forgePresetHonourDescription,
      'The coin you carry.': en.forgePresetGoldDescription,
      'Your raw physical might.': en.forgePresetStrengthDescription,
    };
    for (final e in pinned.entries) {
      test(e.key, () => expect(e.value, e.key));
    }

    test('the connectivity line the app shows is the English one', () {
      expect(
        connectivityMessage,
        'Could not reach Everlore. Check your connection and try again.',
      );
    });
  });

  group('(b) appL10n follows the App language', () {
    test(
      'English while the switch is off, even with a stored pt choice',
      () async {
        final c = _controller('pt', visible: false);
        await c.load();
        expect(c.value, 'pt');
        expect(appL10n(c).realmUntitled, 'Untitled Realm');
        expect(appL10n().realmUntitled, 'Untitled Realm');
      },
    );

    test('pt and es once the switch is on', () async {
      final pt = _controller('pt', visible: true);
      await pt.load();
      expect(appL10n(pt).realmUntitled, 'Reino sem título');
      final es = _controller('es', visible: true);
      await es.load();
      expect(appL10n(es).realmUntitled, 'Reino sin título');
      expect(appL10n(es).notificationStoryGone, 'Esa historia ya no está.');
    });

    test('the lookup is cached per language', () async {
      final pt = _controller('pt', visible: true);
      await pt.load();
      expect(identical(appL10n(pt), appL10n(pt)), isTrue);
    });
  });

  group('(c) the sign-out wipe keeps the App language', () {
    test(
      'app_language survives clearAll, everything else is deleted',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'auth_token': 't',
          'user_data': '{}',
          'app_language': 'pt',
        });
        await SecureStore.clearAll();
        final left = await const FlutterSecureStorage().readAll();
        expect(left, {'app_language': 'pt'});
      },
    );

    test('nothing is written back when no language was stored', () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 't'});
      await SecureStore.clearAll();
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    });

    test('a failing read of the keep never stops the wipe', () async {
      FlutterSecureStorage.setMockInitialValues({
        'auth_token': 't',
        'app_language': 'pt',
      });
      await SecureStore.wipeKeeping(_UnreadableStorage(), 'app_language');
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    });
  });

  group('(d) the Ink limit is read from the code first', () {
    test('the code alone, with a non-English message', () {
      expect(
        isInkLimitError('Sem Tinta suficiente', code: 'INSUFFICIENT_INK'),
        isTrue,
      );
      expect(
        isInkLimitError('Tinta insuficiente', code: 'insufficient_ink'),
        isTrue,
      );
      expect(isInkLimitError(null, code: 'INSUFFICIENT_INK'), isTrue);
    });

    test('the old English text still works without a code', () {
      expect(isInkLimitError('You have no Story Ink left'), isTrue);
      expect(isInkLimitError('Not enough ink to continue'), isTrue);
    });

    test('an unrelated error is not the Ink limit', () {
      expect(isInkLimitError('Something broke', code: 'RATE_LIMITED'), isFalse);
      expect(isInkLimitError('Something broke'), isFalse);
      expect(isInkLimitError(null), isFalse);
    });

    test('the state drops a stale code when a new error has none', () {
      final withCode = const PlayState().copyWith(
        error: 'x',
        errorCode: 'INSUFFICIENT_INK',
      );
      expect(withCode.errorCode, 'INSUFFICIENT_INK');
      expect(withCode.copyWith(isLoading: false).errorCode, 'INSUFFICIENT_INK');
      expect(withCode.copyWith(error: 'y').errorCode, isNull);
      expect(withCode.copyWith(error: null).errorCode, isNull);
    });
  });

  group('(e) a stat preset saves the creator\'s language', () {
    final health = ForgePresets.stats.first;

    test('under pt the pt description is saved and the key is untouched', () {
      final entry = health.toEntry(l10n: AppLocalizationsPt());
      expect(entry.description, 'Quanto dano você aguenta antes de cair.');
      expect(entry.name, 'health');
      expect(health.labelIn(AppLocalizationsPt()), 'Saúde');
    });

    test('under en the entry is exactly what it was', () {
      final entry = health.toEntry();
      expect(entry.name, 'health');
      expect(entry.description, health.description);
      expect(entry.description, 'How much harm you can take before you fall.');
      expect(health.labelIn(en), health.label);
    });

    test('every preset: en label and description equal the English source', () {
      for (final p in ForgePresets.stats) {
        expect(p.labelIn(en), p.label);
        expect(p.descriptionIn(en), p.description);
      }
    });
  });
}

class _UnreadableStorage extends FlutterSecureStorage {
  const _UnreadableStorage();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => throw StateError('keychain unavailable');
}
