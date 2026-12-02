import 'dart:async';
import '../core/config/env.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/auth/auth_service.dart';
import '../core/auth/google_auth_service.dart';
import '../core/errors/user_message.dart';
import '../core/errors/error_codes.dart';
import '../core/guest/guest_session.dart';
import '../core/network/api_client.dart';
import '../core/telemetry/reasons.dart';
import '../core/telemetry/telemetry.dart';
import '../shared/models/user.dart';
import '../app/theme/nexus_theme.dart';
import '../core/onboarding/interests_store.dart';
import '../shared/widgets/everlore_session_loader.dart';
import '../shared/widgets/keyboard_aware_scroll.dart';
import '../shared/widgets/realm_backdrop.dart';
import '../shared/widgets/neu.dart';
import '../shared/widgets/player_avatar.dart';
import '../shared/widgets/interest_picker.dart';
import '../shared/narrative_styles.dart';
import '../shared/widgets/everlore_sheet.dart';
import '../shared/widgets/everlore_notice.dart';
import '../shared/widgets/settings_group.dart';
import '../core/l10n/app_language.dart';
import '../core/l10n/l10n.dart';
import '../core/l10n/language_section.dart';

typedef SendCodeFn = Future<bool> Function(String phone);
typedef VerifyCodeFn =
    Future<User> Function({required String phone, required String code});

/// Where the screen goes once a sign-in has succeeded.
enum AuthExit { popWithSuccess, popPlain, stay, byOnboarding }

/// The post-sign-in decision, kept pure so it can be tested. World mode wins
/// over everything (new account or not, guest or not) and never reaches the
/// onboarding; it falls back to the old routing only when it cannot pop.
@visibleForTesting
AuthExit authExitAfterSignIn({
  required bool wasGuest,
  required bool returnToStory,
  required bool returnToWorld,
  required bool canPop,
  required bool onProfileTab,
}) {
  if (returnToWorld && canPop) return AuthExit.popWithSuccess;
  if (wasGuest) {
    // Back to the story that asked, with the same save and the same turn.
    if (returnToStory && canPop) return AuthExit.popPlain;
    // From the profile there is nowhere to go: it now shows the account.
    if (onProfileTab) return AuthExit.stay;
  }
  return AuthExit.byOnboarding;
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.title,
    this.sendCode = AuthService.sendOtp,
    this.verifyCode = AuthService.verifyOtp,
    this.returnToStory = false,
    this.returnToWorld = false,
  });
  final String? title;

  /// A guest sent here from a story that asked them to sign in. Signing in
  /// returns them to that story instead of starting over at Discover.
  final bool returnToStory;

  /// A signed-out player sent here from a world's page (`?from=world`). Any
  /// sign-in pops back with `true` so the world page carries on into the
  /// world; a brand-new account skips the interests onboarding.
  final bool returnToWorld;

  /// Seams for tests; production always uses [AuthService].
  final SendCodeFn sendCode;
  final VerifyCodeFn verifyCode;

  @override
  State<AuthScreen> createState() => AuthScreenState();
}

class AuthScreenState extends State<AuthScreen> {
  final _googleAuthService = GoogleAuthService();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  DialCode _dialCode = kDefaultDialCode; // United States +1

  @visibleForTesting
  bool get isPhoneLoading => _isPhoneLoading;

  @visibleForTesting
  TextEditingController get otpController => _otpController;

  @visibleForTesting
  Future<void> handleVerifyCode() => _handleVerifyCode();

  User? _currentUser;
  bool _sessionReady = false;
  bool _googleReady = false;
  bool _isGoogleLoading = false;
  bool _isPhoneLoading = false;
  bool _isSavingName = false;
  bool _editingName = false;
  final _nameEditCtrl = TextEditingController();
  final _nameEditFocus = FocusNode();

  /// A guest session is waiting to be claimed by whatever the player signs in
  /// with. Drives the copy only; the token itself is read when signing in.
  bool _guestPending = false;
  bool _isSavingInterests = false;

  /// Genre picks shown on the profile tab. Sourced from the account, falling
  /// back to the device store when the account has none recorded yet.
  List<String> _interests = const [];
  bool _codeSent = false;

  /// The server refused the current code for good (locked or expired). Only a
  /// freshly sent code can move on; the old one must never be posted again.
  bool _needsNewCode = false;

  /// A rate limit told us to wait. [PhoneTab] counts it down; the token makes
  /// two identical waits in a row distinguishable.
  int? _holdSeconds;
  int _holdToken = 0;
  String? _errorMessage;
  String? _successMessage;

  VoidCallback? _sessionListener;

