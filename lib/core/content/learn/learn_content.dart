import 'learn_bn.dart';
import 'learn_en.dart';
import 'learn_hi.dart';
import 'learn_kn.dart';
import 'learn_ml.dart';
import 'learn_mr.dart';
import 'learn_ta.dart';
import 'learn_te.dart';

/// A glossary entry: the term as written in the app language, and a plain
/// definition of one to three sentences.
class GlossaryText {
  const GlossaryText(this.term, this.definition);
  final String term;
  final String definition;
}

/// A short lesson: title, body (paragraphs separated by a blank line) and a
/// one-line note on what is astronomy and what is tradition.
class LessonText {
  const LessonText(this.title, this.body, this.note);
  final String title;
  final String body;
  final String note;
}

/// The glossary and lessons in one language, keyed by the ids below.
class LearnTexts {
  const LearnTexts({required this.glossary, required this.lessons});
  final Map<String, GlossaryText> glossary;
  final Map<String, LessonText> lessons;
}

/// Lessons in teaching order, from the sky itself to the finer techniques.
const lessonIds = [
  'sky',
  'zodiac',
  'two_zodiacs',
  'grahas',
  'nodes',
  'rashi',
  'nakshatra',
  'lagna',
  'houses',
  'chart_styles',
  'tithi',
  'panchang',
  'two_yogas',
  'months',
  'retrograde',
  'combustion',
  'dignity',
  'aspects',
  'dasha',
  'sub_periods',
  'gochar',
  'sade_sati',
  'navamsa',
  'doshas',
  'matching',
  'muhurat',
  'eclipses',
  'western',
  'birth_time',
  'evidence',
];

/// The first lessons are for beginners; the rest are intermediate.
const beginnerLessonCount = 12;

/// Glossary ids in the order of the English glossary (the screen sorts by the
/// term in the app language).
final glossaryIds = learnEn.glossary.keys.toList(growable: false);

const _byLang = <String, LearnTexts>{
  'en': learnEn,
  'hi': learnHi,
  'mr': learnMr,
  'bn': learnBn,
  'ta': learnTa,
  'te': learnTe,
  'kn': learnKn,
  'ml': learnMl,
};

/// The texts for [lang], falling back to English for an unknown language.
LearnTexts learnFor(String lang) => _byLang[lang] ?? learnEn;

/// The glossary entry for [id] in [lang], falling back to English.
GlossaryText glossaryText(String lang, String id) => learnFor(lang).glossary[id] ?? learnEn.glossary[id]!;

/// The lesson [id] in [lang], falling back to English.
LessonText lessonText(String lang, String id) => learnFor(lang).lessons[id] ?? learnEn.lessons[id]!;

/// The lesson of the day: a fixed rotation through all lessons by the local
/// calendar date, so everyone sees the same lesson on the same day.
String lessonOfTheDay(DateTime date) {
  final days = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2026)).inDays;
  return lessonIds[days % lessonIds.length];
}

/// Glossary ids whose term (in [lang] or English) or definition contains
/// [query], ignoring case; term matches come first. An empty query gives all.
List<String> searchGlossary(String lang, String query) {
  final q = query.trim().toLowerCase();
  final ids = [...glossaryIds]
    ..sort((a, b) => glossaryText(lang, a).term.toLowerCase().compareTo(glossaryText(lang, b).term.toLowerCase()));
  if (q.isEmpty) return ids;
  bool inTerm(String id) =>
      glossaryText(lang, id).term.toLowerCase().contains(q) || learnEn.glossary[id]!.term.toLowerCase().contains(q);
  bool inDefinition(String id) => glossaryText(lang, id).definition.toLowerCase().contains(q);
  return [...ids.where(inTerm), ...ids.where((id) => !inTerm(id) && inDefinition(id))];
}
