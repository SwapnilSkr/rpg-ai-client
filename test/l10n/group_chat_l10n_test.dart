import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/l10n/story_strings.dart';
import 'package:everlore/core/l10n/text_fold.dart';
import 'package:everlore/features/group_chat/models/group_chat_models.dart';
import 'package:everlore/features/group_chat/models/group_draft.dart';
import 'package:everlore/features/group_chat/models/group_language_offer.dart';
import 'package:everlore/features/group_chat/presentation/screens/chats_screen.dart';
import 'package:everlore/features/group_chat/presentation/screens/create_group_screen.dart';
import 'package:everlore/features/group_chat/presentation/screens/group_room_screen.dart';
import 'package:everlore/features/group_chat/presentation/widgets/create_group/group_person_editor_sheet.dart';
import 'package:everlore/features/group_chat/presentation/widgets/group_composer.dart';
import 'package:everlore/features/group_chat/presentation/widgets/members_sheet.dart';
import 'package:everlore/features/group_chat/state/chats_cubit.dart';
import 'package:everlore/features/group_chat/state/chats_read_marks.dart';
import 'package:everlore/features/group_chat/state/create_group_cubit.dart';
import 'package:everlore/features/group_chat/state/group_chat_cubit.dart';
import 'package:everlore/features/group_chat/state/group_intro_seen.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/group_chat/fakes.dart';

class _NoOpReadMarks implements ChatsReadMarks {
  const _NoOpReadMarks();

  @override
  Future<Map<String, DateTime>> read() async => <String, DateTime>{};

  @override
  Future<void> write(Map<String, DateTime> marks) async {}
}

class _SeenIntroStore extends GroupIntroSeen {
  @override
  Future<Set<String>> read() async => {'inst_1'};

  @override
  Future<void> add(String instanceId) async {}
}

Widget _wrapApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: EverloreTheme.dark,
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: home,
      ),
    ),
  );
}

void _setPhoneSize(WidgetTester tester, {Size size = const Size(360, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });
}

GroupDraft _sampleDraft() {
  return const GroupDraft(
    id: 'grp_1',
    title: 'Night Shift',
    description: 'Three friends running the late desk.',
    seedPrompt: 'Everyone arrives just after midnight.',
    globalLore: 'A quiet harbor station.',
    topics: ['coffee', 'old rumors'],
    openingLines: [
      GroupOpeningLine(name: 'José', text: 'Did anyone lock the dock?'),
    ],
    cast: [
      GroupDraftPerson(
        name: 'José',
        age: 26,
        role: 'Night clerk',
        appearance: 'Dark curls, tired grin',
        persona: 'Dry humor, loyal',
        speech: 'Short sentences.',
        wants: 'Keep the place running.',
        talkativeness: 0.55,
        startBond: 'friend',
        voice: ['Still awake?'],
        firstTexts: ['Hey, you up?', 'Coffee is on.', 'Need a hand.'],
        statuses: {
          'morning': 'Sleeping in',
          'afternoon': 'Making coffee',
          'evening': 'Heading to work',
          'night': 'At the front desk',
        },
      ),
      GroupDraftPerson(
        name: 'Álvaro',
        age: 29,
        role: 'Mechanic',
        appearance: 'Grease on sleeves',
        persona: 'Calm and stubborn',
        speech: 'Measured.',
        wants: 'Fix the generator.',
        talkativeness: 0.25,
        startBond: 'rival',
        voice: ['Check the fuse.'],
        firstTexts: ['Got a minute?', 'Found a leak.', 'Come see this.'],
        statuses: {
          'morning': 'In the shop',
          'afternoon': 'Testing valves',
          'evening': 'Cleaning tools',
          'night': 'On standby',
        },
      ),
    ],
  );
}

