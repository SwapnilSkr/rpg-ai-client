import 'package:everlore/features/group_chat/models/group_chat_models.dart';
import 'package:everlore/features/group_chat/presentation/widgets/group_intro_sheet.dart';
import 'package:everlore/features/group_chat/state/group_chat_cubit.dart';
import 'package:everlore/features/group_chat/state/group_chat_state.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:everlore/shared/widgets/everlore_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'features/group_chat/fakes.dart';

/// Counts dismissals; the real store and its "seen" rule are covered in
/// group_intro_test.dart.
class _Cubit extends GroupChatCubit {
  _Cubit([GroupChatState? initial])
      : super(instanceId: instanceId, gateway: FakeGateway()) {
    if (initial != null) emit(initial);
  }
  int dismissed = 0;
  String? setLanguageCode;

  @override
  Future<void> dismissIntro() async => dismissed++;

  @override
  Future<bool> setReplyLanguage(String code) async {
    setLanguageCode = code;
    return true;
  }
}

const _members = [
  GroupMember(id: 'c1', name: 'Aria', role: 'The Singer'),
  GroupMember(id: 'c2', name: 'Finn', role: 'The Guitarist'),
];

GroupChatState _state({
  String description = 'Four friends, one dorm.',
  List<GroupMember> members = _members,
  GroupIntro intro = GroupIntro.first,
  List<StoryLanguage> replyLanguages = const [],
  String replyLanguage = 'en',
  bool changingLanguage = false,
  GroupChatError? languageError,
}) => GroupChatState(
  instanceId: instanceId,
  load: GroupChatLoad.ready,
  description: description,
  members: members,
  intro: intro,
  replyLanguages: replyLanguages,
  replyLanguage: replyLanguage,
  changingLanguage: changingLanguage,
  languageError: languageError,
);

Future<_Cubit> _open(WidgetTester tester, GroupChatState state) async {
  final cubit = _Cubit(state);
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

  testWidgets('the row is absent when replyLanguages is empty', (tester) async {
    await _open(tester, _state(replyLanguages: const []));
    expect(find.text('Chat language'), findsNothing);
  });

  testWidgets('shows the current language own name when present', (
    tester,
  ) async {
    const languages = [
      StoryLanguage(code: 'en', label: 'English'),
      StoryLanguage(code: 'pt', label: 'Português'),
      StoryLanguage(code: 'es', label: 'Español'),
    ];
    await _open(
      tester,
      _state(replyLanguages: languages, replyLanguage: 'en'),
    );
    expect(find.text('Chat language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('a pick calls setReplyLanguage with the code', (tester) async {
    const languages = [
      StoryLanguage(code: 'en', label: 'English'),
      StoryLanguage(code: 'pt', label: 'Português'),
      StoryLanguage(code: 'es', label: 'Español'),
    ];
    final cubit = await _open(
      tester,
      _state(replyLanguages: languages, replyLanguage: 'en'),
    );
    expect(find.text('Chat language'), findsOneWidget);
    await tester.tap(find.text('Chat language'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Español'), findsOneWidget);
    await tester.tap(find.text('Español'));
    await tester.pump();

    expect(cubit.setLanguageCode, 'es');
  });

  testWidgets('shows the small gold ring wait while changingLanguage', (
    tester,
  ) async {
    const languages = [
      StoryLanguage(code: 'en', label: 'English'),
      StoryLanguage(code: 'es', label: 'Español'),
    ];
    await _open(
      tester,
      _state(
        replyLanguages: languages,
        replyLanguage: 'es',
        changingLanguage: true,
      ),
    );
    expect(find.byType(EverloreRing), findsOneWidget);
  });

  testWidgets(
    'shows quiet line on languageError using existing failed save wording',
    (tester) async {
      const languages = [
        StoryLanguage(code: 'en', label: 'English'),
        StoryLanguage(code: 'es', label: 'Español'),
      ];
      await _open(
        tester,
        _state(
          replyLanguages: languages,
          replyLanguage: 'en',
          languageError: GroupChatError.failed,
        ),
      );
      expect(find.text('Could not complete that request.'), findsOneWidget);
    },
  );

  testWidgets(
    'the row follows live cubit state: change, rollback, and changingLanguage show without reopening',
    (tester) async {
      const languages = [
        StoryLanguage(code: 'en', label: 'English'),
        StoryLanguage(code: 'pt', label: 'Português'),
        StoryLanguage(code: 'es', label: 'Español'),
      ];
      final initial = _state(
        replyLanguages: languages,
        replyLanguage: 'en',
      );
      final cubit = await _open(tester, initial);
      expect(find.text('English'), findsOneWidget);

      // Simulates cubit.setReplyLanguage in flight:
      cubit.emit(
        initial.copyWith(
          replyLanguage: 'pt',
          changingLanguage: true,
        ),
      );
      await tester.pump();
      expect(find.text('Português'), findsOneWidget);
      expect(find.byType(EverloreRing), findsOneWidget);

      // Simulates rollback on failure:
      cubit.emit(
        initial.copyWith(
          replyLanguage: 'en',
          changingLanguage: false,
          languageError: GroupChatError.failed,
        ),
      );
      await tester.pump();
      expect(find.text('English'), findsOneWidget);
      expect(find.byType(EverloreRing), findsNothing);
      expect(find.text('Could not complete that request.'), findsOneWidget);
    },
  );

  testWidgets(
    'the sheet opens with snapshot in pt and shows English when live cubit emits en',
    (tester) async {
      const languages = [
        StoryLanguage(code: 'en', label: 'English'),
        StoryLanguage(code: 'pt', label: 'Português'),
        StoryLanguage(code: 'es', label: 'Español'),
      ];
      final snapshot = _state(
        replyLanguages: languages,
        replyLanguage: 'pt',
      );
      final cubit = await _open(tester, snapshot);
      expect(find.text('Português'), findsOneWidget);

      cubit.emit(snapshot.copyWith(replyLanguage: 'en'));
      await tester.pump();

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Português'), findsNothing);
    },
  );
}