  @override
  void initState() {
    super.initState();
    _sessionListener = () {
      if (mounted) _bootstrap();
    };
    AuthService.sessionEpoch.addListener(_sessionListener!);
    _bootstrap();
  }

  @override
  void dispose() {
    AuthService.sessionEpoch.removeListener(_sessionListener!);
    _phoneController.dispose();
    _otpController.dispose();
    _nameEditCtrl.dispose();
    _nameEditFocus.dispose();
    super.dispose();
  }

  bool _isProfileTab(BuildContext context) {
    return GoRouterState.of(context).matchedLocation == '/profile';
  }

  Future<void> _initGoogleSignIn() async {
    try {
      final clientId = AppConfig.googleWebClientId;
      // Firebase brokers the credential, so no Firebase app means no Google
      // button — better a hidden button than one that always throws.
      if (Firebase.apps.isNotEmpty && clientId.isNotEmpty) {
        await _googleAuthService.init(serverClientId: clientId);
        if (mounted) setState(() => _googleReady = true);
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _googleReady = false);
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;

    final cachedUser = await AuthService.getCachedUser();
    if (!mounted) return;

    // A guest has no account to show. On the profile they see their profile
    // with the sign-in options in place of sign-out; anywhere else this is
    // simply the sign-in screen, with the guest kept to be claimed.
    final isGuest = cachedUser != null && cachedUser.guest;
    _guestPending = isGuest;
    if (cachedUser != null && !(isGuest && !_isProfileTab(context))) {
      final interests = await _resolveInterests(cachedUser);
      if (!mounted) return;
      setState(() {
        _currentUser = cachedUser;
        _interests = interests;
        _sessionReady = true;
      });
      unawaited(_initGoogleSignIn());
      return;
    }

    // Avoid a loader flash when sign-out already cleared local state.
    final needsLoader = _currentUser != null || !_sessionReady;
    if (needsLoader) {
      setState(() => _sessionReady = false);
    }

    await _initGoogleSignIn();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _sessionReady = true;
    });
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  /// After sign-in: back to the world or story that asked; interests
  /// onboarding for new accounts; Discover otherwise.
  Future<void> _routeAfterAuth({bool wasGuest = false}) async {
    if (!mounted) return;
    final exit = authExitAfterSignIn(
      wasGuest: wasGuest,
      returnToStory: widget.returnToStory,
      returnToWorld: widget.returnToWorld,
      canPop: context.canPop(),
      onProfileTab: _isProfileTab(context),
    );
    switch (exit) {
      case AuthExit.popWithSuccess:
        // `true` is what tells the world page that sign-in succeeded.
        context.pop(true);
        return;
      case AuthExit.popPlain:
        context.pop();
        return;
      case AuthExit.stay:
        return;
      case AuthExit.byOnboarding:
        break;
    }
    final user = await AuthService.getCachedUser();
    final onboarded = await InterestsStore.hasCompletedOnboarding(user: user);
    if (!mounted) return;
    context.go(onboarded ? '/discover' : '/onboarding');
  }

  String _normalizePhone(String input) {
    final trimmed = input.trim();
    if (trimmed.startsWith('+')) {
      return '+${trimmed.substring(1).replaceAll(RegExp(r'\D'), '')}';
    }
    return '+${trimmed.replaceAll(RegExp(r'\D'), '')}';
  }