GroupChatCubit _loadedRoomCubit(FakeGateway gateway, FakeClock clock) {
  final cubit = GroupChatCubit(
    instanceId: 'inst_1',
    gateway: gateway,
    clock: clock,
    introSeen: _SeenIntroStore(),
  );
  cubit.start();
  gateway.pushLoaded({
    'data': {
      'instance': {
        'id': 'inst_1',
        'pending_from': ['c_alvaro'],
      },
      'template': {
        'title': 'Harbor Crew',
        'description': 'Late night shifts at the pier.',
        'is_nsfw_capable': false,
      },
      'characters': [
        {
          'id': 'c_jose',
          'canonical_name': 'José',
          'role': 'Night clerk',
        },
        {
          'id': 'c_alvaro',
          'canonical_name': 'Álvaro',
          'role': 'Mechanic',
        },
      ],
      'recentEvents': [
        {
          '_id': 'ev_1',
          'sequence': 1,
          'player_input': 'Anyone around?',
          'created_at': '2026-11-04T11:55:00.000Z',
          'data': {
            'player_input': 'Anyone around?',
            'lines': [
              {
                'character_id': 'c_jose',
                'name': 'José',
                'text': 'Right here at the desk.',
                'shown_at': '2026-11-04T11:56:00.000Z',
              },
            ],
          },
        },
      ],
      'eventWindow': {'hasOlder': false},
      'reply_language': 'en',
      'reply_languages': [
        {'code': 'en', 'label': 'English'},
        {'code': 'pt', 'label': 'Português'},
        {'code': 'es', 'label': 'Español'},
      ],
    },
  });
  return cubit;
}

