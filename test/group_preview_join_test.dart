import 'dart:async';

import 'package:everlore/core/guest/guest_session.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/features/group_chat/presentation/screens/group_preview_screen.dart';
import 'package:everlore/features/group_chat/state/chats_cubit.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:everlore/shared/models/world_instance.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:everlore/shared/widgets/neu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'features/group_chat/fakes.dart';

User _user({required bool guest}) =>
    User(id: 'u1', email: '', username: 'wanderer', tier: 'free', guest: guest);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GuestSession session;
  late GoRouter router;
  var creates = 0;
  var refuse = true;
  var other = false;
  Future<List<WorldInstance>> Function() loader = () async => const [];

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await guide.onSignedOut();
    await guide.setOptOut(true);
    session = GuestSession();
    GuestSession.replaceInstance(session);
    session.noteUser(_user(guest: true));
    creates = 0;
    refuse = true;
    other = false;
    loader = () async => const [];
  });
  tearDown(() async {
    GuestSession.replaceInstance(GuestSession());
    await guide.setOptOut(false);
    await guide.onSignedOut();
  });

  Future<void> pumpPreview(WidgetTester tester) async {
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => GroupPreviewScreen(
            templateId: 't1',
            template: const WorldTemplate(
              id: 't1',
              creatorId: '',
              title: 'Guild',
              slug: 't1',
              description: 'A circle of friends.',
              kind: 'group',
              members: [TemplateMember(name: 'Jess')],
            ),
            loadSaves: () => loader(),
            createSave: (_) async {
              creates++;
              if (other) throw Exception('boom');
              if (refuse) {
                throw ApiException(
                  statusCode: 403,
                  message: 'Sign in to continue',
                  code: 'sign_in_required',
                );
              }
              return WorldInstance(id: 'new1', templateId: 't1', playerId: 'p');
            },
          ),
        ),
        GoRoute(
          path: '/auth',
          builder: (_, __) => const Scaffold(body: Text('auth page')),
        ),
        GoRoute(
          path: '/group/:id',
          builder: (_, s) =>
              Scaffold(body: Text('room ${s.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider<ChatsCubit>(
        create: (_) => ChatsCubit(
          repository: FakeChatsRepository(),
          loadTemplates: () async => const [],
        ),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> tapJoin(WidgetTester tester) async {
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
  }

  testWidgets('a sign-in refusal shows no notice of its own', (tester) async {
    await pumpPreview(tester);
    await tapJoin(tester);
    expect(creates, 1);
    expect(find.textContaining('sign in'), findsNothing);
    expect(find.text('Could not join that group.'), findsNothing);
    expect(find.text('Join'), findsOneWidget);
  });

  testWidgets('any other failure still shows its notice', (tester) async {
    other = true;
    await pumpPreview(tester);
    await tapJoin(tester);
    expect(creates, 1);
    expect(find.text('Could not join that group.'), findsOneWidget);
  });

  testWidgets('signing in on return carries the join on, once', (tester) async {
    await pumpPreview(tester);
    await tapJoin(tester);
    expect(creates, 1);

    // The sheet's sign-in pushes /auth over the page; the account is saved
    // while it is still on top, then it pops.
    unawaited(router.push('/auth'));
    await tester.pumpAndSettle();
    refuse = false;
    session.noteUser(_user(guest: false));
    await tester.pumpAndSettle();
    expect(creates, 1, reason: 'waits for the page to be showing again');

    router.pop();
    await tester.pumpAndSettle();
    expect(creates, 2);
    expect(find.text('room new1'), findsOneWidget);
  });

  testWidgets('signing in while the page is showing joins at once', (
    tester,
  ) async {
    await pumpPreview(tester);
    await tapJoin(tester);
    refuse = false;
    session.noteUser(_user(guest: false));
    await tester.pumpAndSettle();
    expect(creates, 2);
    expect(find.text('room new1'), findsOneWidget);
  });

  testWidgets('dismissed, or back without signing in: no join', (tester) async {
    await pumpPreview(tester);
    await tapJoin(tester);
    unawaited(router.push('/auth'));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(creates, 1);
    expect(find.text('Join'), findsOneWidget);

    // An account appearing later, with nothing pending, joins nothing.
    refuse = false;
    session.noteUser(_user(guest: false));
    await tester.pumpAndSettle();
    expect(creates, 1);
  });

  group('the button while the save check runs', () {
    NeuButton button(WidgetTester t) =>
        t.widget<NeuButton>(find.byType(NeuButton));

    testWidgets('is lit and waiting, then reads Join', (tester) async {
      final gate = Completer<List<WorldInstance>>();
      loader = () => gate.future;
      await pumpPreview(tester);
      expect(button(tester).loading, isTrue);
      expect(button(tester).onTap, isNotNull, reason: 'not a dead button');
      expect(find.text('Join'), findsNothing);
      gate.complete(const []);
      await tester.pump();
      await tester.pump();
      expect(button(tester).loading, isFalse);
      expect(find.text('Join'), findsOneWidget);
    });

    testWidgets('resolves to Open when a save exists', (tester) async {
      loader = () async => [
        WorldInstance(id: 's1', templateId: 't1', playerId: 'p'),
      ];
      await pumpPreview(tester);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('a failed check falls back to Join', (tester) async {
      loader = () async => throw Exception('offline');
      await pumpPreview(tester);
      expect(button(tester).loading, isFalse);
      expect(find.text('Join'), findsOneWidget);
    });
  });
}
