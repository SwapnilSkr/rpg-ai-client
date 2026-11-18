import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/update/play_updates.dart';
import 'package:everlore/core/update/presentation/must_update_screen.dart';
import 'package:everlore/core/update/presentation/update_host.dart';
import 'package:everlore/core/update/presentation/update_ready_notice.dart';
import 'package:everlore/core/update/update_cubit.dart';
import 'package:everlore/core/update/update_store.dart';
import 'package:everlore/shared/widgets/everlore_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> payload({
  int latest = 20,
  int min = 0,
  Object? notes = const ['New characters arrived', 'Faster storytelling'],
  String storeUrl =
      'https://play.google.com/store/apps/details?id=com.everloreapp',
}) => {
  'latest_build': latest,
  'latest_version': '1.0.20',
  'min_build': min,
  'notes': notes,
  'store_url': storeUrl,
};

class TestRig {
  TestRig({
    this.build = 17,
    Object? response,
    bool available = true,
    bool openUrlResult = true,
  }) : play = FakePlayUpdates(
         available: available,
         downloadDelay: Duration.zero,
       ) {
    this.response = response ?? payload();
    cubit = UpdateCubit(
      play: play,
      store: store,
      fetch: (_) async => this.response,
      currentBuild: () async => build,
      openUrl: (u) async {
        opened.add(u);
        return openUrlResult;
      },
      now: () => clock,
      timeout: const Duration(seconds: 1),
    );
  }

  int build;
  late Object? response;
  final FakePlayUpdates play;
  final store = MemoryUpdateStore();
  final opened = <String>[];
  DateTime clock = DateTime(2026, 11, 18, 12);
  late final UpdateCubit cubit;
}

