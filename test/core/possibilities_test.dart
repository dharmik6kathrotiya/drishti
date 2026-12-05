import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/horoscope/horoscope_generator.dart';
import 'package:drishti/core/horoscope/possibilities.dart';
import 'package:drishti/core/horoscope/possibility_texts_en.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/share/share_screens.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

/// Words a possibility line must never contain (fear or certainty).
const _forbidden = [
  'divorce',
  'affair',
  'cheat',
  'death',
  'die ',
  'accident',
  'guarantee',
  'definitely',
  'curse',
  'doomed',
  'fired',
];

void main() {
  final now = DateTime(2026, 12, 5);
  final adult = Profile(id: 'a', name: 'A', birthDate: DateTime(1990, 1, 1));
  final child = Profile(id: 'c', name: 'C', birthDate: DateTime(2015, 1, 1));
  final en = PossibilityTexts.of('en');

  group('LifeSituation', () {
    final love = en.forArea(LifeArea.love, 2, 0);
    final career = en.forArea(LifeArea.career, 4, 0);

    test('not told: every line is shown', () {
      final s = LifeSituation.of(adult, now: now);
      expect(s.filter(love), hasLength(3));
      expect(s.filter(career), hasLength(6));
    });

    test('told: only the matching line', () {
      final s = LifeSituation.of(
        adult.copyWith(relationship: () => RelationshipStatus.married, work: () => WorkStatus.business),
        now: now,
      );
      expect(s.filter(love).single.group, SituationGroup.married);
      expect(s.filter(career).single.group, SituationGroup.business);
    });

    test('broad groups: unmarried and home', () {
      final s = LifeSituation.of(
        adult.copyWith(relationship: () => RelationshipStatus.single, work: () => WorkStatus.retired),
        now: now,
      );
      final dasha = s.filter(en.forDasha(Planet.saturn)).map((p) => p.group).toSet();
      expect(dasha, {SituationGroup.unmarried, SituationGroup.home});
    });

    test('a recorded marriage counts as married', () {
      final p = adult.copyWith(
        lifeEvents: [LifeEvent(type: LifeEventType.marriage, date: DateTime(2015))],
      );
      expect(LifeSituation.of(p, now: now).relationship, RelationshipStatus.married);
    });

    test('minors: no relationship lines, student by default', () {
      final s = LifeSituation.of(child.copyWith(relationship: () => RelationshipStatus.married), now: now);
      expect(s.filter(love), isEmpty);
      expect(s.filter(career).single.group, SituationGroup.student);
      expect(s.filter(en.forManglik()), isEmpty);
    });

    test("teen app user's own profile is treated as a minor", () {
      final s = LifeSituation.of(adult.copyWith(isSelf: true), teenUser: true, now: now);
      expect(s.filter(love), isEmpty);
    });
  });

  group('Profile', () {
    test('life situation round-trips through JSON', () {
      final p = adult.copyWith(relationship: () => RelationshipStatus.partnered, work: () => WorkStatus.seeking);
      final back = Profile.fromJson(p.toJson());
      expect(back.relationship, RelationshipStatus.partnered);
      expect(back.work, WorkStatus.seeking);
      expect(Profile.fromJson(adult.toJson()).relationship, isNull);
    });

    test('shared profile codes never carry the life situation', () {
      final p = adult.copyWith(relationship: () => RelationshipStatus.married, work: () => WorkStatus.job);
      final back = ProfileCodec.decode(ProfileCodec.encode(p))!;
      expect(back.relationship, isNull);
      expect(back.work, isNull);
    });
  });

  group('English texts', () {
    test('every key the app asks for exists', () {
      for (final area in [LifeArea.love, LifeArea.career, LifeArea.money]) {
        for (final score in [1, 3, 5]) {
          expect(en.forArea(area, score, 0), hasLength(area == LifeArea.love ? 3 : 6), reason: '$area $score');
        }
      }
      for (final area in LifeArea.values) {
        for (final score in [1, 3, 5]) {
          expect(en.carefulFor(area, score, 0), isNotNull, reason: '$area $score');
        }
      }
      for (final p in [
        Planet.sun,
        Planet.moon,
        Planet.mars,
        Planet.mercury,
        Planet.jupiter,
        Planet.venus,
        Planet.saturn,
        Planet.rahu,
        Planet.ketu,
      ]) {
        expect(en.forDasha(p), hasLength(7), reason: '$p');
        expect(en.dashaCareful(p), isNotNull, reason: '$p');
      }
      expect(en.forManglik(), hasLength(2));
      expect(en.forSadeSati(), hasLength(7));
      expect(en.sadeSatiCareful(), isNotNull);
      expect(en.kaalSarpCareful(), isNotNull);
    });

    test('no frightening or certain wording', () {
      for (final e in possibilityTextsEn.entries) {
        for (final line in e.value) {
          final lower = line.toLowerCase();
          for (final w in _forbidden) {
            expect(lower.contains(w), isFalse, reason: '${e.key}: "$w"');
          }
        }
      }
    });
  });

  test('every language has the same keys and variant counts as English', () {
    for (final MapEntry(key: lang, value: pack) in PossibilityTexts.packs.entries) {
      expect(pack.keys.toList(), possibilityTextsEn.keys.toList(), reason: lang);
      for (final e in possibilityTextsEn.entries) {
        expect(pack[e.key]!.length, e.value.length, reason: '$lang ${e.key}');
        expect(pack[e.key]!.every((line) => line.trim().isNotEmpty), isTrue, reason: '$lang ${e.key}');
      }
    }
  });

  group('Readings', () {
    setUpAll(setUpEphemeris);

    test('each area carries its possibilities and a careful line', () {
      final h = generate(
        subject: HoroscopeSubject.fromProfile(adult),
        period: HoroscopePeriod.daily,
        date: DateTime(2026, 10, 26),
        settings: const CalcSettings(),
        utcOffset: const Duration(hours: 5, minutes: 30),
      );
      for (final s in h.sections) {
        final expected = switch (s.area) {
          LifeArea.love => 3,
          LifeArea.career || LifeArea.money => 6,
          LifeArea.health || LifeArea.mind => 0,
        };
        expect(s.possibilities, hasLength(expected), reason: '${s.area}');
        expect(s.careful, isNotNull, reason: '${s.area}');
      }
    });
  });
}