ChatsCubit _loadedChatsCubit() {
  final repo = FakeChatsRepository([
    GroupChatRow(
      instanceId: 'inst_1',
      templateId: 'tpl_1',
      title: 'Harbor Crew',
      last: GroupLastLine(
        from: GroupLastFrom.player,
        text: 'See you at midnight',
        at: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      members: const [GroupMember(id: 'c_jose', name: 'José', role: 'Clerk')],
    ),
  ]);
  return ChatsCubit(
    repository: repo,
    marks: const _NoOpReadMarks(),
    hasSession: () async => true,
    loadTemplates: () async => [
      WorldTemplate(
        id: 'tpl_2',
        creatorId: 'u1',
        title: 'Rooftop Club',
        slug: 'rooftop-club',
        description: 'A rooftop hangout.',
        kind: 'group',
        isPublished: true,
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
  });

  group('(a) English is byte-identical to original copy', () {
    test('every moved English ARB value matches verbatim', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Chats list, All groups, My groups, Preview
      expect(en.groupChatJoinGroupTitle, 'Join a group');
      expect(en.groupChatNoGroupsToJoin, 'No groups to join right now.');
      expect(en.groupChatTitle, 'Chats');
      expect(en.groupChatMakeYourOwn, 'Make your own group');
      expect(en.groupChatYourPeople, 'Your people, your words.');
      expect(en.groupChatYourGroups, 'Your groups');
      expect(
        en.groupChatEmptyPrompt,
        'Group chats are always going. Walk in and say something.',
      );
      expect(en.groupChatJoinGroupHeading, 'JOIN A GROUP');
      expect(en.groupChatSeeAll, 'See all');
      expect(en.groupChatPreviewYou('hello'), 'You: hello');
      expect(en.groupChatTimeMinutes(5), '5m');
      expect(en.groupChatTimeHours(3), '3h');
      expect(en.groupChatTimeDays(2), '2d');
      expect(en.groupChatTimeDate(12, 1), '12/1');
      expect(en.groupChatCreateGroup, 'Create a group');
      expect(en.groupChatNoCreatedGroupsTitle, "You haven't made a group yet.");
      expect(
        en.groupChatNoCreatedGroupsMessage,
        'Write a few people and they start talking.',
      );
      expect(en.groupChatEnteringGroup, 'Entering group');
      expect(en.groupChatJoinError, 'Could not join that group.');
      expect(en.groupChatFallbackTitle, 'Group Chat');
      expect(en.groupChatShowLess, 'Less');
      expect(en.groupChatShowMore, 'More');
      expect(en.groupChatWhosInIt, "WHO'S IN IT");
      expect(en.groupChatBackLabel, 'Back');
      expect(en.groupChatOpenButton, 'Open');
      expect(en.groupChatJoinButton, 'Join');

      // Group room, direct thread, composer, bubbles, sheets
      expect(
        en.groupRoomErrorInsufficientInk,
        'The story ink runs low. Restore your reserve to continue.',
      );
      expect(en.groupRoomErrorOffline, 'You are offline. Reconnecting…');
      expect(
        en.groupRoomErrorBusy,
        'Someone is already replying. One moment…',
      );
      expect(
        en.groupRoomErrorRateLimited,
        'Slow down a moment before sending again.',
      );
      expect(en.groupRoomErrorSignInRequired, 'Sign in to send messages.');
      expect(
        en.groupRoomErrorResting,
        'The ink is resting. It will return soon.',
      );
      expect(
        en.groupRoomErrorNotFound,
        'That conversation could not be found.',
      );
      expect(en.groupRoomErrorRejected, 'That message could not be sent.');
      expect(en.groupRoomErrorFailed, 'Could not complete that request.');
      expect(
        en.groupRoomInkDryBody,
        'Your ink reserve has run dry. Restore your Story Ink to keep the words flowing.',
      );
      expect(en.groupRoomEnteringChat, 'Entering chat');
      expect(en.groupRoomOpenErrorTitle, 'Could not open chat');
      expect(
        en.groupRoomOpenErrorBody,
        'The connection could not be established. Check your network and try again.',
      );
      expect(en.groupRoomAboutTooltip, 'About this group');
      expect(en.groupRoomTabChat, 'Chat');
      expect(en.groupRoomTabActions, 'Actions');
      expect(en.groupRoomNoActionsTitle, 'No actions yet');
      expect(
        en.groupRoomNoActionsBody,
        "Say what you do in the chat, and they'll react.",
      );
      expect(en.groupRoomActionBadge, 'ACTION');
      expect(en.groupRoomBondHeading, 'BOND');
      expect(en.groupRoomSetBondYourself, 'Set it yourself');
      expect(en.groupRoomRecentMomentsHeading, 'RECENT MOMENTS');
      expect(en.groupRoomMessageButton, 'Message');
      expect(
        en.groupRoomComposerActionHint,
        "Say what you do. They'll react.",
      );
      expect(en.groupRoomComposerMessageHint, 'Type a message…');
      expect(en.groupRoomActionModeOnTooltip, 'Action mode on');
      expect(en.groupRoomWriteActionTooltip, 'Write an action');
      expect(en.groupRoomTypingIndicator('José'), 'José is typing…');
      expect(en.groupRoomIntroJoinCta, 'Join the chat');
      expect(en.groupRoomIntroBackCta, 'Back to the chat');
      expect(en.groupRoomIntroWhosHere, "Who's here");
      expect(en.groupRoomChatLanguage, 'Chat language');
      expect(en.groupRoomChatLanguageHeading, 'CHAT LANGUAGE');
      expect(en.groupRoomRewindDialogTitle, 'Rewind the chat?');
      expect(
        en.groupRoomRewindDialogBody,
        'This turn and everything after it will be removed, including later '
        "messages in the group and in direct chats. This can't be undone.",
      );
      expect(en.groupRoomSomeoneFallback, 'Someone');
      expect(en.groupRoomAskForSelfie, 'Ask for a selfie');
      expect(en.groupRoomStatusQueued, 'Queued');
      expect(en.groupRoomStatusSending, 'Sending…');
      expect(en.groupRoomEmptyList, 'The conversation begins with you.');
      expect(en.groupRoomRewinding, 'Rewinding the chat');
      expect(
        en.groupRoomRewindErrorBusy,
        'Wait for the reply to finish, then try again.',
      );
      expect(
        en.groupRoomRewindErrorOffline,
        'You are offline. Try again once you are back.',
      );
      expect(en.groupRoomRewindErrorSignIn, 'Sign in to rewind this chat.');
      expect(
        en.groupRoomRewindErrorFailed,
        'Could not rewind the chat. Please try again.',
      );
      expect(en.groupRoomSelfieFailed, "This picture didn't come through.");
      expect(
        en.groupRoomSelfieRestingTomorrow('9:00 AM'),
        'More pictures tomorrow at 9:00 AM',
      );
      expect(
        en.groupRoomSelfieRestingToday('5:00 PM'),
        'More pictures at 5:00 PM',
      );
      expect(en.groupRoomSelfieTapForPicture, 'Tap for the picture');
      expect(en.groupRoomNoDirectMessagesYet, 'No direct messages yet');
      expect(en.groupRoomMembersHeading, 'MEMBERS');
      expect(en.groupRoomNoMembersFound, 'No members found');
      expect(en.groupRoomMemberWaiting, 'Waiting');
      expect(en.groupRoomPushAskTitle, 'Hear when they write back?');
      expect(
        en.groupRoomPushAskBody,
        "We'll let you know when someone in your chats writes to you. Never at night.",
      );
      expect(en.groupRoomPushAskConfirm, 'Yes, let me know');

      // Create / edit group flow
      expect(en.groupCreateTitleNew, 'New group');
      expect(en.groupCreateTitleLoading, 'Group');
      expect(en.groupCreateTitleEditing, 'Your group');
      expect(en.groupCreateSaved, 'Saved');
      expect(en.groupCreateStartOver, 'Start over');
      expect(en.groupCreateDeleteGroup, 'Delete group');
      expect(en.groupCreateClosenessJustMet, 'Just met');
      expect(en.groupCreateClosenessFriend, 'Friend');
      expect(en.groupCreateClosenessCrush, 'Has a crush on you');
      expect(en.groupCreateClosenessRival, 'Rival');
      expect(en.groupCreateDeleteTitle, 'Delete this group?');
      expect(
        en.groupCreateDeleteBody,
        'Chats already started with it keep going.',
      );
      expect(en.groupCreateLeaveTitle, 'Leave without saving?');
      expect(en.groupCreateLeaveBody, 'Your unsaved changes will be lost.');
      expect(en.groupCreateLeaveConfirm, 'Leave');
      expect(en.groupCreateLeaveCancel, 'Keep editing');
      expect(en.groupCreateStartOverTitle, 'Start over?');
      expect(
        en.groupCreateStartOverBody,
        'This goes back to what you typed. The writing here will be lost.',
      );
      expect(en.groupCreateStartOverCancel, 'Keep this');
      expect(en.groupCreateStopDraftingTitle, 'Stop writing this group?');
      expect(
        en.groupCreateStopDraftingBody,
        'You can always write it again from the form.',
      );
      expect(en.groupCreateStopDraftingConfirm, 'Stop');
      expect(en.groupCreateStopDraftingCancel, 'Keep waiting');
      expect(
        en.groupCreateDraftingGenericWants,
        'Finding out what they want',
      );
      expect(
        en.groupCreateDraftingGenericTalks,
        'Working out how they talk',
      );
      expect(
        en.groupCreateDraftingGenericLooks,
        'Deciding who they look at first',
      );
      expect(
        en.groupCreateDraftingArgue,
        'Giving them something to argue about',
      );
      expect(
        en.groupCreateDraftingPersonWants('José'),
        'Finding out what José wants',
      );
      expect(
        en.groupCreateDraftingPersonTalks('José'),
        'Working out how José talks',
      );
      expect(
        en.groupCreateDraftingPersonLooks('José'),
        'Deciding who José looks at first',
      );
      expect(en.groupCreateDraftingTitle, 'Writing your group');
      expect(en.groupCreateDraftingEta, 'Usually under a minute.');
      expect(en.groupCreatePersonNumber(1), 'Person 1');
      expect(en.groupCreatePersonNameHint, 'Their name…');
      expect(en.groupCreateClosenessLabel, 'To you, they are');
      expect(en.groupCreateLookLabel, 'How they look');
      expect(
        en.groupCreateLookHint,
        'Tall, lean, dark curls, wireframe glasses…',
      );
      expect(en.groupCreatePersonalityLabel, 'Their personality');
      expect(
        en.groupCreatePersonalityHint,
        'Dry humor, warm underneath, fiercely loyal…',
      );
      expect(en.groupCreateKnowsYouLabel, 'How they know you');
      expect(
        en.groupCreateKnowsYouHint,
        'Met through a climbing partner two summers ago…',
      );
      expect(en.groupCreateRemovePerson, 'Remove this person');
      expect(en.groupCreateDone, 'Done');
      expect(en.groupCreateFormTitleHint, 'Name your group');
      expect(
        en.groupCreateFormSettingLabel,
        'Where do they all know each other from?',
      );
      expect(
        en.groupCreateFormSettingHint,
        'A bouldering gym in Lisbon, old friends…',
      );
      expect(en.groupCreateMatureTitle, 'Mature conversations');
      expect(
        en.groupCreateMatureSubtitle,
        'Everyone in the group is an adult.',
      );
      expect(en.groupCreateWriteMyGroup, 'Write my group');
      expect(en.groupCreateNeedsNameAndLook, 'Still needs a name and a look');
      expect(en.groupCreateNeedsName, 'Still needs a name');
      expect(en.groupCreateNeedsLook, 'Still needs a look');
      expect(en.groupCreateNeedsAge, 'Still needs an age');
      expect(en.groupCreateNeedsMoreDetail, 'Still needs more detail');
      expect(en.groupCreateEditorNeedsLook, 'Needs a look');
      expect(en.groupCreateNewFaceAfterSave, 'New face after you save');
      expect(en.groupCreateAddPerson, 'Add a person');
      expect(en.groupCreateSomeoneNew, 'Someone new');
      expect(en.groupCreateTapToDescribe, 'Tap to describe them');
      expect(en.groupCreatePainting, 'Painting…');
      expect(en.groupCreatePaintAgain, 'Paint again');
      expect(en.groupCreatePaintFace, 'Paint a face');
      expect(
        en.groupCreateRefusedLine,
        "This line can't be saved. Change it.",
      );
      expect(en.groupCreateMissingFaces(1), '1 person still needs a face.');
      expect(en.groupCreateMissingFaces(3), '3 people still need a face.');
      expect(en.groupCreateWhoIsSpeaking, 'Who is speaking?');
      expect(en.groupCreateEditorTitleHint, 'Group title…');
      expect(en.groupCreateEditorDescriptionHint, 'About this group…');
      expect(en.groupCreatePaintEveryone, 'Paint everyone');
      expect(
        en.groupCreateTapAnyoneHint,
        'Tap anyone to read or change them.',
      );
      expect(en.groupCreateTheStoryHeading, 'THE STORY');
      expect(en.groupCreateFoldHowItBegins, 'How it begins');
      expect(
        en.groupCreateSeedPromptHint,
        'Direction for how the group behaves…',
      );
      expect(en.groupCreateFoldSetting, 'The setting');
      expect(
        en.groupCreateGlobalLoreHint,
        'Where this group is and background lore…',
      );
      expect(en.groupCreateFoldTopics, 'What they talk about');
      expect(en.groupCreateTopicsCount(2), '2 topics');
      expect(en.groupCreateFoldOpening, 'The first conversation');
      expect(en.groupCreateLinesCount(3), '3 lines');
      expect(en.groupCreateTopicHint, 'A topic they talk about…');
      expect(en.groupCreateAddTopic, 'Add a topic');
      expect(en.groupCreateAddLine, 'Add a line');
      expect(en.groupCreateSelectSpeaker, 'Select speaker');
      expect(en.groupCreateOpeningLineHint, 'Opening line…');
      expect(en.groupCreateShareButton, 'Share');
      expect(en.groupCreateStartChatting, 'Start chatting');
      expect(en.groupCreateRoleLabel, 'Who they are');
      expect(en.groupCreateRoleHint, 'e.g. The regular, Barista, Rookie…');
      expect(en.groupCreatePaintedFromLook, 'Painted from how they look.');
      expect(
        en.groupCreateFaceWillReset,
        'This face will be painted again after you save.',
      );
      expect(
        en.groupCreateFoldTalkAndWants,
        'How they talk and what they want',
      );
      expect(en.groupCreateSpeechLabel, 'How they talk');
      expect(
        en.groupCreateSpeechHint,
        'Short, punchy sentences. Often drops pronouns.',
      );
      expect(en.groupCreateWantsLabel, 'What they want');
      expect(
        en.groupCreateWantsHint,
        'To push everyone to beat their best times.',
      );
      expect(en.groupCreateTalkativenessLabel, 'How much they talk');
      expect(en.groupCreateTalkativenessQuiet, 'Mostly listens');
      expect(en.groupCreateTalkativenessBalanced, 'Joins in');
      expect(en.groupCreateTalkativenessChatty, 'Talks a lot');
      expect(en.groupCreateIntimacyLabel, 'When it gets intimate');
      expect(
        en.groupCreateIntimacyHint,
        'Direct, attentive, forgets the competition.',
      );
      expect(en.groupCreateFoldVoice, 'Things they say');
      expect(en.groupCreateFoldFirstTexts, 'First messages to you');
      expect(en.groupCreateMessagesCount(3), '3 messages');
      expect(en.groupCreateFoldDay, 'Their day');
      expect(en.groupCreateDaySummary, 'Morning to Night');
      expect(en.groupCreateSampleLines, 'Sample lines');
      expect(en.groupCreateAddButton, 'Add');
      expect(en.groupCreateVoiceLineHint, 'Line they might say…');
      expect(en.groupCreateMessageNumber(1), 'Message 1');
      expect(en.groupCreateFirstTextHint, 'First text they send…');
      expect(en.groupCreateStatusMorning, 'Morning');
      expect(en.groupCreateStatusAfternoon, 'Afternoon');
      expect(en.groupCreateStatusEvening, 'Evening');
      expect(en.groupCreateStatusNight, 'Night');
      expect(
        en.groupCreateStatusMorningHint,
        'What they are doing at morning…',
      );
      expect(
        en.groupCreateStatusAfternoonHint,
        'What they are doing at afternoon…',
      );
      expect(
        en.groupCreateStatusEveningHint,
        'What they are doing at evening…',
      );
      expect(
        en.groupCreateStatusNightHint,
        'What they are doing at night…',
      );
      expect(en.groupCreateCharsLeft(12), '12 left');
    });

    testWidgets(
      'Chats list, room, create-a-group (form & person editor) and members sheet render in English',
      (tester) async {
        _setPhoneSize(tester);

        const forgeUser = User(
          id: 'u1',
          email: 'u@test.com',
          username: 'tester',
          tier: 'premium',
          canForge: true,
        );

        // 1. Chats list
        final chatsCubit = _loadedChatsCubit();
        addTearDown(chatsCubit.close);
        await tester.pumpWidget(
          BlocProvider<ChatsCubit>.value(
            value: chatsCubit,
            child: _wrapApp(
              locale: const Locale('en'),
              home: ChatsScreen(
                readCachedUser: () async => forgeUser,
                resolveUser: () async => forgeUser,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chats'), findsOneWidget);
        expect(find.text('Make your own group'), findsOneWidget);
        expect(find.text('Your groups'), findsOneWidget);
        expect(find.text('JOIN A GROUP'), findsOneWidget);
        expect(find.text('See all'), findsOneWidget);
        expect(find.text('You: See you at midnight'), findsOneWidget);

        // 2. Group room (with a message and the composer)
        final gateway = FakeGateway();
        final clock = FakeClock();
        final roomCubit = _loadedRoomCubit(gateway, clock);
        addTearDown(roomCubit.close);
        await tester.pumpWidget(
          BlocProvider<ChatsCubit>.value(
            value: chatsCubit,
            child: _wrapApp(
              locale: const Locale('en'),
              home: GroupRoomScreen(instanceId: 'inst_1', cubit: roomCubit),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chat'), findsOneWidget);
        expect(find.text('Actions'), findsOneWidget);
        expect(find.text('Right here at the desk.'), findsOneWidget);
        expect(find.text('Type a message…'), findsOneWidget);

        // 3. Members sheet
        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: Scaffold(
              body: MembersSheet(
                cubit: roomCubit,
                state: roomCubit.state,
                onSelectMember: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('MEMBERS'), findsOneWidget);
        expect(find.text('Waiting'), findsOneWidget);
        expect(find.text('No direct messages yet'), findsWidgets);

        // 4. Create-a-group form
        final createCubit = CreateGroupCubit();
        addTearDown(createCubit.close);
        await tester.pumpWidget(
          BlocProvider<CreateGroupCubit>.value(
            value: createCubit,
            child: _wrapApp(
              locale: const Locale('en'),
              home: const CreateGroupScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('New group'), findsOneWidget);
        expect(find.text("WHO'S IN IT"), findsOneWidget);
        expect(find.text('Write my group'), findsOneWidget);

        // 5. Person editor sheet
        final editCubit = CreateGroupCubit(
          loadFn: (_) async => _sampleDraft(),
        );
        addTearDown(editCubit.close);
        await editCubit.load('grp_1');
        await tester.pumpWidget(
          BlocProvider<CreateGroupCubit>.value(
            value: editCubit,
            child: _wrapApp(
              locale: const Locale('en'),
              home: const Scaffold(
                body: GroupPersonEditorSheet(personIndex: 0),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Who they are'), findsOneWidget);
        expect(find.text('How they look'), findsOneWidget);
        expect(find.text('Their personality'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);
      },
    );
  });

  group('(b) pt and es render at 360x800 textScale 1.3 with no overflow', () {
    for (final locale in const [Locale('pt'), Locale('es')]) {
      testWidgets(
        'Chats, room, members sheet, create form, and person editor in ${locale.languageCode}',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          final l10n = lookupAppLocalizations(locale);

          const forgeUser = User(
            id: 'u1',
            email: 'u@test.com',
            username: 'tester',
            tier: 'premium',
            canForge: true,
          );

          // 1. Chats list
          final chatsCubit = _loadedChatsCubit();
          addTearDown(chatsCubit.close);
          await tester.pumpWidget(
            BlocProvider<ChatsCubit>.value(
              value: chatsCubit,
              child: _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: ChatsScreen(
                  readCachedUser: () async => forgeUser,
                  resolveUser: () async => forgeUser,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.groupChatTitle), findsOneWidget);
          expect(find.text(l10n.groupChatMakeYourOwn), findsOneWidget);
          expect(find.text(l10n.groupChatJoinGroupHeading), findsOneWidget);

          // 2. Group room
          final gateway = FakeGateway();
          final clock = FakeClock();
          final roomCubit = _loadedRoomCubit(gateway, clock);
          addTearDown(roomCubit.close);
          await tester.pumpWidget(
            BlocProvider<ChatsCubit>.value(
              value: chatsCubit,
              child: _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: GroupRoomScreen(instanceId: 'inst_1', cubit: roomCubit),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.groupRoomTabChat), findsOneWidget);
          expect(find.text(l10n.groupRoomTabActions), findsOneWidget);
          expect(find.text(l10n.groupRoomComposerMessageHint), findsOneWidget);

          // 3. Members sheet
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              textScale: 1.3,
              home: Scaffold(
                body: MembersSheet(
                  cubit: roomCubit,
                  state: roomCubit.state,
                  onSelectMember: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.groupRoomMembersHeading), findsOneWidget);
          expect(find.text(l10n.groupRoomMemberWaiting), findsOneWidget);

          // 4. Create-a-group form
          final createCubit = CreateGroupCubit();
          addTearDown(createCubit.close);
          await tester.pumpWidget(
            BlocProvider<CreateGroupCubit>.value(
              value: createCubit,
              child: _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: const CreateGroupScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.groupCreateTitleNew), findsOneWidget);
          expect(find.text(l10n.groupCreateWriteMyGroup), findsOneWidget);

          // 5. Person editor sheet
          final editCubit = CreateGroupCubit(
            loadFn: (_) async => _sampleDraft(),
          );
          addTearDown(editCubit.close);
          await editCubit.load('grp_1');
          await tester.pumpWidget(
            BlocProvider<CreateGroupCubit>.value(
              value: editCubit,
              child: _wrapApp(
                locale: locale,
                textScale: 1.3,
                home: const Scaffold(
                  body: GroupPersonEditorSheet(personIndex: 0),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.groupCreateRoleLabel), findsOneWidget);
          expect(find.text(l10n.groupCreateDone), findsOneWidget);
        },
      );
    }
  });

  group('(c) accent-insensitive @-mention matching', () {
    test('foldForMatch normalizes Latin accents and preserves base letters', () {
      expect(foldForMatch('José'), 'jose');
      expect(foldForMatch('JOSE'), 'jose');
      expect(foldForMatch('Álvaro'), 'alvaro');
      expect(foldForMatch('Mercè'), 'merce');
      expect(foldForMatch('Chloé'), 'chloe');
      expect(foldForMatch('Máté'), 'mate');
      expect(foldForMatch('Ñoño'), 'nono');
      expect(foldForMatch('François'), 'francois');
      // NFD decomposed form (e + combining acute accent)
      expect(foldForMatch('Jose\u0301'), 'jose');

      final names = ['José', 'Álvaro', 'John'];
      List<String> findMatches(String q) {
        final fq = foldForMatch(q);
        return names.where((n) => foldForMatch(n).contains(fq)).toList();
      }

      expect(findMatches('jose'), ['José']);
      expect(findMatches('José'), ['José']);
      expect(findMatches('JOSE'), ['José']);
      expect(findMatches('alv'), ['Álvaro']);
      expect(findMatches('john'), ['John']);
      expect(findMatches('xyz'), isEmpty);
    });

    testWidgets(
      'typing @jose in GroupComposer suggests José and choosing it inserts @José ',
      (tester) async {
        _setPhoneSize(tester);

        await tester.pumpWidget(
          _wrapApp(
            locale: const Locale('en'),
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: GroupComposer(
                  members: const [
                    GroupMember(id: 'm1', name: 'José', role: 'Clerk'),
                    GroupMember(id: 'm2', name: 'Álvaro', role: 'Mechanic'),
                    GroupMember(id: 'm3', name: 'John', role: 'Driver'),
                  ],
                  onSend: (_, __) {},
                  onRetryFailed: (_) {},
                  onDiscardFailed: (_) {},
                ),
              ),
            ),
          ),
        );

        final textField = find.byType(TextField);
        await tester.tap(textField);
        await tester.enterText(textField, '@jose');
        await tester.pump();

        expect(find.text('José'), findsOneWidget);
        expect(find.text('Álvaro'), findsNothing);
        expect(find.text('John'), findsNothing);

        await tester.tap(find.text('José'));
        await tester.pump();

        final editable = tester.widget<TextField>(textField);
        expect(editable.controller?.text, '@José ');
      },
    );
  });

  group('(d) plurals for 0, 1, and 2 in en, pt, and es', () {
    test('groupCreateMissingFaces, TopicsCount, LinesCount, MessagesCount', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      // Missing faces
      expect(en.groupCreateMissingFaces(0), '0 people still need a face.');
      expect(en.groupCreateMissingFaces(1), '1 person still needs a face.');
      expect(en.groupCreateMissingFaces(2), '2 people still need a face.');

      expect(
        pt.groupCreateMissingFaces(0),
        '0 pessoas ainda precisam de um rosto.',
      );
      expect(
        pt.groupCreateMissingFaces(1),
        '1 pessoa ainda precisa de um rosto.',
      );
      expect(
        pt.groupCreateMissingFaces(2),
        '2 pessoas ainda precisam de um rosto.',
      );

      expect(
        es.groupCreateMissingFaces(0),
        '0 personas aún necesitan un rostro.',
      );
      expect(
        es.groupCreateMissingFaces(1),
        '1 persona aún necesita un rostro.',
      );
      expect(
        es.groupCreateMissingFaces(2),
        '2 personas aún necesitan un rostro.',
      );

      // Topics count (English stays verbatim "{count} topics")
      expect(en.groupCreateTopicsCount(0), '0 topics');
      expect(en.groupCreateTopicsCount(1), '1 topics');
      expect(en.groupCreateTopicsCount(2), '2 topics');

      expect(pt.groupCreateTopicsCount(0), '0 assuntos');
      expect(pt.groupCreateTopicsCount(1), '1 assunto');
      expect(pt.groupCreateTopicsCount(2), '2 assuntos');

      expect(es.groupCreateTopicsCount(0), '0 temas');
      expect(es.groupCreateTopicsCount(1), '1 tema');
      expect(es.groupCreateTopicsCount(2), '2 temas');

      // Lines count (English stays verbatim "{count} lines")
      expect(en.groupCreateLinesCount(0), '0 lines');
      expect(en.groupCreateLinesCount(1), '1 lines');
      expect(en.groupCreateLinesCount(2), '2 lines');

      expect(pt.groupCreateLinesCount(0), '0 falas');
      expect(pt.groupCreateLinesCount(1), '1 fala');
      expect(pt.groupCreateLinesCount(2), '2 falas');

      expect(es.groupCreateLinesCount(0), '0 líneas');
      expect(es.groupCreateLinesCount(1), '1 línea');
      expect(es.groupCreateLinesCount(2), '2 líneas');

      // Messages count
      expect(en.groupCreateMessagesCount(0), '0 messages');
      expect(en.groupCreateMessagesCount(1), '1 message');
      expect(en.groupCreateMessagesCount(2), '2 messages');

      expect(pt.groupCreateMessagesCount(0), '0 mensagens');
      expect(pt.groupCreateMessagesCount(1), '1 mensagem');
      expect(pt.groupCreateMessagesCount(2), '2 mensagens');

      expect(es.groupCreateMessagesCount(0), '0 mensajes');
      expect(es.groupCreateMessagesCount(1), '1 mensaje');
      expect(es.groupCreateMessagesCount(2), '2 mensajes');
    });
  });

  group('(e) group language strings follow the group language, not app locale', () {
    testWidgets('pt app with an en group resolves English storyStrings', (
      tester,
    ) async {
      late AppLocalizations appL10n;
      late AppLocalizations groupL10n;

      await tester.pumpWidget(
        _wrapApp(
          locale: const Locale('pt'),
          home: Builder(
            builder: (context) {
              appL10n = context.l10n;
              groupL10n = storyStrings('en');
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(appL10n.localeName, 'pt');
      expect(groupL10n.localeName, 'en');
      expect(groupLanguageOfferText('en'), isNull);
      expect(
        groupLanguageOfferText('pt')?.question,
        'Prefere conversar em português?',
      );
    });
  });
}
