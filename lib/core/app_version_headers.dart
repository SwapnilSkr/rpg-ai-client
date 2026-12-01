/// The two headers every request to the Everlore API carries, so the server
/// can tell which app version is asking. Never sent to third-party hosts.
library;

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

final RegExp _semver = RegExp(r'^\d+\.\d+\.\d+$');

class AppVersionHeaders {
  AppVersionHeaders._();

  // The value, not the future: a future made inside one test's fake-async zone
  // would never complete for the next test that awaits it.
  static Map<String, String>? _cached;

  /// `X-Everlore-Version` / `X-Everlore-Build`, each only when well formed.
  /// Read from the platform once; an unreadable platform gives `{}` so a
  /// request is never held up or failed by it.
  static Future<Map<String, String>> get() async =>
      _cached ??= await _load();

  /// What is known right now, never waiting: `{}` until the one platform read
  /// finishes (it is started here if nothing started it). A request must never
  /// hang on the platform: in widget tests the read never completes, and a
  /// device where it stalled would otherwise stall every request.
  static Map<String, String> get current {
    final cached = _cached;
    if (cached != null) return cached;
    warm();
    return const {};
  }

  static Future<Map<String, String>>? _loading;

  /// Starts the one read early (from `main`) so the first request already has it.
  static void warm() {
    if (_cached != null || _loading != null) return;
    _loading = get().whenComplete(() => _loading = null);
  }

  static Future<Map<String, String>> _load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber);
      return {
        if (_semver.hasMatch(info.version)) 'X-Everlore-Version': info.version,
        if (build != null && build > 0) 'X-Everlore-Build': '$build',
      };
    } catch (_) {
      return const {};
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _cached = null;
    _loading = null;
  }
}
