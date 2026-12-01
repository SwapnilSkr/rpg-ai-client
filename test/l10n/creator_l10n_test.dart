import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/features/creator/presentation/create_character_screen.dart';
import 'package:everlore/features/creator/presentation/forge_world_screen.dart';
import 'package:everlore/features/creator/presentation/my_worlds_screen.dart';
import 'package:everlore/features/creator/presentation/widgets/autofill_card.dart';
import 'package:everlore/features/creator/presentation/widgets/image_forge.dart';
import 'package:everlore/features/creator/presentation/widgets/my_world_card.dart';
import 'package:everlore/features/creator/presentation/widgets/publish_world_sheet.dart';
import 'package:everlore/features/creator/presentation/widgets/voice_picker.dart';
import 'package:everlore/features/creator/presentation/widgets/world_review_notice_card.dart';
import 'package:everlore/features/creator/presentation/widgets/world_status_chip.dart';
import 'package:everlore/shared/models/world_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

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

WorldTemplate _sampleWorld({
  bool isPublished = true,
  String? visibility = 'public',
  String? reviewStatus = 'changes_requested',
  String? reviewNote = 'Clarify the opening scene.',
}) {
  return WorldTemplate(
    id: 'tpl_1',
    creatorId: 'u_1',
    title: 'The Ashen Vale',
    slug: 'the-ashen-vale',
    description: 'A quiet valley of embers and old oaths.',
    isSentient: false,
    isNsfwCapable: false,
    isPublished: isPublished,
    visibility: visibility,
    reviewStatus: reviewStatus,
    reviewNote: reviewNote,
    seedPrompt: 'Grim, sparing, and never cruel for sport.',
    globalLore: 'In the age before the Sundering, five houses kept the gates.',
    sceneTags: const ['combat', 'mystery'],
    baseStatsTemplate: const {
      'health': StatDefinition(
        defaultValue: 100,
        min: 0,
        max: 100,
        description: 'How much harm you can take before you fall.',
      ),
    },
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
  );
}