  Future<void> _handleGoogleSignIn() async {
    Telemetry.instance.track('sign_in_started', {'method': 'google'});
    setState(() {
      _isGoogleLoading = true;
      _clearMessages();
    });
    try {
      if (!_googleReady) throw Exception('Google sign-in is not available.');
      // A Firebase ID token now. The account chooser is still Google's, but the
      // credential it returns is exchanged with Firebase before it reaches us.
      final idToken = await _googleAuthService.signIn();
      // Null now means one thing only: the player closed the chooser. That is a
      // choice, not a failure, so the screen says nothing and simply stops.
      // Anything actually broken arrives as a GoogleSignInFailure instead.
      if (idToken == null || idToken.isEmpty) {
        Telemetry.instance.track('sign_in_failed', {
          'method': 'google',
          'reason': 'cancelled',
        });
        return;
      }
      final wasGuest = await GuestSession.instance.pendingGuestToken() != null;
      final user = await AuthService.loginWithGoogle(idToken);
      _signedIn('google');
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _guestPending = false;
      });
      await _routeAfterAuth(wasGuest: wasGuest);
    } catch (e) {
      Telemetry.instance.track('sign_in_failed', {
        'method': 'google',
        'reason': signInFailureReason(e),
      });
      setState(
        () => _errorMessage = userFacingError(
          e,
          fallback: context.l10n.profileGoogleSignInError,
        ),
      );
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  /// Copy for a sign-in failure. A body carrying a `code` was written for the
  /// player by the sign-in routes (including their 503), so it is shown as is;
  /// anything else goes through the usual filter.
  String _signInError(Object e, String fallback) {
    if (e is ApiException && e.code != null && e.message.trim().isNotEmpty) {
      return serverErrorText(e, fallback: fallback).trim();
    }
    return userFacingError(e, fallback: fallback);
  }

  /// Starts the wait the server asked for when it rate-limited us.
  void _holdFor(ApiException e) {
    _holdSeconds = e.retryAfter != null && e.retryAfter! > 0
        ? e.retryAfter
        : 600;
    _holdToken++;
  }

  /// The token is stored, so the queue can now be sent under the account: the
  /// events from before sign-in are linked to it by the server.
  void _signedIn(String method) {
    // Absent from the response means an existing account: omit the prop.
    final created = AuthService.takeNewAccountFlag();
    Telemetry.instance
      ..track('sign_in_completed', {
        'method': method,
        if (created) 'new_account': true,
      })
      ..flush();
  }

  Future<void> _handleSendCode() async {
    // A resend after the code step is reached is not a second sign-in attempt.
    if (!_codeSent) {
      Telemetry.instance.track('sign_in_started', {'method': 'phone'});
    }
    setState(() {
      _isPhoneLoading = true;
      _clearMessages();
    });
    try {
      final phone = _normalizePhone(
        '${_dialCode.code}${_phoneController.text}',
      );
      await widget.sendCode(phone);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _needsNewCode = false;
        _successMessage = context.l10n.profileCodeSentNotice(phone);
      });
    } catch (e) {
      Telemetry.instance.track('sign_in_failed', {
        'method': 'phone',
        'reason': signInFailureReason(e),
      });
      setState(() {
        if (e is ApiException && e.code == 'send_limited') _holdFor(e);
        _errorMessage = _signInError(
          e,
          context.l10n.profileSendCodeError,
        );
      });
    } finally {
      if (mounted) setState(() => _isPhoneLoading = false);
    }
  }

  /// "Send new code" after a locked or expired code: empty the field first so
  /// the dead code can neither be seen nor resubmitted, then ask for a fresh one.
  Future<void> _handleSendNewCode() async {
    _otpController.clear();
    await _handleSendCode();
  }

  Future<void> _handleVerifyCode() async {
    final code = _otpController.text.trim();
    if (code.length != 6 || _needsNewCode) return;
    setState(() {
      _isPhoneLoading = true;
      _clearMessages();
    });
    try {
      final wasGuest = await GuestSession.instance.pendingGuestToken() != null;
      final user = await widget.verifyCode(
        phone: _normalizePhone('${_dialCode.code}${_phoneController.text}'),
        code: code,
      );
      _signedIn('phone');
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _guestPending = false;
      });
      await _routeAfterAuth(wasGuest: wasGuest);
    } catch (e) {
      Telemetry.instance.track('sign_in_failed', {
        'method': 'phone',
        'reason': signInFailureReason(e),
      });
      setState(() {
        if (e is ApiException) {
          // A pending guest transfer may have used the code up, and a spent
          // code is never posted again.
          if (e.code == 'code_locked' ||
              e.code == 'code_expired' ||
              e.code == 'guest_transfer_pending') {
            _needsNewCode = true;
          } else if (e.code == 'verify_limited') {
            _holdFor(e);
          }
        }
        _errorMessage = _signInError(
          e,
          context.l10n.profileVerifyCodeError,
        );
      });
    } finally {
      if (mounted) setState(() => _isPhoneLoading = false);
    }
  }

  // Return from the OTP step to phone entry to edit the number.
  void _handleEditPhone() {
    setState(() {
      _codeSent = false;
      _needsNewCode = false;
      _otpController.clear();
      _clearMessages();
    });
  }

  Future<void> _handleSignOut() async {
    setState(() {
      _currentUser = null;
      _sessionReady = true;
      _codeSent = false;
      _phoneController.clear();
      _otpController.clear();
    });
    try {
      try {
        // Bounded: offline, the Google and Firebase sign-out can hang for many
        // seconds, and the session must still end promptly.
        await _googleAuthService.signOut().timeout(const Duration(seconds: 2));
      } catch (_) {}
      await AuthService.logout();
      Telemetry.instance.track('account_action', {'action': 'signed_out'});
    } catch (_) {
      // UI already shows signed-out state; session clear is best-effort.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // Shrink the scroll viewport with keyboard [viewInsets] (see [Padding]
      // on the scroll area) — avoids Android resize/viewport mismatches.
      resizeToAvoidBottomInset: false,
      backgroundColor: EverloreTheme.void0,
      body: RealmBackdrop(
        // Profile view doesn't need the gallery band — keep it focused.
        showPortraits: _sessionReady && _currentUser == null,
        child: SafeArea(
          child: Column(
            children: [
              // Back button — shown wherever this screen was pushed over
              // something, the profile included. It used to be hidden there on
              // the theory that the profile was a nav tab; it is not, it is a
              // pushed route, so the only way out was the OS back gesture.
              if (_sessionReady && context.canPop())
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: EverloreTheme.ash,
                        size: 20,
                      ),
                      onPressed: () =>
                          context.canPop() ? context.pop() : context.go('/'),
                      tooltip: l10n.groupChatBackLabel,
                    ),
                  ),
                )
              else
                const SizedBox(height: 12),
              Expanded(child: _buildSessionBody(context, l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionBody(BuildContext context, AppLocalizations l10n) {
    if (!_sessionReady) {
      return EverloreSessionLoader(
        message: _isProfileTab(context)
            ? l10n.profileOpeningLoader
            : l10n.profileOneMomentLoader,
      );
    }
    if (_currentUser != null) {
      return KeyboardAwareScroll(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        keyboardOpenBottomSlack: 120,
        closedBottomSlack: 0,
        child: _buildProfile(_currentUser!, l10n),
      );
    }
    return KeyboardAwareScroll(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: _buildSignIn(l10n),
    );
  }

  String _displayName(User user, AppLocalizations l10n) {
    final name = user.preferences.playerName.trim();
    return name.isNotEmpty ? name : l10n.profileDefaultName;
  }

  void _beginNameEdit(User user) {
    _nameEditCtrl.text = user.preferences.playerName;
    setState(() => _editingName = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameEditFocus.requestFocus();
    });
  }

  void _cancelNameEdit() {
    setState(() => _editingName = false);
    _nameEditCtrl.clear();
  }

  Future<void> _saveNameEdit() async {
    final name = _nameEditCtrl.text.trim();
    if (name.length < 2) return;
    setState(() {
      _isSavingName = true;
      _errorMessage = null;
    });
    try {
      final updated = await AuthService.updatePreferences({
        'player_name': name,
      });
      if (!mounted) return;
      setState(() {
        _currentUser = updated;
        _editingName = false;
      });
      showEverloreNotice(
        context,
        context.l10n.profileNameUpdatedNotice,
        tone: NoticeTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      showEverloreNotice(
        context,
        userFacingError(
          e,
          fallback: context.l10n.profileSaveNameError,
        ),
        tone: NoticeTone.error,
      );
    } finally {
      if (mounted) setState(() => _isSavingName = false);
    }
  }

  Future<List<String>> _resolveInterests(User user) async {
    final fromAccount = user.preferences.interests;
    if (fromAccount.isNotEmpty) return fromAccount;
    return InterestsStore.getInterests();
  }

  Future<void> _openInterestsEditor() async {
    Telemetry.instance.sheet('interests_editor');
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EverloreTheme.void2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _InterestsEditorSheet(initial: _interests),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _isSavingInterests = true;
      _clearMessages();
    });
    // Written locally first so discovery ranking reflects the change even if
    // the account update fails; the store is the reader for that path.
    await InterestsStore.saveInterests(picked);
    try {
      final updated = await AuthService.updatePreferences({
        'interests': picked,
      });
      Telemetry.instance.track('account_action', {
        'action': 'interests_updated',
        'count': picked.length.clamp(0, 200),
      });
      if (!mounted) return;
      setState(() {
        _currentUser = updated;
        _interests = picked;
      });
      showEverloreNotice(
        context,
        context.l10n.profileInterestsUpdatedNotice,
        tone: NoticeTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _interests = picked);
      showEverloreNotice(
        context,
        userFacingError(
          e,
          fallback: context.l10n.profileSaveInterestsError,
        ),
        tone: NoticeTone.error,
      );
    } finally {
      if (mounted) setState(() => _isSavingInterests = false);
    }
  }

  Widget _buildProfile(User user, AppLocalizations l10n) {
    final displayName = _displayName(user, l10n);
    final nameReady = _nameEditCtrl.text.trim().length >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),

        PlayerAvatar(gender: user.preferences.gender, size: 88),

        const SizedBox(height: 16),

        if (_editingName) ...[
          KeyboardAwareInputGroup(
            focusNode: _nameEditFocus,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: NeuField(
                controller: _nameEditCtrl,
                focusNode: _nameEditFocus,
                hintText: l10n.onboardingNameLabel,
                // Same reason as the onboarding name field: an undeclared
                // field lets the platform offer whatever it guessed.
                autofillHints: const [AutofillHints.name],
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NeuButton(
                  label: l10n.playCancel,
                  primary: false,
                  onTap: _isSavingName ? null : _cancelNameEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NeuButton(
                  label: l10n.playSave,
                  loadingLabel: l10n.onboardingSaving,
                  loading: _isSavingName,
                  onTap: nameReady && !_isSavingName ? _saveNameEdit : null,
                ),
              ),
            ],
          ),
        ] else ...[
          GestureDetector(
            onTap: _isSavingName ? null : () => _beginNameEdit(user),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: EverloreTheme.parchment,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: EverloreTheme.goldDim.withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 6),

        if (user.email.isNotEmpty)
          Text(user.email, style: const TextStyle(color: EverloreTheme.ash)),
        if (user.phone != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              user.phone!,
              style: const TextStyle(color: EverloreTheme.ash),
            ),
          ),

        const SizedBox(height: 8),

        // Tier badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: _tierColor(user.tier).withValues(alpha: 0.15),
            border: Border.all(
              color: _tierColor(user.tier).withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            _tierLabel(user.tier, l10n),
            style: TextStyle(
              color: _tierColor(user.tier),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),

        const SizedBox(height: 28),

        _InterestsSummary(
          interests: _interests,
          saving: _isSavingInterests,
          onEdit: _isSavingInterests ? null : _openInterestsEditor,
        ),
        const SizedBox(height: 16),

        SettingsGroup(
          children: [
            SettingsNavRow(
              icon: Icons.badge_outlined,
              label: l10n.profileYourPersonasRow,
              onTap: () => context.push('/personas?from=profile'),
            ),
            SettingsNavRow(
              icon: Icons.public_rounded,
              label: l10n.profileYourWorldsRow,
              onTap: () => context.push('/my-worlds'),
            ),
            SettingsNavRow(
              icon: Icons.auto_awesome_rounded,
              label: l10n.membershipTitle,
              onTap: () => context.push('/membership?source=profile'),
            ),
            SettingsNavRow(
              icon: Icons.tune_rounded,
              label: l10n.settingsTitle,
              onTap: () => context.push('/settings'),
            ),
          ],
        ),

        // Hidden until the whole app is translated (plan §1.6).
        if (kAppLanguageVisible) const LanguageSection(),

        // Debug builds only. There is no player-facing guide switch.
        if (AppConfig.guideRehearsal) ...[
          const SizedBox(height: 16),
          const _GuideControls(),
        ],

        if (user.guest) ...[
          const SizedBox(height: 28),
          // A guest's profile offers a dedicated call-to-action to keep their
          // story, opening the full sign-in flow on /auth.
          Container(
            decoration: EverloreTheme.cardDecorationGlow,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.keepStoryTitle,
                  style: EverloreTheme.ui(
                    size: 16,
                    weight: FontWeight.w700,
                    color: EverloreTheme.parchment,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.profileGuestKeepStoryBody,
                  style: EverloreTheme.ui(
                    size: 13,
                    color: EverloreTheme.ash,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                NeuButton(
                  label: l10n.profileSignInButton,
                  primary: true,
                  onTap: () => context.push('/auth'),
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 28),
          Center(
            child: TextButton.icon(
              onPressed: _handleSignOut,
              icon: const Icon(
                Icons.logout_rounded,
                size: 16,
                color: EverloreTheme.ash,
              ),
              label: Text(
                l10n.profileSignOutButton,
                style: EverloreTheme.ui(
                  size: 14,
                  weight: FontWeight.w600,
                  color: EverloreTheme.ash,
                ),
              ),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
        const SizedBox(height: 96), // clear the floating nav on the profile tab
      ],
    );
  }

  String _tierLabel(String tier, AppLocalizations l10n) {
    return switch (tier) {
      'free' => l10n.membershipTierFree,
      'premium' => l10n.membershipTierPremium,
      'creator' => l10n.membershipTierCreator,
      _ => tier.toUpperCase(),
    };
  }

  Color _tierColor(String tier) {
    return switch (tier) {
      'creator' => EverloreTheme.violet,
      'premium' => EverloreTheme.gold,
      _ => EverloreTheme.ash,
    };
  }

  /// Messages, phone code entry and Google: the ways to sign in. Used by the
  /// sign-in screen (/auth).
  List<Widget> _signInOptions(AppLocalizations l10n) {
    return [
      // Messages
      //
      // Above the form, not below it. These used to sit under the Google
      // button — off the bottom of the screen while the number pad is up, so
      // a failed "Send the Code" showed the player nothing at all and read as
      // a dead button. That is exactly how the 1.0.1 outage was reported to
      // us: "Send the Code seems to have no action". The failure was being
      // announced the whole time, just somewhere nobody could see it.
      if (_errorMessage != null) ...[
        const SizedBox(height: 24),
        EngravedBanner(message: _errorMessage!, error: true),
      ],
      if (_successMessage != null) ...[
        const SizedBox(height: 24),
        EngravedBanner(message: _successMessage!),
      ],

      const SizedBox(height: 32),

      PhoneTab(
        phoneController: _phoneController,
        otpController: _otpController,
        isLoading: _isPhoneLoading,
        codeSent: _codeSent,
        dialCode: _dialCode,
        onDialCodeChanged: (c) => setState(() => _dialCode = c),
        onSendCode: _handleSendCode,
        onVerifyCode: _handleVerifyCode,
        onEditPhone: _handleEditPhone,
        needsNewCode: _needsNewCode,
        onSendNewCode: _handleSendNewCode,
        holdSeconds: _holdSeconds,
        holdToken: _holdToken,
      ),

      const SizedBox(height: 28),
      Row(
        children: [
          Expanded(
            child: Divider(
              color: EverloreTheme.ash.withValues(alpha: 0.35),
              height: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              l10n.profileOrDivider,
              style: TextStyle(
                fontFamily: EverloreTheme.uiFamily,
                color: EverloreTheme.ash,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: EverloreTheme.ash.withValues(alpha: 0.35),
              height: 1,
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      NeuButton(
        label: l10n.profileContinueWithGoogle,
        loadingLabel: l10n.profileSigningIn,
        icon: Icons.g_mobiledata,
        primary: false,
        loading: _isGoogleLoading,
        onTap: (_isGoogleLoading || !_googleReady) ? null : _handleGoogleSignIn,
      ),
      if (!_googleReady)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            l10n.profileGoogleUnavailable,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: EverloreTheme.uiFamily,
              color: EverloreTheme.ash.withValues(alpha: 0.6),
              fontSize: 11,
            ),
          ),
        ),
    ];
  }

  Widget _buildSignIn(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),

        // Header
        const Center(child: ForgeMark(size: 76)),
        const SizedBox(height: 20),
        Text(
          _guestPending ? l10n.profileSignInGuestTitle : l10n.profileSignInTitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.cinzel(
            color: EverloreTheme.gold,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _guestPending
              ? l10n.profileSignInGuestSubtitle
              : l10n.profileSignInSubtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.ebGaramond(
            color: EverloreTheme.ash,
            fontSize: 16,
            height: 1.5,
          ),
        ),

        ..._signInOptions(l10n),

        const SizedBox(height: 32),
      ],
    );
  }
}

@visibleForTesting
class PhoneTab extends StatefulWidget {
  const PhoneTab({
    super.key,
    required this.phoneController,
    required this.otpController,
    required this.isLoading,
    required this.codeSent,
    required this.dialCode,
    required this.onDialCodeChanged,
    required this.onSendCode,
    required this.onVerifyCode,
    required this.onEditPhone,
    this.needsNewCode = false,
    this.onSendNewCode,
    this.holdSeconds,
    this.holdToken = 0,
  });

  final TextEditingController phoneController;
  final TextEditingController otpController;
  final bool isLoading;
  final bool codeSent;
  final DialCode dialCode;
  final ValueChanged<DialCode> onDialCodeChanged;
  final Future<void> Function() onSendCode;
  final Future<void> Function() onVerifyCode;
  final VoidCallback onEditPhone;

  /// The code on screen is spent; show "Send new code" instead of verify.
  final bool needsNewCode;
  final Future<void> Function()? onSendNewCode;

  /// A rate limit's wait in seconds, applied whenever [holdToken] changes.
  final int? holdSeconds;
  final int holdToken;

  @override
  State<PhoneTab> createState() => PhoneTabState();
}

class PhoneTabState extends State<PhoneTab> {
  static const int _resendSeconds = 30;
  Timer? _timer;
  int _cooldown = 0;

  /// The current countdown is a server-imposed wait, not the routine resend
  /// delay: it also disables the first "Send the Code" button.
  bool _holding = false;
  final FocusNode _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.codeSent) _startCooldown();
    widget.otpController.addListener(_onFieldChanged);
    widget.phoneController.addListener(_onFieldChanged);
  }

  @override
  void didUpdateWidget(PhoneTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.codeSent && !oldWidget.codeSent) _startCooldown();
    // A fresh code replaced the spent one: the resend delay starts over.
    if (oldWidget.needsNewCode && !widget.needsNewCode && widget.codeSent) {
      _startCooldown();
    }
    if (widget.holdToken != oldWidget.holdToken && widget.holdSeconds != null) {
      _startCooldown(widget.holdSeconds!, true);
    }
    if (widget.otpController != oldWidget.otpController) {
      oldWidget.otpController.removeListener(_onFieldChanged);
      widget.otpController.addListener(_onFieldChanged);
    }
    if (widget.phoneController != oldWidget.phoneController) {
      oldWidget.phoneController.removeListener(_onFieldChanged);
      widget.phoneController.addListener(_onFieldChanged);
    }
  }

  @override
  void dispose() {
    widget.otpController.removeListener(_onFieldChanged);
    widget.phoneController.removeListener(_onFieldChanged);
    _timer?.cancel();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  /// Mirrors the server's own check (`^\+[1-9]\d{7,14}$`): 8 to 15 digits
  /// counting the country code. Without it the button sent a bare `+91`, the
  /// server refused it, and the player saw a generic error with no reason.
  bool get _numberComplete {
    final national = widget.phoneController.text.replaceAll(RegExp(r'\D'), '');
    final digits =
        widget.dialCode.code.replaceAll(RegExp(r'\D'), '').length +
        national.length;
    return national.isNotEmpty && digits >= 8 && digits <= 15;
  }

  void _startCooldown([int seconds = _resendSeconds, bool hold = false]) {
    _timer?.cancel();
    setState(() {
      _cooldown = seconds;
      _holding = hold;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _cooldown--;
        if (_cooldown <= 0) {
          _holding = false;
          t.cancel();
        }
      });
    });
  }

  String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  Future<void> _resend() async {
    _startCooldown(); // optimistic — blocks spamming even if the call 429s
    await widget.onSendCode();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: widget.codeSent ? _buildOtpStep(l10n) : _buildPhoneStep(l10n),
    );
  }

  Widget _buildPhoneStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey('phone-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyboardAwareInputGroup(
          focusNode: _phoneFocus,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeuField(
                controller: widget.phoneController,
                focusNode: _phoneFocus,
                scrollPadding: const EdgeInsets.symmetric(horizontal: 24),
                hintText: '555 000 0000',
                keyboardType: TextInputType.phone,
                // The counterpart to the name hints: naming the field that
                // genuinely wants a phone number is what stops the platform
                // guessing that some other field wanted one. National, not
                // full — the country code comes from the prefix selector.
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                ],
                prefix: DialCodeButton(
                  value: widget.dialCode,
                  onChanged: widget.onDialCodeChanged,
                ),
              ),
              const SizedBox(height: 14),
              NeuButton(
                label: (_holding && _cooldown > 0)
                    ? l10n.profileTryAgainIn(_clock(_cooldown))
                    : l10n.profileSendCodeButton,
                loadingLabel: l10n.profileSendingCode,
                loading: widget.isLoading,
                onTap:
                    (widget.isLoading ||
                        (_holding && _cooldown > 0) ||
                        !_numberComplete)
                    ? null
                    : widget.onSendCode,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(AppLocalizations l10n) {
    final fullNumber =
        '${widget.dialCode.code} ${widget.phoneController.text.trim()}';
    final hasValidOtp = widget.otpController.text.trim().length == 6;
    return Column(
      key: const ValueKey('otp-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.profileEnterCodePrompt,
          textAlign: TextAlign.center,
          style: GoogleFonts.ebGaramond(color: EverloreTheme.ash, fontSize: 15),
        ),
        const SizedBox(height: 6),
        // The number, with a Change affordance back to phone entry.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                fullNumber,
                style: TextStyle(
                  fontFamily: EverloreTheme.uiFamily,
                  color: EverloreTheme.parchment,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: widget.isLoading ? null : widget.onEditPhone,
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.profileChangeAction,
                style: TextStyle(
                  fontFamily: EverloreTheme.uiFamily,
                  color: EverloreTheme.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        KeyboardAwareInputGroup(
          active: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OtpField(
                controller: widget.otpController,
                length: 6,
                autofocus: true,
                scrollPadding: const EdgeInsets.symmetric(horizontal: 24),
                onCompleted: () {
                  // A spent code is never posted again, however it is typed.
                  if (!widget.isLoading && !widget.needsNewCode) {
                    widget.onVerifyCode();
                  }
                },
              ),
              const SizedBox(height: 18),
              if (widget.needsNewCode)
                NeuButton(
                  label: (_holding && _cooldown > 0)
                      ? l10n.profileTryAgainIn(_clock(_cooldown))
                      : l10n.profileSendNewCodeButton,
                  loadingLabel: l10n.profileSendingCode,
                  loading: widget.isLoading,
                  onTap:
                      (widget.isLoading ||
                          (_holding && _cooldown > 0) ||
                          widget.onSendNewCode == null)
                      ? null
                      : widget.onSendNewCode,
                )
              else
                NeuButton(
                  label: l10n.profileEnterRealmButton,
                  loadingLabel: l10n.profileCheckingCode,
                  accent: EverloreTheme.aether,
                  loading: widget.isLoading,
                  onTap: (widget.isLoading || !hasValidOtp)
                      ? null
                      : widget.onVerifyCode,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Resend, with a cooldown countdown. The spent-code state has its own
        // prominent button above, so the small link steps aside.
        if (!widget.needsNewCode)
          Center(
            child: _cooldown > 0
                ? Text(
                    l10n.profileResendCodeIn(_clock(_cooldown)),
                    style: TextStyle(
                      fontFamily: EverloreTheme.uiFamily,
                      color: EverloreTheme.ash,
                      fontSize: 13,
                    ),
                  )
                : GestureDetector(
                    onTap: widget.isLoading ? null : _resend,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      l10n.profileResendCode,
                      style: TextStyle(
                        fontFamily: EverloreTheme.uiFamily,
                        color: EverloreTheme.gold,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}

/// Debug builds only: the tell that sign-in is handing the guide a blank
/// record rather than the player's own history.
///
/// There is deliberately no player-facing guide switch. Every new player is
/// walked through each surface the first time they open it and never again,
/// so a toggle had nothing left to control — its real job was setting up
/// GUIDE_REHEARSAL while building the thing, and that is what remains.
class _GuideControls extends StatelessWidget {
  const _GuideControls();

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.guideRehearsal) return const SizedBox.shrink();
    return Container(
      decoration: EverloreTheme.cardDecoration,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            size: 15,
            color: EverloreTheme.gold.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Rehearsal mode (GUIDE_REHEARSAL) \u2014 every sign-in '
              'replays the whole guide.',
              style: EverloreTheme.ui(
                size: 12,
                color: EverloreTheme.gold.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Profile card listing the player's genre interests, with a tap to change
/// them. The same picks the interests onboarding beat collects.
class _InterestsSummary extends StatelessWidget {
  final List<String> interests;
  final bool saving;
  final VoidCallback? onEdit;

  const _InterestsSummary({
    required this.interests,
    required this.saving,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: EverloreTheme.cardDecoration,
      // Same icon column and text column as the settings rows below it.
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Icon(
                  Icons.auto_stories_outlined,
                  size: 20,
                  color: EverloreTheme.gold.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.profileInterestsTitle,
                  style: TextStyle(
                    fontFamily: EverloreTheme.uiFamily,
                    color: EverloreTheme.parchment,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: saving ? null : onEdit,
                child: Text(
                  saving ? l10n.onboardingSaving : l10n.profileChangeAction,
                  style: TextStyle(
                    fontFamily: EverloreTheme.uiFamily,
                    color: saving ? EverloreTheme.ash : EverloreTheme.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            interests.isEmpty
                ? l10n.profileInterestsEmptySubtitle
                : l10n.profileInterestsFilledSubtitle,
            style: const TextStyle(
              fontFamily: EverloreTheme.uiFamily,
              color: EverloreTheme.ash,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (interests.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in interests)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: EverloreTheme.gold.withValues(alpha: 0.12),
                      border: Border.all(
                        color: EverloreTheme.gold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      narrativeStyleLabelIn(key, l10n),
                      style: TextStyle(
                        fontFamily: EverloreTheme.uiFamily,
                        color: EverloreTheme.parchment,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet wrapping the shared interests grid. Pops the new selection, or
/// null when the player backs out without saving.
class _InterestsEditorSheet extends StatefulWidget {
  final List<String> initial;
  const _InterestsEditorSheet({required this.initial});

  @override
  State<_InterestsEditorSheet> createState() => _InterestsEditorSheetState();
}

class _InterestsEditorSheetState extends State<_InterestsEditorSheet> {
  late final Set<String> _selected = {...widget.initial};

  void _toggle(String key) {
    setState(() {
      if (!_selected.remove(key)) _selected.add(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _selected.isNotEmpty;
    return SheetFrame(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      footer: NeuButton(
        label: ready
            ? l10n.profileSaveInterestsButton
            : l10n.profileChooseAtLeastOne,
        icon: ready ? Icons.auto_awesome : null,
        onTap: ready ? () => Navigator.pop(context, _selected.toList()) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.profileInterestsSheetTitle,
            style: GoogleFonts.cinzel(
              color: EverloreTheme.gold,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l10n.profileInterestsSheetSubtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.ebGaramond(
                color: EverloreTheme.ash,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 18),
          InterestPickerGrid(selected: _selected, onToggle: _toggle),
        ],
      ),
    );
  }
}
