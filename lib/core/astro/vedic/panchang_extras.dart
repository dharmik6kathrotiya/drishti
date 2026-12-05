import '../constants.dart';
import '../ephemeris.dart';
import '../settings.dart';
import 'panchang.dart';

/// Extra daily Panchang items: Panchaka, Ganda Moola, the vara + nakshatra
/// (+ tithi) yogas and the Udaya Lagna table.
///
/// Everything is computed for one Hindu day, from sunrise to the next sunrise
/// at the Panchang place, and kept separate from [Panchang] so the many
/// screens that only need the five limbs stay fast.
///
/// Tables used (Muhurta Chintamani of Rama Daivajna, 1600, Shubhashubha
/// Prakarana, as reproduced by most printed panchangs and Drik Panchang):
///
/// Sarvartha Siddhi yoga (weekday + nakshatra):
///   Sunday:    Ashwini, Pushya, Uttara Phalguni, Hasta, Mula, Uttara Ashadha, Uttara Bhadrapada
///   Monday:    Rohini, Mrigashira, Pushya, Anuradha, Shravana
///   Tuesday:   Ashwini, Krittika, Ashlesha, Uttara Bhadrapada
///   Wednesday: Krittika, Rohini, Mrigashira, Hasta, Anuradha
///   Thursday:  Ashwini, Punarvasu, Pushya, Anuradha, Revati
///   Friday:    Ashwini, Punarvasu, Anuradha, Shravana, Revati
///   Saturday:  Rohini, Swati, Shravana
///
/// Amrita Siddhi yoga (one nakshatra per weekday): Sunday Hasta, Monday
/// Mrigashira, Tuesday Ashwini, Wednesday Anuradha, Thursday Pushya, Friday
/// Revati, Saturday Rohini. The same text says it turns into a Visha (poison)
/// yoga when it falls on a particular tithi: Sunday Panchami, Monday
/// Shashthi, Tuesday Saptami, Wednesday Ashtami, Thursday Navami, Friday
/// Dashami, Saturday Ekadashi (either paksha). The app flags that overlap.
///
/// Ravi Pushya: Sunday + Pushya. Guru Pushya: Thursday + Pushya.
///
/// Tripushkara and Dwipushkara: a Bhadra tithi (Dwitiya, Saptami, Dwadashi,
/// either paksha) on Sunday, Tuesday or Saturday, with
///   Tripushkara: Krittika, Punarvasu, Uttara Phalguni, Vishakha,
///                Uttara Ashadha, Purva Bhadrapada (nakshatras with one pada
///                in one sign and three in the next);
///   Dwipushkara: Mrigashira, Chitra, Dhanishta (two padas in each sign).
///
/// Panchaka: the Moon in the last two padas of Dhanishta through Revati
/// (sidereal 293°20' to 360°). Named by the weekday it starts on: Sunday
/// Roga, Monday Raja, Tuesday Agni, Friday Chora, Saturday Mrityu; Wednesday
/// and Thursday have no special name.
///
/// Ganda Moola: the junction nakshatras Ashwini, Ashlesha, Magha, Jyeshtha,
/// Mula and Revati.

/// Nakshatra indexes (0 = Ashwini ... 26 = Revati).
const _ashwini = 0, _krittika = 2, _rohini = 3, _mrigashira = 4, _punarvasu = 6, _pushya = 7, _ashlesha = 8;
const _magha = 9, _uPhalguni = 11, _hasta = 12, _chitra = 13, _swati = 14, _vishakha = 15, _anuradha = 16;
const _jyeshtha = 17, _mula = 18, _uAshadha = 20, _shravana = 21, _dhanishta = 22, _pBhadra = 24, _uBhadra = 25;
const _revati = 26;

/// Sarvartha Siddhi nakshatras by weekday (Sunday first).
const sarvarthaSiddhiTable = <Set<int>>[
  {_ashwini, _pushya, _uPhalguni, _hasta, _mula, _uAshadha, _uBhadra},
  {_rohini, _mrigashira, _pushya, _anuradha, _shravana},
  {_ashwini, _krittika, _ashlesha, _uBhadra},
  {_krittika, _rohini, _mrigashira, _hasta, _anuradha},
  {_ashwini, _punarvasu, _pushya, _anuradha, _revati},
  {_ashwini, _punarvasu, _anuradha, _shravana, _revati},
  {_rohini, _swati, _shravana},
];

