import 'dart:async';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/notifications/notification_opener.dart';
import 'package:everlore/core/whats_new/presentation/whats_new_card.dart';
import 'package:everlore/core/whats_new/presentation/whats_new_host.dart';
import 'package:everlore/core/whats_new/presentation/whats_new_sheet.dart';
import 'package:everlore/core/whats_new/presentation/whats_new_skeleton.dart';
import 'package:everlore/core/whats_new/release_note.dart';
import 'package:everlore/core/whats_new/whats_new_cubit.dart';
import 'package:everlore/core/whats_new/whats_new_launcher.dart';
import 'package:everlore/core/whats_new/whats_new_page.dart';
import 'package:everlore/features/notifications/data/notifications_repository.dart';
import 'package:everlore/features/notifications/models/app_notification.dart';
import 'package:everlore/features/notifications/presentation/notifications_screen.dart';
import 'package:everlore/features/notifications/presentation/widgets/notification_banner.dart';
import 'package:everlore/features/notifications/state/notifications_cubit.dart';
import 'package:everlore/features/notifications/state/notifications_state.dart';
import 'package:everlore/shared/widgets/everlore_network_image.dart';
import 'package:everlore/shared/widgets/everlore_ring.dart';
import 'package:everlore/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

ReleaseNote sampleNote({
  int build = 20,
  String version = '1.0.20',
  String title = 'Groups you can make yourself',
  String? intro = 'A plain sentence describing this wonderful release.',
  List<ReleaseNoteItem>? items,
  DateTime? publishedAt,
}) {
  return ReleaseNote(
    build: build,
    version: version,
    title: title,
    intro: intro,
    items: items ??
        const [
          ReleaseNoteItem(
            heading: 'Custom Group Stories',
            body: 'Create companions and assemble them into unique adventures.',
            imageUrl: 'https://cdn.example.com/groups.png',
          ),
          ReleaseNoteItem(
            heading: 'Memory Polish',
            body: 'Companions now recall past promises with greater nuance.',
            imageUrl: null,
          ),
        ],
    publishedAt: publishedAt ?? DateTime(2026, 11, 20),
  );
}

class FakeWhatsNewCubit extends Cubit<WhatsNewState>
    implements WhatsNewCubit {
  FakeWhatsNewCubit(super.initial);

  int updateToGetCalls = 0;
  Completer<UpdateToGetResult>? updateCompleter;

  @override
  Duration get timeout => const Duration(seconds: 1);

  @override
  Future<void> load(int build) async {}

  @override
  Future<UpdateToGetResult> updateToGet() async {
    updateToGetCalls++;
    if (updateCompleter != null) {
      return updateCompleter!.future;
    }
    return UpdateToGetResult.updateShown;
  }
}

class _DummyRepo implements NotificationsRepository {
  const _DummyRepo();
  @override
  Future<NotificationsPage> page({String? before}) async =>
      const NotificationsPage(items: [], unread: 0, hasMore: false);
  @override
  Future<int> markIds(List<String> ids) async => 0;
  @override
  Future<int> markAll() async => 0;
  @override
  Future<int> markMedia(String mediaId) async => 0;
}

class _TestNotificationsCubit extends NotificationsCubit {
  _TestNotificationsCubit(NotificationsState initial)
      : super(
          repository: const _DummyRepo(),
          frames: const Stream.empty(),
          connection: const Stream.empty(),
        ) {
    emit(initial);
  }

  final openedItems = <AppNotification>[];

  @override
  Future<void> load() async {}

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> markAllRead() async {}

  @override
  Future<OpenResult> open(AppNotification item) async {
    openedItems.add(item);
    return OpenResult.opened;
  }
}

