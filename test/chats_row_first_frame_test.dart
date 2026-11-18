import 'dart:async';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/features/group_chat/presentation/screens/chats_screen.dart';
import 'package:everlore/features/group_chat/state/chats_cubit.dart';
import 'package:everlore/features/group_chat/state/chats_read_marks.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/group_chat/fakes.dart';

class _NoMarks implements ChatsReadMarks {
  const _NoMarks();
  @override
  Future<Map<String, DateTime>> read() async => const {};
  @override
  Future<void> write(Map<String, DateTime> marks) async {}
  Future<void> clear() async {}
}

const _forge = User(
  id: 'u',
  email: 'f@test.com',
  username: 'f',
  tier: 'premium',
  canForge: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
  });

  testWidgets('the row is there on the first frame the list is, never inserted '
      'afterwards', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cached = Completer<User?>();
    final live = Completer<User?>();
    final cubit = ChatsCubit(
      repository: FakeChatsRepository(),
      marks: const _NoMarks(),
      loadTemplates: () async => const [],
    );
    addTearDown(cubit.close);
    await cubit.refresh();
    expect(cubit.state.hasLoaded, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        theme: EverloreTheme.dark,
        home: BlocProvider.value(
          value: cubit,
          child: ChatsScreen(
            readCachedUser: () => cached.future,
            resolveUser: () => live.future,
          ),
        ),
      ),
    );
    await tester.pump();

    // The list's data is in, the profile is not: no list yet, so nothing to
    // shift later.
    expect(find.byType(RefreshIndicator), findsNothing);
    expect(find.text('Make your own group'), findsNothing);

    cached.complete(_forge);
    await tester.pump();
    await tester.pump();

    // The list and the row arrive together.
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.text('Make your own group'), findsOneWidget);

    // The live profile arriving changes nothing about the layout.
    final before = tester.getTopLeft(find.text('Make your own group'));
    live.complete(_forge);
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(find.text('Make your own group')), before);
  });

  testWidgets('without forge access the list appears with no row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final cubit = ChatsCubit(
      repository: FakeChatsRepository(),
      marks: const _NoMarks(),
      loadTemplates: () async => const [],
    );
    addTearDown(cubit.close);
    await cubit.refresh();
    await tester.pumpWidget(
      MaterialApp(
        theme: EverloreTheme.dark,
        home: BlocProvider.value(
          value: cubit,
          child: ChatsScreen(
            readCachedUser: () async => null,
            resolveUser: () async => null,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.text('Make your own group'), findsNothing);
  });
}