Widget buildTestApp({
  required UpdateCubit cubit,
  GlobalKey<NavigatorState>? navKey,
  Widget? child,
  TextScaler? textScaler,
}) {
  final key = navKey ?? GlobalKey<NavigatorState>();
  return MaterialApp(
    navigatorKey: key,
    theme: NexusTheme.dark,
    builder: (context, routerChild) {
      final base = routerChild ?? child ?? const SizedBox();
      final content = textScaler != null
          ? MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: base,
            )
          : base;
      return UpdateHost(
        cubit: cubit,
        navigatorKey: key,
        child: content,
      );
    },
    home: child ?? const Scaffold(body: Text('App Content')),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Update sheet', () {
    testWidgets('appears with notes, and Update now calls cubit', (
      tester,
    ) async {
      final rig = TestRig(
        build: 17,
        response: payload(
          latest: 20,
          notes: ['New characters arrived', 'Faster storytelling'],
        ),
      );
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateSheet>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('A new Everlore is here'), findsOneWidget);
      expect(find.text('New characters arrived'), findsOneWidget);
      expect(find.text('Faster storytelling'), findsOneWidget);
      expect(find.text('Update now'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);

      await tester.tap(find.text('Update now'));
      await tester.pump();

      expect(rig.play.flexibleStarts, 1);
      expect(rig.cubit.state, isA<UpdateDownloading>());

      await tester.pumpAndSettle();
      expect(find.text('A new Everlore is here'), findsNothing);
    });

    testWidgets('Later calls cubit and dismisses sheet', (tester) async {
      final rig = TestRig(build: 17);
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateSheet>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('A new Everlore is here'), findsOneWidget);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();

      expect(rig.cubit.state, isA<UpdateIdle>());
      final dismissal = await rig.store.readDismissal();
      // "Later" is keyed by the version Play offers (the fake's 18).
      expect(dismissal?.build, 18);
      expect(find.text('A new Everlore is here'), findsNothing);
    });

    testWidgets('swiping away counts as Later', (tester) async {
      final rig = TestRig(build: 17);
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateSheet>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('A new Everlore is here'), findsOneWidget);

      // Drag grab handle downwards to dismiss
      await tester.drag(find.byType(SheetGrabHandle), const Offset(0, 300));
      await tester.pumpAndSettle();

      expect(rig.cubit.state, isA<UpdateIdle>());
      final dismissal = await rig.store.readDismissal();
      // "Later" is keyed by the version Play offers (the fake's 18).
      expect(dismissal?.build, 18);
      expect(find.text('A new Everlore is here'), findsNothing);
    });

    testWidgets('empty notes fall back to default copy', (tester) async {
      final rig = TestRig(
        build: 17,
        response: payload(latest: 20, notes: []),
      );
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateSheet>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('New stories and fixes are waiting.'), findsOneWidget);
    });
  });

  group('Must-update screen (blocked)', () {
    testWidgets('draws over everything and ignores Back', (tester) async {
      final rig = TestRig(
        build: 10,
        response: payload(latest: 20, min: 15),
      );
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateBlocked>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('This version of Everlore has retired'),
        findsOneWidget,
      );
      expect(find.text('EVERLORE'), findsOneWidget);
      expect(find.text('Update'), findsOneWidget);

      // System back should be swallowed / ignored
      final popped = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(
        find.text('This version of Everlore has retired'),
        findsOneWidget,
      );
      expect(find.byType(MustUpdateScreen), findsOneWidget);
    });

    testWidgets('Update button calls openStore and shows wait style', (
      tester,
    ) async {
      final rig = TestRig(
        build: 10,
        response: payload(latest: 20, min: 15),
      );
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateBlocked>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Update'));
      await tester.pump();

      expect(rig.play.immediates, 1);
      expect(find.text('This version of Everlore has retired'), findsOneWidget);
    });

    testWidgets('failed openStore shows help text under button', (
      tester,
    ) async {
      final rig = TestRig(
        build: 10,
        response: payload(latest: 20, min: 15),
        openUrlResult: false,
      );
      rig.play.immediateOk = false;

      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateBlocked>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Open Google Play and update Everlore to keep playing.'),
        findsNothing,
      );

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(
        find.text('Open Google Play and update Everlore to keep playing.'),
        findsOneWidget,
      );
    });
  });

  group('Update ready notice', () {
    testWidgets('appears on UpdateReadyToRestart and calls restart()', (
      tester,
    ) async {
      final rig = TestRig(build: 17);
      await rig.cubit.check(UpdateTrigger.start);
      await rig.cubit.updateNow();
      rig.play.finishDownload();
      await tester.pump();
      expect(rig.cubit.state, isA<UpdateReadyToRestart>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('Update ready'), findsOneWidget);
      expect(find.text('Restart'), findsOneWidget);

      await tester.tap(find.text('Restart'));
      await tester.pumpAndSettle();

      expect(rig.play.completes, 1);
      expect(rig.cubit.state, isA<UpdateIdle>());
      expect(find.text('Update ready'), findsNothing);
    });
  });

  group('Idle and Downloading', () {
    testWidgets('idle shows nothing extra', (tester) async {
      // Play has nothing newer, so nothing shows.
      final rig = TestRig(build: 20, available: false);
      await rig.cubit.check(UpdateTrigger.start);
      expect(rig.cubit.state, isA<UpdateIdle>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('App Content'), findsOneWidget);
      expect(find.text('A new Everlore is here'), findsNothing);
      expect(
        find.text('This version of Everlore has retired'),
        findsNothing,
      );
      expect(find.text('Update ready'), findsNothing);
    });

    testWidgets('downloading shows nothing extra', (tester) async {
      final rig = TestRig(build: 17);
      await rig.cubit.check(UpdateTrigger.start);
      await rig.cubit.updateNow();
      expect(rig.cubit.state, isA<UpdateDownloading>());

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(cubit: rig.cubit, navKey: navKey),
      );
      await tester.pumpAndSettle();

      expect(find.text('App Content'), findsOneWidget);
      expect(find.text('A new Everlore is here'), findsNothing);
      expect(
        find.text('This version of Everlore has retired'),
        findsNothing,
      );
      expect(find.text('Update ready'), findsNothing);
    });
  });

  group('Responsive and large text layout', () {
    testWidgets('nothing overflows at 320 px with textScaler 1.3', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const longNotes = [
        'A very detailed first announcement line about grand new story features and fixes.',
        'A second very thorough and descriptive line detailing the realm improvements.',
        'A third narrative line ensuring complete coverage of all changes in this release.',
      ];

      // 1. Test sheet at 320px + textScaler 1.3
      final sheetRig = TestRig(
        build: 17,
        response: payload(latest: 20, notes: longNotes),
      );
      await sheetRig.cubit.check(UpdateTrigger.start);
      final navKey1 = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(
          cubit: sheetRig.cubit,
          navKey: navKey1,
          textScaler: const TextScaler.linear(1.3),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A new Everlore is here'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Dismiss sheet
      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();

      // 2. Test blocked screen at 320px + textScaler 1.3 (with error text shown)
      final blockedRig = TestRig(
        build: 10,
        response: payload(latest: 20, min: 15, notes: longNotes),
        openUrlResult: false,
      );
      blockedRig.play.immediateOk = false;
      await blockedRig.cubit.check(UpdateTrigger.start);
      final navKey2 = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(
          cubit: blockedRig.cubit,
          navKey: navKey2,
          textScaler: const TextScaler.linear(1.3),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MustUpdateScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Trigger failed open to also display error text
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(
        find.text('Open Google Play and update Everlore to keep playing.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // 3. Test update ready notice at 320px + textScaler 1.3
      final readyRig = TestRig(build: 17);
      await readyRig.cubit.check(UpdateTrigger.start);
      await readyRig.cubit.updateNow();
      readyRig.play.finishDownload();
      await tester.pump();
      final navKey3 = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(
          cubit: readyRig.cubit,
          navKey: navKey3,
          textScaler: const TextScaler.linear(1.3),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(UpdateReadyNotice), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
