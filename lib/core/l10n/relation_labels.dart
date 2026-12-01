import '../../l10n/gen/app_localizations.dart';

/// The label a player reads for a relationship key. The key (`mother`,
/// `fiancee`…) is what the server stores and what the app sends; only this
/// label is translated, and this is the one place that maps key to words.
/// An unknown key gets its capitalised self, as before.
String relationLabel(AppLocalizations l, String key) {
  switch (key) {
    case 'mother':
      return l.relationMother;
    case 'father':
      return l.relationFather;
    case 'sister':
      return l.relationSister;
    case 'brother':
      return l.relationBrother;
    case 'daughter':
      return l.relationDaughter;
    case 'son':
      return l.relationSon;
    case 'aunt':
      return l.relationAunt;
    case 'uncle':
      return l.relationUncle;
    case 'grandmother':
      return l.relationGrandmother;
    case 'grandfather':
      return l.relationGrandfather;
    case 'niece':
      return l.relationNiece;
    case 'nephew':
      return l.relationNephew;
    case 'cousin':
      return l.relationCousin;
    case 'wife':
      return l.relationWife;
    case 'husband':
      return l.relationHusband;
    case 'fiance':
      return l.relationFiance;
    case 'fiancee':
      return l.relationFiancee;
    case 'partner':
      return l.relationPartner;
  }
  return key.isEmpty ? key : key[0].toUpperCase() + key.substring(1);
}
