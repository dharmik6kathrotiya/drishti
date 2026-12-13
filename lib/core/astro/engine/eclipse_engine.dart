// Solar and lunar eclipses: when they happen, what kind they are, and how
// they look from a place. The shadow-cone geometry follows Astronomy Engine
// (Don Cross, MIT licence); contacts and local circumstances are Drishti's.

import 'dart:math' as math;

import 'astro_engine.dart';

/// Eclipse kind flags (the same bit values the app has always stored).
abstract final class EclipseKind {
  static const central = 1;
  static const nonCentral = 2;
  static const total = 4;
  static const annular = 8;
  static const partial = 16;
  static const hybrid = 32;
  static const penumbral = 64;
}

/// The Earth's atmosphere makes its shadow on the Moon a little larger than
/// the solid Earth's: the umbra by about 1.5%, the penumbra by about 0.9%.
/// These are the enlargements the app has always used.
const _umbraEnlargement = 1.01548;
const _penumbraEnlargement = 1.00896;

/// The Earth's shadow at the Moon at [jd], with the atmosphere included.
Shadow _earthShadowAt(double jd) {
  final s = earthShadow(jd, earthRadiusKm: earthMeanRadiusKm);
  return Shadow(s.jd, s.u, s.r, s.k * _umbraEnlargement, s.p * _penumbraEnlargement, s.target, s.dir);
}

class SolarEclipse {
  const SolarEclipse(this.kind, this.maximum, this.begin, this.end);

  /// [EclipseKind] bits.
  final int kind;

  /// Greatest eclipse, and the first and last contact of the Moon's
  /// penumbra with the Earth (Julian days, UT).
  final double maximum, begin, end;
}

class LunarEclipse {
  const LunarEclipse(this.kind, this.maximum, this.penumbralBegin, this.penumbralEnd, this.partialBegin, this.partialEnd);

  final int kind;
  final double maximum;
  final double penumbralBegin, penumbralEnd;

  /// Umbral phase, or 0 for a penumbral eclipse.
  final double partialBegin, partialEnd;
}

class LocalEclipse {
  const LocalEclipse(this.kind, this.magnitude, this.penumbralMagnitude, this.altitude);

  /// [EclipseKind] bits as seen from the place, 0 when nothing is eclipsed.
  final int kind;

  /// Solar: fraction of the Sun's diameter covered. Lunar: umbral magnitude.
  final double magnitude;

  /// Lunar only: penumbral magnitude.
  final double penumbralMagnitude;

  /// Apparent altitude of the eclipsed body's centre, degrees.
  final double altitude;
}

double _elongation(double jd) {
  final t = AstroTime.jd(jd);
  return norm360(eclipticOfDate(Body.moon, t).$1 - eclipticOfDate(Body.sun, t).$1);
}

/// Next time after [jd] when the Moon is [target] degrees east of the Sun.
double moonPhaseAfter(double target, double jd) {
  var t = jd + norm360(target - _elongation(jd)) / 12.19;
  for (var i = 0; i < 20; i++) {
    final diff = norm360(target - _elongation(t) + 180) - 180;
    if (diff.abs() < 1e-7) break;
    t += diff / 12.19;
  }
  if (t < jd) t = moonPhaseAfter(target, jd + 15);
  return t;
}

/// The Earth's radius (km) towards the point nearest the Moon's shadow axis:
/// the Earth is flattened, so a shadow passing near a pole meets it later.
(Vec3, double) _nearestToAxis(Shadow s) {
  final toAxis = s.dir * s.u - s.target; // Earth centre to the axis, J2000
  final eqd = eqjToEqd(toAxis, AstroTime.jd(s.jd));
  final sinLat = eqd.z / eqd.length;
  const f = 1 / 298.257;
  return (toAxis, earthEquatorialRadiusKm * (1 - f * sinLat * sinLat));
}

double _moonLatitude(double jd) => eclipticOfDate(Body.moon, AstroTime.jd(jd)).$2;

/// Root of [f] in [a, b], given f(a) and f(b) of opposite sign.
double _root(double Function(double) f, double a, double b) => bisectRoot(f, a, b, tol: 1e-7);

LunarEclipse nextLunarEclipse(double jdStart) {
  var t = jdStart;
  for (var i = 0; i < 20; i++) {
    final full = moonPhaseAfter(180, t);
    t = full + 10;
    if (_moonLatitude(full).abs() > 1.8) continue;
    const at = _earthShadowAt;
    final peakJd = minimize((jd) => at(jd).r, full - 0.25, full + 0.25);
    final peak = at(peakJd);
    if (peak.r >= peak.p + moonMeanRadiusKm) continue;

    (double, double) contacts(double Function(Shadow) limit) {
      double g(double jd) {
        final s = at(jd);
        return s.r - limit(s);
      }

      return (_root(g, peakJd - 0.3, peakJd), _root(g, peakJd, peakJd + 0.3));
    }

    final pen = contacts((s) => s.p + moonMeanRadiusKm);
    var kind = EclipseKind.penumbral;
    var partial = (0.0, 0.0);
    if (peak.r < peak.k + moonMeanRadiusKm) {
      partial = contacts((s) => s.k + moonMeanRadiusKm);
      kind = peak.r + moonMeanRadiusKm < peak.k ? EclipseKind.total : EclipseKind.partial;
    }
    return LunarEclipse(kind, peakJd, pen.$1, pen.$2, partial.$1, partial.$2);
  }
  throw StateError('No lunar eclipse found');
}

