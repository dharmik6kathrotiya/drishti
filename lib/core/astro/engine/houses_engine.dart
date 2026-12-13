// House cusps from the local sidereal angle (RAMC), latitude and obliquity.
//
// Most systems are found geometrically: each house circle is a great circle
// through the north and south points of the horizon, and its cusp is where
// that circle crosses the ecliptic on the eastern side. Placidus is found by
// iterating on semi-arcs. Above the polar circles Placidus and Koch are not
// defined, and Porphyry is used instead.

import 'dart:math' as math;

import 'astro_engine.dart' show Vec3, norm360;

const _deg = math.pi / 180;
const _rad = 180 / math.pi;

enum HouseMethod { placidus, koch, equal, wholeSign, porphyry, regiomontanus, campanus, sripati }

class Cusps {
  const Cusps(this.cusps, this.ascendant, this.midheaven, this.armc, this.vertex);

  /// Twelve cusps, index 0 = first house.
  final List<double> cusps;
  final double ascendant, midheaven, armc, vertex;
}

class _Frame {
  _Frame(double armc, double lat, double eps) {
    final t = armc * _deg, f = lat * _deg, e = eps * _deg;
    zenith = Vec3(math.cos(f) * math.cos(t), math.cos(f) * math.sin(t), math.sin(f));
    east = Vec3(-math.sin(t), math.cos(t), 0);
    north = Vec3(-math.sin(f) * math.cos(t), -math.sin(f) * math.sin(t), math.cos(f));
    eclPole = Vec3(0, -math.sin(e), math.cos(e));
    eclY = Vec3(0, math.cos(e), math.sin(e));
  }

  late final Vec3 zenith, east, north, eclPole, eclY;

  double longitude(Vec3 d) => norm360(_rad * math.atan2(d.dot(eclY), d.x));

  /// Where the great circle with [normal] meets the ecliptic, on the side
  /// that [side] points to.
  double crossing(Vec3 normal, Vec3 side) {
    final d = normal.cross(eclPole);
    return longitude(d.dot(side) >= 0 ? d : -d);
  }

  /// The two points where the house circle through the north and south
  /// points and [point] crosses the ecliptic.
  (double, double) circleThrough(Vec3 point) {
    final d = north.cross(point).cross(eclPole);
    return (longitude(d), longitude(-d));
  }

}

double _ascendant(double armc, double lat, double eps) {
  final f = _Frame(armc, lat, eps);
  return f.crossing(f.zenith, f.east);
}

double _midheaven(double armc, double eps) {
  final t = armc * _deg;
  return norm360(_rad * math.atan2(math.sin(t), math.cos(t) * math.cos(eps * _deg)));
}

/// Ecliptic longitude of the point with right ascension [ra].
double _lonFromRa(double ra, double eps) =>
    norm360(_rad * math.atan2(math.sin(ra * _deg), math.cos(ra * _deg) * math.cos(eps * _deg)));

double _arcForward(double from, double to) => norm360(to - from);

List<double> _porphyry(double asc, double mc) {
  final c = List<double>.filled(12, 0);
  final ic = norm360(mc + 180);
  final upper = _arcForward(mc, asc) / 3;
  final lower = _arcForward(asc, ic) / 3;
  c[9] = mc;
  c[10] = norm360(mc + upper);
  c[11] = norm360(mc + 2 * upper);
  c[0] = asc;
  c[1] = norm360(asc + lower);
  c[2] = norm360(asc + 2 * lower);
  for (var i = 3; i < 9; i++) {
    c[i] = norm360(c[(i + 6) % 12] + 180);
  }
  return c;
}

/// Placidus cusp: the ecliptic point whose right ascension is
/// [armc] + [fraction] x its own semi-arc (counted from the upper meridian
/// above the horizon, from the lower meridian below it), starting the search
/// [guess] degrees east of the meridian. Null if it does not exist.
double? _placidusCusp(double armc, double lat, double eps, double guess, double fraction, {required bool diurnal}) {
  final tf = math.tan(lat * _deg);
  var ra = armc + guess;
  for (var i = 0; i < 200; i++) {
    final lon = _lonFromRa(ra, eps);
    final dec = math.asin(math.sin(eps * _deg) * math.sin(lon * _deg));
    final x = -tf * math.tan(dec);
    if (x.abs() > 1) return null;
    final sa = _rad * math.acos(x); // diurnal semi-arc
    final next = diurnal ? armc + fraction * sa : armc + 180 - fraction * (180 - sa);
    if ((norm360(next - ra + 180) - 180).abs() < 1e-10) return _lonFromRa(next, eps);
    ra = next;
  }
  return _lonFromRa(ra, eps);
}

