import 'package:sweph/sweph.dart';

import '../astro/constants.dart';
import '../astro/ephemeris.dart';
import '../astro/settings.dart';
import '../astro/vedic/dasha.dart';

enum SkyEventType { ingress, stationRetrograde, stationDirect, solarEclipse, lunarEclipse }

/// A notable sky event: a planet changing sign, turning retrograde/direct,
/// or an eclipse.
class SkyEvent {
  const SkyEvent({
    required this.type,
    required this.time,
    this.planet,
    this.sign,
    this.eclipseKind,
    this.start,
    this.end,
    this.visibility,
  });

  final SkyEventType type;
  final DateTime time; // UTC
  final Planet? planet;

  /// Sign entered (ingress) or occupied (station, eclipse = Moon's sign).
  final Sign? sign;

  /// 'total', 'annular', 'partial', 'penumbral' or 'hybrid' for eclipses.
  final String? eclipseKind;

  /// For eclipses: first and last moment anywhere on Earth (UTC).
  final DateTime? start;
  final DateTime? end;

  /// For eclipses, when a place was given: how it looks from there.
  final EclipseVisibility? visibility;
}

/// How an eclipse looks from one place: whether any of it happens while the
/// Sun (solar) or Moon (lunar) is above the horizon there, and when.
class EclipseVisibility {
  const EclipseVisibility({required this.visible, this.start, this.end, this.maximum, this.kind, this.magnitude});

  static const none = EclipseVisibility(visible: false);

  final bool visible;

  /// First and last moment it can be seen from the place (UTC).
  final DateTime? start;
  final DateTime? end;

  /// Greatest phase seen from the place (UTC).
  final DateTime? maximum;

  /// Kind as seen from the place (a total solar eclipse is often only
  /// partial elsewhere): 'total', 'annular', 'partial' or 'penumbral'.
  final String? kind;

  /// Solar: fraction of the Sun's diameter covered. Lunar: umbral magnitude
  /// (penumbral magnitude for a penumbral eclipse).
  final double? magnitude;
}

/// A Sade Sati change for one natal Moon sign: Saturn moving into a sign
/// that starts, changes or ends the 7.5-year span.
class SadeSatiChange {
  const SadeSatiChange({required this.time, required this.sign, required this.phase, required this.previousPhase});

  final DateTime time; // UTC
  /// Sign Saturn enters (sidereal).
  final Sign sign;

  /// 0 = not running, 1 = rising (12th), 2 = peak (1st), 3 = setting (2nd).
  final int phase;
  final int previousPhase;
}

class SkyEvents {
  SkyEvents._();