/// Amrita Siddhi nakshatra by weekday (Sunday first).
const amritaSiddhiTable = [_hasta, _mrigashira, _ashwini, _anuradha, _pushya, _revati, _rohini];

/// Tithi within the paksha (1..15) that turns Amrita Siddhi into Visha yoga,
/// by weekday (Sunday first).
const amritaSiddhiVishaTithi = [5, 6, 7, 8, 9, 10, 11];

const tripushkaraNakshatras = {_krittika, _punarvasu, _uPhalguni, _vishakha, _uAshadha, _pBhadra};
const dwipushkaraNakshatras = {_mrigashira, _chitra, _dhanishta};

/// Bhadra tithis (1..30): Dwitiya, Saptami, Dwadashi of both pakshas.
const bhadraTithis = {2, 7, 12, 17, 22, 27};

/// Weekdays (0 = Sunday) for Dwi/Tripushkara.
const pushkaraVaras = {0, 2, 6};

const gandaMoolaNakshatras = {_ashwini, _ashlesha, _magha, _jyeshtha, _mula, _revati};

/// Sidereal longitude where Panchaka starts (Dhanishta 3rd pada).
const panchakaStart = 22 * (360 / 27) + 2 * (360 / 108); // 293°20'

enum SpecialYoga { sarvarthaSiddhi, amritaSiddhi, raviPushya, guruPushya, dwipushkara, tripushkara }

enum PanchakaKind {
  roga('Roga'),
  raja('Raja'),
  agni('Agni'),
  chora('Chora'),
  mrityu('Mrityu');

  const PanchakaKind(this.label);
  final String label;

  /// Kind by the weekday Panchaka starts on (0 = Sunday); null on Wednesday
  /// and Thursday.
  static PanchakaKind? forVara(int vara) => const [roga, raja, agni, null, null, chora, mrityu][vara % 7];
}

/// The Moon in one nakshatra, clipped to the Hindu day.
class NakshatraSpan {
  const NakshatraSpan(this.index, this.start, this.end);
  final int index;
  final DateTime start;
  final DateTime end;
}

/// One tithi (1..30), clipped to the Hindu day.
class TithiSpan {
  const TithiSpan(this.tithi, this.start, this.end);
  final int tithi;
  final DateTime start;
  final DateTime end;
}

class SpecialYogaSpan {
  const SpecialYogaSpan(this.yoga, this.start, this.end, {required this.nakshatra, this.tithi, this.vishaTithi});
  final SpecialYoga yoga;
  final DateTime start;
  final DateTime end;
  final int nakshatra;

  /// The tithi (1..30) that is part of the yoga (Dwi/Tripushkara).
  final int? tithi;

  /// For Amrita Siddhi: the tithi (1..30) during which Muhurta Chintamani
  /// calls it a Visha yoga, when that tithi overlaps the yoga.
  final int? vishaTithi;
}

class Panchaka {
  const Panchaka({required this.start, required this.end, required this.startVara});

  /// The whole period (it lasts about five days).
  final DateTime start;
  final DateTime end;

  /// Hindu weekday (0 = Sunday) of the start.
  final int startVara;

  PanchakaKind? get kind => PanchakaKind.forVara(startVara);
}

/// One sidereal ascendant sign rising.
class LagnaSpan {
  const LagnaSpan(this.sign, this.start, this.end);
  final Sign sign;
  final DateTime start;
  final DateTime end;
  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

class PanchangExtras {
  const PanchangExtras({
    required this.nakshatras,
    required this.tithis,
    required this.panchaka,
    required this.gandaMoola,
    required this.yogas,
    required this.lagnas,
  });

  /// Nakshatras and tithis from sunrise to the next sunrise.
  final List<NakshatraSpan> nakshatras;
  final List<TithiSpan> tithis;

  /// The Panchaka period overlapping this day, or null.
  final Panchaka? panchaka;

  /// Ganda Moola nakshatra spans within this day (consecutive ones merged
  /// by the UI if it wants).
  final List<NakshatraSpan> gandaMoola;
  final List<SpecialYogaSpan> yogas;

  /// Udaya Lagna table: each rising sign from sunrise to the next sunrise.
  final List<LagnaSpan> lagnas;
}

class PanchangExtrasCalculator {
  PanchangExtrasCalculator._();