Cusps housesFromArmc(double armc, double lat, double eps, HouseMethod method) {
  final asc = _ascendant(armc, lat, eps);
  final mc = _midheaven(armc, eps);
  final frame = _Frame(armc, lat, eps);
  // Vertex: where the prime vertical meets the ecliptic in the west.
  final vertex = frame.crossing(frame.north, -frame.east);
  final polar = lat.abs() >= 90 - eps;

  // Inside the polar circles the ecliptic can culminate below the horizon.
  // Regiomontanus and Campanus then take the opposite point as the MC.
  final decMc = math.asin(math.sin(eps * _deg) * math.sin(mc * _deg)) * _rad;
  final mcBelow = polar && 90 - (lat - decMc).abs() < 0;
  final flipMc = mcBelow && (method == HouseMethod.regiomontanus || method == HouseMethod.campanus);
  final mcOut = flipMc ? norm360(mc + 180) : mc;

  // Of a house circle's two crossings, take the one inside its quadrant: from
  // the MC to the ascendant for houses 11 and 12, from the ascendant to the IC
  // for houses 2 and 3 (counted backwards when the MC was flipped).
  double inQuadrant((double, double) c, double from, double to) {
    bool inside(double x) =>
        flipMc ? norm360(from - x) <= norm360(from - to) : norm360(x - from) <= norm360(to - from);
    return inside(c.$1) || !inside(c.$2) ? c.$1 : c.$2;
  }

  double upper((double, double) c) => inQuadrant(c, mcOut, asc);
  double lower((double, double) c) => inQuadrant(c, asc, norm360(mcOut + 180));

  List<double> fromEastern(double c11, double c12, double c2, double c3) {
    final c = List<double>.filled(12, 0);
    c[0] = asc;
    c[1] = c2;
    c[2] = c3;
    c[9] = mcOut;
    c[10] = c11;
    c[11] = c12;
    for (var i = 3; i < 9; i++) {
      c[i] = norm360(c[(i + 6) % 12] + 180);
    }
    return c;
  }

  List<double> cusps;
  switch (method) {
    case HouseMethod.equal:
      cusps = [for (var i = 0; i < 12; i++) norm360(asc + 30 * i)];
    case HouseMethod.wholeSign:
      final start = (asc / 30).floor() * 30.0;
      cusps = [for (var i = 0; i < 12; i++) norm360(start + 30 * i)];
    case HouseMethod.porphyry:
      cusps = _porphyry(asc, mc);
    case HouseMethod.sripati:
      // Porphyry cusps are the house middles; the cusps lie halfway between.
      final p = _porphyry(asc, mc);
      cusps = [for (var i = 0; i < 12; i++) norm360(p[(i + 11) % 12] + _arcForward(p[(i + 11) % 12], p[i]) / 2)];
    case HouseMethod.regiomontanus:
      // Equal divisions of the celestial equator.
      Vec3 eq(double ra) => Vec3(math.cos(ra * _deg), math.sin(ra * _deg), 0);
      cusps = fromEastern(
        upper(frame.circleThrough(eq(armc + 30))),
        upper(frame.circleThrough(eq(armc + 60))),
        lower(frame.circleThrough(eq(armc + 120))),
        lower(frame.circleThrough(eq(armc + 150))),
      );
    case HouseMethod.campanus:
      // Equal divisions of the prime vertical.
      Vec3 pv(double a) => frame.east * math.cos(a * _deg) + frame.zenith * math.sin(a * _deg);
      cusps = fromEastern(
        upper(frame.circleThrough(pv(60))),
        upper(frame.circleThrough(pv(30))),
        lower(frame.circleThrough(pv(-30))),
        lower(frame.circleThrough(pv(-60))),
      );
    case HouseMethod.koch:
      if (polar) {
        cusps = _porphyry(asc, mc);
        break;
      }
      // Trisect the time the MC degree takes to rise to the meridian.
      final ad = _rad * math.asin((math.tan(lat * _deg) * math.tan(decMc * _deg)).clamp(-1.0, 1.0));
      final sa = 90 + ad;
      cusps = fromEastern(
        _ascendant(armc - 2 * sa / 3, lat, eps),
        _ascendant(armc - sa / 3, lat, eps),
        _ascendant(armc + sa / 3, lat, eps),
        _ascendant(armc + 2 * sa / 3, lat, eps),
      );
    case HouseMethod.placidus:
      final c11 = polar ? null : _placidusCusp(armc, lat, eps, 30, 1 / 3, diurnal: true);
      final c12 = polar ? null : _placidusCusp(armc, lat, eps, 60, 2 / 3, diurnal: true);
      final c2 = polar ? null : _placidusCusp(armc, lat, eps, 120, 2 / 3, diurnal: false);
      final c3 = polar ? null : _placidusCusp(armc, lat, eps, 150, 1 / 3, diurnal: false);
      cusps = c11 == null || c12 == null || c2 == null || c3 == null
          ? _porphyry(asc, mc)
          : fromEastern(c11, c12, c2, c3);
  }
  return Cusps(cusps, asc, mcOut, norm360(armc), vertex);
}
