import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/story_language.dart';
import '../guide/guide_controller.dart';
import '../network/api_client.dart';
import '../onboarding/interests_store.dart';
import '../telemetry/telemetry.dart';
import '../update/update_cubit.dart';
import '../whats_new/whats_new_launcher.dart';
import 'app_language.dart';

/// Tells a player whose app is in English, once, that it comes in other
/// languages. The app is never switched for them.
///
/// Only players it may matter to see it: the phone is in one of the languages,
/// or the server suggests one for where they connect from
/// (`suggested_app_language` on `/auth/me`; an English phone says nothing).
/// That guess decides WHETHER the note opens and nothing else: the sheet lists
/// every language alike, so a wrong guess reads as ordinary news and a right one
/// never looks like we know where they are (owner, 2026-12-03).
///
/// The state is whether the note is up. It waits for the update and "What's new"
/// sheets and for a screen's walkthrough, and never opens over a story.
class AppLanguageOffer extends Cubit<bool> {
  AppLanguageOffer({
    AppLanguageController? language,
    Future<bool> Function()? isDue,
    Future<void> Function(bool due)? setDue,
    Future<dynamic> Function(String path)? fetch,
    String Function()? phoneLanguage,
    bool Function()? othersIdle,
    void Function(String name, Map<String, Object?> props)? track,
    this.settle = const Duration(milliseconds: 1500),
  }) : _language = language ?? appLanguage,
       _isDue = isDue ?? InterestsStore.isAppLanguageAskDue,
       _setDue = setDue ?? InterestsStore.setAppLanguageAskDue,
       _fetch = fetch ?? ApiClient.get,
       _phoneLanguage = phoneLanguage ?? devicePrimaryLanguage,
       _othersIdle =
           othersIdle ??
           (() =>
               UpdateCubit.instance.state is UpdateIdle &&
               !WhatsNewLauncher.instance.isWaiting &&
               !GuideController.instance.isBusy),
       _track = track ?? Telemetry.instance.track,
       super(false);

  /// The app's own instance.
  static final AppLanguageOffer instance = AppLanguageOffer();

  final AppLanguageController _language;
  final Future<bool> Function() _isDue;
  final Future<void> Function(bool due) _setDue;
  final Future<dynamic> Function(String path) _fetch;
  final String Function() _phoneLanguage;
  final bool Function() _othersIdle;
  final void Function(String name, Map<String, Object?> props) _track;

  /// How long a screen must be quiet first. A new player's first screen opens
  /// its walkthrough about half a second in, and the gap after one is 0.9 s.
  final Duration settle;
  Timer? _settling;

  /// Set by the UI: false on a story screen and before Home.
  bool Function() canInterrupt = () => true;

  /// The language the app is in, the one the note marks.
  String get current => _language.value;

  bool _due = false;
  bool _busy = false;
  bool _asked = false;

  static bool _offerable(Object? code) =>
      code is String &&
      code != kDefaultAppLanguage &&
      kAppLanguageCodes.contains(code);

  /// Once per app start, after the other sheets had their turn.
  Future<void> onStart() async {
    if (!_language.visible) return;
    try {
      _due = await _isDue();
    } catch (_) {
      return;
    }
    interruptionEnded();
  }

  /// A screen change or a walkthrough step: a note that had to wait gets its
  /// chance once nothing more has happened for [settle].
  void interruptionEnded() {
    if (!_due || _asked || isClosed) return;
    _settling?.cancel();
    _settling = Timer(settle, () => unawaited(_tryShow()));
  }

  @override
  Future<void> close() {
    _settling?.cancel();
    return super.close();
  }

  bool get _clear => !isClosed && canInterrupt() && _othersIdle();

  Future<void> _tryShow() async {
    if (!_due || _busy || _asked || !_clear) return;
    _busy = true;
    try {
      // They found the setting by themselves; there is nothing left to say.
      if (_language.value != kDefaultAppLanguage) return await _settle();
      if (!_offerable(_phoneLanguage())) {
        final me = await _fetch('/auth/me');
        // An older server: try on a later start instead.
        if (me is! Map || !me.containsKey('suggested_app_language')) {
          _due = false;
          return;
        }
        if (!_offerable(me['suggested_app_language'])) return await _settle();
      }
      if (!_clear || _language.value != kDefaultAppLanguage) return;
      _asked = true;
      _track('app_language_offer_shown', const {});
      emit(true);
    } catch (_) {
      // Offline or signed out: the note stays owed for a later start.
      _due = false;
    } finally {
      _busy = false;
    }
  }

  /// The language they picked; null when they closed the note, which keeps the
  /// app as it is.
  Future<void> answer(String? code) async {
    if (!state) return;
    emit(false);
    final picked = code ?? _language.value;
    _track('app_language_offer_answered', {
      'answer': picked == _language.value ? 'no' : 'yes',
      'code': picked,
    });
    await _settle();
    await _language.set(picked);
  }

  Future<void> _settle() async {
    _due = false;
    try {
      await _setDue(false);
    } catch (_) {}
  }
}
