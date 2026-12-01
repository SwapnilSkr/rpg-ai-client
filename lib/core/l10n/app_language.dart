import 'package:flutter/widgets.dart';

import '../../shared/story_language.dart';
import '../onboarding/interests_store.dart';

/// The switch that keeps the app's own translation dark until it is whole
/// (`everlore-docs/phases/app-language.md` §1.6, "A switch keeps it dark").
///
/// While false the stored choice is ignored and the app runs in English for
/// everyone, so a half-translated app is never shown, and the Profile →
/// Language section stays hidden. It turns true in the release that follows
/// the last string batch and the emulator pass.
const bool kAppLanguageVisible = false;

/// The languages the app can be shown in, source language first.
const List<String> kAppLanguageCodes = ['en', 'pt', 'es'];

const List<Locale> kAppLocales = [Locale('en'), Locale('pt'), Locale('es')];

/// The language the app falls back to, and the one every string is written in.
const String kDefaultAppLanguage = 'en';

/// What a player sees in the picker: each language in its own words, never
/// translated, so someone lost in the wrong one can still find theirs.
const Map<String, String> kAppLanguageNames = {
  'en': 'English',
  'pt': 'Português',
  'es': 'Español',
};

/// The code to start with when nothing is stored: the phone's language when
/// the app has it, else English.
String defaultAppLanguage(String phoneLanguage) =>
    phoneLanguage == 'pt' || phoneLanguage == 'es'
    ? phoneLanguage
    : kDefaultAppLanguage;

/// The player's App language: kept on the device, never sent to the server
/// yet (plan step 5). [value] is the stored choice; [locale] is what the app
/// actually runs in, which is English while the switch is off.
class AppLanguageController extends ChangeNotifier {
  AppLanguageController({
    this.visible = kAppLanguageVisible,
    Future<String?> Function()? read,
    Future<void> Function(String code)? write,
    String Function()? phoneLanguage,
  }) : _read = read ?? InterestsStore.getAppLanguage,
       _write = write ?? InterestsStore.saveAppLanguage,
       _phoneLanguage = phoneLanguage ?? devicePrimaryLanguage;

  final bool visible;
  final Future<String?> Function() _read;
  final Future<void> Function(String code) _write;
  final String Function() _phoneLanguage;

  String _value = kDefaultAppLanguage;

  /// The choice, whether or not the switch lets it show.
  String get value => _value;

  Locale get locale => Locale(visible ? _value : kDefaultAppLanguage);

  /// Reads the stored choice, or the phone's language on a first launch. Never
  /// throws: a storage failure leaves the default in place.
  Future<void> load() async {
    String? stored;
    try {
      stored = await _read();
    } catch (_) {}
    final next = stored != null && kAppLanguageCodes.contains(stored)
        ? stored
        : defaultAppLanguage(_phoneLanguage());
    if (next == _value) return;
    _value = next;
    notifyListeners();
  }

  /// Applies the choice at once and keeps it. A failed write still leaves the
  /// choice on screen for this run.
  Future<void> set(String code) async {
    if (!kAppLanguageCodes.contains(code) || code == _value) return;
    _value = code;
    notifyListeners();
    try {
      await _write(code);
    } catch (_) {}
  }
}

/// The one controller the whole app shares.
final AppLanguageController appLanguage = AppLanguageController();
