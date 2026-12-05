import 'package:drishti/core/content/learn/learn_content.dart';
import 'package:drishti/core/feed/feed_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _langs = ['hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml'];

void main() {
  final en = learnFor('en');

  test('English has 30 lessons and about 60 terms, all complete', () {
    expect(lessonIds.length, 30);
    expect(lessonIds.toSet().length, 30);
    expect(en.lessons.keys.toSet(), lessonIds.toSet());
    expect(glossaryIds.length, greaterThanOrEqualTo(60));
    for (final id in lessonIds) {
      final t = en.lessons[id]!;
      final words = '${t.body} ${t.note}'.split(RegExp(r'\s+')).length;
      expect(words, inInclusiveRange(100, 190), reason: '$id has $words words');
      expect(t.note, contains('Astronomy:'), reason: id);
      expect(t.note, contains('Tradition:'), reason: id);
    }
    // Both meanings of "yoga" are in the glossary.
    expect(glossaryIds, containsAll(['yoga_panchang', 'yoga_chart', 'lagna', 'ayanamsa', 'vakri', 'drishti']));
  });

  for (final lang in _langs) {
    test('$lang has every lesson and term, translated', () {
      final t = learnFor(lang);
      expect(identical(t, en), isFalse, reason: '$lang falls back to English');
      expect(t.lessons.keys.toSet(), lessonIds.toSet(), reason: lang);
      expect(t.glossary.keys.toSet(), glossaryIds.toSet(), reason: lang);
      for (final id in lessonIds) {
        final l = t.lessons[id]!, e = en.lessons[id]!;
        for (final s in [l.title, l.body, l.note]) {
          expect(s.trim(), isNotEmpty, reason: '$lang/$id');
        }
        expect(l.body, isNot(e.body), reason: '$lang/$id untranslated');
        expect(l.note, isNot(e.note), reason: '$lang/$id note untranslated');
        expect(l.body.split('\n\n').length, e.body.split('\n\n').length, reason: '$lang/$id paragraphs');
      }
      for (final id in glossaryIds) {
        final g = t.glossary[id]!;
        expect(g.term.trim(), isNotEmpty, reason: '$lang/$id');
        expect(g.definition, isNot(en.glossary[id]!.definition), reason: '$lang/$id untranslated');
      }
    });
  }

  test('lesson of the day rotates through every lesson by date', () {
    final start = DateTime(2026, 12, 1);
    final seen = {for (var d = 0; d < 30; d++) lessonOfTheDay(start.add(Duration(days: d)))};
    expect(seen, lessonIds.toSet());
    expect(lessonOfTheDay(DateTime(2026, 12, 1, 0, 5)), lessonOfTheDay(DateTime(2026, 12, 1, 23, 55)));
    expect(lessonOfTheDay(DateTime(2026, 12, 1)), lessonOfTheDay(DateTime(2026, 12, 31)));
    expect(lessonOfTheDay(DateTime(1999, 1, 1)), isIn(lessonIds)); // before the epoch too
  });

  test('glossary search finds the localized and the English term', () {
    expect(searchGlossary('en', 'retro').first, 'vakri');
    expect(searchGlossary('hi', 'lagna').first, 'lagna');
    expect(searchGlossary('en', ''), hasLength(glossaryIds.length));
    expect(searchGlossary('en', 'zzzz'), isEmpty);
    // Term matches come before matches in a definition.
    final r = searchGlossary('en', 'nakshatra');
    expect(r.first, 'nakshatra');
    expect(r.length, greaterThan(3));
  });

  group('feed lessons', () {
    test('an old feed without lessons still parses', () {
      final f = DailyFeed.fromJson({
        'version': 1,
        'date': '2026-12-01',
        'announcements': [
          {'id': 'a', 'title': 'T', 'body': 'B'},
        ],
      });
      expect(f.announcements, hasLength(1));
      expect(f.lessons, isEmpty);
    });

    test('valid lessons are read and bad entries skipped', () {
      final f = DailyFeed.fromJson({
        'version': 2,
        'date': '2026-12-01',
        'lessons': [
          {'id': 'x1', 'lang': 'hi', 'title': 'शीर्षक', 'body': 'पाठ'},
          {'id': 'x2', 'lang': 'en', 'title': 'Title'},
          'not a lesson',
          {'id': 3, 'lang': 'en', 'title': 'T', 'body': 'B'},
        ],
      });
      expect(f.lessons, hasLength(1));
      expect(f.lessons.single.id, 'x1');
      expect(f.lessons.single.lang, 'hi');
    });

    test('a lessons field of the wrong type is ignored', () {
      expect(DailyFeed.fromJson({'date': '', 'lessons': 'oops'}).lessons, isEmpty);
    });
  });
}
