import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const _storage = FlutterSecureStorage();

  /// Written by `InterestsStore.saveAppLanguage` into this same storage.
  static const appLanguageKey = 'app_language';

  static const _tokenKey = 'auth_token';
  static const _userKey = 'user_data';

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  static Future<void> saveUserData(String json) async {
    await _storage.write(key: _userKey, value: json);
  }

  static Future<String?> getUserData() async {
    return _storage.read(key: _userKey);
  }

  /// Signs the device out of everything but the App language, which is a
  /// device setting: it must survive the wipe. A failure to read or write the
  /// keep never stops the wipe.
  static Future<void> clearAll() => wipeKeeping(_storage, appLanguageKey);

  /// [clearAll]'s logic over any storage, so a test can use a fake.
  @visibleForTesting
  static Future<void> wipeKeeping(
    FlutterSecureStorage storage,
    String key,
  ) async {
    String? kept;
    try {
      kept = await storage.read(key: key);
    } catch (_) {}
    await storage.deleteAll();
    if (kept == null || kept.isEmpty) return;
    try {
      await storage.write(key: key, value: kept);
    } catch (_) {}
  }
}
