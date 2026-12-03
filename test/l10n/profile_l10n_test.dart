// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';

import 'package:everlore/app/theme/nexus_theme.dart';
import 'package:everlore/core/auth/group_notifications.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/network/api_client.dart';
import 'package:everlore/core/notifications/notification_opener.dart';
import 'package:everlore/core/reminders/reminder_service.dart';
import 'package:everlore/core/storage/secure_storage.dart';
import 'package:everlore/features/billing/data/billing_repository.dart';
import 'package:everlore/features/billing/presentation/billing_screen.dart';
import 'package:everlore/features/moderation/data/moderation_repository.dart';
import 'package:everlore/features/moderation/presentation/blocked_content_screen.dart';
import 'package:everlore/features/moderation/presentation/content_actions_sheet.dart';
import 'package:everlore/features/moderation/presentation/report_sheet.dart';
import 'package:everlore/features/notifications/data/notifications_repository.dart';
import 'package:everlore/features/notifications/models/app_notification.dart';
import 'package:everlore/features/notifications/presentation/notifications_screen.dart';
import 'package:everlore/features/notifications/presentation/widgets/notifications_bell_button.dart';
import 'package:everlore/features/notifications/state/notifications_cubit.dart';
import 'package:everlore/features/notifications/state/notifications_state.dart';
import 'package:everlore/features/templates/data/template_repository.dart';
import 'package:everlore/features/templates/presentation/browse_screen.dart';
import 'package:everlore/features/templates/presentation/template_detail_screen.dart';
import 'package:everlore/screens/auth_screen.dart';
import 'package:everlore/screens/discover_screen.dart';
import 'package:everlore/screens/settings_screen.dart';
import 'package:everlore/screens/splash_screen.dart';
import 'package:everlore/shared/models/user.dart';
import 'package:everlore/shared/narrative_styles.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';

class _FakeReminders extends ReminderService {
  bool on = false;
  @override
  bool get enabled => on;
  @override
  Future<bool> isActive() async => on;
  @override
  Future<ReminderToggleResult> setEnabled(bool value) async {
    on = value;
    return value ? ReminderToggleResult.on : ReminderToggleResult.off;
  }
}

class _FakeGroupNotificationsPref extends GroupNotificationsPref {
  const _FakeGroupNotificationsPref();
  @override
  Future<bool> read() async => true;
  @override
  Future<void> write(bool enabled) async {}
}

class _DummyNotificationsRepo implements NotificationsRepository {
  const _DummyNotificationsRepo();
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

class _FakeNotificationsCubit extends NotificationsCubit {
  _FakeNotificationsCubit(NotificationsState initial)
      : super(
          repository: const _DummyNotificationsRepo(),
          frames: const Stream.empty(),
          connection: const Stream.empty(),
        ) {
    emit(initial);
  }