Widget buildTestApp({
  required Widget child,
  TextScaler? textScaler,
  GlobalKey<NavigatorState>? navKey,
}) {
  return MaterialApp(
    navigatorKey: navKey,
    theme: NexusTheme.dark,
    builder: (context, routerChild) {
      final base = routerChild ?? child;
      if (textScaler != null) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: base,
        );
      }
      return base;
    },
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("What's new page - ready states and layout", () {
    testWidgets(
      'ready with and without images, with no layout jump: card heights are stable before and after an image resolves, or the 16:9 space is reserved',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 1200 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final note = sampleNote();
        final cubit = FakeWhatsNewCubit(
          WhatsNewReady(note, behind: false),
        );

        await tester.pumpWidget(
          buildTestApp(
            child: WhatsNewPage(
              releaseBuild: 20,
              cubit: cubit,
            ),
          ),
        );

        // Header and metadata checks
        expect(find.text("WHAT'S NEW"), findsOneWidget);
        expect(find.text('Groups you can make yourself'), findsOneWidget);
        expect(find.text('Version 1.0.20 · Nov 20, 2026'), findsOneWidget);
        expect(
          find.text('A plain sentence describing this wonderful release.'),
          findsOneWidget,
        );

        // Cards check
        final cards = find.byType(WhatsNewCard);
        expect(cards, findsNWidgets(2));

        // Card 1 has an image: 16:9 space is reserved by AspectRatio
        final card1 = cards.at(0);
        final card1AspectRatio = find.descendant(
          of: card1,
          matching: find.byType(AspectRatio),
        );
        expect(card1AspectRatio, findsOneWidget);
        final aspectWidget = tester.widget<AspectRatio>(card1AspectRatio);
        expect(aspectWidget.aspectRatio, 16 / 9);

        // Measure Card 1 height before resolution
        final heightBefore = tester.getSize(card1).height;
        expect(heightBefore, greaterThan(0));

        // Pump and let any animations or frames settle
        await tester.pumpAndSettle();

        // Measure Card 1 height after resolution - height is completely stable (no layout jump)
        final heightAfter = tester.getSize(card1).height;
        expect(heightAfter, equals(heightBefore));

        // Card 2 has no image: AspectRatio is not present in Card 2
        final card2 = cards.at(1);
        final card2AspectRatio = find.descendant(
          of: card2,
          matching: find.byType(AspectRatio),
        );
        expect(card2AspectRatio, findsNothing);
      },
    );
  });

  group("What's new page - behind update button", () {
    testWidgets('the behind button calls updateToGet() and is absent when not behind', (
      tester,
    ) async {
      // 1. Behind is true: button is present and triggers updateToGet with progress ring
      final completer = Completer<UpdateToGetResult>();
      final behindCubit = FakeWhatsNewCubit(
        WhatsNewReady(sampleNote(), behind: true),
      )..updateCompleter = completer;

      await tester.pumpWidget(
        buildTestApp(
          child: WhatsNewPage(
            releaseBuild: 20,
            cubit: behindCubit,
          ),
        ),
      );

      final buttonFinder = find.text('Update to get this');
      expect(buttonFinder, findsOneWidget);

      // Tap the button
      await tester.tap(buttonFinder);
      await tester.pump();

      // Expect opening progress ring and copy while awaiting result
      expect(behindCubit.updateToGetCalls, 1);
      expect(find.text('Opening…'), findsOneWidget);
      expect(find.byType(EverloreRing), findsOneWidget);

      // Complete the action
      completer.complete(UpdateToGetResult.updateShown);
      await tester.pumpAndSettle();

      // 2. Behind is false: button is absent
      final notBehindCubit = FakeWhatsNewCubit(
        WhatsNewReady(sampleNote(), behind: false),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: WhatsNewPage(
            releaseBuild: 20,
            cubit: notBehindCubit,
          ),
        ),
      );

      expect(find.text('Update to get this'), findsNothing);
      expect(find.text('Opening…'), findsNothing);
    });
  });

  group("What's new page - loading skeleton and gone state", () {
    testWidgets('loading skeleton is displayed during loading', (tester) async {
      final cubit = FakeWhatsNewCubit(const WhatsNewLoading());

      await tester.pumpWidget(
        buildTestApp(
          child: WhatsNewPage(
            releaseBuild: 20,
            cubit: cubit,
          ),
        ),
      );

      expect(find.byType(WhatsNewSkeleton), findsOneWidget);
      expect(find.byType(LoadingShimmer), findsWidgets);
    });

    testWidgets('gone state displays message and Back button which pops', (
      tester,
    ) async {
      final cubit = FakeWhatsNewCubit(const WhatsNewGone());
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          theme: NexusTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WhatsNewPage(
                      releaseBuild: 20,
                      cubit: cubit,
                    ),
                  ),
                ),
                child: const Text('Open Page'),
              ),
            ),
          ),
        ),
      );

      // Navigate to WhatsNewPage
      await tester.tap(find.text('Open Page'));
      await tester.pumpAndSettle();

      expect(
        find.text('This update note is no longer here.'),
        findsOneWidget,
      );
      final backButton = find.text('Back');
      expect(backButton, findsOneWidget);

      // Tap Back: page is popped back to home
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.text('Open Page'), findsOneWidget);
      expect(
        find.text('This update note is no longer here.'),
        findsNothing,
      );
    });
  });

  group("What's new sheet", () {
    testWidgets(
      "the sheet's three rows, See everything navigates and Got it closes",
      (tester) async {
        final fourItemNote = sampleNote(
          items: const [
            ReleaseNoteItem(
              heading: 'Item One',
              body: 'Body one text goes here.',
              imageUrl: 'https://cdn.example.com/one.png',
            ),
            ReleaseNoteItem(
              heading: 'Item Two',
              body: 'Body two text without image.',
              imageUrl: null,
            ),
            ReleaseNoteItem(
              heading: 'Item Three',
              body: 'Body three text with image.',
              imageUrl: 'https://cdn.example.com/three.png',
            ),
            ReleaseNoteItem(
              heading: 'Item Four',
              body: 'Body four text that should be ignored by the sheet.',
              imageUrl: null,
            ),
          ],
        );

        final launcher = WhatsNewLauncher();
        final navKey = GlobalKey<NavigatorState>();
        int? seeEverythingBuild;

        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navKey,
            theme: NexusTheme.dark,
            home: WhatsNewHost(
              launcher: launcher,
              navigatorKey: navKey,
              child: const Scaffold(body: Text('App Home')),
            ),
          ),
        );

        // Show sheet via direct showWhatsNewSheet
        unawaited(
          showWhatsNewSheet(
            context: navKey.currentState!.overlay!.context,
            note: fourItemNote,
            launcher: launcher,
            onSeeEverything: (build) => seeEverythingBuild = build,
          ),
        );
        await tester.pumpAndSettle();

        // Verify sheet content
        expect(find.text("WHAT'S NEW"), findsOneWidget);
        expect(find.text('Groups you can make yourself'), findsOneWidget);

        // First 3 items are present
        expect(find.text('Item One'), findsOneWidget);
        expect(find.text('Item Two'), findsOneWidget);
        expect(find.text('Item Three'), findsOneWidget);
        // 4th item is omitted
        expect(find.text('Item Four'), findsNothing);

        // Item Two has no image, so it renders the sparkle mark (Icons.auto_awesome)
        expect(find.byIcon(Icons.auto_awesome), findsOneWidget);

        // Tap "See everything"
        final seeEverythingButton = find.text('See everything');
        expect(seeEverythingButton, findsOneWidget);
        await tester.tap(seeEverythingButton);
        await tester.pumpAndSettle();

        // Sheet closed and navigated
        expect(seeEverythingBuild, equals(20));
        expect(find.text('Groups you can make yourself'), findsNothing);

        // 2. Test "Got it" closes the sheet
        unawaited(
          showWhatsNewSheet(
            context: navKey.currentState!.overlay!.context,
            note: fourItemNote,
            launcher: launcher,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Got it'), findsOneWidget);

        await tester.tap(find.text('Got it'));
        await tester.pumpAndSettle();

        expect(find.text('Got it'), findsNothing);
      },
    );
  });

  group('Notifications row and banner for whatsNew', () {
    testWidgets('the bell row for whatsNew renders the sparkle mark and no cover', (
      tester,
    ) async {
      final item = AppNotification(
        id: 'n1',
        type: 'whats_new',
        instanceId: '',
        title: 'New Everlore Features',
        body: 'Explore groups and companion memories.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        releaseBuild: 20,
        imageUrl: 'https://cdn.example.com/cover.png',
      );

      final notificationsCubit = _TestNotificationsCubit(
        NotificationsState(
          items: [item],
          hasLoaded: true,
          unread: 1,
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: BlocProvider<NotificationsCubit>.value(
            value: notificationsCubit,
            child: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Finds the round gold sparkle mark
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);

      // Verifies no world cover is rendered
      expect(find.byType(EverloreNetworkImage), findsNothing);

      // Single line title and body
      expect(find.text('New Everlore Features'), findsOneWidget);
      expect(find.text('Explore groups and companion memories.'), findsOneWidget);
    });

    testWidgets('the notification banner for whatsNew renders the sparkle mark', (
      tester,
    ) async {
      final item = AppNotification(
        id: 'n2',
        type: 'whats_new',
        instanceId: '',
        title: 'New Release Available',
        body: 'Check out the latest updates.',
        createdAt: DateTime.now(),
        releaseBuild: 20,
        imageUrl: 'https://cdn.example.com/banner.png',
      );

      final notificationsCubit = _TestNotificationsCubit(
        NotificationsState(
          banner: NotificationBanner(item, 1),
          hasLoaded: true,
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: BlocProvider<NotificationsCubit>.value(
            value: notificationsCubit,
            child: const NotificationBannerHost(
              child: Scaffold(body: Text('Banner Test App')),
            ),
          ),
        ),
      );
      await tester.pump();

      // Renders sparkle mark icon
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
      expect(find.byType(EverloreNetworkImage), findsNothing);
    });
  });

  group('Responsive and large text layout', () {
    testWidgets('no overflow at 320 px with textScaler 1.3, for the page and the sheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final longNote = sampleNote(
        title: 'An Extremely Elaborate and Extended Title For What Is New In This Great Release',
        intro: 'A very lengthy and narrative introduction sentence setting the stage for every magnificent chronicle update across all realms.',
        items: const [
          ReleaseNoteItem(
            heading: 'A Very Long Heading Describing An Immensely Rich System Feature',
            body: 'This is an extensive body description detailing the intricate mechanics, options, character dialog, and endless possibilities now unlocked for every adventurer.',
            imageUrl: 'https://cdn.example.com/long.png',
          ),
          ReleaseNoteItem(
            heading: 'Second Elaborate Heading Without Any Art Assets',
            body: 'Another very substantial paragraph of narrative copy ensuring text scaling causes maximum stress on line wrapping and layout constraints.',
            imageUrl: null,
          ),
          ReleaseNoteItem(
            heading: 'Third Heading For The Final Card In The Release List',
            body: 'Further explanations of fixes, story engine improvements, and stability tuning throughout the tome.',
            imageUrl: 'https://cdn.example.com/third.png',
          ),
        ],
      );

      // 1. Test WhatsNewPage at 320 px + textScaler 1.3
      final pageCubit = FakeWhatsNewCubit(
        WhatsNewReady(longNote, behind: true),
      );

      await tester.pumpWidget(
        buildTestApp(
          textScaler: const TextScaler.linear(1.3),
          child: WhatsNewPage(
            releaseBuild: 20,
            cubit: pageCubit,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("WHAT'S NEW"), findsOneWidget);
      expect(find.text('Update to get this'), findsOneWidget);

      // 2. Test WhatsNewSheetWidget at 320 px + textScaler 1.3
      final launcher = WhatsNewLauncher();
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        buildTestApp(
          navKey: navKey,
          textScaler: const TextScaler.linear(1.3),
          child: const Scaffold(body: Text('Sheet Test Base')),
        ),
      );

      unawaited(
        showWhatsNewSheet(
          context: navKey.currentState!.overlay!.context,
          note: longNote,
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('See everything'), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);

      // Dismiss sheet
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
