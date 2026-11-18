import 'package:everlore/core/guest/guest_session.dart';
import 'package:everlore/core/guest/keep_story_host.dart';
import 'package:everlore/core/guest/keep_story_sheet.dart';
import 'package:everlore/core/guest/sign_in_required.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

User _user({required bool guest, int turns = 0}) => User(
  id: 'u1',
  email: '',
  username: 'wanderer',
  tier: 'free',
  guest: guest,
  guestTurns: turns,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GuestSession session;
  setUp(() {
    session = GuestSession();
    GuestSession.replaceInstance(session);
    session.noteUser(_user(guest: true));
  });
  tearDown(() => GuestSession.replaceInstance(GuestSession()));

  /// Pumps a router with a tab root `/discover`, a pushed `/group-preview/t1`
  /// and a stub `/auth`; returns the router.
  Future<GoRouter> pump(WidgetTester tester, {required String start}) async {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/discover',
          builder: (_, __) => const Scaffold(body: Text('discover')),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, __) => const Scaffold(body: Text('profile')),
        ),
        GoRoute(
          path: '/group-preview/:id',
          builder: (_, __) => const Scaffold(body: Text('preview')),
        ),
        GoRoute(
          path: '/auth',
          builder: (_, __) => const Scaffold(body: Text('auth')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        builder: (_, child) =>
            KeepStoryHost(routerOverride: router, child: child!),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> raiseAndSignIn(WidgetTester tester) async {
    SignInRequired.raise();
    // The host shows the sheet after the next frame; nothing else asks for one.
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in to keep it'));
    await tester.pumpAndSettle();
  }

  String? authUri(GoRouter r) {
    // A pushed page is an imperative match; the config's own uri is its base.
    final c = r.routerDelegate.currentConfiguration;
    final last = c.matches.last;
    return last is ImperativeRouteMatch
        ? last.matches.uri.toString()
        : c.uri.toString();
  }

  testWidgets('a pushed page (not a play path) signs in with from=story', (
    tester,
  ) async {
    final router = await pump(tester, start: '/discover');
    router.push('/group-preview/t1');
    await tester.pumpAndSettle();
    await raiseAndSignIn(tester);
    expect(find.text('auth'), findsOneWidget);
    expect(authUri(router), '/auth?from=story');
  });

  testWidgets('a tab root keeps the plain /auth', (tester) async {
    final router = await pump(tester, start: '/discover');
    await raiseAndSignIn(tester);
    expect(authUri(router), '/auth');
  });

  testWidgets('profile keeps the plain /auth even when pushed', (tester) async {
    final router = await pump(tester, start: '/discover');
    router.push('/profile');
    await tester.pumpAndSettle();
    await raiseAndSignIn(tester);
    expect(authUri(router), '/auth');
  });

  group('sheet copy by turns used', () {
    testWidgets('no turns played: the join wording', (tester) async {
      await pump(tester, start: '/discover');
      SignInRequired.raise();
      tester.binding.scheduleFrame();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text(KeepStorySheet.bodyFor(0)), findsOneWidget);
      expect(
        find.textContaining('Sign in to join. Your name'),
        findsOneWidget,
      );
      expect(find.textContaining('played the first part'), findsNothing);
    });

    testWidgets('turns played: today\'s wording', (tester) async {
      session.noteUser(_user(guest: true, turns: 2));
      await pump(tester, start: '/discover');
      SignInRequired.raise();
      tester.binding.scheduleFrame();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.textContaining('played the first part'), findsOneWidget);
      expect(find.textContaining('Sign in to join'), findsNothing);
    });
  });
}
