// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get appLanguageLabel => 'App language';

  @override
  String get storyLanguageLabel => 'Story language';

  @override
  String get settingsMatureTitle => 'Allow mature themes';

  @override
  String get settingsMatureSubtitle =>
      'Needed before a world with mature themes will open.';

  @override
  String bondDraftApproach(String name) {
    return '*I approach $name.* ';
  }

  @override
  String bondDraftCheckIn(String name) {
    return '*I turn to $name.* \"How are you feeling?\" ';
  }

  @override
  String bondDraftSeekOut(String name) {
    return '*I set out to find $name.* ';
  }

  @override
  String get relationMother => 'Mother';

  @override
  String get relationFather => 'Father';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationDaughter => 'Daughter';

  @override
  String get relationSon => 'Son';

  @override
  String get relationAunt => 'Aunt';

  @override
  String get relationUncle => 'Uncle';

  @override
  String get relationGrandmother => 'Grandmother';

  @override
  String get relationGrandfather => 'Grandfather';

  @override
  String get relationNiece => 'Niece';

  @override
  String get relationNephew => 'Nephew';

  @override
  String get relationCousin => 'Cousin';

  @override
  String get relationWife => 'Wife';

  @override
  String get relationHusband => 'Husband';

  @override
  String get relationFiance => 'Fiancé';

  @override
  String get relationFiancee => 'Fiancée';

  @override
  String get relationPartner => 'Partner';
}
