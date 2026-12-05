import 'package:drishti/core/astro/chart.dart';
import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/astro/vedic/matching.dart';
import 'package:drishti/core/astro/vedic/papasamya.dart';
import 'package:drishti/core/astro/vedic/porutham.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

/// Moon in the middle of nakshatra [i] (0 = Ashwini).
MatchInput star(int i) => MatchInput(moonLongitude: i * Nakshatra.span + Nakshatra.span / 2);

/// Moon at [deg] degrees of sign [s].
MatchInput at(Sign s, double deg) => MatchInput(moonLongitude: s.index * 30 + deg);

void main() {
  // Nakshatra indices used below.
  const ashwini = 0, bharani = 1, krittika = 2, rohini = 3, mrigashira = 4, ardra = 5, magha = 9;
  const hasta = 12, chitra = 13, swati = 14, vishakha = 15, anuradha = 16, jyeshtha = 17, mula = 18;
  const shravana = 21, dhanishta = 22, shatabhisha = 23, revati = 26;

  PoruthamLevel level(int bride, int groom, String id) =>
      Porutham.match(groom: star(groom), bride: star(bride)).byId(id).level;

  group('published tables', () {
    // Rajju groups as published (findyourfate.com, hindutone.com):
    // Siro: Mrigashira, Chitra, Dhanishta; Kantha: Rohini, Ardra, Hasta,
    // Swati, Shravana, Shatabhisha; Nabhi: Krittika, Punarvasu, U.Phalguni,
    // Vishakha, U.Ashadha, P.Bhadrapada; Kati: Bharani, Pushya, P.Phalguni,
    // Anuradha, P.Ashadha, U.Bhadrapada; Pada: Ashwini, Ashlesha, Magha,
    // Jyeshtha, Mula, Revati.
    test('rajju groups', () {
      const groups = {
        4: [4, 13, 22],
        3: [3, 5, 12, 14, 21, 23],
        2: [2, 6, 11, 15, 20, 24],
        1: [1, 7, 10, 16, 19, 25],
        0: [0, 8, 9, 17, 18, 26],
      };
      for (final e in groups.entries) {
        for (final s in e.value) {
          expect(Porutham.rajjuOf[s], e.key, reason: Nakshatra.all[s].name);
        }
      }
    });

    test('vedha pairs', () {
      for (final (a, b) in [
        (ashwini, jyeshtha),
        (bharani, anuradha),
        (krittika, vishakha),
        (rohini, swati),
        (ardra, shravana),
        (magha, revati),
        (hasta, shatabhisha),
        (mrigashira, chitra),
        (chitra, dhanishta),
        (mrigashira, dhanishta),
      ]) {
        expect(level(a, b, 'vedha'), PoruthamLevel.none, reason: '$a-$b');
        expect(level(b, a, 'vedha'), PoruthamLevel.none, reason: '$b-$a');
      }
      expect(level(ashwini, bharani, 'vedha'), PoruthamLevel.match);
      expect(level(rohini, mula, 'vedha'), PoruthamLevel.match);
    });

    test('dina, mahendra and stree deergha counts from the bride\'s star', () {
      // Dina: counts 2, 4, 6, 8, 9, 11, 13, 15, 18, 20, 24, 26 agree.
      for (var n = 2; n <= 27; n++) {
        final groom = (ashwini + n - 1) % 27;
        expect(level(ashwini, groom, 'dina') == PoruthamLevel.match, Porutham.dinaGood.contains(n), reason: 'dina $n');
        // Mahendra: 4, 7, 10, 13, 16, 19, 22, 25.
        expect(
          level(ashwini, groom, 'mahendra') == PoruthamLevel.match,
          const {4, 7, 10, 13, 16, 19, 22, 25}.contains(n),
          reason: 'mahendra $n',
        );
        // Stree Deergha: more than 13 agrees.
        expect(level(ashwini, groom, 'streeDeergha') == PoruthamLevel.match, n > 13, reason: 'stree $n');
      }
      // Same star: Rohini agrees, Ashwini as a second choice, Bharani not.
      expect(level(rohini, rohini, 'dina'), PoruthamLevel.match);
      expect(level(ashwini, ashwini, 'dina'), PoruthamLevel.partial);
      expect(level(bharani, bharani, 'dina'), PoruthamLevel.none);
    });

    test('yoni enemy pairs', () {
      // Ashwini (horse) and Hasta (buffalo); Bharani (elephant) and
      // Dhanishta (lion); Ardra (dog) and Mula (dog) are the same yoni.
      expect(level(ashwini, hasta, 'yoni'), PoruthamLevel.none);
      expect(level(bharani, dhanishta, 'yoni'), PoruthamLevel.none);
      expect(level(ardra, mula, 'yoni'), PoruthamLevel.match);
    });
  });

  test('worked pair: bride Ashwini, groom Magha (10th star)', () {
    final r = Porutham.match(groom: star(magha), bride: star(ashwini));
    expect(r.byId('dina').n, 10);
    expect(r.byId('dina').level, PoruthamLevel.none); // 10 is not in the Dina list
    expect(r.byId('mahendra').level, PoruthamLevel.match);
    expect(r.byId('streeDeergha').level, PoruthamLevel.partial);
    expect(r.byId('gana').level, PoruthamLevel.none); // Deva bride, Rakshasa groom
    expect(r.byId('yoni').level, PoruthamLevel.match); // horse and rat
    expect(r.byId('rasi').n, 5); // Aries to Leo
    expect(r.byId('rasi').level, PoruthamLevel.partial);
    expect(r.byId('rasiAdhipati').level, PoruthamLevel.match); // Mars and Sun are friends
    expect(r.byId('vasya').level, PoruthamLevel.match); // Leo is vasya to Aries
    expect(r.byId('rajju').level, PoruthamLevel.none); // both Pada rajju
    expect(r.byId('vedha').level, PoruthamLevel.match);
    expect(r.keyOk, isFalse);
  });

  test('rasi: 6/8 fails with the lords exception, Cancer-Capricorn 7th fails', () {
    final r = Porutham.match(groom: at(Sign.scorpio, 10), bride: at(Sign.aries, 10));
    // Aries to Scorpio is the 8th sign; both are ruled by Mars.
    expect(r.byId('rasi').reason, 'rasiSixEight');
    expect(r.byId('rasi').exceptions.single.applies, isTrue);
    final c = Porutham.match(groom: at(Sign.capricorn, 10), bride: at(Sign.cancer, 10));
    expect(c.byId('rasi').reason, 'rasiSeventhBad');
    final s = Porutham.match(groom: at(Sign.libra, 10), bride: at(Sign.aries, 10));
    expect(s.byId('rasi').level, PoruthamLevel.match);
  });

  group('papasamya and dasha sandhi', () {
    setUpAll(setUpEphemeris);

    test('papasamya counts malefics with the documented weights', () {
      final c = ChartCalculator.cast(
        utc: DateTime.utc(1990, 8, 15, 5),
        settings: const CalcSettings(),
        latitude: 19.076,
        longitude: 72.8777,
      );
      final side = Papasamya.side(c, withLagna: true);
      // Recount by hand from the placements.
      var expected = 0.0;
      for (final (ref, w) in [(c.ascendantSign!, 1.0), (c.moon.sign, 0.5), (c[Planet.venus].sign, 0.25)]) {
        for (final p in Papasamya.malefics) {
          if (Papasamya.houses.contains(ref.countTo(c[p].sign))) expected += w;
        }
      }
      expect(side.total, expected);
      expect(side.points.every((p) => Papasamya.houses.contains(p.house)), isTrue);
      final noLagna = Papasamya.side(c, withLagna: false);
      expect(noLagna.points.any((p) => p.from == 'lagna'), isFalse);
    });

    test('dasha sandhi flags changes within a year', () {
      final birth = DateTime.utc(1990, 1, 1);
      // Same Moon and birth dates 100 days apart: every change is close.
      final r = DashaSandhi.check(
        groomBirthUtc: birth,
        groomMoon: 100,
        brideBirthUtc: birth.add(const Duration(days: 100)),
        brideMoon: 100,
        now: DateTime.utc(2026),
      );
      expect(r.flagged, isTrue);
      expect(r.close.first.$1.to, r.close.first.$2.to);
      // Moons far apart in the cycle: changes years apart.
      final far = DashaSandhi.check(
        groomBirthUtc: birth,
        groomMoon: 0.1,
        brideBirthUtc: birth,
        brideMoon: 0.1 + 40 * 3,
        now: DateTime.utc(2026),
      );
      for (final (g, b) in far.close) {
        expect(g.at.difference(b.at).abs() <= DashaSandhi.window, isTrue);
      }
    });
  });
}
