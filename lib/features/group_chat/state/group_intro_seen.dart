import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The groups whose context card the player has dismissed on this device. The
/// server keeps no such state, and a card that came back on every open would
/// nag.
///
/// Stored in secure storage like the app's other small stores (there is no
/// preferences plugin in this app): one JSON list of instance ids under one
/// key. Every read and write is trapped. A failed read means "not seen", so the
/// card may show again; the cubit still opens it at most once per session.
class GroupIntroSeen {
  static const String _storageKey = 'group_intro_seen';

  final FlutterSecureStorage _storage;

  const GroupIntroSeen([this._storage = const FlutterSecureStorage()]);

  Future<Set<String>> read() async {
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      return {
        for (final id in decoded)
          if (id is String && id.isNotEmpty) id,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> add(String instanceId) async {
    try {
      final ids = await read()
        ..add(instanceId);
      await _storage.write(key: _storageKey, value: jsonEncode(ids.toList()));
    } catch (_) {
      // Losing the mark only means the card may open once more next launch.
    }
  }
}