SolarEclipse nextSolarEclipse(double jdStart) {
  var t = jdStart;
  for (var i = 0; i < 20; i++) {
    final nm = moonPhaseAfter(0, t);
    t = nm + 10;
    if (_moonLatitude(nm).abs() > 1.8) continue;
    final peakJd = minimize((jd) => moonShadow(jd).r, nm - 0.25, nm + 0.25);
    final peak = moonShadow(peakJd);
    if (peak.r >= peak.p + earthEquatorialRadiusKm) continue;

    var kind = EclipseKind.partial;
    final o = shadowAxisOnEarth(peak);
    if (o != null) {
      // Central: total where the umbra reaches the ground, annular where it
      // falls short. Hybrid when that changes between the two ends of the
      // central track.
      bool hits(double jd) => shadowAxisOnEarth(moonShadow(jd)) != null;
      double edge(double inside, double outside) {
        for (var i = 0; i < 40; i++) {
          final mid = (inside + outside) / 2;
          if (hits(mid)) {
            inside = mid;
          } else {
            outside = mid;
          }
        }
        return inside;
      }

      bool totalAt(double jd) {
        final sh = moonShadow(jd);
        final p = shadowAxisOnEarth(sh);
        return p != null && umbraAtSurface(sh, p) > 0;
      }

      final atPeak = umbraAtSurface(peak, o) > 0;
      final first = totalAt(edge(peakJd, peakJd - 0.3));
      final last = totalAt(edge(peakJd, peakJd + 0.3));
      final hybrid = first != atPeak || last != atPeak;
      kind = EclipseKind.central | (hybrid ? EclipseKind.hybrid : (atPeak ? EclipseKind.total : EclipseKind.annular));
    } else {
      // The axis misses the Earth. The umbra (or antumbra) may still graze
      // the ground at the point nearest the axis.
      final (toAxis, radius) = _nearestToAxis(peak);
      final near = peak.target + toAxis * (radius / kmPerAu / toAxis.length);
      final k = umbraAtSurface(peak, near);
      if (peak.r - radius < k.abs()) {
        kind = EclipseKind.nonCentral | (k > 0 ? EclipseKind.total : EclipseKind.annular);
      } else {
        kind = EclipseKind.nonCentral | EclipseKind.partial;
      }
    }

    double g(double jd) {
      final s = moonShadow(jd);
      return s.r - (s.p + _nearestToAxis(s).$2);
    }

    final begin = _root(g, peakJd - 0.3, peakJd);
    final end = _root(g, peakJd, peakJd + 0.3);
    return SolarEclipse(kind, peakJd, begin, end);
  }
  throw StateError('No solar eclipse found');
}

/// How the Sun looks from a place at [jd].
LocalEclipse solarEclipseAt(double jd, double latitude, double longitude) {
  final time = AstroTime.jd(jd);
  final sun = topocentricOfDate(Body.sun, time, latitude, longitude);
  final moon = topocentricOfDate(Body.moon, time, latitude, longitude);
  final rs = angularRadius(Body.sun, sun.length), rm = angularRadius(Body.moon, moon.length);
  final sep = angleBetween(sun, moon);
  final h = altitudeOf(sun, time, latitude, longitude);
  final altitude = h + refractionAtTrue(h);
  if (sep >= rs + rm) return LocalEclipse(0, 0, 0, altitude);
  final kind = sep <= rm - rs ? EclipseKind.total : (sep <= rs - rm ? EclipseKind.annular : EclipseKind.partial);
  return LocalEclipse(kind, (rs + rm - sep) / (2 * rs), 0, altitude);
}

/// How the Moon looks from a place at [jd] during a lunar eclipse.
LocalEclipse lunarEclipseAt(double jd, double latitude, double longitude) {
  final time = AstroTime.jd(jd);
  final s = _earthShadowAt(jd);
  final moon = topocentricOfDate(Body.moon, time, latitude, longitude);
  final h = altitudeOf(moon, time, latitude, longitude);
  final altitude = h + refractionAtTrue(h);
  const rm = moonMeanRadiusKm;
  final umbral = (s.k + rm - s.r) / (2 * rm);
  final penumbral = (s.p + rm - s.r) / (2 * rm);
  final kind = s.r + rm < s.k
      ? EclipseKind.total
      : (s.r < s.k + rm ? EclipseKind.partial : (s.r < s.p + rm ? EclipseKind.penumbral : 0));
  return LocalEclipse(kind, math.max(0, umbral), math.max(0, penumbral), altitude);
}
