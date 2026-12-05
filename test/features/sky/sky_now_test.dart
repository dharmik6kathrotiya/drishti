import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/ephemeris.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/horoscope/sky_events.dart';
import 'package:drishti/features/sky/sky_now.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ephemeris_setup.dart';

/// US Naval Observatory, "Phases of the Moon" for 2027 (UT, rounded to the
/// minute): https://aa.usno.navy.mil/api/moon/phases/year?year=2027
const _usno2027 = [
  ('N', 1, 7, 20, 24),
  ('F', 1, 15, 20, 34),
  ('M', 1, 22, 12, 17),
  ('L', 1, 29, 10, 55),
  ('N', 2, 6, 15, 56),
  ('F', 2, 14, 7, 58),
  ('M', 2, 20, 23, 23),
  ('L', 2, 28, 5, 16),
  ('N', 3, 8, 9, 29),
  ('F', 3, 15, 16, 25),
  ('M', 3, 22, 10, 44),
  ('L', 3, 30, 0, 54),
  ('N', 4, 6, 23, 51),
  ('F', 4, 13, 22, 56),
  ('M', 4, 20, 22, 27),
  ('L', 4, 28, 20, 18),
  ('N', 5, 6, 10, 58),
  ('F', 5, 13, 4, 44),
  ('M', 5, 20, 10, 59),
  ('L', 5, 28, 13, 58),
  ('N', 6, 4, 19, 40),
  ('F', 6, 11, 10, 56),
  ('M', 6, 19, 0, 44),
  ('L', 6, 27, 4, 54),
  ('N', 7, 4, 3, 2),
  ('F', 7, 10, 18, 39),
  ('M', 7, 18, 15, 45),
  ('L', 7, 26, 16, 55),
  ('N', 8, 2, 10, 5),
  ('F', 8, 9, 4, 54),
  ('M', 8, 17, 7, 29),
  ('L', 8, 25, 2, 27),
  ('N', 8, 31, 17, 41),
  ('F', 9, 7, 18, 31),
  ('M', 9, 15, 23, 3),
  ('L', 9, 23, 10, 20),
  ('N', 9, 30, 2, 36),
  ('F', 10, 7, 11, 47),
  ('M', 10, 15, 13, 47),
  ('L', 10, 22, 17, 29),
  ('N', 10, 29, 13, 36),
  ('F', 11, 6, 8, 0),
  ('M', 11, 14, 3, 26),
  ('L', 11, 21, 0, 48),
  ('N', 11, 28, 3, 24),
  ('F', 12, 6, 5, 22),
  ('M', 12, 13, 16, 9),
  ('L', 12, 20, 9, 11),
  ('N', 12, 27, 20, 12),
];

const _phaseCode = {
  'N': MoonPhaseName.newMoon,
  'F': MoonPhaseName.firstQuarter,
  'M': MoonPhaseName.fullMoon,
  'L': MoonPhaseName.lastQuarter,
};

