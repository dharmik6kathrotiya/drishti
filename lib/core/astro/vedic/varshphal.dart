import '../chart.dart';
import '../constants.dart';
import '../ephemeris.dart';
import '../settings.dart';
import 'dasha.dart';
import 'divisional.dart';

/// The five office-bearers (Panchadhikaris) of a Tajik year.
enum TajikOffice { janmaLagnaLord, varshaLagnaLord, munthaLord, triRashiLord, dinaRatriLord }

class OfficeBearer {
  const OfficeBearer(this.office, this.planet, this.aspectsLagna, this.strength);
  final TajikOffice office;
  final Planet planet;

  /// The planet has a Tajik aspect on the year's ascendant.
  final bool aspectsLagna;

  /// Pancha-vargeeya bala (0..20).
  final double strength;
}

/// One Mudda dasha period.
class MuddaPeriod {
  const MuddaPeriod(this.lord, this.start, this.end);
  final Planet lord;
  final DateTime start;
  final DateTime end;
  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

/// A Tajik aspect between two planets of the annual chart.
class TajikAspect {
  const TajikAspect(this.a, this.b, this.angle, this.orb, this.applying);
  final Planet a;
  final Planet b;

  /// 0, 60, 90, 120 or 180.
  final int angle;

  /// Distance from exact, in degrees.
  final double orb;

  /// Applying (Ithasala) rather than separating (Ishrafa).
  final bool applying;

  /// 60° and 120° are friendly; 90° and 180° inimical; 0° depends on the
  /// planets.
  bool get friendly => angle == 60 || angle == 120;
}

class VarshphalResult {
  const VarshphalResult({
    required this.age,
    required this.returnUtc,
    required this.nextReturnUtc,
    required this.chart,
    required this.muntha,
    required this.munthaHouse,
    required this.dayReturn,
    required this.officeBearers,
    required this.yearLord,
    required this.yearLordByAspect,
    required this.mudda,
    required this.aspects,
  });

  /// Completed years at the start of this Varsha (0 = the birth year).
  final int age;
  final DateTime returnUtc;
  final DateTime nextReturnUtc;

  /// The Varsha (annual) chart, cast for the return moment.
  final Chart chart;
  final Sign muntha;

  /// House of the Muntha counted from the year's ascendant.
  final int munthaHouse;
  Planet get munthaLord => muntha.lord;

  /// The Sun is above the horizon at the return.
  final bool dayReturn;
  final List<OfficeBearer> officeBearers;
  final Planet yearLord;

  /// False when no office-bearer aspects the ascendant and the strongest of
  /// all five was taken instead.
  final bool yearLordByAspect;
  final List<MuddaPeriod> mudda;
  final List<TajikAspect> aspects;
}

/// Varshphal (Tajik annual horoscopy), after Tajika Neelakanthi as presented
/// by B.V. Raman ("Varshaphal or the Hindu Progressed Horoscope").
///
/// The year starts at the sidereal solar return: the Sun back at its natal
/// sidereal longitude. Choices where traditions differ are noted where they
/// are made.
class Varshphal {
  Varshphal._();

  /// The moment (UTC) the Sun returns to its natal sidereal longitude after
  /// [age] completed years. [natal] must be sidereal.
  static DateTime returnTime(Chart natal, DateTime birthUtc, int age) {
    if (age == 0) return birthUtc;
    final anniversary = DateTime.utc(birthUtc.year + age, birthUtc.month, birthUtc.day);
    // The sidereal return falls a little later than the birthday each
    // century; start well before it.
    final jd = Ephemeris.sunCrossing(
      natal.sun.longitude,
      Ephemeris.julianDay(anniversary.subtract(const Duration(days: 10))),
      ayanamsa: natal.settings.ayanamsa,
    );
    return Ephemeris.dateTimeFromJd(jd);
  }

  /// Completed years at [at]: the Varsha that is running then.
  static int ageAt(Chart natal, DateTime birthUtc, DateTime at) {
    var age = at.year - birthUtc.year;
    if (age < 0) return 0;
    while (age > 0 && returnTime(natal, birthUtc, age).isAfter(at)) {
      age--;
    }
    return age;
  }

  /// Tri-rashi lords by the year's ascendant (Aries first), for a day and a
  /// night return.
  static const triRashiDay = [
    Planet.sun, Planet.venus, Planet.saturn, Planet.venus, Planet.jupiter, Planet.moon, //
    Planet.mercury, Planet.mars, Planet.saturn, Planet.mars, Planet.jupiter, Planet.moon,
  ];
  static const triRashiNight = [
    Planet.jupiter, Planet.moon, Planet.mercury, Planet.mars, Planet.sun, Planet.venus, //
    Planet.saturn, Planet.venus, Planet.saturn, Planet.mars, Planet.jupiter, Planet.moon,
  ];

