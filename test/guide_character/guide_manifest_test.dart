import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses frame, bodies and part positions', () {
    final m = GuideManifest.parse(
      '''
{"size":[540,720],
 "bodies":{"folded":"body_folded.webp"},
 "parts":{"eyes_open":{"file":"eyes_open.webp","x":185,"y":153,"w":177,"h":35}}}''',
    );
    expect(m.width, 540);
    expect(m.height, 720);
    expect(m.bodyAsset('folded'), 'assets/guide/body_folded.webp');
    final p = m.part('eyes_open');
    expect([p.x, p.y, p.w, p.h], [185, 153, 177, 35]);
    expect(p.asset, 'assets/guide/eyes_open.webp');
    expect(() => m.part('nope'), throwsStateError);
  });

  test('rejects a malformed manifest', () {
    expect(() => GuideManifest.parse('[]'), throwsFormatException);
    expect(() => GuideManifest.parse('{"size":[1]}'), throwsFormatException);
  });

  test('the bundled manifest has every part the figure asks for', () async {
    final m = GuideManifest.parse(
      await rootBundle.loadString(GuideManifest.assetPath),
    );
    for (final p in GuidePose.values) {
      expect(m.bodies.containsKey(p.name), isTrue, reason: p.name);
    }
    for (final k in [
      for (final e in GuideEyes.values) 'eyes_${e.name}',
      for (final e in GuideMouth.values) 'mouth_${e.name}',
      'brows_level',
      'brows_raised',
    ]) {
      expect(m.parts.containsKey(k), isTrue, reason: k);
    }
    // Every file the manifest names is really bundled.
    for (final a in m.allAssets) {
      expect(
        (await rootBundle.load(a)).lengthInBytes,
        greaterThan(0),
        reason: a,
      );
    }
  });
}
