import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/features/templates/data/template_repository.dart';
import 'package:everlore/screens/discover_screen.dart';
import 'package:everlore/shared/media/cover_warmer.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/page_skeletons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

WorldTemplate _t(int n) => WorldTemplate.fromJson({
  '_id': n.toRadixString(16).padLeft(24, '0'),
  'title': 'World $n',
  'image_url': 'https://cdn/full$n.png',
  'image_thumb_url': 'https://cdn/thumb$n.png',
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStorage.setMockInitialValues({});

  setUp(() async {
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
    TemplateRepository.invalidate();
    TemplateRepository.listPublishedOverride =
        ({
          int page = 1,
          int limit = 20,
          String? search,
          String? genre,
          String? kind,
          Iterable<String>? styles,
          String? sort,
          bool forceRefresh = false,
        }) async => {
          'templates': [for (var i = 1; i <= 8; i++) _t(i)],
          'total': 8,
        };
  });

  tearDown(() {
    TemplateRepository.listPublishedOverride = null;
    TemplateRepository.invalidate();
  });

  Future<void> pumpDiscover(
    WidgetTester tester,
    CoverWarmer warmer, {
    int pumps = 6,
  }) async {
    // A Pixel 10 Pro: 412 dp wide at 2.625x, two columns of ~184 dp cards
    // (604 px, which must still take the thumb).
    tester.view.physicalSize = const Size(1081.5, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: EverloreTheme.dark,
        home: DiscoverScreen(coverWarmer: warmer),
      ),
    );
    for (var i = 0; i < pumps; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('first load keeps the skeleton until the first six covers are warmed', (
    tester,
  ) async {
    final gate = Completer<void>();
    final asked = <List<String>>[];
    await pumpDiscover(tester, (urls, {timeout = coverWarmTimeout}) {
      asked.add(urls.toList());
      return gate.future;
    });

    expect(asked, isNotEmpty);
    // Six cards, each the small copy (a card this size decodes under 540).
    expect(asked.first, [for (var i = 1; i <= 6; i++) 'https://cdn/thumb$i.png']);
    expect(find.byType(CoverGridSkeleton), findsOneWidget);
    expect(find.text('World 1'), findsNothing);

    gate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CoverGridSkeleton), findsNothing);
    expect(find.text('World 1'), findsOneWidget);
  });

  testWidgets('the urls it warms are the files the cards load', (tester) async {
    final asked = <String>[];
    await pumpDiscover(tester, (urls, {timeout = coverWarmTimeout}) async {
      asked.addAll(urls);
    });
    final loaded = tester
        .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .map((w) => w.imageUrl)
        .toList();
    expect(loaded, isNotEmpty);
    expect(loaded.every((u) => u.contains('thumb')), isTrue);
    expect(asked, hasLength(6));
    expect(loaded.toSet(), containsAll(asked));
  });

  testWidgets('a warmer that gives up at its timeout also releases the skeleton', (
    tester,
  ) async {
    await pumpDiscover(
      tester,
      (urls, {timeout = coverWarmTimeout}) => warmCovers(
        urls,
        timeout: const Duration(milliseconds: 120),
        fetch: (_) => Completer<void>().future,
      ),
      pumps: 2,
    );
    expect(find.byType(CoverGridSkeleton), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CoverGridSkeleton), findsNothing);
    expect(find.text('World 1'), findsOneWidget);
  });
}
