import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/everlore_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _full = 'https://cdn/full.png';
const _thumb = 'https://cdn/thumb.png';

WorldTemplate _t({String image = _full, String? thumb}) =>
    WorldTemplate.fromJson({
      '_id': '0' * 24,
      'title': 'W',
      'image_url': image,
      'image_thumb_url': ?thumb,
    });

/// The url the CachedNetworkImage inside a box of [size] asks for.
Future<String> _loadedUrl(
  WidgetTester tester, {
  required Size size,
  String? thumbUrl = _thumb,
  bool fullResolution = false,
  double dpr = 1,
  int? memCacheWidth,
}) async {
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: EverloreNetworkImage(
            imageUrl: _full,
            thumbUrl: thumbUrl,
            fullResolution: fullResolution,
            memCacheWidth: memCacheWidth,
          ),
        ),
      ),
    ),
  );
  return tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage)).imageUrl;
}

void main() {
  group('thumb or full by box width', () {
    String pick(double? w, double dpr, {String? thumb = _thumb}) =>
        coverUrlForBox(
          imageUrl: _full,
          thumbUrl: thumb,
          boxWidth: w,
          devicePixelRatio: dpr,
        );

    test('a 184 dp card at 2.625x (604 px) takes the thumb', () {
      expect(pick(184, 2.625), _thumb);
    });

    test('a 184 dp card at 3x (552 px) takes the thumb by the tolerance', () {
      expect(pick(184, 3), _thumb);
    });

    test('the edge: exactly 540 x 1.15 px is thumb, a pixel more is full', () {
      const edge = coverThumbWidth * coverThumbTolerance;
      expect(pick(edge, 1), _thumb);
      expect(pick(edge + 1, 1), _full);
    });

    test('a 360 dp wide box at 2.625x is full', () {
      expect(pick(360, 2.625), _full);
    });

    test('no, empty or identical thumb, or no usable width, means full', () {
      for (final thumb in [null, '', _full]) {
        expect(pick(150, 1, thumb: thumb), _full);
      }
      expect(pick(null, 1), _full);
      expect(pick(double.infinity, 1), _full);
      expect(pick(0, 1), _full);
    });

    testWidgets('a 184x230 box at 2.625x loads the thumb', (tester) async {
      expect(
        await _loadedUrl(tester, size: const Size(184, 230), dpr: 2.625),
        _thumb,
      );
    });

    testWidgets('a 360 wide box at 2.625x loads the full cover', (tester) async {
      expect(
        await _loadedUrl(tester, size: const Size(360, 450), dpr: 2.625),
        _full,
      );
    });

    testWidgets('an explicit memCacheWidth of 720 does not force the full cover', (
      tester,
    ) async {
      expect(
        await _loadedUrl(
          tester,
          size: const Size(184, 230),
          dpr: 2.625,
          memCacheWidth: 720,
        ),
        _thumb,
      );
    });

    testWidgets('fullResolution never takes the thumb', (tester) async {
      expect(
        await _loadedUrl(
          tester,
          size: const Size(100, 100),
          fullResolution: true,
        ),
        _full,
      );
    });
  });

  group('thumb failure', () {
    test('falls back to the full cover, which keeps the caller fallback', () {
      const image = EverloreNetworkImage(
        imageUrl: _full,
        thumbUrl: _thumb,
        fallbackUrl: 'https://cdn/other.png',
        errorWidget: Text('gave up'),
      );
      final next = image.buildFailure(usedThumb: true) as EverloreNetworkImage;
      expect(next.imageUrl, _full);
      expect(next.thumbUrl, isNull);
      expect(next.fallbackUrl, 'https://cdn/other.png');
      final last = next.buildFailure() as EverloreNetworkImage;
      expect(last.imageUrl, 'https://cdn/other.png');
      expect(last.buildFailure(), isA<Text>());
    });
  });

  group('coverUrlForCard', () {
    test('names the file a card of that width shows', () {
      final t = _t(thumb: _thumb);
      expect(coverUrlForCard(t, width: 184, devicePixelRatio: 2.625), _thumb);
      expect(coverUrlForCard(t, width: 360, devicePixelRatio: 2.625), _full);
      expect(
        coverUrlForCard(_t(), width: 184, devicePixelRatio: 2.625),
        _full,
      );
      expect(
        coverUrlForCard(_t(image: ''), width: 184, devicePixelRatio: 2),
        '',
      );
    });
  });

  group('warmCovers', () {
    test('fetches each distinct non-empty url once', () async {
      final seen = <String>[];
      await warmCovers(
        ['a', '', 'b', 'a'],
        fetch: (u) async => seen.add(u),
      );
      expect(seen..sort(), ['a', 'b']);
    });

    test('runs the downloads in parallel', () async {
      final started = <String>[];
      final gate = Completer<void>();
      final done = warmCovers(
        ['a', 'b', 'c'],
        fetch: (u) async {
          started.add(u);
          await gate.future;
        },
      );
      await Future<void>.delayed(Duration.zero);
      expect(started, ['a', 'b', 'c']);
      gate.complete();
      await done;
    });

    test('completes at the timeout when one url hangs', () async {
      final hang = Completer<void>();
      final sw = Stopwatch()..start();
      await warmCovers(
        ['fast', 'slow'],
        timeout: const Duration(milliseconds: 80),
        fetch: (u) => u == 'slow' ? hang.future : Future.value(),
      );
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(70));
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });

    test('completes early when all finish before the timeout', () async {
      final sw = Stopwatch()..start();
      await warmCovers(
        ['a', 'b'],
        timeout: const Duration(seconds: 5),
        fetch: (_) async {},
      );
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });

    test('never throws, whether a fetch throws sync or async', () async {
      await warmCovers(
        ['a', 'b'],
        fetch: (u) => u == 'a' ? throw StateError('sync') : Future.error('async'),
      );
    });

    test('no urls completes at once', () async {
      await warmCovers(const [], fetch: (_) => throw StateError('no call'));
    });
  });
}
