import 'package:flutter/widgets.dart';

import '../../shared/story_language.dart';
import '../onboarding/interests_store.dart';
import 'app_language_codes.dart';

export 'app_language_codes.dart';

/// The switch that keeps the app's own translation dark until it is whole
/// (`everlore-docs/phases/app-language.md` §1.6, "A switch keeps it dark").
///
/// While false the stored choice is ignored and the app runs in English for
/// everyone, so a half-translated app is never shown, and the Profile →
/// Language section stays hidden. It turns true in the release that follows
/// the last string batch and the emulator pass.
const bool kAppLanguageVisible = false;

final List<Locale> kAppLocales = List.unmodifiable([
  for (final code in kAppLanguageCodes) Locale(code),
]);

/// The code to start with when nothing is stored: the phone's language when
/// the app has it, else English.
String defaultAppLanguage(String phoneLanguage) =>
    phoneLanguage != kDefaultAppLanguage &&
        kAppLanguageCodes.contains(phoneLanguage)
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
    Future<bool> Function()? usedBefore,
    Future<void> Function(bool due)? setAskDue,
    String Function()? phoneLanguage,
  }) : _read = read ?? InterestsStore.getAppLanguage,
       _write = write ?? InterestsStore.saveAppLanguage,
       _usedBefore = usedBefore ?? InterestsStore.hasUsedAppBefore,
       _setAskDue = setAskDue ?? InterestsStore.setAppLanguageAskDue,
       _phoneLanguage = phoneLanguage ?? devicePrimaryLanguage;

  final bool visible;
  final Future<String?> Function() _read;
  final Future<void> Function(String code) _write;
  final Future<bool> Function() _usedBefore;
  final Future<void> Function(bool due) _setAskDue;
  final String Function() _phoneLanguage;

  String _value = kDefaultAppLanguage;

  /// The choice, whether or not the switch lets it show.
  String get value => _value;

  Locale get locale => Locale(visible ? _value : kDefaultAppLanguage);

  /// Reads the stored choice. Without one, a new install follows the phone and
  /// a device that already used the app stays in English, as its player knows
  /// it. Starting in English owes one note about the other languages
  /// (`AppLanguageOffer`). Either start is kept, so the next never decides again. Never throws: when the storage
  /// cannot be read the app stays in English and nothing is kept.
  Future<void> load() async {
    String? stored;
    bool usedBefore;
    try {
      stored = await _read();
      if (stored != null && kAppLanguageCodes.contains(stored)) {
        _apply(stored);
        return;
      }
      usedBefore = await _usedBefore();
    } catch (_) {
      return;
    }
    final first = usedBefore
        ? kDefaultAppLanguage
        : defaultAppLanguage(_phoneLanguage());
    _apply(first);
    // While the switch is off nobody has seen a language to keep.
    if (!visible) return;
    try {
      // The note first: if only one of the two is written, the next start
      // sees no language and does both again.
      if (first == kDefaultAppLanguage) await _setAskDue(true);
      await _write(first);
    } catch (_) {}
  }

  void _apply(String code) {
    if (code == _value) return;
    _value = code;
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
