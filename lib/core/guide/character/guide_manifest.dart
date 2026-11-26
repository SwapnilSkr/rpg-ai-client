import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One face patch: its asset file and where it sits in the body frame.
class GuidePart {
  const GuidePart({
    required this.file,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  final String file;
  final double x;
  final double y;
  final double w;
  final double h;

  /// Full asset path of this part.
  String get asset => '${GuideManifest.assetDir}$file';
}

/// The guide art's `manifest.json`: frame size, body files and where every
/// face patch goes. Positions are read from here, never hard-coded.
class GuideManifest {
  const GuideManifest({
    required this.width,
    required this.height,
    required this.bodies,
    required this.parts,
  });

  static const assetDir = 'assets/guide/';
  static const assetPath = '${assetDir}manifest.json';

  final double width;
  final double height;

  /// Body key (`folded`, `point`, `greet`) to file name.
  final Map<String, String> bodies;

  /// Part key (`eyes_open`, `mouth_smirk`, ...) to its patch.
  final Map<String, GuidePart> parts;

  factory GuideManifest.parse(String source) {
    final json = jsonDecode(source);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('guide manifest: not an object');
    }
    final size = json['size'];
    if (size is! List || size.length != 2) {
      throw const FormatException('guide manifest: bad size');
    }
    final bodies = <String, String>{
      for (final e in (json['bodies'] as Map<String, dynamic>).entries)
        e.key: e.value as String,
    };
    final parts = <String, GuidePart>{
      for (final e in (json['parts'] as Map<String, dynamic>).entries)
        e.key: GuidePart(
          file: e.value['file'] as String,
          x: (e.value['x'] as num).toDouble(),
          y: (e.value['y'] as num).toDouble(),
          w: (e.value['w'] as num).toDouble(),
          h: (e.value['h'] as num).toDouble(),
        ),
    };
    return GuideManifest(
      width: (size[0] as num).toDouble(),
      height: (size[1] as num).toDouble(),
      bodies: bodies,
      parts: parts,
    );
  }

  GuidePart part(String key) {
    final p = parts[key];
    if (p == null) throw StateError('guide manifest has no part "$key"');
    return p;
  }

  String bodyAsset(String key) {
    final f = bodies[key];
    if (f == null) throw StateError('guide manifest has no body "$key"');
    return '$assetDir$f';
  }

  /// Every asset path, for precaching.
  Iterable<String> get allAssets => [
    ...bodies.values.map((f) => '$assetDir$f'),
    ...parts.values.map((p) => p.asset),
  ];

  static Future<GuideManifest>? _cached;

  /// Read once and cached for the life of the app.
  static Future<GuideManifest> load([AssetBundle? bundle]) =>
      _cached ??= (bundle ?? rootBundle)
          .loadString(assetPath)
          .then(GuideManifest.parse)
          .catchError((Object e) {
            _cached = null; // let a later build retry
            throw e;
          });

  @visibleForTesting
  static void debugReset() => _cached = null;
}