  static PanchangExtras compute(
    Panchang p, {
    required double latitude,
    required double longitude,
    required Duration utcOffset,
    Ayanamsa ayanamsa = Ayanamsa.lahiri,
  }) {
    final rise = Ephemeris.julianDay(p.sunrise);
    final next = Ephemeris.julianDay(p.nextSunrise);
    // Day edges map back to the Panchang's own sunrise times exactly.
    DateTime dt(double jd) => jd == rise
        ? p.sunrise
        : jd == next
        ? p.nextSunrise
        : Ephemeris.dateTimeFromJd(jd);
    double moonSid(double jd) => Ephemeris.position(jd, Planet.moon, ayanamsa: ayanamsa).longitude;
    double clip(double t) => t < rise ? rise : (t > next ? next : t);

    // Nakshatra spans.
    final naks = <(int, double, double)>[];
    var t = rise;
    var idx = (moonSid(rise) / Nakshatra.span).floor() % 27;
    while (t < next) {
      final end = Ephemeris.moonCrossing(norm360((idx + 1) * Nakshatra.span), t, ayanamsa: ayanamsa);
      naks.add((idx, t, clip(end)));
      t = end;
      idx = (idx + 1) % 27;
    }

    // Tithi spans.
    final tithis = <(int, double, double)>[];
    t = rise;
    var tithi = (_elongation(rise) / 12).floor() % 30 + 1;
    while (t < next) {
      final end = _elongationTime(tithi * 12.0, t);
      tithis.add((tithi, t, clip(end)));
      t = end;
      tithi = tithi % 30 + 1;
    }

    // Panchaka.
    Panchaka? panchaka;
    final mRise = moonSid(rise);
    double? pStart;
    if (mRise >= panchakaStart) {
      pStart = Ephemeris.moonCrossing(panchakaStart, rise - 6.5, ayanamsa: ayanamsa);
    } else {
      final s = Ephemeris.moonCrossing(panchakaStart, rise, ayanamsa: ayanamsa);
      if (s < next) pStart = s;
    }
    if (pStart != null) {
      final pEnd = Ephemeris.moonCrossing(0, pStart, ayanamsa: ayanamsa);
      panchaka = Panchaka(
        start: dt(pStart),
        end: dt(pEnd),
        startVara: _hinduVara(pStart, latitude, longitude, utcOffset),
      );
    }

    final ganda = [
      for (final n in naks)
        if (gandaMoolaNakshatras.contains(n.$1)) NakshatraSpan(n.$1, dt(n.$2), dt(n.$3)),
    ];

    // Vara + nakshatra (+ tithi) yogas. The weekday holds from sunrise to the
    // next sunrise, so each yoga lasts while its nakshatra (and tithi) does.
    final vara = p.vara;
    final yogas = <SpecialYogaSpan>[];
    for (final (n, s, e) in naks) {
      if (e <= s) continue;
      if (sarvarthaSiddhiTable[vara].contains(n)) {
        yogas.add(SpecialYogaSpan(SpecialYoga.sarvarthaSiddhi, dt(s), dt(e), nakshatra: n));
      }
      if (amritaSiddhiTable[vara] == n) {
        final visha = amritaSiddhiVishaTithi[vara];
        final hit = tithis
            .where((x) => (x.$1 - 1) % 15 + 1 == visha && x.$2 < e && x.$3 > s)
            .map((x) => x.$1)
            .firstOrNull;
        yogas.add(SpecialYogaSpan(SpecialYoga.amritaSiddhi, dt(s), dt(e), nakshatra: n, vishaTithi: hit));
      }
      if (n == _pushya && vara == 0) yogas.add(SpecialYogaSpan(SpecialYoga.raviPushya, dt(s), dt(e), nakshatra: n));
      if (n == _pushya && vara == 4) yogas.add(SpecialYogaSpan(SpecialYoga.guruPushya, dt(s), dt(e), nakshatra: n));
      final pushkara = !pushkaraVaras.contains(vara)
          ? null
          : tripushkaraNakshatras.contains(n)
          ? SpecialYoga.tripushkara
          : dwipushkaraNakshatras.contains(n)
          ? SpecialYoga.dwipushkara
          : null;
      if (pushkara != null) {
        for (final (ti, ts, te) in tithis) {
          if (!bhadraTithis.contains(ti)) continue;
          final a = s > ts ? s : ts;
          final b = e < te ? e : te;
          if (b > a) yogas.add(SpecialYogaSpan(pushkara, dt(a), dt(b), nakshatra: n, tithi: ti));
        }
      }
    }

    // Two back-to-back nakshatras can both give the same yoga (for example
    // Punarvasu then Pushya on a Thursday): show it as one span.
    final merged = <SpecialYogaSpan>[];
    for (final y in yogas) {
      final i = merged.lastIndexWhere((m) => m.yoga == y.yoga);
      if (i >= 0 && merged[i].end == y.start) {
        final m = merged[i];
        merged[i] = SpecialYogaSpan(
          m.yoga,
          m.start,
          y.end,
          nakshatra: m.nakshatra,
          tithi: m.tithi,
          vishaTithi: m.vishaTithi ?? y.vishaTithi,
        );
      } else {
        merged.add(y);
      }
    }

    return PanchangExtras(
      nakshatras: [for (final n in naks) NakshatraSpan(n.$1, dt(n.$2), dt(n.$3))],
      tithis: [for (final x in tithis) TithiSpan(x.$1, dt(x.$2), dt(x.$3))],
      panchaka: panchaka,
      gandaMoola: ganda,
      yogas: merged,
      lagnas: [
        for (final g in lagnaTable(rise, next, latitude, longitude, ayanamsa))
          LagnaSpan(
            g.sign,
            g.start == Ephemeris.dateTimeFromJd(rise) ? p.sunrise : g.start,
            g.end == Ephemeris.dateTimeFromJd(next) ? p.nextSunrise : g.end,
          ),
      ],
    );
  }