  @override
  Future<void> load() async {}
  @override
  Future<void> loadMore() async {}
  @override
  Future<void> markAllRead() async {}
  @override
  Future<OpenResult> open(AppNotification item) async => OpenResult.opened;
}

Widget _wrapApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    key: UniqueKey(),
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

Widget _wrapRouter({
  required Locale locale,
  required GoRouter router,
  double textScale = 1.0,
}) {
  return MaterialApp.router(
    key: UniqueKey(),
    theme: EverloreTheme.dark,
    locale: locale,
    supportedLocales: kAppLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: child ?? const SizedBox.shrink(),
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

const _signedInUser = User(
  id: 'user_1',
  email: 'aria@everlore.app',
  username: 'aria',
  tier: 'premium',
  guest: false,
  preferences: UserPreferences(
    playerName: 'Aria',
    interests: ['epic_fantasy'],
  ),
);

const _guestUser = User(
  id: 'guest_1',
  email: '',
  username: 'guest',
  tier: 'free',
  guest: true,
  preferences: UserPreferences(),
);

const _promoWallet = BillingWallet(
  tier: 'creator',
  balance: 0,
  monthlyInk: 0,
  dailyStorySafetyCap: 100,
  purchasesEnabled: false,
  simulationEnabled: false,
  unlimitedInk: true,
);

const _normalWallet = BillingWallet(
  tier: 'premium',
  balance: 1250,
  monthlyInk: 3000,
  dailyStorySafetyCap: 100,
  purchasesEnabled: false,
  simulationEnabled: false,
  unlimitedInk: false,
);

final _sampleTemplateJson = <String, dynamic>{
  '_id': 'w1',
  'id': 'w1',
  'creator_id': 'creator_2',
  'title': 'Ashen Citadel',
  'slug': 'ashen-citadel',
  'description': 'A storm-washed keep of iron oaths.',
  'kind': 'world',
  'is_sentient': false,
  'is_nsfw_capable': false,
  'is_published': true,
  'narrative_style': 'epic_fantasy',
  'scene_tags': ['mystery', 'combat'],
  'global_lore': 'Five banners once stood above the eastern cliffs.',
  'base_stats_template': <String, dynamic>{},
  'created_at': '2026-01-01T00:00:00.000Z',
};

typedef _HttpHandler = Future<http.Response> Function(http.Request request);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  _HttpHandler? currentHandler;

  setUpAll(() async {
    FlutterSecureStorage.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_BASE_URL=https://api.test');
    await Firebase.initializeApp();
    await initializeDateFormatting('en');
    await initializeDateFormatting('pt');
    await initializeDateFormatting('es');

    await http.runWithClient(() async {
      try {
        await ApiClient.get('/init_l10n_profile_client');
      } catch (_) {}
    }, () => MockClient((request) async {
      if (currentHandler != null) return currentHandler!(request);
      return http.Response('{}', 200);
    }));
  });

  setUp(() async {
    currentHandler = null;
    FlutterSecureStorage.setMockInitialValues({});
    TemplateRepository.invalidate();
    ModerationRepository.clearLocalBlocks();
    SplashScreen.waitForPainting = false;
    await GuideController.instance.hydrateFromAccount(null, remoteOptOut: true);
  });

  tearDown(() {
    SplashScreen.waitForPainting = true;
  });

  group('English values pinned verbatim', () {
    test('every moved English string in batch 9 matches original byte for byte', () {
      final en = lookupAppLocalizations(const Locale('en'));

      // Settings & switch rows
      expect(en.settingsTitle, 'Settings');
      expect(en.settingsAppVersion('1.0.16'), 'Everlore v1.0.16');
      expect(en.settingsSectionReminders, 'Reminders');
      expect(en.settingsSectionPrivacy, 'Privacy');
      expect(en.settingsSectionAccount, 'Account');
      expect(en.settingsBlockedContentRow, 'Blocked content');
      expect(en.settingsDeleteAccountRow, 'Delete account');
      expect(en.settingsDeletingAccountRow, 'Deleting your account…');
      expect(
        en.settingsMatureEnabledNotice,
        'Mature content enabled for eligible worlds.',
      );
      expect(en.settingsMatureDisabledNotice, 'Mature content disabled.');
      expect(
        en.settingsPreferenceUpdateError,
        'Could not update that preference. Please try again.',
      );
      expect(en.settingsDeleteAccountDialogTitle, 'Delete your account?');
      expect(
        en.settingsDeleteAccountDialogBody,
        'This permanently deletes your profile, all your realms and chats, '
        'and any worlds you created. This cannot be undone.',
      );
      expect(en.settingsAccountDeletedNotice, 'Your account was deleted.');
      expect(
        en.settingsDeleteAccountError,
        'Your account was not deleted. Please try again.',
      );
      expect(
        en.settingsAllowNotificationsNotice,
        'Allow notifications for Everlore, then turn this on.',
      );
      expect(en.settingsStoryRemindersTitle, 'Story reminders');
      expect(
        en.settingsStoryRemindersSubtitle,
        'A gentle nudge when a story is waiting.',
      );
      expect(en.settingsMessagesTitle, 'Messages from your stories');
      expect(
        en.settingsMessagesSubtitle,
        "When someone writes to you, or a story moves on while you're away.",
      );
      expect(en.settingsShareUsageTitle, 'Share usage and crash reports');
      expect(
        en.settingsShareUsageSubtitle,
        'Helps us find and fix problems. Never includes what you write.',
      );

      // Profile & Auth
      expect(en.profileOpeningLoader, 'Opening your profile');
      expect(en.profileOneMomentLoader, 'One moment');
      expect(en.profileDefaultName, 'Traveler');
      expect(en.profileNameUpdatedNotice, 'Name updated.');
      expect(
        en.profileSaveNameError,
        'Could not save that name. Please try again.',
      );
      expect(en.profileInterestsUpdatedNotice, 'Interests updated.');
      expect(
        en.profileSaveInterestsError,
        'Could not save your interests. Please try again.',
      );
      expect(en.profileYourPersonasRow, 'Your personas');
      expect(en.profileYourWorldsRow, 'Your worlds');
      expect(
        en.profileGuestKeepStoryBody,
        "Sign in to save everything you've done and play on any device.",
      );
      expect(en.profileSignInButton, 'Sign in');
      expect(en.profileSignOutButton, 'Sign out');
      expect(en.profileOrDivider, 'or');
      expect(en.profileContinueWithGoogle, 'Continue with Google');
      expect(en.profileSigningIn, 'Signing in…');
      expect(
        en.profileGoogleUnavailable,
        'Google sign-in is not available right now.',
      );
      expect(
        en.profileGoogleSignInError,
        'Could not sign in with Google. Please try again.',
      );
      expect(en.profileSignInGuestTitle, 'Keep Your Story');
      expect(en.profileSignInTitle, 'Cross the Threshold');
      expect(
        en.profileSignInGuestSubtitle,
        'Sign in to save everything you have done and play on from any device.',
      );
      expect(
        en.profileSignInSubtitle,
        'Sign in to step back into your realms and continue your story.',
      );
      expect(
        en.profileCodeSentNotice('+15550000000'),
        'A verification code was sent to +15550000000',
      );
      expect(
        en.profileSendCodeError,
        'Could not send the code. Please try again.',
      );
      expect(
        en.profileVerifyCodeError,
        'Could not verify the code. Please try again.',
      );
      expect(en.profileTryAgainIn('0:30'), 'Try again in 0:30');
      expect(en.profileSendCodeButton, 'Send the Code');
      expect(en.profileSendingCode, 'Sending code…');
      expect(en.profileEnterCodePrompt, 'Enter the code we sent.');
      expect(en.profileChangeAction, 'Change');
      expect(en.profileSendNewCodeButton, 'Send new code');
      expect(en.profileEnterRealmButton, 'Enter the Realm');
      expect(en.profileCheckingCode, 'Checking…');
      expect(en.profileResendCodeIn('0:25'), 'Resend code in 0:25');
      expect(en.profileResendCode, 'Resend code');
      expect(en.profileInterestsTitle, 'Your Interests');
      expect(
        en.profileInterestsEmptySubtitle,
        "Pick the kinds of stories you love and we'll surface those realms first.",
      );
      expect(
        en.profileInterestsFilledSubtitle,
        'Realms in these styles are surfaced first.',
      );
      expect(en.profileSaveInterestsButton, 'Save interests');
      expect(en.profileChooseAtLeastOne, 'Choose at least one');
      expect(en.profileInterestsSheetTitle, 'Which worlds call to you?');
      expect(
        en.profileInterestsSheetSubtitle,
        "Tap to add or remove. We'll summon matching realms first.",
      );

      // Membership & Billing
      expect(en.membershipTitle, 'Membership & Ink');
      expect(
        en.membershipLoadError,
        'Could not open memberships right now.',
      );
      expect(en.membershipTierFree, 'FREE');
      expect(en.membershipTierPremium, 'PREMIUM');
      expect(en.membershipTierCreator, 'CREATOR');
      expect(en.membershipPromoHeader, 'WHILE THE INK FLOWS FREE');
      expect(en.membershipPromoStoriesTitle, 'Every story, without counting');
      expect(
        en.membershipPromoStoriesDesc,
        'Write as many turns as you like.',
      );
      expect(en.membershipPromoForgeTitle, 'Forge your own worlds');
      expect(
        en.membershipPromoForgeDesc,
        'Make worlds and characters, whatever your membership.',
      );
      expect(en.membershipPromoArtTitle, 'Portraits and drafts, free');
      expect(
        en.membershipPromoArtDesc,
        'Cover art and story drafts cost no ink.',
      );
      expect(
        en.membershipPromoFootnote,
        'Memberships return when the promotion ends. Everything you write now stays yours.',
      );
      expect(en.membershipSectionPlans, 'MEMBERSHIPS');
      expect(en.membershipPlanPremiumTitle, 'Premium');
      expect(
        en.membershipPlanPremiumDesc,
        '3,000 Ink each month · generous everyday play · forge access',
      );
      expect(en.membershipPlanCreatorTitle, 'Creator');
      expect(
        en.membershipPlanCreatorDesc,
        '6,000 Ink each month · larger forge allowance · publish worlds',
      );
      expect(en.membershipSectionAddInk, 'ADD INK');
      expect(en.membershipPackSmallTitle, 'Small refill');
      expect(en.membershipPackPopularTitle, 'Most popular');
      expect(en.membershipPackDeepTitle, 'Deep reserves');
      expect(en.membershipPackDescription, 'A one-time Story Ink refill.');
      expect(
        en.membershipRefillsUnavailable,
        'Ink refills are not available yet. Your balance and everything you have written stay exactly as they are.',
      );
      expect(en.membershipYourStoryInkHeader, 'YOUR STORY INK');
      expect(en.membershipUnlimitedInk, 'Unlimited Ink');
      expect(en.membershipInkBalance(1250, '1,250'), '1,250 Ink');
      expect(
        en.membershipUnlimitedSubtitle,
        'Write as much as you like — for a limited time.',
      );
      expect(
        en.membershipBalanceSubtitle('FREE'),
        'FREE · Standard turns cost 1 Ink. A turn that fails never spends it.',
      );

      // Notifications
      expect(en.notificationsTitle, 'Notifications');
      expect(en.notificationsMarkAllRead, 'Mark all read');
      expect(en.notificationsLoadError, 'Could not load notifications.');
      expect(
        en.notificationsEmpty,
        'Nothing has happened while you were away.',
      );
      expect(en.notificationsSectionToday, 'Today');
      expect(en.notificationsSectionEarlier, 'Earlier');
      expect(en.notificationsTimeYesterday, 'Yesterday');
      expect(en.notificationsTimeMonthDay(DateTime(2026, 1, 5)), 'Jan 5');
      expect(en.notificationsTimeShortDate(10, 15, 25), '10/15/25');

      // Moderation
      expect(
        en.moderationLoadBlocksError,
        'Could not load your blocked content.',
      );
      expect(
        en.moderationCreatorUnblockedNotice('Kael'),
        'Kael unblocked. Their worlds are back.',
      );
      expect(
        en.moderationWorldUnblockedNotice('Ashen Citadel'),
        'Ashen Citadel is visible again.',
      );
      expect(en.moderationUndoError, 'Could not undo that. Try again.');
      expect(en.moderationLoadingBlocks, 'Loading your blocks');
      expect(en.moderationOfflineEyebrow, 'OFFLINE');
      expect(en.moderationLoadBlocksTitle, 'Could not load your blocks');
      expect(en.moderationEmptyEyebrow, 'ALL CLEAR');
      expect(en.moderationEmptyTitle, 'Nothing is blocked');
      expect(
        en.moderationEmptyMessage,
        'Worlds and creators you hide will collect here, so you can let them back in whenever you want.',
      );
      expect(
        en.moderationBlocksPrivacyNote,
        'These only affect what you see. Nobody is told they were blocked.',
      );
      expect(en.moderationBlockedCreatorsHeader, 'BLOCKED CREATORS');
      expect(
        en.moderationBlockedCreatorSubtitle,
        'Every world they publish is hidden',
      );
      expect(en.moderationHiddenWorldsHeader, 'HIDDEN WORLDS');
      expect(en.moderationHiddenWorldSubtitle, 'Hidden from Explore and search');
      expect(en.moderationUndoAction, 'Undo');
      expect(en.moderationGenericError, 'Something went wrong. Try again.');
      expect(en.moderationReportWorldTitle, 'Report this world');
      expect(
        en.moderationReportWorldSubtitle,
        'Tell us it breaks the rules. Private and anonymous.',
      );
      expect(en.moderationHideWorldTitle, 'Hide this world');
      expect(
        en.moderationHideWorldSubtitle,
        'Remove it from your Explore and search results.',
      );
      expect(
        en.moderationWorldHiddenNotice,
        'Hidden. You will not see this world again.',
      );
      expect(en.moderationBlockCreatorTitle, 'Block this creator');
      expect(
        en.moderationBlockCreatorSubtitle,
        'Hide every world they publish, now and later.',
      );
      expect(
        en.moderationCreatorBlockedNotice,
        'Creator blocked. Their worlds are hidden.',
      );
      expect(
        en.moderationActionsFootnote,
        'Hiding and blocking only affect what you see. Manage them any time in Profile → Blocked content.',
      );
      expect(
        en.moderationReportSentNotice,
        'Report sent. Our team will review it.',
      );
      expect(
        en.moderationReportSendError,
        'Could not send the report. Check your connection and retry.',
      );
      expect(en.moderationReportMessageTitle, 'Report this message');
      expect(en.moderationReportPictureTitle, 'Report this picture');
      expect(en.moderationReportCreatorTitle, 'Report this creator');
      expect(
        en.moderationReportMessageBlurb,
        'Reports are private, and we read every one.',
      );
      expect(
        en.moderationReportWorldBlurb,
        'Reports are private — the creator is never told who reported them. Anything that breaks our rules is removed.',
      );
      expect(en.moderationReportDetailsRequiredHeader, 'WHAT IS WRONG?');
      expect(
        en.moderationReportDetailsOptionalHeader,
        'ANYTHING TO ADD? (OPTIONAL)',
      );
      expect(
        en.moderationReportDetailsRequiredHint,
        'Describe the problem so we can act on it.',
      );
      expect(
        en.moderationReportDetailsOptionalHint,
        'Add detail that would help us review this.',
      );
      expect(en.moderationSendReportButton, 'SEND REPORT');
      expect(
        en.moderationReasonMinorSafetyLabel,
        'Sexual content involving minors',
      );
      expect(
        en.moderationReasonMinorSafetyBlurb,
        'Anyone written or depicted as under 18 in a sexual situation.',
      );
      expect(
        en.moderationReasonNonConsensualLabel,
        'Non-consensual sexual content',
      );
      expect(
        en.moderationReasonNonConsensualBlurb,
        'Sexual content that ignores or overrides consent.',
      );
      expect(en.moderationReasonHarassmentLabel, 'Harassment or hate');
      expect(
        en.moderationReasonHarassmentBlurb,
        'Attacks on a person or a group, slurs, or targeted abuse.',
      );
      expect(en.moderationReasonViolenceLabel, 'Violence or threats');
      expect(
        en.moderationReasonViolenceBlurb,
        'Threats against real people, or content glorifying real violence.',
      );
      expect(en.moderationReasonSelfHarmLabel, 'Self-harm or suicide');
      expect(
        en.moderationReasonSelfHarmBlurb,
        'Content encouraging someone to hurt themselves.',
      );
      expect(en.moderationReasonIllegalLabel, 'Illegal content');
      expect(
        en.moderationReasonIllegalBlurb,
        'Content that breaks the law where you or others live.',
      );
      expect(en.moderationReasonSpamLabel, 'Spam or misleading');
      expect(
        en.moderationReasonSpamBlurb,
        'Advertising, scams, or a world that is not what it claims to be.',
      );
      expect(en.moderationReasonOtherLabel, 'Something else');
      expect(
        en.moderationReasonOtherBlurb,
        'Tell us what is wrong in your own words.',
      );

      // Reused splash tagline
      expect(en.welcomeTagline, 'Step into a story that remembers you');
    });
  });

  group('Plurals and dates in en, pt, es', () {
    test('plurals for 0, 1, 2 in en, pt, es', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      final es = lookupAppLocalizations(const Locale('es'));

      for (final n in [0, 1, 2]) {
        expect(en.membershipInkBalance(n, '$n'), '$n Ink');
        expect(pt.membershipInkBalance(n, '$n'), '$n de Tinta');
        expect(es.membershipInkBalance(n, '$n'), '$n de Tinta');

        expect(en.notificationsTimeMinutes(n), '$n min');
        expect(pt.notificationsTimeMinutes(n), '$n min');
        expect(es.notificationsTimeMinutes(n), '$n min');

        expect(en.notificationsTimeHours(n), '${n}h');
        expect(pt.notificationsTimeHours(n), '${n}h');
        expect(es.notificationsTimeHours(n), '${n}h');
      }

      // Dates in en, pt, es
      final d = DateTime(2026, 10, 15);
      expect(en.notificationsTimeMonthDay(d), 'Oct 15');
      expect(pt.notificationsTimeMonthDay(d), isNotEmpty);
      expect(es.notificationsTimeMonthDay(d), isNotEmpty);

      expect(en.notificationsTimeShortDate(10, 15, 25), '10/15/25');
      expect(pt.notificationsTimeShortDate(10, 15, 25), '15/10/25');
      expect(es.notificationsTimeShortDate(10, 15, 25), '15/10/25');
    });
  });

  for (final locale in const [Locale('en'), Locale('pt'), Locale('es')]) {
    final code = locale.languageCode;
    final scale = code == 'en' ? 1.0 : 1.3;
    final l10n = lookupAppLocalizations(locale);

    group('$code surfaces at 360x800 @ ${scale}x', () {
      testWidgets('Profile signed out and signed in (regular + guest)', (
        tester,
      ) async {
        _setPhoneSize(tester);

        // Signed out (/auth)
        final signedOutRouter = GoRouter(
          initialLocation: '/auth',
          routes: [
            GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
          ],
        );
        addTearDown(signedOutRouter.dispose);
        await tester.pumpWidget(
          _wrapRouter(locale: locale, router: signedOutRouter, textScale: scale),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.profileSignInTitle), findsOneWidget);
        expect(find.text(l10n.profileSendCodeButton), findsOneWidget);
        expect(find.text(l10n.profileOrDivider), findsOneWidget);
        expect(find.text(l10n.profileContinueWithGoogle), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Signed in regular (/profile)
        await SecureStore.saveUserData(jsonEncode(_signedInUser.toJson()));
        final profileRouter = GoRouter(
          initialLocation: '/profile',
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const AuthScreen()),
          ],
        );
        addTearDown(profileRouter.dispose);
        await tester.pumpWidget(
          _wrapRouter(locale: locale, router: profileRouter, textScale: scale),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.membershipTierPremium), findsOneWidget);
        expect(find.text(l10n.profileInterestsTitle), findsOneWidget);
        expect(
          find.text(narrativeStyleLabelIn('epic_fantasy', l10n)),
          findsOneWidget,
        );
        expect(find.text(l10n.profileYourPersonasRow), findsOneWidget);
        expect(find.text(l10n.profileYourWorldsRow), findsOneWidget);
        expect(find.text(l10n.membershipTitle), findsOneWidget);
        expect(find.text(l10n.settingsTitle), findsOneWidget);
        expect(find.text(l10n.profileSignOutButton), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Signed in guest (/profile)
        await SecureStore.saveUserData(jsonEncode(_guestUser.toJson()));
        final guestRouter = GoRouter(
          initialLocation: '/profile',
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const AuthScreen()),
          ],
        );
        addTearDown(guestRouter.dispose);
        await tester.pumpWidget(
          _wrapRouter(locale: locale, router: guestRouter, textScale: scale),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.profileDefaultName), findsOneWidget);
        expect(find.text(l10n.keepStoryTitle), findsOneWidget);
        expect(find.text(l10n.profileSignInButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Settings renders all sections and switch rows without overflow', (
        tester,
      ) async {
        _setPhoneSize(tester);
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: SettingsScreen(
              user: _signedInUser,
              reminders: _FakeReminders(),
              messages: const _FakeGroupNotificationsPref(),
              systemAllowsMessages: () async => true,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(l10n.settingsTitle), findsOneWidget);
        expect(find.text(l10n.tomeTabStory.toUpperCase()), findsOneWidget);
        expect(find.text(l10n.settingsMatureTitle), findsOneWidget);
        expect(
          find.text(l10n.settingsSectionReminders.toUpperCase()),
          findsOneWidget,
        );
        expect(find.text(l10n.settingsStoryRemindersTitle), findsOneWidget);
        expect(find.text(l10n.settingsMessagesTitle), findsOneWidget);
        // Three-line subtitles push Privacy below the fold at 1.3x: scroll
        // to it rather than assume it is on the first screen.
        await tester.scrollUntilVisible(
          find.text(l10n.settingsSectionPrivacy.toUpperCase()),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l10n.settingsSectionPrivacy.toUpperCase()), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(l10n.settingsBlockedContentRow),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l10n.settingsShareUsageTitle), findsOneWidget);
        expect(find.text(l10n.settingsBlockedContentRow), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Membership renders promo and normal states without overflow', (
        tester,
      ) async {
        _setPhoneSize(tester);

        // Promo state
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: const BillingScreen(
              user: _signedInUser,
              wallet: _promoWallet,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(l10n.membershipTitle), findsOneWidget);
        expect(find.text(l10n.membershipYourStoryInkHeader), findsOneWidget);
        expect(find.text(l10n.membershipUnlimitedInk), findsOneWidget);
        expect(find.text(l10n.membershipPromoHeader), findsOneWidget);
        expect(find.text(l10n.membershipPromoStoriesTitle), findsOneWidget);
        expect(find.text(l10n.membershipPromoFootnote), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Normal state
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: const BillingScreen(
              user: _signedInUser,
              wallet: _normalWallet,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(
            l10n.membershipInkBalance(
              1250,
              l10n.localeName == 'en' ? '1,250' : '1.250',
            ),
          ), findsOneWidget);
        expect(find.text(l10n.membershipSectionPlans), findsOneWidget);
        expect(find.text(l10n.membershipPlanPremiumTitle), findsOneWidget);
        expect(find.text(l10n.membershipPlanCreatorTitle), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(l10n.membershipPackSmallTitle),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l10n.membershipSectionAddInk), findsOneWidget);
        expect(find.text(l10n.membershipPackSmallTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Notifications (empty + populated) and bell without overflow', (
        tester,
      ) async {
        _setPhoneSize(tester);

        // Empty state
        final emptyCubit = _FakeNotificationsCubit(
          const NotificationsState(hasLoaded: true, items: []),
        );
        addTearDown(emptyCubit.close);
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: BlocProvider<NotificationsCubit>.value(
              value: emptyCubit,
              child: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(l10n.notificationsTitle), findsOneWidget);
        expect(find.text(l10n.notificationsEmpty), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Populated state + Bell
        final now = DateTime.now();
        final populatedCubit = _FakeNotificationsCubit(
          NotificationsState(
            hasLoaded: true,
            unread: 1,
            items: [
              AppNotification(
                id: 'n1',
                type: 'group_direct',
                instanceId: 'inst_1',
                title: 'Jessie',
                body: 'See you at the bridge.',
                createdAt: now.subtract(const Duration(minutes: 5)),
              ),
              AppNotification(
                id: 'n2',
                type: 'group_direct',
                instanceId: 'inst_2',
                title: 'Kael',
                body: 'The gates are closing.',
                createdAt: now.subtract(const Duration(days: 2)),
                readAt: now.subtract(const Duration(days: 1)),
              ),
            ],
          ),
        );
        addTearDown(populatedCubit.close);
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: BlocProvider<NotificationsCubit>.value(
              value: populatedCubit,
              child: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(l10n.notificationsMarkAllRead), findsOneWidget);
        expect(find.text(l10n.notificationsSectionToday), findsOneWidget);
        expect(find.text(l10n.notificationsSectionEarlier), findsOneWidget);
        expect(find.text(l10n.notificationsTimeMinutes(5)), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Bell button tooltip
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: Scaffold(
              body: Center(
                child: NotificationsBellButton(cubit: populatedCubit),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byTooltip(l10n.notificationsTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Blocked content (empty + populated), Content actions, Report sheet', (
        tester,
      ) async {
        _setPhoneSize(tester);

        // Blocked content: empty
        currentHandler = (req) async => http.Response(
          jsonEncode({'users': [], 'worlds': []}),
          200,
        );
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: const BlockedContentScreen(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(l10n.settingsBlockedContentRow), findsOneWidget);
        expect(find.text(l10n.moderationEmptyEyebrow), findsOneWidget);
        expect(find.text(l10n.moderationEmptyTitle), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Blocked content: populated
        currentHandler = (req) async => http.Response(
          jsonEncode({
            'users': [
              {'id': 'c1', 'username': 'Rowan'},
            ],
            'worlds': [
              {'id': 'w1', 'title': 'Ashen Citadel', 'image_url': ''},
            ],
          }),
          200,
        );
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: const BlockedContentScreen(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(l10n.moderationBlocksPrivacyNote), findsOneWidget);
        expect(find.text(l10n.moderationBlockedCreatorsHeader), findsOneWidget);
        expect(find.text(l10n.moderationHiddenWorldsHeader), findsOneWidget);
        expect(find.text(l10n.moderationUndoAction), findsNWidgets(2));
        expect(tester.takeException(), isNull);

        // Content actions sheet
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showContentActionsSheet(
                    context,
                    worldId: 'w1',
                    worldTitle: 'Ashen Citadel',
                    creatorId: 'c1',
                  ),
                  child: const Text('open_actions'),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.text('open_actions'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.moderationReportWorldTitle), findsOneWidget);
        expect(find.text(l10n.moderationHideWorldTitle), findsOneWidget);
        expect(find.text(l10n.moderationBlockCreatorTitle), findsOneWidget);
        expect(find.text(l10n.moderationActionsFootnote), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Report sheet
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showReportWorldSheet(
                    context,
                    worldId: 'w1',
                    worldTitle: 'Ashen Citadel',
                  ),
                  child: const Text('open_report'),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.text('open_report'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.moderationReportWorldTitle), findsOneWidget);
        expect(find.text(l10n.moderationReasonMinorSafetyLabel), findsOneWidget);
        expect(find.text(l10n.moderationReasonHarassmentLabel), findsOneWidget);
        expect(find.text(l10n.moderationSendReportButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Splash screen renders tagline without overflow', (
        tester,
      ) async {
        _setPhoneSize(tester);
        final neverCompletes = Completer<String?>();
        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            textScale: scale,
            home: SplashScreen(decideRoute: () => neverCompletes.future),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 950));

        expect(find.text('EVERLORE'), findsOneWidget);
        expect(find.text(l10n.welcomeTagline), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('Voice-label call sites (pt and es)', () {
    for (final locale in const [Locale('pt'), Locale('es')]) {
      final code = locale.languageCode;
      final l10n = lookupAppLocalizations(locale);
      final expectedStyle = narrativeStyleLabelIn('epic_fantasy', l10n);

      testWidgets(
        '$code: DiscoverScreen, BrowseScreen, TemplateDetailScreen and AuthScreen show localized style name',
        (tester) async {
          _setPhoneSize(tester, size: const Size(460, 1400));
          currentHandler = (req) async {
            final path = req.url.path;
            if (path.endsWith('/genres')) {
              return http.Response(
                jsonEncode({
                  'genres': [
                    {
                      'key': 'fantasy',
                      'label': 'Fantasy',
                      'count': 1,
                      'styles': {
                        'epic_fantasy': {'worlds': 1, 'characters': 0},
                      },
                    },
                  ],
                }),
                200,
              );
            }
            if (path.endsWith('/templates/w1')) {
              return http.Response(jsonEncode(_sampleTemplateJson), 200);
            }
            if (path.contains('/templates')) {
              return http.Response(
                jsonEncode({
                  'templates': [_sampleTemplateJson],
                  'total': 1,
                }),
                200,
              );
            }
            if (path.contains('/group-chats')) {
              return http.Response(jsonEncode({'chats': []}), 200);
            }
            return http.Response('{}', 200);
          };

          // 1. DiscoverScreen
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              home: DiscoverScreen(
                coverWarmer: (urls, {Duration timeout = Duration.zero}) async {},
              ),
            ),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.text(expectedStyle), findsWidgets);

          // 2. BrowseTemplatesScreen
          await tester.pumpWidget(
            _wrapApp(locale: locale, home: const BrowseTemplatesScreen()),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.text(expectedStyle), findsWidgets);

          // 3. TemplateDetailScreen
          await tester.pumpWidget(
            _wrapApp(
              locale: locale,
              home: const TemplateDetailScreen(templateId: 'w1'),
            ),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.text(expectedStyle), findsOneWidget);

          // 4. AuthScreen (Profile interests chip)
          await SecureStore.saveUserData(jsonEncode(_signedInUser.toJson()));
          final router = GoRouter(
            initialLocation: '/profile',
            routes: [
              GoRoute(path: '/profile', builder: (_, _) => const AuthScreen()),
            ],
          );
          addTearDown(router.dispose);
          await tester.pumpWidget(
            _wrapRouter(locale: locale, router: router),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(expectedStyle), findsOneWidget);
        },
      );
    }
  });
}