  /// Deeptamsha (orb of influence) of each planet; an aspect's orb is the
  /// mean of the two.
  static const deeptamsha = {
    Planet.sun: 15.0,
    Planet.moon: 12.0,
    Planet.mars: 8.0,
    Planet.mercury: 7.0,
    Planet.jupiter: 9.0,
    Planet.venus: 7.0,
    Planet.saturn: 9.0,
  };

  static const _planets = [
    Planet.sun,
    Planet.moon,
    Planet.mars,
    Planet.mercury,
    Planet.jupiter,
    Planet.venus,
    Planet.saturn,
  ];

  /// Tajik sign aspect: a planet aspects the signs 1, 3, 4, 5, 7, 9, 10 and
  /// 11 from its own (not the 2nd, 6th, 8th or 12th).
  static bool aspectsSign(Sign from, Sign to) => const {1, 3, 4, 5, 7, 9, 10, 11}.contains(from.countTo(to));

  static VarshphalResult compute(Chart natal, DateTime birthUtc, int age, {double? latitude, double? longitude}) {
    final start = returnTime(natal, birthUtc, age);
    final next = returnTime(natal, birthUtc, age + 1);
    final chart = ChartCalculator.cast(
      utc: start,
      settings: natal.settings.copyWith(system: AstroSystem.vedic),
      latitude: latitude ?? natal.latitude,
      longitude: longitude ?? natal.longitude,
    );
    final lagna = chart.ascendantSign!;
    final muntha = natal.ascendantSign! + age;
    // The ecliptic below the horizon runs from the ascendant 180° onwards.
    final day = norm360(chart.sun.longitude - chart.ascendant!) >= 180;

    final offices = {
      TajikOffice.janmaLagnaLord: natal.ascendantSign!.lord,
      TajikOffice.varshaLagnaLord: lagna.lord,
      TajikOffice.munthaLord: muntha.lord,
      TajikOffice.triRashiLord: (day ? triRashiDay : triRashiNight)[lagna.index],
      TajikOffice.dinaRatriLord: (day ? chart.sun.sign : chart.moon.sign).lord,
    };
    final bearers = [
      for (final e in offices.entries)
        OfficeBearer(e.key, e.value, aspectsSign(chart[e.value].sign, lagna), panchaVargeeyaBala(chart[e.value])),
    ];

    // Year lord: the strongest office-bearer that aspects the ascendant. If
    // none does, the strongest of all five (texts differ on this fallback).
    final aspecting = bearers.where((b) => b.aspectsLagna).toList();
    final pool = aspecting.isEmpty ? bearers : aspecting;
    var best = pool.first;
    for (final b in pool) {
      if (b.strength > best.strength + 1e-9) best = b;
    }

    return VarshphalResult(
      age: age,
      returnUtc: start,
      nextReturnUtc: next,
      chart: chart,
      muntha: muntha,
      munthaHouse: lagna.countTo(muntha),
      dayReturn: day,
      officeBearers: bearers,
      yearLord: best.planet,
      yearLordByAspect: aspecting.isNotEmpty,
      mudda: mudda(natal.moon.longitude, age, start, next),
      aspects: tajikAspects(chart),
    );
  }

  /// Tajik (Egyptian) terms: for each sign, (lord, end degree).
  static const hadda = [
    [(Planet.jupiter, 6), (Planet.venus, 12), (Planet.mercury, 20), (Planet.mars, 25), (Planet.saturn, 30)],
    [(Planet.venus, 8), (Planet.mercury, 14), (Planet.jupiter, 22), (Planet.saturn, 27), (Planet.mars, 30)],
    [(Planet.mercury, 6), (Planet.jupiter, 12), (Planet.venus, 17), (Planet.mars, 24), (Planet.saturn, 30)],
    [(Planet.mars, 7), (Planet.venus, 13), (Planet.mercury, 19), (Planet.jupiter, 26), (Planet.saturn, 30)],
    [(Planet.jupiter, 6), (Planet.venus, 11), (Planet.saturn, 18), (Planet.mercury, 24), (Planet.mars, 30)],
    [(Planet.mercury, 7), (Planet.venus, 17), (Planet.jupiter, 21), (Planet.mars, 28), (Planet.saturn, 30)],
    [(Planet.saturn, 6), (Planet.mercury, 14), (Planet.jupiter, 21), (Planet.venus, 28), (Planet.mars, 30)],
    [(Planet.mars, 7), (Planet.venus, 11), (Planet.mercury, 19), (Planet.jupiter, 24), (Planet.saturn, 30)],
    [(Planet.jupiter, 12), (Planet.venus, 17), (Planet.mercury, 21), (Planet.saturn, 26), (Planet.mars, 30)],
    [(Planet.mercury, 7), (Planet.jupiter, 14), (Planet.venus, 22), (Planet.saturn, 26), (Planet.mars, 30)],
    [(Planet.mercury, 7), (Planet.venus, 13), (Planet.jupiter, 20), (Planet.mars, 25), (Planet.saturn, 30)],
    [(Planet.venus, 12), (Planet.jupiter, 16), (Planet.mercury, 19), (Planet.mars, 28), (Planet.saturn, 30)],
  ];

