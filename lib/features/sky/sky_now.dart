import 'dart:math';

import '../../core/astro/constants.dart';
import '../../core/astro/ephemeris.dart';
import '../../core/astro/settings.dart';
import '../../core/horoscope/sky_events.dart';

/// The eight traditional Moon phases, in order from New Moon.
enum MoonPhaseName {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent;

  /// The four exact phases (New, First Quarter, Full, Last Quarter).
  bool get isPrincipal => index.isEven;

  /// Sun-Moon elongation of an exact phase (principal phases only).
  double get angle => index * 45.0;
}

/// The five Ptolemaic (major) aspects.
enum MajorAspect {
  conjunction(0),
  sextile(60),
  square(90),
  trine(120),
  opposition(180);

  const MajorAspect(this.angle);
  final double angle;

  /// The aspect whose angle matches a separation of [deg] (0..360).
  static MajorAspect ofSeparation(double deg) {
    final d = norm360(deg);
    final folded = d > 180 ? 360 - d : d;
    return MajorAspect.values.reduce((a, b) => (a.angle - folded).abs() <= (b.angle - folded).abs() ? a : b);
  }
}

/// A void-of-course Moon period: from the Moon's last major aspect to a
/// classical planet in its current sign until it enters the next sign.
class VoidOfCourse {
  const VoidOfCourse({
    required this.start,
    required this.end,
    required this.sign,
    required this.nextSign,
    this.planet,
    this.aspect,
  });

  /// UTC time of the last aspect (or the sign entry when there is none).
  final DateTime start;

  /// UTC time the Moon enters [nextSign].
  final DateTime end;
  final Sign sign;
  final Sign nextSign;

  /// The planet and aspect that open the void; null when the Moon makes no
  /// major aspect at all in this sign.
  final Planet? planet;
  final MajorAspect? aspect;