void main() {
  setUpAll(setUpEphemeris);

  test('every 2027 New, First Quarter, Full and Last Quarter matches USNO within 1 minute', () {
    final got = SkyNowCalculator.phasesBetween(DateTime.utc(2027), DateTime.utc(2028));
    expect(got.length, _usno2027.length);
    for (var i = 0; i < got.length; i++) {
      final (code, m, d, h, min) = _usno2027[i];
      final expected = DateTime.utc(2027, m, d, h, min);
      expect(got[i].$1, _phaseCode[code], reason: 'phase #$i');
      // USNO rounds to the nearest minute.
      expect(
        got[i].$2.difference(expected).inSeconds.abs(),
        lessThanOrEqualTo(60),
        reason: 'got ${got[i].$2} expected $expected',
      );
    }
  });

  test('next phases after a date are the four principal phases, soonest first', () {
    final next = SkyNowCalculator.nextPhases(DateTime.utc(2027, 1, 10));
    expect(next.map((e) => e.$1), [
      MoonPhaseName.firstQuarter,
      MoonPhaseName.fullMoon,
      MoonPhaseName.lastQuarter,
      MoonPhaseName.newMoon,
    ]);
    expect(next.first.$2.difference(DateTime.utc(2027, 1, 15, 20, 34)).inMinutes.abs(), lessThanOrEqualTo(1));
  });

  test('phase names and illumination', () {
    final full = SkyNowCalculator.moon(DateTime.utc(2027, 1, 22, 12, 17));
    expect(full.phase, MoonPhaseName.fullMoon);
    expect(full.illumination, greaterThan(0.99));
    final newMoon = SkyNowCalculator.moon(DateTime.utc(2027, 2, 6, 15, 56));
    expect(newMoon.phase, MoonPhaseName.newMoon);
    expect(newMoon.illumination, lessThan(0.01));
    final quarter = SkyNowCalculator.moon(DateTime.utc(2027, 3, 15, 16, 25));
    expect(quarter.phase, MoonPhaseName.firstQuarter);
    expect(quarter.illumination, closeTo(0.5, 0.02));
    expect(SkyNowCalculator.phaseOf(30), MoonPhaseName.waxingCrescent);
    expect(SkyNowCalculator.phaseOf(130), MoonPhaseName.waxingGibbous);
    expect(SkyNowCalculator.phaseOf(220), MoonPhaseName.waningGibbous);
    expect(SkyNowCalculator.phaseOf(330), MoonPhaseName.waningCrescent);
    expect(SkyNowCalculator.phaseOf(358), MoonPhaseName.newMoon);
  });

  for (final ayanamsa in [null, Ayanamsa.lahiri]) {
    test('void-of-course Moon (${ayanamsa == null ? 'tropical' : 'sidereal'}): last aspect, then ingress', () {
      var t = DateTime.utc(2027, 3, 1);
      for (var n = 0; n < 12; n++) {
        final voc = SkyNowCalculator.voidOfCourse(t, ayanamsa: ayanamsa);
        final jdEnd = Ephemeris.julianDay(voc.end);
        // Ends when the Moon enters the next sign.
        final before = Ephemeris.position(jdEnd - 1e-4, Planet.moon, ayanamsa: ayanamsa).longitude;
        final after = Ephemeris.position(jdEnd + 1e-4, Planet.moon, ayanamsa: ayanamsa).longitude;
        expect(Sign.fromLongitude(before), voc.sign);
        expect(Sign.fromLongitude(after), voc.nextSign);
        expect(voc.start.isBefore(voc.end), isTrue);
        expect(voc.planet, isNotNull, reason: 'the Moon almost always makes an aspect in a sign');

        // The start is an exact aspect.
        final jdStart = Ephemeris.julianDay(voc.start);
        final sep = norm360(
          Ephemeris.position(jdStart, Planet.moon).longitude - Ephemeris.position(jdStart, voc.planet!).longitude,
        );
        final folded = sep > 180 ? 360 - sep : sep;
        expect(folded, closeTo(voc.aspect!.angle, 0.01));

        // No classical planet is aspected exactly between the start and the
        // ingress: check with fine sampling (every 6 minutes).
        for (final p in SkyNowCalculator.classical) {
          double gap(double jd) {
            final s = norm360(Ephemeris.position(jd, Planet.moon).longitude - Ephemeris.position(jd, p).longitude);
            return [
              0.0,
              60.0,
              90.0,
              120.0,
              180.0,
              240.0,
              270.0,
              300.0,
            ].map((a) => (norm360(s - a) + 540) % 360 - 180).reduce((a, b) => a.abs() < b.abs() ? a : b);
          }

          for (var jd = jdStart + 0.01; jd < jdEnd - 0.005; jd += 0.004) {
            final g0 = gap(jd), g1 = gap(jd + 0.004);
            expect(g0 < 0 && g1 >= 0 && (g1 - g0) < 5, isFalse, reason: 'aspect to $p inside the void at $jd');
          }
        }
        t = voc.end.add(const Duration(hours: 1));
      }
    });
  }

  test('a Mercury retrograde in 2027 shows both station dates', () {
    // Find a date when Mercury is retrograde and check its station dates.
    final stations = SkyEvents.stations(
      DateTime.utc(2027),
      DateTime.utc(2027, 6),
    ).where((e) => e.planet == Planet.mercury).toList();
    final sr = stations.firstWhere((e) => e.type == SkyEventType.stationRetrograde);
    final sd = stations.firstWhere((e) => e.type == SkyEventType.stationDirect && e.time.isAfter(sr.time));
    final mid = sr.time.add(sd.time.difference(sr.time) ~/ 2);
    final now = SkyNowCalculator.planets(mid, ayanamsa: Ayanamsa.lahiri);
    final mercury = now.retrogrades.firstWhere((r) => r.planet == Planet.mercury);
    // Same search, different start: equal to well under a minute.
    expect(mercury.stationedRetrograde!.difference(sr.time).inSeconds.abs(), lessThan(60));
    expect(mercury.stationsDirect!.difference(sd.time).inSeconds.abs(), lessThan(60));
    // Vedic mode leaves out the outer planets.
    expect(now.retrogrades.any((r) => r.planet.isOuter), isFalse);
    expect(now.upcoming.every((e) => e.time.isAfter(mid)), isTrue);
    expect(now.upcoming.any((e) => e.type == SkyEventType.stationDirect && e.planet == Planet.mercury), isTrue);
  });
}