  static Planet haddaLord(double longitude) {
    final lon = norm360(longitude);
    final deg = lon % 30;
    return hadda[Sign.fromLongitude(lon).index].firstWhere((t) => deg < t.$2, orElse: () => (Planet.saturn, 30)).$1;
  }

  /// Share of a division's full points by the planet's relation to that
  /// division's lord: own 1, friend 1/2, neutral 3/8, enemy 1/4 (neutral
  /// taken midway between friend and enemy; Parashari natural friendship).
  static double _share(Planet p, Planet lord) {
    if (p == lord) return 1;
    return switch (Dignity.naturalRelation(p, lord)) {
      1 => 0.5,
      0 => 0.375,
      _ => 0.25,
    };
  }

  /// Pancha-vargeeya bala (0..20): Kshetra (30), Uchcha (20), Hadda (15),
  /// Drekkana (10) and Navamsa (5) strengths, divided by 4.
  static double panchaVargeeyaBala(PlanetPlacement p) {
    if (p.planet.isNode) return 0;
    final lon = p.longitude;
    final kshetra = 30 * _share(p.planet, p.sign.lord);
    final deb = norm360(Dignity.exaltation[p.planet]! + 180);
    final uchcha = 20 * angularDistance(lon, deb) / 180;
    final haddaB = 15 * _share(p.planet, haddaLord(lon));
    final drekkana = 10 * _share(p.planet, Varga.d3.signOf(lon).lord);
    final navamsa = 5 * _share(p.planet, Varga.d9.signOf(lon).lord);
    return (kshetra + uchcha + haddaB + drekkana + navamsa) / 4;
  }

  /// Mudda dasha: Vimshottari compressed into the year. The first lord is
  /// the natal nakshatra lord moved on by the completed years; the first
  /// period keeps the natal balance (as PyJHora does), and each period
  /// lasts its Vimshottari years / 120 of the year from this return to the
  /// next. The year ends with the first lord's remaining part.
  static List<MuddaPeriod> mudda(double natalMoon, int age, DateTime start, DateTime next) {
    final nak = Nakshatra.fromLongitude(natalMoon);
    final elapsed = (norm360(natalMoon) % Nakshatra.span) / Nakshatra.span;
    final yearMicros = next.difference(start).inMicroseconds;
    Duration len(Planet p, [double f = 1]) =>
        Duration(microseconds: (yearMicros * Vimshottari.years[p]! / Vimshottari.total * f).round());
    final first = Vimshottari.order.indexOf(nak.lord) + age;
    final out = <MuddaPeriod>[];
    var t = start;
    for (var i = 0; i < 9; i++) {
      final lord = Vimshottari.order[(first + i) % 9];
      final end = i == 0 ? t.add(len(lord, 1 - elapsed)) : t.add(len(lord));
      out.add(MuddaPeriod(lord, t, end));
      t = end;
    }
    if (t.isBefore(next)) out.add(MuddaPeriod(out.first.lord, t, next));
    return out;
  }

  /// Aspects within orb between the seven planets: conjunction, sextile,
  /// square, trine and opposition, each marked applying or separating.
  static List<TajikAspect> tajikAspects(Chart c) {
    final out = <TajikAspect>[];
    for (var i = 0; i < _planets.length; i++) {
      for (var j = i + 1; j < _planets.length; j++) {
        final a = c[_planets[i]], b = c[_planets[j]];
        final d = angularDistance(a.longitude, b.longitude);
        final limit = (deeptamsha[a.planet]! + deeptamsha[b.planet]!) / 2;
        for (final angle in const [0, 60, 90, 120, 180]) {
          final orb = (d - angle).abs();
          if (orb > limit) continue;
          // A tenth of a day later: is the aspect closer to exact?
          const dt = 0.1;
          final later = angularDistance(a.longitude + a.speed * dt, b.longitude + b.speed * dt);
          out.add(TajikAspect(a.planet, b.planet, angle, orb, (later - angle).abs() < orb));
        }
      }
    }
    out.sort((x, y) => x.orb.compareTo(y.orb));
    return out;
  }
}
