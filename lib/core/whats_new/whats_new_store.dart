import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What the once-per-build sheet remembers on this install.
class WhatsNewMemory {
  /// The build the app was last started on; null on a fresh install.
  final int? lastRunBuild;

  /// Builds whose sheet was already shown.
  final Set<int> seen;
  const WhatsNewMemory({this.lastRunBuild, this.seen = const {}});
}

abstract class WhatsNewStore {
  Future<WhatsNewMemory> read();
  Future<void> writeLastRun(int build);
  Future<void> markSeen(int build);
}

/// Secure-storage backing, like the update nudge's: every read and write is
/// trapped, and anything unreadable reads as a fresh install (which shows no
/// sheet, the safe side).
class SecureWhatsNewStore implements WhatsNewStore {
  const SecureWhatsNewStore([this._storage = const FlutterSecureStorage()]);
  static const _key = 'whats_new_memory';
  final FlutterSecureStorage _storage;

  @override
  Future<WhatsNewMemory> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return const WhatsNewMemory();
      final m = jsonDecode(raw);
      if (m is! Map) return const WhatsNewMemory();
      final last = m['last_run'];
      final seen = m['seen'];
      return WhatsNewMemory(
        lastRunBuild: last is int ? last : null,
        seen: seen is List ? seen.whereType<int>().toSet() : const {},
      );
    } catch (_) {
      return const WhatsNewMemory();
    }
  }

  Future<void> _write(WhatsNewMemory m) async {
    try {
      await _storage.write(
        key: _key,
        value: jsonEncode({
          if (m.lastRunBuild != null) 'last_run': m.lastRunBuild,
          'seen': m.seen.toList(),
        }),
      );
    } catch (_) {}
  }

  @override
  Future<void> writeLastRun(int build) async {
    final m = await read();
    await _write(WhatsNewMemory(lastRunBuild: build, seen: m.seen));
  }

  @override
  Future<void> markSeen(int build) async {
    final m = await read();
    await _write(
      WhatsNewMemory(lastRunBuild: m.lastRunBuild, seen: {...m.seen, build}),
    );
  }
}

class MemoryWhatsNewStore implements WhatsNewStore {
  int? lastRun;
  final seen = <int>{};
  @override
  Future<WhatsNewMemory> read() async =>
      WhatsNewMemory(lastRunBuild: lastRun, seen: {...seen});
  @override
  Future<void> writeLastRun(int build) async => lastRun = build;
  @override
  Future<void> markSeen(int build) async => seen.add(build);
}