  /// Rising sidereal signs between [fromJd] and [toJd] (UT Julian days).
  static List<LagnaSpan> lagnaTable(double fromJd, double toJd, double lat, double lon, Ayanamsa ayanamsa) {
    double asc(double jd) => Ephemeris.houses(jd, lat, lon, HouseSystem.equal, ayanamsa: ayanamsa).ascendant;
    const step = 5 / 1440; // 5 minutes
    final out = <LagnaSpan>[];
    var start = fromJd;
    var sign = (asc(fromJd) / 30).floor() % 12;
    var lo = fromJd;
    while (start < toJd) {
      // Ascendant distance past the next sign boundary (negative before it).
      final boundary = ((sign + 1) % 12) * 30.0;
      double past(double jd) => norm360(asc(jd) - boundary + 180) - 180;
      var hi = lo + step;
      while (past(hi) < 0 && hi < toJd + 0.5) {
        lo = hi;
        hi += step;
      }
      for (var i = 0; i < 20; i++) {
        final mid = (lo + hi) / 2;
        if (past(mid) < 0) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final end = hi;
      out.add(
        LagnaSpan(
          Sign.values[sign],
          Ephemeris.dateTimeFromJd(start),
          Ephemeris.dateTimeFromJd(end < toJd ? end : toJd),
        ),
      );
      start = end;
      lo = end;
      sign = (sign + 1) % 12;
    }
    return out;
  }

  /// Hindu weekday (0 = Sunday) of the instant [jd]: before local sunrise
  /// it still belongs to the previous day.
  static int _hinduVara(double jd, double lat, double lon, Duration utcOffset) {
    final local = Ephemeris.dateTimeFromJd(jd).add(utcOffset);
    final midnight = Ephemeris.julianDay(DateTime.utc(local.year, local.month, local.day).subtract(utcOffset));
    final sunrise = Ephemeris.riseSet(midnight, Planet.sun, lat, lon, rise: true) ?? midnight + 0.25;
    final weekday = local.weekday % 7;
    return jd < sunrise ? (weekday + 6) % 7 : weekday;
  }

  static double _elongation(double jd) =>
      norm360(Ephemeris.position(jd, Planet.moon).longitude - Ephemeris.position(jd, Planet.sun).longitude);

  /// Next moment after [jd] when the Moon-Sun elongation reaches [target].
  static double _elongationTime(double target, double jd) {
    target = norm360(target);
    var t = jd + norm360(target - _elongation(jd)) / 12.2;
    for (var i = 0; i < 30; i++) {
      final diff = norm360(target - _elongation(t) + 180) - 180;
      if (diff.abs() < 1e-7) break;
      t += diff / 12.2;
    }
    return t;
  }
}
