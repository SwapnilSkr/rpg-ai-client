import 'dart:io';

import 'package:everlore/core/guide/character/guide_bubble.dart';
import 'package:everlore/core/guide/character/guide_figure.dart';
import 'package:everlore/core/onboarding/interest_tiles.dart';
import 'package:everlore/core/onboarding/onboarding_flow.dart';
import 'package:everlore/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'dart:convert';

GuideManifest _manifest() =>
    GuideManifest.parse(File('assets/guide/manifest.json').readAsStringSync());

Widget _app() {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => OnboardingScreen(
          starterChoicesLoader: ({count = 4, exclude = const []}) async => [],
          starterCoverWarmer:
              (urls, {timeout = const Duration(seconds: 1)}) async {},
          guideManifest: _manifest(),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

const sizes = <Size>[
  Size(320, 568),
  Size(360, 640),
  Size(360, 780),
  Size(393, 852),
  Size(412, 915),
  Size(480, 1040),
];
const scales = <double>[1.0, 1.3, 2.0];

/// The layout each non-default size and text scale gets (anything not listed
/// gets 3 x 4). "i" is the 24 dp top and 48 dp bottom inset case.
const expectedOther = <String, String>{
  '320x568 text 1.0x with insets': 'fourByThree',
  '320x568 text 1.3x': 'fourByThree',
  '320x568 text 1.3x with insets': 'fourByThree',
  '320x568 text 2.0x': 'fourByThree',
  '320x568 text 2.0x with insets': 'scrolling',
  '360x640 text 1.3x with insets': 'fourByThree',
  '360x640 text 2.0x with insets': 'fourByThree',
};

/// One row of the matrix the report prints.
final List<String> table = [];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'user_data': jsonEncode({
        'id': 'u1',
        'email': 'a@b.c',
        'username': 'u',
        'tier': 'free',
        'preferences': {'player_name': 'Kael'},
      }),
    });
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:3000');
  });

  tearDownAll(() {
    // ignore: avoid_print
    print('MATRIX\n${table.join('\n')}');
  });

  for (final size in sizes) {
    for (final scale in scales) {
      for (final insets in [false, true]) {
        final name =
            '${size.width.toInt()}x${size.height.toInt()} text ${scale}x'
            '${insets ? ' with insets' : ''}';
        testWidgets(name, (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          if (insets) {
            const pad = FakeViewPadding(top: 24, bottom: 48);
            tester.view.padding = pad;
            tester.view.viewPadding = pad;
          }
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            tester.view.resetPadding();
            tester.view.resetViewPadding();
            tester.platformDispatcher.clearAllTestValues();
          });

          await tester.pumpWidget(_app());
          for (var i = 0; i < 14; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.text('Surprise me'), findsOneWidget);

          final screen = Offset.zero & size;
          Future<void> checkChrome(String when) async {
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            expect(
              tester.takeException(),
              isNull,
              reason: '$when: no overflow',
            );
            for (final label in ['Continue', 'Surprise me']) {
              final f = find.text(label);
              expect(f, findsOneWidget);
              final r = tester.getRect(f);
              expect(
                screen.contains(r.topLeft) && screen.contains(r.bottomRight),
                isTrue,
                reason: '$when: $label $r fully on screen',
              );
              expect(
                f.hitTestable(),
                findsOneWidget,
                reason: '$when: $label hit-testable',
              );
            }
            final bubble = tester.getRect(find.byType(GuideBubble));
            final panel = tester.getRect(
              find.byKey(const ValueKey('onboarding.panel')),
            );
            expect(
              bubble.top,
              greaterThanOrEqualTo(0),
              reason: '$when: bubble top',
            );
            expect(
              bubble.bottom,
              lessThanOrEqualTo(panel.top + 0.5),
              reason: '$when: bubble $bubble above panel $panel',
            );
            expect(panel.bottom, lessThanOrEqualTo(size.height + 0.5));
          }

          await checkChrome('start');

          // Every tile is reachable: visible as is, or by scrolling the grid.
          final scrolls = _gridMode(tester) == 'scrolling';
          final grid = _gridMode(tester);
          expect(
            grid,
            expectedOther[name] ?? 'threeByFour',
            reason: 'layout for $name',
          );
          for (final tile in kInterestTiles) {
            final f = find.text(tile.label);
            if (scrolls) {
              await tester.dragUntilVisible(
                f,
                find.byType(GridView),
                const Offset(0, -40),
              );
              await tester.ensureVisible(f);
              await tester.pump();
            }
            expect(f, findsOneWidget, reason: tile.label);
            expect(f.hitTestable(), findsOneWidget, reason: tile.label);
            // Labels grow with the player's text size only up to 1.3x, and
            // stop at two lines.
            final para = tester.renderObject<RenderParagraph>(f);
            expect(
              para.textScaler.scale(10),
              lessThanOrEqualTo(13.01),
              reason: '${tile.label} text scale clamped',
            );
            expect(para.maxLines, 2);
            expect(para.overflow, TextOverflow.ellipsis);
            final r = tester.getRect(f);
            expect(
              screen.contains(r.topLeft) && screen.contains(r.bottomRight),
              isTrue,
              reason: '${tile.label} $r on screen',
            );
          }
          expect(tester.takeException(), isNull);

          // Back to the top, then fill it up to the longest line Noa has.
          if (scrolls) {
            await tester.dragUntilVisible(
              find.text(kInterestTiles.first.label),
              find.byType(GridView),
              const Offset(0, 40),
            );
          }
          for (final tile in kInterestTiles.take(6)) {
            final f = find.text(tile.label);
            if (scrolls) {
              await tester.dragUntilVisible(
                f,
                find.byType(GridView),
                const Offset(0, -40),
              );
              await tester.ensureVisible(f);
              await tester.pump();
            }
            await tester.tap(f);
            await tester.pump();
          }
          expect(find.text('5 of 5'), findsOneWidget);
          expect(
            find.bySemanticsLabel(guideLineInterestsLimit),
            findsOneWidget,
          );
          await checkChrome('after five picks and a sixth tap');

          table.add('$name -> $grid');
        });
      }
    }
  }
}

String _gridMode(WidgetTester tester) {
  for (final m in ['threeByFour', 'fourByThree', 'scrolling']) {
    if (find.byKey(ValueKey('interests.grid.$m')).evaluate().isNotEmpty) {
      return m;
    }
  }
  return 'none';
}