  bool activeAt(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

/// A planet that is retrograde now, with the stations around it.
class RetrogradeNow {
  const RetrogradeNow({required this.planet, required this.sign, this.stationedRetrograde, this.stationsDirect});

  final Planet planet;
  final Sign sign;

  /// UTC; null when outside the searched range.
  final DateTime? stationedRetrograde;
  final DateTime? stationsDirect;
}

/// The Moon right now: phase, sign and void-of-course period.
class MoonNow {
  const MoonNow({
    required this.at,
    required this.elongation,
    required this.illumination,
    required this.phase,
    required this.nextPhases,
    required this.sign,
    required this.nextSign,
    required this.signEnds,
    required this.voidOfCourse,
  });

  final DateTime at;

  /// Moon minus Sun in ecliptic longitude, 0..360 (0 = New, 180 = Full).
  final double elongation;

  /// Lit fraction of the disc, 0..1.
  final double illumination;
  final MoonPhaseName phase;

  /// The next New, First Quarter, Full and Last Quarter (UTC), soonest first.
  final List<(MoonPhaseName, DateTime)> nextPhases;
  final Sign sign;
  final Sign nextSign;

  /// UTC time the Moon leaves [sign].
  final DateTime signEnds;

  /// The void period of the Moon's current sign (current or still ahead).
  final VoidOfCourse voidOfCourse;

  bool get waxing => elongation < 180;
}

/// Planets: which are retrograde now, and stations and sign changes ahead.
class PlanetsNow {
  const PlanetsNow({required this.retrogrades, required this.upcoming});

  final List<RetrogradeNow> retrogrades;

  /// Stations and ingresses in the coming days (UTC), soonest first.
  final List<SkyEvent> upcoming;
}

/// Calculations for the "Sky now" screen. Pass [ayanamsa] for sidereal
/// (Vedic) signs, or null for tropical (Western) signs. Phases and aspects do
/// not depend on the zodiac; only the sign boundaries do.
class SkyNowCalculator {
  SkyNowCalculator._();

  /// Classical planets used for void-of-course aspects (no outer planets).
  static const classical = [Planet.sun, Planet.mercury, Planet.venus, Planet.mars, Planet.jupiter, Planet.saturn];

  /// Signed difference a - b folded into -180..180.
  static double _signed(double a, double b) => (norm360(a - b) + 540) % 360 - 180;

  static double elongationAt(double jd) =>
      norm360(Ephemeris.position(jd, Planet.moon).longitude - Ephemeris.position(jd, Planet.sun).longitude);

  /// Lit fraction from the Sun-Moon angular separation, using the Moon's
  /// latitude. The phase angle is taken as 180° minus the separation, which is
  /// accurate to about 0.3% because the Sun is so far away.
  static double illuminationAt(double jd) {
    final m = Ephemeris.position(jd, Planet.moon);
    final s = Ephemeris.position(jd, Planet.sun);
    final cosPsi = cos(m.latitude * pi / 180) * cos((m.longitude - s.longitude) * pi / 180);
    return ((1 - cosPsi) / 2).clamp(0.0, 1.0);
  }

  /// Phase name from the elongation. The four principal phases cover about
  /// half a day on either side of the exact moment (the Moon gains about
  /// 12° a day on the Sun).
  static MoonPhaseName phaseOf(double elongation) {
    final e = norm360(elongation);
    const halfWidth = 6.0;
    for (final p in MoonPhaseName.values.where((p) => p.isPrincipal)) {
      if (_signed(e, p.angle).abs() <= halfWidth) return p;
    }
    // In between: crescent / gibbous by octant.
    if (e < 90) return MoonPhaseName.waxingCrescent;
    if (e < 180) return MoonPhaseName.waxingGibbous;
    if (e < 270) return MoonPhaseName.waningGibbous;
    return MoonPhaseName.waningCrescent;
  }

  /// First moment after [from] when the Moon-Sun elongation equals [target].
  static DateTime nextElongation(double target, DateTime from) {
    final jd0 = Ephemeris.julianDay(from);
    var delta = norm360(target - elongationAt(jd0));
    if (delta < 1e-6) delta += 360;
    var jd = jd0 + delta / 12.19;
    // Newton steps on the elongation, using the bodies' daily speeds.
    for (var i = 0; i < 30; i++) {
      final m = Ephemeris.position(jd, Planet.moon);
      final s = Ephemeris.position(jd, Planet.sun);
      final step = _signed(m.longitude - s.longitude, target) / (m.speed - s.speed);
      jd -= step;
      if (step.abs() < 1e-7) break;
    }
    return Ephemeris.dateTimeFromJd(jd);
  }

  /// The next exact New, First Quarter, Full and Last Quarter after [from].
  static List<(MoonPhaseName, DateTime)> nextPhases(DateTime from) {
    final out = [for (final p in MoonPhaseName.values.where((p) => p.isPrincipal)) (p, nextElongation(p.angle, from))];
    out.sort((a, b) => a.$2.compareTo(b.$2));
    return out;
  }

  /// All exact principal phases between [from] and [to] (UTC).
  static List<(MoonPhaseName, DateTime)> phasesBetween(DateTime from, DateTime to) {
    final out = <(MoonPhaseName, DateTime)>[];
    var t = from;
    while (true) {
      final next = nextPhases(t).first;
      if (!next.$2.isBefore(to)) break;
      out.add(next);
      t = next.$2.add(const Duration(minutes: 1));
    }
    return out;
  }

  static double _moonLon(double jd, Ayanamsa? ayanamsa) =>
      Ephemeris.position(jd, Planet.moon, ayanamsa: ayanamsa).longitude;

  /// The Moon's last major aspect to a classical planet between [jdStart] and
  /// [jdEnd]; null when there is none. Aspect angles are the same in both
  /// zodiacs, so tropical positions are used.
  static (double jd, Planet planet, MajorAspect aspect)? lastAspect(double jdStart, double jdEnd) {
    const step = 0.1; // days; the Moon moves about 1.3° in that time
    const targets = [0.0, 60.0, 90.0, 120.0, 180.0, 240.0, 270.0, 300.0];
    (double, Planet, MajorAspect)? best;
    for (final p in classical) {
      double sep(double jd) =>
          norm360(Ephemeris.position(jd, Planet.moon).longitude - Ephemeris.position(jd, p).longitude);
      var t = jdStart;
      var prev = sep(t);
      while (t < jdEnd) {
        final next = min(t + step, jdEnd);
        final cur = sep(next);
        for (final a in targets) {
          // The Moon always gains on every planet, so the separation rises
          // through each target exactly once.
          final g0 = _signed(prev, a), g1 = _signed(cur, a);
          if (g0 < 0 && g1 >= 0 && g1 - g0 < 90) {
            var lo = t, hi = next;
            for (var i = 0; i < 40; i++) {
              final mid = (lo + hi) / 2;
              if (_signed(sep(mid), a) < 0) {
                lo = mid;
              } else {
                hi = mid;
              }
            }
            if (best == null || hi > best.$1) best = (hi, p, MajorAspect.ofSeparation(a));
          }
        }
        prev = cur;
        t = next;
      }
    }
    return best;
  }

  /// The void-of-course period of the sign the Moon is in at [at].
  static VoidOfCourse voidOfCourse(DateTime at, {Ayanamsa? ayanamsa}) {
    final jd = Ephemeris.julianDay(at);
    final lon = _moonLon(jd, ayanamsa);
    final sign = Sign.fromLongitude(lon);
    final signStart = sign.index * 30.0;
    final nextStart = norm360(signStart + 30);
    final jdEnd = Ephemeris.moonCrossing(nextStart, jd, ayanamsa: ayanamsa);
    // The Moon spends at most about 2.7 days in a sign.
    final jdStart = Ephemeris.moonCrossing(signStart, jd - 3, ayanamsa: ayanamsa);
    final last = lastAspect(min(jdStart, jd), jdEnd);
    return VoidOfCourse(
      start: Ephemeris.dateTimeFromJd(last?.$1 ?? min(jdStart, jd)),
      end: Ephemeris.dateTimeFromJd(jdEnd),
      sign: sign,
      nextSign: Sign.values[(sign.index + 1) % 12],
      planet: last?.$2,
      aspect: last?.$3,
    );
  }

  /// Phase, sign and void-of-course Moon at [at].
  static MoonNow moon(DateTime at, {Ayanamsa? ayanamsa}) {
    final jd = Ephemeris.julianDay(at);
    final elong = elongationAt(jd);
    final voc = voidOfCourse(at, ayanamsa: ayanamsa);
    return MoonNow(
      at: at,
      elongation: elong,
      illumination: illuminationAt(jd),
      phase: phaseOf(elong),
      nextPhases: nextPhases(at),
      sign: voc.sign,
      nextSign: voc.nextSign,
      signEnds: voc.end,
      voidOfCourse: voc,
    );
  }

  /// Planets whose retrogrades and sign changes are shown for each system.
  static List<Planet> retrogradeCandidates({required bool vedic}) => [
    Planet.mercury,
    Planet.venus,
    Planet.mars,
    Planet.jupiter,
    Planet.saturn,
    if (!vedic) ...[Planet.uranus, Planet.neptune, Planet.pluto],
  ];

  static List<Planet> ingressPlanets({required bool vedic}) => [
    Planet.sun,
    Planet.mercury,
    Planet.venus,
    Planet.mars,
    Planet.jupiter,
    Planet.saturn,
    if (vedic) ...[Planet.rahu, Planet.ketu] else ...[Planet.uranus, Planet.neptune, Planet.pluto],
  ];

  /// Planets retrograde at [at] (quick check, no station dates).
  static List<Planet> retrogradeAt(DateTime at, {required bool vedic}) {
    final jd = Ephemeris.julianDay(at);
    return [
      for (final p in retrogradeCandidates(vedic: vedic))
        if (Ephemeris.position(jd, p).speed < 0) p,
    ];
  }

  /// Retrogrades with their station dates, and stations and ingresses in the
  /// next [days] days.
  static PlanetsNow planets(DateTime at, {Ayanamsa? ayanamsa, NodeType node = NodeType.mean, int days = 30}) {
    final vedic = ayanamsa != null;
    final candidates = retrogradeCandidates(vedic: vedic);
    // Outer planets stay retrograde for up to about 160 days.
    final stations = SkyEvents.stations(
      at.subtract(const Duration(days: 200)),
      at.add(const Duration(days: 200)),
      ayanamsa: ayanamsa,
    ).where((e) => candidates.contains(e.planet)).toList();
    final jd = Ephemeris.julianDay(at);
    final retro = <RetrogradeNow>[];
    for (final p in candidates) {
      final pos = Ephemeris.position(jd, p, ayanamsa: ayanamsa);
      if (pos.speed >= 0) continue;
      final mine = stations.where((e) => e.planet == p);
      retro.add(
        RetrogradeNow(
          planet: p,
          sign: Sign.fromLongitude(pos.longitude),
          stationedRetrograde: mine
              .where((e) => e.type == SkyEventType.stationRetrograde && !e.time.isAfter(at))
              .lastOrNull
              ?.time,
          stationsDirect: mine
              .where((e) => e.type == SkyEventType.stationDirect && e.time.isAfter(at))
              .firstOrNull
              ?.time,
        ),
      );
    }
    final until = at.add(Duration(days: days));
    final upcoming = [
      ...stations.where((e) => e.time.isAfter(at) && !e.time.isAfter(until)),
      ...SkyEvents.ingresses(
        at,
        until,
        ingressPlanets(vedic: vedic),
        ayanamsa: ayanamsa,
        node: node,
      ),
    ]..sort((a, b) => a.time.compareTo(b.time));
    return PlanetsNow(retrogrades: retro, upcoming: upcoming);
  }
}
