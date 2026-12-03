import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../shared/models/user.dart';

/// Local cache for post-auth onboarding progress and genre interests.
///
/// Flow: name (required) → interests (skippable) → gender (skippable) → mature (gentle/allow) → pick.
/// Genre keys drive discovery ranking and mirror to the server via
/// `AuthService.updatePreferences`. Logout clears this store; returning users
/// re-hydrate from `user.preferences` on sign-in (see `syncFromUser`).
class InterestsStore {
  static const _storage = FlutterSecureStorage();
  static const _interestsKey = 'user_interests';
  static const _onboardedKey = 'onboarding_done';
  static const _genderStepKey = 'onboarding_gender_done';
  static const _interestsStepKey = 'onboarding_interests_done';
  static const _interestsPassedKey = 'onboarding_interests_step_passed';
  static const _matureStepKey = 'onboarding_mature_done';
  static const _flowDoneKey = 'onboarding_flow_done';
  static const _appLanguageKey = 'app_language';
  static const _appLanguageAskKey = 'app_language_ask';

  /// The App language the player picked on this device (`en`, `pt`, `es`), or
  /// null before the first start that can show it. A device setting, not an
  /// account one; sign-out keeps it.
  static Future<String?> getAppLanguage() async {
    final raw = await _storage.read(key: _appLanguageKey);
    return raw == null || raw.isEmpty ? null : raw;
  }

  static Future<void> saveAppLanguage(String code) =>
      _storage.write(key: _appLanguageKey, value: code);

  /// Whether the one-time "want the app in your language?" is still owed. Only
  /// a device that already used the app in English ever owes it.
  static Future<bool> isAppLanguageAskDue() async =>
      (await _storage.read(key: _appLanguageAskKey)) == 'due';

  static Future<void> setAppLanguageAskDue(bool due) =>
      _storage.write(key: _appLanguageAskKey, value: due ? 'due' : 'done');

  /// Whether this device was used before this start: signed in or a guest, part
  /// way through onboarding, or simply started once on an earlier build.
  static Future<bool> hasUsedAppBefore() async {
    final stored = await _storage.readAll();
    return const [
      'auth_token',
      'user_data',
      'whats_new_memory',
      _onboardedKey,
      _genderStepKey,
      _matureStepKey,
      _flowDoneKey,
    ].any(stored.containsKey);
  }

  /// Saved interest style keys (e.g. `['noir', 'kdrama']`). Empty if unset.
  static Future<List<String>> getInterests() async {
    final raw = await _storage.read(key: _interestsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {}
    return const [];
  }

  static Future<void> saveInterests(List<String> styleKeys) async {
    await _storage.write(key: _interestsKey, value: jsonEncode(styleKeys));
  }

  /// Whether interests onboarding has been completed OR skipped on this device.
  static Future<bool> isOnboarded() async {
    return (await _storage.read(key: _onboardedKey)) == 'true';
  }

  /// Mark interests step finished (completed or skipped).
  static Future<void> markOnboarded() async {
    await _storage.write(key: _onboardedKey, value: 'true');
    await _storage.write(key: _interestsStepKey, value: 'true');
  }

  static Future<bool> isGenderStepDone() async {
    return (await _storage.read(key: _genderStepKey)) == 'true';
  }

  static Future<void> markGenderStepDone() async {
    await _storage.write(key: _genderStepKey, value: 'true');
  }

  static Future<bool> isInterestsStepDone() async {
    return (await _storage.read(key: _interestsStepKey)) == 'true' ||
        (await _storage.read(key: _onboardedKey)) == 'true';
  }

  static Future<void> markInterestsStepDone() async {
    await _storage.write(key: _interestsStepKey, value: 'true');
    await _storage.write(key: _onboardedKey, value: 'true');
  }

  /// The player went through the interests step of the current order (picked
  /// or chose "Surprise me"). Unlike [isInterestsStepDone], which an account
  /// sync and the old order also set, only that step writes it, so it tells
  /// "done mid-way" from "finished under the old order".
  static Future<bool> isInterestsStepPassed() async {
    return (await _storage.read(key: _interestsPassedKey)) == 'true';
  }

  static Future<void> markInterestsStepPassed() async {
    await markInterestsStepDone();
    await _storage.write(key: _interestsPassedKey, value: 'true');
  }

  static Future<bool> isMatureStepDone() async {
    return (await _storage.read(key: _matureStepKey)) == 'true';
  }

  static Future<void> markMatureStepDone() async {
    await _storage.write(key: _matureStepKey, value: 'true');
  }

  /// The pick is the last step, so its finish is its own mark; the old order's
  /// finish stays `isInterestsStepDone`.
  static Future<bool> isFlowDone() async {
    return (await _storage.read(key: _flowDoneKey)) == 'true';
  }

  static Future<void> markFlowDone() async {
    await _storage.write(key: _flowDoneKey, value: 'true');
  }

  /// Restore local state from the account after logout wiped device storage.
  static Future<void> syncFromUser(User user) async {
    final interests = user.preferences.interests;
    if (interests.isNotEmpty) {
      await saveInterests(interests);
      await markOnboarded();
    }
    if (user.preferences.gender != null) {
      await markGenderStepDone();
    }
    if (user.ageConfirmedAt != null || user.preferences.nsfwEnabled) {
      await markMatureStepDone();
    }
  }

  /// Whether to skip the full onboarding flow (name + gender + interests + mature done).
  static Future<bool> hasCompletedOnboarding({User? user}) async {
    if (user != null) await syncFromUser(user);

    final name = user?.preferences.playerName ?? '';
    if (name.trim().length < 2) return false;
    if (!await isGenderStepDone()) return false;
    if (!await isInterestsStepDone() && !await isFlowDone()) return false;
    return await isMatureStepDone();
  }

  /// Resume step for the multi-step onboarding screen (0 = name, 1 = gender, 2 = interests, 3 = mature).
  static Future<int> resolveStartStep({User? user}) async {
    if (user != null) await syncFromUser(user);
    final name = user?.preferences.playerName ?? '';
    if (name.trim().length < 2) return 0;
    if (!await isGenderStepDone()) return 1;
    if (!await isInterestsStepDone()) return 2;
    return 3;
  }
}
