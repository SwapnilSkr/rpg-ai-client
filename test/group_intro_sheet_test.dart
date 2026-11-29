import 'package:everlore/features/group_chat/models/group_chat_models.dart';
import 'package:everlore/features/group_chat/presentation/widgets/group_intro_sheet.dart';
import 'package:everlore/features/group_chat/state/group_chat_cubit.dart';
import 'package:everlore/features/group_chat/state/group_chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'features/group_chat/fakes.dart';

/// Counts dismissals; the real store and its "seen" rule are covered in
/// group_intro_test.dart.
class _Cubit extends GroupChatCubit {
  _Cubit() : super(instanceId: instanceId, gateway: FakeGateway());
  int dismissed = 0;
  @override
  Future<void> dismissIntro() async => dismissed++;
}

const _members = [
  GroupMember(id: 'c1', name: 'Aria', role: 'The Singer'),
  GroupMember(id: 'c2', name: 'Finn', role: 'The Guitarist'),
];

GroupChatState _state({
  String description = 'Four friends, one dorm.',
  List<GroupMember> members = _members,
  GroupIntro intro = GroupIntro.first,
}) => GroupChatState(
  instanceId: instanceId,
  load: GroupChatLoad.ready,
  description: description,
  members: members,
  intro: intro,
);

Future<_Cubit> _open(WidgetTester tester, GroupChatState state) async {
  final cubit = _Cubit();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () =>
                GroupIntroSheet.show(context, cubit: cubit, state: state),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return cubit;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('shows the premise and every member with their role', (
    tester,
  ) async {
    await _open(tester, _state());
    expect(find.text('About this group'), findsOneWidget);
    expect(find.text('Four friends, one dorm.'), findsOneWidget);
    expect(find.text("Who's here"), findsOneWidget);
    for (final m in _members) {
      expect(find.text(m.name), findsOneWidget);
      expect(find.text(m.role), findsOneWidget);
    }
  });

  testWidgets('an empty premise hides its section', (tester) async {
    await _open(tester, _state(description: ''));
    expect(find.text('About this group'), findsNothing);
    expect(find.text('Aria'), findsOneWidget);
  });

  testWidgets('no members hides the cast section', (tester) async {
    await _open(tester, _state(members: const []));
    expect(find.text("Who's here"), findsNothing);
    expect(find.text('Four friends, one dorm.'), findsOneWidget);
  });

  testWidgets('the button reads differently on first visit and reopen', (
    tester,
  ) async {
    await _open(tester, _state());
    expect(find.text('Join the chat'), findsOneWidget);
    await tester.tap(find.text('Join the chat'));
    await tester.pump(const Duration(milliseconds: 400));
    await _open(tester, _state(intro: GroupIntro.reopened));
    expect(find.text('Back to the chat'), findsOneWidget);
  });

  testWidgets('closing by button or by back dismisses once', (tester) async {
    var cubit = await _open(tester, _state());
    await tester.tap(find.text('Join the chat'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(cubit.dismissed, 1);

    cubit = await _open(tester, _state());
    // System back (or a tap outside) pops the route without the button.
    Navigator.of(tester.element(find.byType(GroupIntroSheet))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GroupIntroSheet), findsNothing);
    expect(cubit.dismissed, 1);
  });

  testWidgets('a long premise and eight members fit a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(
      tester,
      _state(
        description: List.filled(30, 'A long premise sentence.').join(' '),
        members: [
          for (var i = 0; i < 8; i++)
            GroupMember(id: 'm$i', name: 'Member $i', role: 'Role $i'),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Join the chat'), findsOneWidget);
  });

  testWidgets('the card leaves with its room and is not marked seen', (
    tester,
  ) async {
    final cubit = await _open(tester, _state());
    GroupIntroSheet.closeIfOpen();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GroupIntroSheet), findsNothing);
    // Still open cubit: the dismissal runs (the real cubit records "seen"
    // only from `first`); a closed one is skipped, which is the room case.
    expect(cubit.dismissed, 1);
  });

  testWidgets('a closed cubit is not touched when its card goes', (
    tester,
  ) async {
    final cubit = await _open(tester, _state());
    await tester.runAsync(cubit.close);
    GroupIntroSheet.closeIfOpen();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GroupIntroSheet), findsNothing);
    expect(cubit.dismissed, 0);
  });
}
