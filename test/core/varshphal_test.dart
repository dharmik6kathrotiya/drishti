import 'dart:math' as math;

import 'package:drishti/core/astro/chart.dart';
import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/ephemeris.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/astro/vedic/dasha.dart';
import 'package:drishti/core/astro/vedic/varshphal.dart';
import 'package:drishti/core/astro/western/returns.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

/// Independent sidereal Sun: Meeus, Astronomical Algorithms ch. 25 (low
/// precision, about 0.01°), minus a linear Lahiri ayanamsa (23°51′11″ at
/// J2000, 50.29″ a year). The app's engine is not involved.
double meeusSiderealSun(DateTime utc) {
  final jd = utc.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  final t = (jd - 2451545.0) / 36525;
  double rad(double d) => d * math.pi / 180;
  final l0 = 280.46646 + 36000.76983 * t + 0.0003032 * t * t;
  final m = 357.52911 + 35999.05029 * t - 0.0001537 * t * t;
  final c =
      (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(rad(m)) +
      (0.019993 - 0.000101 * t) * math.sin(rad(2 * m)) +
      0.000289 * math.sin(rad(3 * m));
  final apparent = l0 + c - 0.00569 - 0.00478 * math.sin(rad(125.04 - 1934.136 * t));
  final ayanamsa = 23.85306 + 0.0139694 * (jd - 2451545.0) / 365.25;
  return norm360(apparent - ayanamsa);
}

/// Bisection on the independent Sun for the moment it reaches [target].
DateTime meeusReturn(double target, DateTime from) {
  double f(DateTime t) {
    final d = norm360(meeusSiderealSun(t) - target);
    return d > 180 ? d - 360 : d;
  }

  var lo = from, hi = from.add(const Duration(days: 20));
  for (var i = 0; i < 50; i++) {
    final mid = lo.add(Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 2));
    if (f(mid) < 0) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

void main() {
  setUpAll(setUpEphemeris);

  // 15 Aug 1990 10:30 IST, Mumbai.
  final birth = DateTime.utc(1990, 8, 15, 5, 0);
  Chart natal() =>
      ChartCalculator.cast(utc: birth, settings: const CalcSettings(), latitude: 19.076, longitude: 72.8777);

  test('sidereal solar return agrees with an independent calculation', () {
    final n = natal();
    final ret = Varshphal.returnTime(n, birth, 36);
    // The app's engine: the Sun is back at its natal sidereal longitude.
    final sun = Ephemeris.position(Ephemeris.julianDay(ret), Planet.sun, ayanamsa: Ayanamsa.lahiri);
    expect(angularDistance(sun.longitude, n.sun.longitude), lessThan(1 / 3600));
    // Meeus + linear Lahiri, natal Sun from the same formula.
    final independent = meeusReturn(meeusSiderealSun(birth), DateTime.utc(2026, 8, 5));
    expect(ret.difference(independent).inMinutes.abs(), lessThan(5), reason: '$ret vs $independent');
    // The ayanamsa grows about 0.5° in 36 years, so the sidereal return
    // comes roughly half a day after the tropical one.
    final tropical = Returns.solarReturnTime(n, birth, 2026);
    final hours = ret.difference(tropical).inMinutes / 60;
    expect(hours, inInclusiveRange(11.5, 13.5));
  });

  test('current year of life and the Varsha', () {
    final n = natal();
    expect(Varshphal.ageAt(n, birth, DateTime.utc(2026, 12, 1)), 36);
    expect(Varshphal.ageAt(n, birth, DateTime.utc(2026, 8, 1)), 35);
    final v = Varshphal.compute(n, birth, 36);
    // Muntha moves one sign a year from the natal ascendant.
    expect(v.muntha, n.ascendantSign! + 36);
    expect(v.munthaHouse, v.chart.ascendantSign!.countTo(v.muntha));
    expect(v.officeBearers.length, 5);
    expect(v.officeBearers.map((b) => b.planet), contains(v.yearLord));
    if (v.yearLordByAspect) {
      final lord = v.officeBearers.firstWhere((b) => b.planet == v.yearLord);
      expect(lord.aspectsLagna, isTrue);
      for (final b in v.officeBearers.where((b) => b.aspectsLagna)) {
        expect(b.strength, lessThanOrEqualTo(lord.strength + 1e-9));
      }
    }
    for (final b in v.officeBearers) {
      expect(b.strength, inInclusiveRange(0, 20));
    }
  });

  test('mudda dasha fills the year in Vimshottari proportions', () {
    final n = natal();
    final v = Varshphal.compute(n, birth, 36);
    final m = v.mudda;
    expect(m.first.start, v.returnUtc);
    expect(m.last.end, v.nextReturnUtc);
    for (var i = 1; i < m.length; i++) {
      expect(m[i].start, m[i - 1].end);
    }
    // First lord: natal nakshatra lord moved on 36 places.
    final natalLord = n.moon.nakshatra.lord;
    expect(m.first.lord, Vimshottari.order[(Vimshottari.order.indexOf(natalLord) + 36) % 9]);
    // A full period (the 2nd) lasts its share of the year.
    final year = v.nextReturnUtc.difference(v.returnUtc).inMinutes;
    final second = m[1].end.difference(m[1].start).inMinutes;
    expect(second, closeTo(year * Vimshottari.years[m[1].lord]! / 120, 1));
  });

  test('pancha-vargeeya bala and hadda', () {
    // Tajik terms: Jupiter opens Aries, Mercury 8°-14° Taurus, Saturn closes Pisces.
    expect(Varshphal.haddaLord(3), Planet.jupiter);
    expect(Varshphal.haddaLord(30 + 13), Planet.mercury);
    expect(Varshphal.haddaLord(359.9), Planet.saturn);
    final exalted = PlanetPlacement(planet: Planet.sun, longitude: 10, latitude: 0, speed: 1);
    final debilitated = PlanetPlacement(planet: Planet.sun, longitude: 190, latitude: 0, speed: 1);
    expect(Varshphal.panchaVargeeyaBala(exalted), greaterThan(Varshphal.panchaVargeeyaBala(debilitated)));
  });

  test('tajik sign aspects', () {
    expect(Varshphal.aspectsSign(Sign.aries, Sign.aries), isTrue);
    expect(Varshphal.aspectsSign(Sign.aries, Sign.taurus), isFalse);
    expect(Varshphal.aspectsSign(Sign.aries, Sign.leo), isTrue);
    expect(Varshphal.aspectsSign(Sign.aries, Sign.virgo), isFalse);
    expect(Varshphal.aspectsSign(Sign.aries, Sign.scorpio), isFalse);
    expect(Varshphal.aspectsSign(Sign.aries, Sign.pisces), isFalse);
  });
}