Future<void> _pumpCreatorSurfaces(
  WidgetTester tester, {
  required Locale locale,
  required double textScale,
}) async {
  final l10n = lookupAppLocalizations(locale);

  // 1. Forge world: step 0 -> 1 -> 2 -> 3 -> 4
  final existing = _sampleWorld();
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: ForgeWorldScreen(existing: existing),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepEssence), findsOneWidget);
  expect(find.text(l10n.forgeHeaderEditWorld), findsOneWidget);
  expect(find.text(l10n.forgeAutofillSummon), findsOneWidget);

  // Step 0 -> Step 1 (Oracle's Voice)
  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepVoice), findsOneWidget);
  expect(find.text(l10n.forgeVoiceTipsTitle), findsOneWidget);

  // Step 1 -> Step 2 (Ancient Lore)
  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepLore), findsOneWidget);
  expect(find.text(l10n.forgeStoryThreadsHeading), findsOneWidget);

  // Step 2 -> Step 3 (Vital Forces)
  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepForces), findsOneWidget);
  expect(find.text(l10n.forgeQuickAddHeading), findsOneWidget);
  expect(find.text(l10n.forgeSummaryHeading), findsOneWidget);

  // Step 3 -> Step 4 (Portrait)
  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepPortrait), findsOneWidget);
  expect(find.text(l10n.forgeSubmitButton), findsOneWidget);

  // 2. My worlds (signed-out gate renders without network)
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const MyWorldsScreen(),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text(l10n.exploreFilterWorlds), findsOneWidget);
  expect(find.text(l10n.myWorldsUnauthTitle), findsOneWidget);

  // 3. My world card + review notice + publish sheet
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              WorldReviewNoticeCard(
                template: existing,
                onDismiss: () {},
                onEdit: () {},
              ),
              const SizedBox(height: 12),
              MyWorldCard(
                template: existing,
                onEdit: () {},
                onTap: () {},
                onDelete: () async => true,
                onMakePrivate: () {},
                onShareWithAll: () {},
              ),
              const SizedBox(height: 12),
              PublishWorldSheet(template: existing),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(
    find.text(l10n.myWorldsReviewNeedsChanges(existing.title)),
    findsOneWidget,
  );
  expect(find.text(l10n.myWorldsReviewEditWorld), findsOneWidget);
  expect(find.text(l10n.myWorldsStatusChangesRequested), findsOneWidget);
  expect(find.text(l10n.forgePublishWorldTitle), findsOneWidget);

  // 4. Create character: step 0 -> 1 -> 2
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: const CreateCharacterScreen(),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text(l10n.createCharacterHeaderTitle), findsOneWidget);
  expect(find.text(l10n.createCharacterStepWho), findsOneWidget);

  // Fill required fields on step 0 so Continue is enabled
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'Mira');
  await tester.enterText(fields.at(1), 'A quiet archivist');
  await tester.enterText(
    fields.at(2),
    'Observant, patient, remembers every promise.',
  );
  await tester.pump();

  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.createCharacterStepVoice), findsOneWidget);
  expect(find.text(l10n.forgeVoicePickerDefaultLabel), findsOneWidget);

  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pumpAndSettle();
  expect(find.text(l10n.forgeStepPortrait), findsOneWidget);
  expect(find.text(l10n.createCharacterSubmitButton), findsOneWidget);

  // 5. Standalone widgets: VoicePicker, ImageForge, AutofillLauncher (busy)
  await tester.pumpWidget(
    _wrapApp(
      locale: locale,
      textScale: textScale,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AutofillLauncher(
                target: 'world',
                busy: true,
                error: null,
                isSentient: false,
                isNsfwCapable: false,
                onSetSentient: (_) {},
                onSetNsfw: (_) {},
                onGenerate: (_) {},
              ),
              const SizedBox(height: 12),
              VoicePicker(
                selected: '',
                onSelect: (_) {},
                onNotesChanged: (_) {},
              ),
              const SizedBox(height: 12),
              ImageForge(
                imageUrl: '',
                prompt: '',
                busy: false,
                error: null,
                onPromptChanged: (_) {},
                onGenerate: () {},
                onUpload: (_, __) async {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(find.text(l10n.forgeAutofillDrafting), findsOneWidget);
  expect(find.text(l10n.forgeAutofillConjuring('world')), findsOneWidget);
  expect(find.text(l10n.forgeImageHeading), findsOneWidget);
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

      // Forge route
      expect(en.forgeRouteSignInTitle, 'Sign in to forge');
      expect(
        en.forgeRouteSignInBody,
        'You need an account to use the arcane forge.',
      );
      expect(en.forgeRouteUpgradeTitle, 'Ascend to forge');
      expect(
        en.forgeRouteUpgradeBody,
        'World creation is granted to Premium and Creator wielders. You can upgrade from your profile.',
      );
      expect(en.forgeRouteLoadingWorld, 'Loading world…');
      expect(en.forgeRouteLoadErrorTitle, 'Could not load world');
      expect(
        en.forgeRouteLoadErrorFallback,
        'Could not open this world for forging.',
      );

      // My worlds screen
      expect(en.myWorldsSubtitle, 'Your creations');
      expect(en.myWorldsNoMatching, 'No matching worlds');
      expect(en.myWorldsNoWorldsYet, 'No worlds yet');
      expect(en.myWorldsCount(1), '1 world');
      expect(en.myWorldsCount(3), '3 worlds');
      expect(en.myWorldsSearchTooltip, 'Search worlds');
      expect(en.myWorldsDraftsSection(1), '1 DRAFTS');
      expect(en.myWorldsDraftsSection(2), '2 DRAFTS');
      expect(en.myWorldsPublishedSection(1), '1 PUBLISHED');
      expect(en.myWorldsPublishedSection(2), '2 PUBLISHED');
      expect(en.myWorldsUnauthTitle, 'Sign in to forge worlds');
      expect(
        en.myWorldsUnauthBody,
        'Only authenticated creators may wield the arcane forge and breathe life into new realms.',
      );
      expect(en.myWorldsUpgradeTitle, 'ASCEND TO FORGE');
      expect(
        en.myWorldsUpgradeBody,
        'World creation is granted to Premium and Creator wielders. Upgrade your pact to unlock the arcane forge.',
      );
      expect(en.myWorldsUpgradeFeaturePublishTitle, 'Create & Publish Worlds');
      expect(
        en.myWorldsUpgradeFeaturePublishSubtitle,
        'Share your realms with all adventurers',
      );
      expect(en.myWorldsUpgradeFeatureVoicesTitle, 'Custom Voices');
      expect(
        en.myWorldsUpgradeFeatureVoicesSubtitle,
        "Define the Oracle's voice and soul",
      );
      expect(
        en.myWorldsUpgradeFeatureStatsTitle,
        'Shape what the world measures',
      );
      expect(
        en.myWorldsUpgradeFeatureStatsSubtitle,
        'Health, mana, honour — your rules',
      );
      expect(en.myWorldsUpgradeFeatureThreadsTitle, 'Forge Scene Threads');
      expect(
        en.myWorldsUpgradeFeatureThreadsSubtitle,
        'Shape combat, dialogue, exploration',
      );
      expect(en.myWorldsUpgradeFooter, 'Upgrade available through your profile');
      expect(en.myWorldsEmptyEyebrow, 'THE FORGE');
      expect(en.myWorldsEmptySearchTitle, 'No worlds found');
      expect(en.myWorldsEmptyTitle, 'Your forge awaits');
      expect(
        en.myWorldsEmptySearchMessage,
        'Try another title or clear the search to see all your creations.',
      );
      expect(
        en.myWorldsEmptyMessage,
        'Shape the lore, set the rules, and release a world for adventurers to discover.',
      );
      expect(en.myWorldsEmptyAction, 'Forge your first world');
      expect(en.myWorldsSearchHint, 'Search your worlds');

      // Status chip & review notice
      expect(en.myWorldsStatusPublishing, 'Publishing…');
      expect(en.myWorldsStatusDraft, 'Draft');
      expect(en.myWorldsStatusPrivate, 'Just for you');
      expect(en.myWorldsStatusPending, 'Awaiting the seal');
      expect(en.myWorldsStatusApproved, 'Shared with all');
      expect(en.myWorldsStatusChangesRequested, 'Needs changes');
      expect(
        localizedWorldReviewStateLabel(WorldReviewState.unpublished, en),
        'Draft',
      );
      expect(
        localizedWorldReviewStateLabel(WorldReviewState.private, en),
        'Just for you',
      );
      expect(
        localizedWorldReviewStateLabel(WorldReviewState.pending, en),
        'Awaiting the seal',
      );
      expect(
        localizedWorldReviewStateLabel(WorldReviewState.approved, en),
        'Shared with all',
      );
      expect(
        localizedWorldReviewStateLabel(WorldReviewState.changesRequested, en),
        'Needs changes',
      );
      expect(
        en.myWorldsReviewNeedsChanges('Ashen Vale'),
        'Ashen Vale needs changes',
      );
      expect(
        en.myWorldsReviewApproved('Ashen Vale'),
        'Ashen Vale is now shared with every traveller',
      );
      expect(en.myWorldsReviewEditWorld, 'Edit world');

      // My world card
      expect(en.forgeWorldTypeSentient, 'Conscious Soul');
      expect(en.forgeWorldTypeGameMaster, 'Game Master');
      expect(en.myWorldsStatCount(1), '1 stat');
      expect(en.myWorldsStatCount(3), '3 stats');
      expect(en.myWorldsForgedAgo('2d ago'), 'Forged 2d ago');
      expect(en.myWorldsTimeMonthsAgo(1), '1 months ago');
      expect(en.myWorldsTimeMonthsAgo(2), '2 months ago');
      expect(en.myWorldsActionReleasing, 'Releasing…');
      expect(en.myWorldsActionPublish, 'Publish');
      expect(en.myWorldsActionPreview, 'Preview');
      expect(en.myWorldsOptionsTooltip, 'World options');
      expect(en.myWorldsOptionMakePrivate, 'Make it just for you');
      expect(en.myWorldsOptionShareWithAll, 'Share with every traveller');
      expect(en.myWorldsDeleteDraftTitle, 'Unforge This World?');
      expect(en.myWorldsDeletePublishedTitle, 'Destroy This World?');
      expect(
        en.myWorldsDeleteDraftBody,
        'This draft will be permanently deleted. This action cannot be undone.',
      );
      expect(
        en.myWorldsDeletePublishedBody,
        'This will permanently delete your world and all adventurer realms created from it. This action cannot be undone.',
      );
      expect(en.myWorldsDeleteKeepButton, 'Keep World');
      expect(
        en.myWorldsDeleteError,
        'The deletion could not be completed. This world is still here — try again.',
      );
      expect(en.myWorldsDeleting, 'Destroying…');

      // Publish sheet
      expect(
        en.forgePublishError,
        'Could not publish right now. Please try again.',
      );
      expect(en.forgePublishGroupTitle, 'Who can join this group?');
      expect(en.forgePublishWorldTitle, 'Who can enter this world?');
      expect(
        en.forgePublishGroupPrivateDesc,
        'Ready to chat now. Only you will see it.',
      );
      expect(
        en.forgePublishWorldPrivateDesc,
        'Ready to play now. Only you will see it.',
      );
      expect(en.forgePublishGroupPublicTitle, 'For everyone');
      expect(en.forgePublishWorldPublicTitle, 'For every traveller');
      expect(
        en.forgePublishGroupPublicDesc,
        'We read every shared group first, usually within a day. You can chat in it while you wait.',
      );
      expect(
        en.forgePublishWorldPublicDesc,
        'We read every shared world first, usually within a day. You can play it while you wait.',
      );
      expect(en.forgePublishActionShareEveryone, 'Share with everyone');
      expect(en.forgePublishActionKeepPrivate, 'Keep it just for me');
      expect(en.forgePublishChangeLater, 'You can change this later.');
      expect(
        en.forgePublishNeedsFacesFallback,
        'Every person needs a face first.',
      );

      // Autofill card
      expect(en.forgeAutofillDrafting, 'Drafting…');
      expect(en.forgeAutofillSummon, 'Summon a draft');
      expect(
        en.forgeAutofillSubtitle,
        'Describe your idea and set the tone — everything is drafted for you to edit.',
      );
      expect(
        en.forgeAutofillCharacterHint,
        'e.g. a tsundere childhood friend who is secretly an idol',
      );
      expect(
        en.forgeAutofillWorldHint,
        'e.g. a cozy magical coffee shop in a floating sky-city',
      );
      expect(en.forgeAutofillSheetEyebrow, 'GENERATE WITH AI');
      expect(en.forgeAutofillDraftButton, 'Draft it');
      expect(en.forgeAutofillSteersHeading, 'STEERS THIS DRAFT');
      expect(en.forgeAutofillWorldTypeLabel, 'World Type');
      expect(en.forgeMatureLabel, 'Mature');
      expect(
        en.forgeAutofillMatureOff,
        'The draft stays within safe-for-all themes.',
      );

      // Voice picker
      expect(en.forgeVoicePickerDefaultLabel, 'VOICE & STYLE');
      expect(
        en.forgeVoicePickerSubtitle,
        "How it should read — diction, energy, and rhythm. This is locked to your world; players can't change it.",
      );
      expect(en.forgeVoicePickerNotesLabel, 'CUSTOM NOTES (OPTIONAL)');
      expect(
        en.forgeVoicePickerNotesHint,
        'Refine the voice — e.g. "she swears when flustered; dry, deadpan humor".',
      );

      // Image forge
      expect(en.forgeImageHeading, 'AVATAR & BACKGROUND');
      expect(
        en.forgeImageSubtitle,
        'Summon a portrait or upload your own. One image appears on the card and as the scene background; uploads are preserved and optimized for fast loading. PNG, JPEG, WebP, and HEIC are supported.',
      );
      expect(en.forgeImageLoading, 'Loading…');
      expect(en.forgeImageLoadFailed, 'Image failed to load');
      expect(en.forgeImageSemanticLabel, 'World artwork');
      expect(en.forgeImageConjuringNew, 'Conjuring a new take…');
      expect(en.forgeImageConjuring, 'Conjuring your image…');
      expect(en.forgeImageEmpty, 'No image yet');
      expect(en.forgeImagePromptLabel, 'How it should look');
      expect(
        en.forgeImagePromptHint,
        'Describe the look, or use “Summon a draft” to fill it in.',
      );
      expect(en.forgeImageRegenerate, 'Regenerate');
      expect(en.forgeImageGenerate, 'Generate image');
      expect(en.forgeImageReplaceUpload, 'Replace with upload');
      expect(en.forgeImageUploadOwn, 'Upload your own');

      // Shared discard + Create character
      expect(en.forgeStepPortrait, 'PORTRAIT');
      expect(
        en.forgeDiscardBody,
        'Nothing you have written here has been saved yet. Leaving now discards it.',
      );
      expect(en.forgeDiscardKeepButton, 'Keep forging');
      expect(en.forgeDiscardConfirmButton, 'Discard');
      expect(en.createCharacterStepWho, 'WHO THEY ARE');
      expect(en.createCharacterStepVoice, 'VOICE & STORY');
      expect(en.createCharacterDiscardTitle, 'Leave this character unfinished?');
      expect(
        en.createCharacterWhoIntro,
        "Create someone to talk to. They'll remember your conversations and grow with them. Their backstory can bring a supporting cast into play — no world systems are required.",
      );
      expect(en.createCharacterNameHint, 'e.g. Mira, Captain Vale, Aria…');
      expect(en.createCharacterTaglineLabel, 'Tagline');
      expect(
        en.createCharacterTaglineHint,
        'A short line — who are they at a glance?',
      );
      expect(en.createCharacterPersonalityLabel, 'Personality');
      expect(
        en.createCharacterPersonalityHint,
        'How do they think, talk, and treat you? Their mood, quirks, and relationship to you.',
      );
      expect(
        en.createCharacterVoiceIntro,
        "How they sound, and what they always know. All optional — skip and they'll still come alive.",
      );
      expect(en.createCharacterGreetingLabel, 'Greeting');
      expect(
        en.createCharacterGreetingHint,
        'The first thing they say when the story opens.',
      );
      expect(en.createCharacterBackstoryLabel, 'Backstory & world');
      expect(
        en.createCharacterBackstoryHint,
        'Anything they should always know — their past, setting, relationships.',
      );
      expect(
        en.createCharacterPortraitIntro,
        'An optional portrait — shown on their card and as the scene background. Drafted by “Summon a draft”, or write your own.',
      );
      expect(en.createCharacterHeaderTitle, 'NEW CHARACTER');
      expect(en.createCharacterMatureTitle, 'Mature character');
      expect(
        en.createCharacterMatureSubtitle,
        'Allows mature themes if you enable them in preferences. Also steers “Summon a draft”.',
      );
      expect(en.createCharacterSubmitButton, 'Create & Chat');

      // Forge world screen
      expect(en.forgeResubmitTitle, 'Send it to be read again?');
      expect(
        en.forgeResubmitBody,
        'Changes to a shared world are read again before it returns to Discover. You can keep playing it meanwhile.',
      );
      expect(en.forgeResubmitConfirm, 'Save and resubmit');
      expect(en.forgeDiscardWorldTitle, 'Leave this world unfinished?');
      expect(en.forgeStepEssence, 'THE ESSENCE');
      expect(en.forgeStepVoice, "ORACLE'S VOICE");
      expect(en.forgeStepLore, 'ANCIENT LORE');
      expect(en.forgeStepForces, 'VITAL FORCES');
      expect(en.forgeHeaderEditWorld, 'EDIT WORLD');
      expect(en.forgeHeaderForgeWorld, 'FORGE WORLD');
      expect(en.forgeSubmitButton, 'FORGE THIS WORLD');
      expect(
        en.forgeEssenceIntro,
        "Define a full RPG setting. You'll shape its lore, scene threads, cast, and systems in the steps ahead.",
      );
      expect(en.forgeWorldNameLabel, 'World Name');
      expect(
        en.forgeWorldNameHint,
        'The name adventurers will know it by',
      );
      expect(
        en.forgeWorldNamePlaceholder,
        'e.g. The Shattered Kingdoms, Veilborn...',
      );
      expect(en.forgeWorldDescLabel, 'World Description');
      expect(
        en.forgeWorldDescHint,
        'A compelling summary shown to adventurers in the world browser',
      );
      expect(
        en.forgeWorldDescPlaceholder,
        'Describe the world, its tone, and what kind of adventure awaits...',
      );
      expect(en.forgeWorldTypeHeading, 'WORLD TYPE');
      expect(
        en.forgeWorldTypeSentientSubtitle,
        'A lead character with a mind of their own — the lore, scenes, cast, and systems still belong to the setting',
      );
      expect(
        en.forgeWorldTypeGameMasterSubtitle,
        'A neutral narrator who orchestrates the world and answers what players choose',
      );
      expect(en.forgeContentHeading, 'CONTENT');
      expect(en.forgeMatureRealmTitle, 'Mature Realm');
      expect(
        en.forgeMatureRealmSubtitle,
        'Enables mature themes and content for players who have enabled it in their preferences',
      );
      expect(
        en.forgePortraitIntro,
        'An optional portrait for your world — shown on its card and as the scene background. Drafted by “Summon a draft”, or write your own.',
      );
      expect(
        en.forgeVoiceIntro,
        "The Oracle's Voice is how your world speaks — the narrator's personality, tone, rules, and the soul of the place.",
      );
      expect(en.forgeVoiceTipsTitle, 'Tips for a powerful voice');
      expect(
        en.forgeVoiceTipTone,
        "Describe the narrator's tone (grim, whimsical, epic...)",
      );
      expect(en.forgeVoiceTipGenre, 'State the genre and setting explicitly');
      expect(
        en.forgeVoiceTipFocus,
        'Say what this voice lingers on, and what it refuses',
      );
      expect(
        en.forgeVoiceTipLaw,
        'Name any law of the land the voice must keep',
      );
      expect(en.forgeOracleVoiceLabel, "Oracle's Voice");
      expect(
        en.forgeOracleVoiceHint,
        'The voice they keep, from the first line to the last',
      );
      expect(
        en.forgeOracleVoicePlaceholder,
        'Grim, sparing, and never cruel for sport. The land is old and the fires are low.',
      );
      expect(en.forgeOpeningLineLabel, 'Opening Line');
      expect(
        en.forgeOpeningLineHint,
        'Optional — the first thing said when a player enters. A greeting, or a scene that sets the stage. Leave blank to start on a clean slate.',
      );
      expect(
        en.forgeOpeningLinePlaceholder,
        'e.g. "You stand at the gates of Eldrath as rain begins to fall..."',
      );
      expect(
        en.forgeLoreIntro,
        "The Ancient Lore is your world's foundational knowledge — history, geography, factions, mythology. Your narrator draws on it as an encyclopedia.",
      );
      expect(en.forgeLoreLabel, 'Ancient Lore');
      expect(
        en.forgeLoreHint,
        'World history, lore, geography, factions, rules of magic...',
      );
      expect(
        en.forgeLorePlaceholder,
        'In the age before the Sundering, the realm of Eldrath was unified under...\n\nThe five great factions are...\n\nMagic in this world works by...',
      );
      expect(en.forgeStoryThreadsHeading, 'STORY THREADS');
      expect(
        en.forgeStoryThreadsSubtitle,
        'Tags that describe the kinds of scenes adventurers will encounter',
      );
      expect(en.forgeAddThreadPlaceholder, 'Add a thread (e.g. combat)');
      expect(en.forgeTagCombat, 'combat');
      expect(en.forgeTagDialogue, 'dialogue');
      expect(en.forgeTagExploration, 'exploration');
      expect(en.forgeTagMystery, 'mystery');
      expect(en.forgeTagRomance, 'romance');
      expect(en.forgeTagHorror, 'horror');
      expect(en.forgeTagPolitics, 'politics');
      expect(en.forgeTagMagic, 'magic');
      expect(en.forgeTagSurvival, 'survival');
      expect(en.forgeTagStealth, 'stealth');
      expect(
        en.forgeForcesIntro,
        'Vital Forces are the measurable attributes that track adventurer progress. Health, mana, honour — define any stats your world tracks.',
      );
      expect(
        en.forgeForcesRequiredNotice,
        'At least one Vital Force is required — define health, mana, or any tracked stat before continuing.',
      );
      expect(en.forgeQuickAddHeading, 'QUICK ADD');
      expect(en.forgePresetHealth, 'Health');
      expect(en.forgePresetMana, 'Mana');
      expect(en.forgePresetSanity, 'Sanity');
      expect(en.forgePresetHonour, 'Honour');
      expect(en.forgePresetGold, 'Gold');
      expect(en.forgePresetStrength, 'Strength');
      expect(en.forgeVitalForcesCount(1), '1 VITAL FORCE');
      expect(en.forgeVitalForcesCount(2), '2 VITAL FORCES');
      expect(en.forgeAddCustomForce, 'Add Custom Force');
      expect(en.forgeFlagsHeading, 'THINGS REMEMBERED');
      expect(
        en.forgeFlagsSubtitle,
        'Optional marks the story can set and later ask about — a door opened, a debt owed, a name learned.',
      );
      expect(en.forgeAddFlagButton, 'Add something to remember');
      expect(en.forgeFlagKindBoolShort, 'bool');
      expect(en.forgeFlagKindIntShort, 'int');
      expect(en.forgeFlagKindTextShort, 'text');
      expect(en.forgeFlagMeta('bool', 'false'), 'bool · default: false');
      expect(en.forgeFlagSheetTitle, 'Something to remember');
      expect(en.forgeFlagNameLabel, 'Name (a short phrase is enough)');
      expect(en.forgeFlagTypeBool, 'Yes or no');
      expect(en.forgeFlagTypeInt, 'A number');
      expect(en.forgeFlagTypeString, 'Words');
      expect(en.forgeFlagDefaultBoolLabel, 'Starts as yes or no');
      expect(en.forgeFlagDefaultLabel, 'Default value');
      expect(en.forgeFieldDescriptionLabel, 'Description');
      expect(en.forgeFlagKeepButton, 'Keep this');
      expect(
        en.forgeStatRangeMeta('0', '100', '50'),
        '0 – 100  ·  default: 50',
      );
      expect(en.forgeStatAddDescription, 'Add a description');
      expect(en.forgeStatNameRequired, 'Name is required');
      expect(en.forgeStatSheetEditTitle, 'Edit Vital Force');
      expect(en.forgeStatSheetNewTitle, 'New Vital Force');
      expect(en.forgeStatNamePlaceholder, 'health, mana, honour...');
      expect(en.forgeStatMinLabel, 'Min');
      expect(en.forgeStatMaxLabel, 'Max');
      expect(en.forgeStatDefaultLabel, 'Default');
      expect(
        en.forgeStatDescPlaceholder,
        'e.g. The life force of the adventurer',
      );
      expect(en.forgeStatUpdateButton, 'Update Force');
      expect(en.forgeStatAddButton, 'Add Force');
      expect(en.forgeSummaryHeading, 'READY TO FORGE');
      expect(en.forgeSummaryStatusLabel, 'Status');
      expect(en.forgeSummaryContentLabel, 'Content');
      expect(en.forgeSummaryContentStandard, 'Standard');
      expect(en.forgeSummaryStatsLabel, 'Stats');
      expect(en.forgeSummaryStatsNone, 'None (narrative only)');
      expect(en.forgeSummaryStatsDefined(2), '2 defined');
      expect(en.forgeSummaryThreadsLabel, 'Scene Threads');
      expect(en.forgeSummaryNone, 'None');
      expect(
        en.forgeSummaryFooterNew,
        'Your world will be saved as a draft. You can review and publish it from My Worlds.',
      );
      expect(
        en.forgeSummaryFooterEdit,
        'Your changes will be saved to your world.',
      );
    });

    testWidgets(
      'Forge (all 5 steps), My worlds, and Create character (all 3 steps) render in English',
      (tester) async {
        _setPhoneSize(tester);
        await _pumpCreatorSurfaces(
          tester,
          locale: const Locale('en'),
          textScale: 1.0,
        );
      },
    );
  });

  group('(b) pt and es render at 360x800 textScale 1.3 with no overflow', () {
    for (final locale in const [Locale('pt'), Locale('es')]) {
      testWidgets(
        'Creator surfaces render without overflow in ${locale.languageCode}',
        (tester) async {
          _setPhoneSize(tester, size: const Size(360, 800));
          await _pumpCreatorSurfaces(tester, locale: locale, textScale: 1.3);
        },
      );
    }
  });

  group('(c) autofill subject-noun sentences for world and character', () {
    test('en is identical and pt/es agree grammatically per subject', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      // Conjuring
      expect(
        en.forgeAutofillConjuring('world'),
        'Conjuring your world — one moment.',
      );
      expect(
        en.forgeAutofillConjuring('character'),
        'Conjuring your character — one moment.',
      );
      expect(
        pt.forgeAutofillConjuring('world'),
        'Conjurando seu mundo — um momento.',
      );
      expect(
        pt.forgeAutofillConjuring('character'),
        'Conjurando seu personagem — um momento.',
      );
      expect(
        es.forgeAutofillConjuring('world'),
        'Conjurando tu mundo — un momento.',
      );
      expect(
        es.forgeAutofillConjuring('character'),
        'Conjurando tu personaje — un momento.',
      );

      // Sheet prompt
      expect(
        en.forgeAutofillSheetPrompt('world'),
        'What should this world be? Describe it however you like — a few '
        'words is plenty. The draft fills in every detail (including the image '
        'prompt), and you can edit all of it afterward.',
      );
      expect(
        en.forgeAutofillSheetPrompt('character'),
        'What should this character be? Describe it however you like — a few '
        'words is plenty. The draft fills in every detail (including the image '
        'prompt), and you can edit all of it afterward.',
      );
      expect(pt.forgeAutofillSheetPrompt('world'), contains('esse mundo'));
      expect(
        pt.forgeAutofillSheetPrompt('character'),
        contains('esse personagem'),
      );
      expect(es.forgeAutofillSheetPrompt('world'), contains('este mundo'));
      expect(
        es.forgeAutofillSheetPrompt('character'),
        contains('este personaje'),
      );

      // Mature subtitle
      expect(
        en.forgeAutofillMatureOn('world'),
        'The draft may explore mature themes for this world.',
      );
      expect(
        en.forgeAutofillMatureOn('character'),
        'The draft may explore mature themes for this character.',
      );
      expect(
        pt.forgeAutofillMatureOn('world'),
        'O rascunho pode explorar temas adultos para este mundo.',
      );
      expect(
        pt.forgeAutofillMatureOn('character'),
        'O rascunho pode explorar temas adultos para este personagem.',
      );
      expect(
        es.forgeAutofillMatureOn('world'),
        'El borrador de este mundo puede explorar temas para adultos.',
      );
      expect(
        es.forgeAutofillMatureOn('character'),
        'El borrador de este personaje puede explorar temas para adultos.',
      );
    });
  });

  group('(d) MyWorldCard time-ago branches', () {
    test('every branch matches English verbatim, plus pt and es cases', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));
      final now = DateTime.utc(2026, 12, 1, 12, 0);

      // > 30 days (31-59 days -> "1 months ago" in en, singular in pt/es)
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 45)),
          en,
          now: now,
        ),
        '1 months ago',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 75)),
          en,
          now: now,
        ),
        '2 months ago',
      );
      // 30 days is still days, not months (> 30 threshold)
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 30)),
          en,
          now: now,
        ),
        '30d ago',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 1)),
          en,
          now: now,
        ),
        '1d ago',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(hours: 5)),
          en,
          now: now,
        ),
        '5h ago',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(minutes: 12)),
          en,
          now: now,
        ),
        '12m ago',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(seconds: 20)),
          en,
          now: now,
        ),
        'just now',
      );

      // pt & es cases
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 45)),
          pt,
          now: now,
        ),
        'há 1 mês',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 75)),
          pt,
          now: now,
        ),
        'há 2 meses',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 45)),
          es,
          now: now,
        ),
        'hace 1 mes',
      );
      expect(
        formatMyWorldTimeAgo(
          now.subtract(const Duration(days: 75)),
          es,
          now: now,
        ),
        'hace 2 meses',
      );
    });
  });

  group('(e) plurals for 0, 1 and 2 in en, pt and es', () {
    test('all creator plural messages format 0, 1 and 2', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      // myWorldsCount
      expect(en.myWorldsCount(0), '0 worlds');
      expect(en.myWorldsCount(1), '1 world');
      expect(en.myWorldsCount(2), '2 worlds');
      expect(pt.myWorldsCount(0), '0 mundos');
      expect(pt.myWorldsCount(1), '1 mundo');
      expect(pt.myWorldsCount(2), '2 mundos');
      expect(es.myWorldsCount(0), '0 mundos');
      expect(es.myWorldsCount(1), '1 mundo');
      expect(es.myWorldsCount(2), '2 mundos');

      // myWorldsDraftsSection
      expect(en.myWorldsDraftsSection(0), '0 DRAFTS');
      expect(en.myWorldsDraftsSection(1), '1 DRAFTS');
      expect(en.myWorldsDraftsSection(2), '2 DRAFTS');
      expect(pt.myWorldsDraftsSection(0), '0 RASCUNHOS');
      expect(pt.myWorldsDraftsSection(1), '1 RASCUNHO');
      expect(pt.myWorldsDraftsSection(2), '2 RASCUNHOS');
      expect(es.myWorldsDraftsSection(0), '0 BORRADORES');
      expect(es.myWorldsDraftsSection(1), '1 BORRADOR');
      expect(es.myWorldsDraftsSection(2), '2 BORRADORES');

      // myWorldsPublishedSection
      expect(en.myWorldsPublishedSection(0), '0 PUBLISHED');
      expect(en.myWorldsPublishedSection(1), '1 PUBLISHED');
      expect(en.myWorldsPublishedSection(2), '2 PUBLISHED');
      expect(pt.myWorldsPublishedSection(0), '0 PUBLICADOS');
      expect(pt.myWorldsPublishedSection(1), '1 PUBLICADO');
      expect(pt.myWorldsPublishedSection(2), '2 PUBLICADOS');
      expect(es.myWorldsPublishedSection(0), '0 PUBLICADOS');
      expect(es.myWorldsPublishedSection(1), '1 PUBLICADO');
      expect(es.myWorldsPublishedSection(2), '2 PUBLICADOS');

      // myWorldsStatCount
      expect(en.myWorldsStatCount(0), '0 stats');
      expect(en.myWorldsStatCount(1), '1 stat');
      expect(en.myWorldsStatCount(2), '2 stats');
      expect(pt.myWorldsStatCount(0), '0 atributos');
      expect(pt.myWorldsStatCount(1), '1 atributo');
      expect(pt.myWorldsStatCount(2), '2 atributos');
      expect(es.myWorldsStatCount(0), '0 atributos');
      expect(es.myWorldsStatCount(1), '1 atributo');
      expect(es.myWorldsStatCount(2), '2 atributos');

      // myWorldsTimeMonthsAgo
      expect(en.myWorldsTimeMonthsAgo(0), '0 months ago');
      expect(en.myWorldsTimeMonthsAgo(1), '1 months ago');
      expect(en.myWorldsTimeMonthsAgo(2), '2 months ago');
      expect(pt.myWorldsTimeMonthsAgo(0), 'há 0 meses');
      expect(pt.myWorldsTimeMonthsAgo(1), 'há 1 mês');
      expect(pt.myWorldsTimeMonthsAgo(2), 'há 2 meses');
      expect(es.myWorldsTimeMonthsAgo(0), 'hace 0 meses');
      expect(es.myWorldsTimeMonthsAgo(1), 'hace 1 mes');
      expect(es.myWorldsTimeMonthsAgo(2), 'hace 2 meses');

      // forgeVitalForcesCount
      expect(en.forgeVitalForcesCount(0), '0 VITAL FORCES');
      expect(en.forgeVitalForcesCount(1), '1 VITAL FORCE');
      expect(en.forgeVitalForcesCount(2), '2 VITAL FORCES');
      expect(pt.forgeVitalForcesCount(0), '0 FORÇAS VITAIS');
      expect(pt.forgeVitalForcesCount(1), '1 FORÇA VITAL');
      expect(pt.forgeVitalForcesCount(2), '2 FORÇAS VITAIS');
      expect(es.forgeVitalForcesCount(0), '0 FUERZAS VITALES');
      expect(es.forgeVitalForcesCount(1), '1 FUERZA VITAL');
      expect(es.forgeVitalForcesCount(2), '2 FUERZAS VITALES');

      // forgeSummaryStatsDefined
      expect(en.forgeSummaryStatsDefined(0), '0 defined');
      expect(en.forgeSummaryStatsDefined(1), '1 defined');
      expect(en.forgeSummaryStatsDefined(2), '2 defined');
      expect(pt.forgeSummaryStatsDefined(0), '0 definidos');
      expect(pt.forgeSummaryStatsDefined(1), '1 definido');
      expect(pt.forgeSummaryStatsDefined(2), '2 definidos');
      expect(es.forgeSummaryStatsDefined(0), '0 definidos');
      expect(es.forgeSummaryStatsDefined(1), '1 definido');
      expect(es.forgeSummaryStatsDefined(2), '2 definidos');
    });
  });
}
