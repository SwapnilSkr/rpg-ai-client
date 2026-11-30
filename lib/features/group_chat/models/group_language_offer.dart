import '../../../shared/story_language.dart';

const Map<String, StoryLanguageOfferText> _groupOfferTexts = {
  'pt': StoryLanguageOfferText(
    question: 'Prefere conversar em português?',
    accept: 'Sim',
    decline: 'Agora não',
  ),
  'es': StoryLanguageOfferText(
    question: '¿Prefieres chatear en español?',
    accept: 'Sí',
    decline: 'Ahora no',
  ),
};

/// The group chat's offer wording for [code] ("chat", where a solo story says
/// "play"), or null: a language with no text here is never offered.
StoryLanguageOfferText? groupLanguageOfferText(String code) =>
    _groupOfferTexts[code];
