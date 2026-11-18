import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// "Later": the build the player put off and when.
class UpdateDismissal {
  final int build;
  final DateTime at;
  const UpdateDismissal(this.build, this.at);
}

abstract class UpdateStore {
  Future<UpdateDismissal?> readDismissal();
  Future<void> writeDismissal(UpdateDismissal d);
}

/// Secure-storage backing, like the rating prompt's: every read and write is
/// trapped, and anything unreadable reads as "never dismissed".
class SecureUpdateStore implements UpdateStore {
  const SecureUpdateStore([this._storage = const FlutterSecureStorage()]);
  static const _key = 'update_dismissal';
  final FlutterSecureStorage _storage;

  @override
  Future<UpdateDismissal?> readDismissal() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return null;
      final m = jsonDecode(raw);
      if (m is! Map) return null;
      final build = m['build'];
      final at = DateTime.tryParse('${m['at']}');
      if (build is! int || at == null) return null;
      return UpdateDismissal(build, at);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeDismissal(UpdateDismissal d) async {
    try {
      await _storage.write(
        key: _key,
        value: jsonEncode({'build': d.build, 'at': d.at.toIso8601String()}),
      );
    } catch (_) {}
  }
}

class MemoryUpdateStore implements UpdateStore {
  UpdateDismissal? value;
  @override
  Future<UpdateDismissal?> readDismissal() async => value;
  @override
  Future<void> writeDismissal(UpdateDismissal d) async => value = d;
}