  /// Sign ingresses of [planets] between [from] and [to] (UTC).
  /// Sidereal when [ayanamsa] is given.
  static List<SkyEvent> ingresses(
    DateTime from,
    DateTime to,
    List<Planet> planets, {
    Ayanamsa? ayanamsa,
    NodeType node = NodeType.mean,
  }) {
    final out = <SkyEvent>[];
    final jd0 = Ephemeris.julianDay(from);
    final jd1 = Ephemeris.julianDay(to);
    for (final p in planets) {
      final step = _step(p);
      double lon(double jd) => Ephemeris.position(jd, p, ayanamsa: ayanamsa, node: node).longitude;
      var t = jd0;
      var sign = Sign.fromLongitude(lon(t));
      while (t < jd1) {
        final next = t + step > jd1 ? jd1 : t + step;
        final s = Sign.fromLongitude(lon(next));
        if (s != sign) {
          var lo = t, hi = next;
          for (var i = 0; i < 40; i++) {
            final mid = (lo + hi) / 2;
            if (Sign.fromLongitude(lon(mid)) == sign) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          out.add(SkyEvent(type: SkyEventType.ingress, time: Ephemeris.dateTimeFromJd(hi), planet: p, sign: s));
          sign = s;
        }
        t = next;
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  /// Planets that turn retrograde and direct (not the Sun, Moon or nodes).
  static const stationPlanets = [
    Planet.mercury,
    Planet.venus,
    Planet.mars,
    Planet.jupiter,
    Planet.saturn,
    Planet.uranus,
    Planet.neptune,
    Planet.pluto,
  ];

  /// Retrograde and direct stations of [planets] (default: all that have
  /// them) between [from] and [to].
  static List<SkyEvent> stations(DateTime from, DateTime to, {Ayanamsa? ayanamsa, List<Planet>? planets}) {
    final out = <SkyEvent>[];
    final jd0 = Ephemeris.julianDay(from);
    final jd1 = Ephemeris.julianDay(to);
    for (final p in planets ?? stationPlanets) {
      if (!stationPlanets.contains(p)) continue;
      double speed(double jd) => Ephemeris.position(jd, p).speed;
      var t = jd0;
      var retro = speed(t) < 0;
      while (t < jd1) {
        final next = t + 1 > jd1 ? jd1 : t + 1;
        final r = speed(next) < 0;
        if (r != retro) {
          var lo = t, hi = next;
          for (var i = 0; i < 30; i++) {
            final mid = (lo + hi) / 2;
            if ((speed(mid) < 0) == retro) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          final lon = Ephemeris.position(hi, p, ayanamsa: ayanamsa).longitude;
          out.add(
            SkyEvent(
              type: r ? SkyEventType.stationRetrograde : SkyEventType.stationDirect,
              time: Ephemeris.dateTimeFromJd(hi),
              planet: p,
              sign: Sign.fromLongitude(lon),
            ),
          );
          retro = r;
        }
        t = next;
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  /// Solar and lunar eclipses between [from] and [to] (time of greatest
  /// eclipse). When [latitude] and [longitude] are given, each event also
  /// says whether and when it can be seen from that place.
  static List<SkyEvent> eclipses(
    DateTime from,
    DateTime to, {
    Ayanamsa? ayanamsa,
    double? latitude,
    double? longitude,
  }) {
    final out = <SkyEvent>[];
    final jd1 = Ephemeris.julianDay(to);
    final geo = latitude != null && longitude != null ? GeoPosition(longitude, latitude) : null;
    Sign moonSign(double jd) => Sign.fromLongitude(Ephemeris.position(jd, Planet.moon, ayanamsa: ayanamsa).longitude);

    var t = Ephemeris.julianDay(from);
    while (true) {
      final e = Sweph.swe_sol_eclipse_when_glob(t, SwephFlag.SEFLG_SWIEPH, EclipseFlag.SE_ECL_ALLTYPES_SOLAR, false);
      final times = e.times;
      final max = times?.first ?? jd1 + 1;
      if (max > jd1 || times == null) break;
      // Global first and last contact (tret[2], tret[3]).
      final (begin, end) = (times[2], times[3]);
      out.add(
        SkyEvent(
          type: SkyEventType.solarEclipse,
          time: Ephemeris.dateTimeFromJd(max),
          sign: moonSign(max),
          eclipseKind: _kind(e.eclipseType?.value ?? 0),
          start: begin > 0 ? Ephemeris.dateTimeFromJd(begin) : null,
          end: end > 0 ? Ephemeris.dateTimeFromJd(end) : null,
          visibility: geo == null || begin <= 0 || end <= 0 ? null : _seen(geo, begin, end, solar: true),
        ),
      );
      t = max + 20;
    }

    t = Ephemeris.julianDay(from);
    while (true) {
      final e = Sweph.swe_lun_eclipse_when(t, SwephFlag.SEFLG_SWIEPH, EclipseFlag.SE_ECL_ALLTYPES_LUNAR, false);
      final times = e.times;
      final max = times?.first ?? jd1 + 1;
      if (max > jd1 || times == null) break;
      final kind = _kind(e.eclipseType?.value ?? 0);
      // Penumbral contacts (tret[6], tret[7]) bound the whole event; what
      // people notice is the umbral (partial) phase (tret[2], tret[3]).
      final (penBegin, penEnd) = (times[6], times[7]);
      final umbral = kind != 'penumbral' && times[2] > 0 && times[3] > 0;
      final (seenFrom, seenTo) = umbral ? (times[2], times[3]) : (penBegin, penEnd);
      out.add(
        SkyEvent(
          type: SkyEventType.lunarEclipse,
          time: Ephemeris.dateTimeFromJd(max),
          sign: moonSign(max),
          eclipseKind: kind,
          start: penBegin > 0 ? Ephemeris.dateTimeFromJd(penBegin) : null,
          end: penEnd > 0 ? Ephemeris.dateTimeFromJd(penEnd) : null,
          visibility: geo == null || seenFrom <= 0 || seenTo <= 0
              ? null
              : _seen(geo, seenFrom, seenTo, solar: false, umbral: umbral),
        ),
      );
      t = max + 20;
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  /// Samples the eclipse every two minutes from [begin] to [end] (JD, UT)
  /// and keeps the moments when it is under way at [geo] with the body
  /// above the horizon (apparent altitude, so refraction is included).
  static EclipseVisibility _seen(GeoPosition geo, double begin, double end, {required bool solar, bool umbral = true}) {
    // Returns the magnitude at [jd] (0 when not seen) and the local kind flag.
    (double, int) at(double jd) {
      final h = solar
          ? Sweph.swe_sol_eclipse_how(jd, SwephFlag.SEFLG_SWIEPH, geo)
          : Sweph.swe_lun_eclipse_how(jd, SwephFlag.SEFLG_SWIEPH, geo);
      final a = h.attributes;
      final type = h.eclipseType?.value ?? 0;
      if (a == null || type & 0x7c == 0 || a[6] <= 0) return (0, 0);
      final mag = solar ? a[0] : (umbral ? a[0] : a[1]);
      return mag > 0 ? (mag, type) : (0, 0);
    }

    bool seen(double jd) => at(jd).$1 > 0;
    // Moves the edge between a seen and an unseen sample to within seconds.
    double edge(double inside, double outside) {
      for (var i = 0; i < 12; i++) {
        final mid = (inside + outside) / 2;
        if (seen(mid)) {
          inside = mid;
        } else {
          outside = mid;
        }
      }
      return inside;
    }

    const step = 2 / 1440;
    double? first, last, best;
    var bestMag = 0.0;
    var bestType = 0;
    double? prev;
    for (var jd = begin; jd <= end + step / 2; jd += step) {
      final t = jd > end ? end : jd;
      final (mag, type) = at(t);
      if (mag > 0) {
        first ??= prev == null ? t : edge(t, prev);
        last = t;
        if (mag > bestMag) (bestMag, bestType, best) = (mag, type, t);
      } else if (last != null && last == prev) {
        last = edge(last, t);
      }
      prev = t;
    }
    if (first == null || last == null || best == null) return EclipseVisibility.none;
    return EclipseVisibility(
      visible: true,
      start: Ephemeris.dateTimeFromJd(first),
      end: Ephemeris.dateTimeFromJd(last),
      maximum: Ephemeris.dateTimeFromJd(best),
      kind: _kind(bestType),
      magnitude: bestMag,
    );
  }

  /// Vimshottari mahadashas and antardashas that begin between [from] and
  /// [to]. When a mahadasha begins, its first antardasha begins with it, so
  /// only the mahadasha (level 1) is listed.
  static List<DashaPeriod> dashaStarts(DateTime birthUtc, double siderealMoon, DateTime from, DateTime to) {
    bool starts(DashaPeriod p) => !p.start.isBefore(from) && p.start.isBefore(to);
    final v = Vimshottari();
    final out = <DashaPeriod>[];
    for (final m in v.mahadashas(birthUtc, siderealMoon)) {
      if (!m.end.isAfter(from) || !m.start.isBefore(to)) continue;
      if (starts(m)) out.add(m);
      for (final a in v.subPeriods(m)) {
        if (starts(a) && !a.start.isAtSameMomentAs(m.start)) out.add(a);
      }
    }
    out.sort((a, b) => a.start.compareTo(b.start));
    return out;
  }

  /// Saturn's sidereal sign changes between [from] and [to] that start,
  /// change the phase of, or end Sade Sati for [natalMoon] (12th, 1st and
  /// 2nd sign from the Moon's sign).
  static List<SadeSatiChange> sadeSatiChanges(Sign natalMoon, DateTime from, DateTime to, Ayanamsa ayanamsa) {
    int phase(Sign saturn) => switch (natalMoon.countTo(saturn)) {
      12 => 1,
      1 => 2,
      2 => 3,
      _ => 0,
    };
    final out = <SadeSatiChange>[];
    var previous = phase(
      Sign.fromLongitude(Ephemeris.position(Ephemeris.julianDay(from), Planet.saturn, ayanamsa: ayanamsa).longitude),
    );
    for (final e in ingresses(from, to, const [Planet.saturn], ayanamsa: ayanamsa)) {
      final p = phase(e.sign!);
      if (p != previous) out.add(SadeSatiChange(time: e.time, sign: e.sign!, phase: p, previousPhase: previous));
      previous = p;
    }
    return out;
  }

  static String _kind(int v) {
    if (v & 32 != 0) return 'hybrid';
    if (v & 4 != 0) return 'total';
    if (v & 8 != 0) return 'annular';
    if (v & 16 != 0) return 'partial';
    if (v & 64 != 0) return 'penumbral';
    return 'partial';
  }

  static double _step(Planet p) => switch (p) {
    Planet.moon => 0.25,
    Planet.sun || Planet.mercury || Planet.venus => 1,
    Planet.mars => 2,
    _ => 5,
  };
}
