// Drishti's astronomy engine.
//
// The time scales, precession, nutation, Moon theory, Pluto model, light-time
// and shadow geometry are ported from Astronomy Engine by Don Cross
// (https://github.com/cosinekitty/astronomy, MIT licence, see
// LICENSE-astronomy-engine.txt in this folder). Planet positions use the VSOP87B
// theory (Bretagnon & Francou 1988). Rise/set, eclipse contacts, nodes and the
// rest are Drishti's own code.
//
// Times passed in are Julian days in Universal Time. Angles are in degrees
// unless a name says otherwise.

import 'dart:math' as math;

import 'delta_t_data.dart';
import 'pluto_data.dart';
import 'vsop87_data.dart';

const _deg = math.pi / 180;
const _rad = 180 / math.pi;
const _pi2 = 2 * math.pi;
const _asec2rad = 4.848136811095359935899141e-6;
const _asec360 = 1296000.0;
const _arc = 3600 * 180 / math.pi; // arcseconds per radian

const kmPerAu = 1.4959787069098932e+8;
const _cAuDay = 173.1446326846693; // speed of light in AU/day
const sunRadiusKm = 695700.0;
const earthEquatorialRadiusKm = 6378.1366;
const _earthFlattening = 0.996647180302104;
const _earthFlattening2 = _earthFlattening * _earthFlattening;
const _earthEquatorialRadiusAu = earthEquatorialRadiusKm / kmPerAu;
const earthMeanRadiusKm = 6371.0;
const moonMeanRadiusKm = 1737.4;
const moonEquatorialRadiusKm = 1738.1;
const moonPolarRadiusKm = 1736.0;

const _sunGm = 0.2959122082855911e-03;
const _jupiterGm = 0.2825345909524226e-06;
const _saturnGm = 0.8459715185680659e-07;
const _uranusGm = 0.1292024916781969e-07;
const _neptuneGm = 0.1524358900784276e-07;

double norm360(double x) {
  final r = x % 360;
  return r < 0 ? r + 360 : r;
}

double _frac(double x) => x - x.floorToDouble();

// ---------------------------------------------------------------------------
// Time.

/// Delta T (TT - UT) in seconds at Julian day [jdUt].
double deltaTSeconds(double jdUt) {
  final year = 2000 + (jdUt - 2451544.5) / 365.2425;
  final i = year - deltaTFirstYear;
  final last = deltaTTable.length - 1;
  if (i >= 0 && i < last) {
    final k = i.floor();
    final f = i - k;
    return deltaTTable[k] + f * (deltaTTable[k + 1] - deltaTTable[k]);
  }
  // Outside the table: the long-term parabola of Morrison & Stephenson,
  // shifted to meet the table's end.
  double parabola(double y) {
    final u = (y - 1820) / 100;
    return -20 + 32 * u * u;
  }

  if (i < 0) return parabola(year) - parabola(deltaTFirstYear.toDouble()) + deltaTTable.first;
  final endYear = (deltaTFirstYear + last).toDouble();
  return parabola(year) - parabola(endYear) + deltaTTable.last;
}

/// A moment in both time scales, as days since J2000.0.
class AstroTime {
  AstroTime._(this.ut, this.tt);

  factory AstroTime.jd(double jdUt) {
    final ut = jdUt - 2451545.0;
    return AstroTime._(ut, ut + deltaTSeconds(jdUt) / 86400);
  }

  final double ut;
  final double tt;

  double get jd => ut + 2451545.0;
  AstroTime addDays(double days) => AstroTime.jd(jd + days);
}

// ---------------------------------------------------------------------------
// Vectors and rotations.

class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);
  Vec3 operator -() => Vec3(-x, -y, -z);
  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) => Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(x * x + y * y + z * z);
  Vec3 mean(Vec3 o) => Vec3((x + o.x) / 2, (y + o.y) / 2, (z + o.z) / 2);
}

/// Row-major 3x3 rotation, applied as in Astronomy Engine: out = r^T * v.
class _Rot {
  const _Rot(this.m);
  final List<List<double>> m;

  Vec3 apply(Vec3 v) => Vec3(
    m[0][0] * v.x + m[1][0] * v.y + m[2][0] * v.z,
    m[0][1] * v.x + m[1][1] * v.y + m[2][1] * v.z,
    m[0][2] * v.x + m[1][2] * v.y + m[2][2] * v.z,
  );
}

double angleBetween(Vec3 a, Vec3 b) {
  final r = a.dot(b) / (a.length * b.length);
  if (r <= -1) return 180;
  if (r >= 1) return 0;
  return _rad * math.acos(r);
}

// ---------------------------------------------------------------------------
// Earth orientation: nutation (IAU2000B), precession (IAU2006), sidereal time.

class EarthTilt {
  const EarthTilt(this.dpsi, this.deps, this.ee, this.mobl, this.tobl);

  /// Nutation in longitude and obliquity, arcseconds.
  final double dpsi, deps;

  /// Equation of the equinoxes, seconds of time.
  final double ee;

  /// Mean and true obliquity of the ecliptic, degrees.
  final double mobl, tobl;
}

double _meanObliq(double tt) {
  final t = tt / 36525;
  final asec =
      (((((-0.0000000434 * t - 0.000000576) * t + 0.00200340) * t - 0.0001831) * t - 46.836769) * t + 84381.406);
  return asec / 3600.0;
}

double? _tiltTt;
EarthTilt? _tilt;

EarthTilt earthTilt(AstroTime time) {
  if (_tiltTt == time.tt) return _tilt!;
  double mod(double x) => (x % _asec360) * _asec2rad;
  final t = time.tt / 36525;
  final elp = mod(1287104.79305 + t * 129596581.0481);
  final f = mod(335779.526232 + t * 1739527262.8478);
  final d = mod(1072260.70369 + t * 1602961601.2090);
  final om = mod(450160.398036 - t * 6962890.5431);

  var sarg = math.sin(om);
  var carg = math.cos(om);
  var dp = (-172064161.0 - 174666.0 * t) * sarg + 33386.0 * carg;
  var de = (92052331.0 + 9086.0 * t) * carg + 15377.0 * sarg;

  var arg = 2.0 * (f - d + om);
  sarg = math.sin(arg);
  carg = math.cos(arg);
  dp += (-13170906.0 - 1675.0 * t) * sarg - 13696.0 * carg;
  de += (5730336.0 - 3015.0 * t) * carg - 4587.0 * sarg;

  arg = 2.0 * (f + om);
  sarg = math.sin(arg);
  carg = math.cos(arg);
  dp += (-2276413.0 - 234.0 * t) * sarg + 2796.0 * carg;
  de += (978459.0 - 485.0 * t) * carg + 1374.0 * sarg;

  arg = 2.0 * om;
  sarg = math.sin(arg);
  carg = math.cos(arg);
  dp += (2074554.0 + 207.0 * t) * sarg - 698.0 * carg;
  de += (-897492.0 + 470.0 * t) * carg - 291.0 * sarg;

  sarg = math.sin(elp);
  carg = math.cos(elp);
  dp += (1475877.0 - 3633.0 * t) * sarg + 11817.0 * carg;
  de += (73871.0 - 184.0 * t) * carg - 1924.0 * sarg;

  final dpsi = -0.000135 + dp * 1.0e-7;
  final deps = 0.000388 + de * 1.0e-7;
  final mobl = _meanObliq(time.tt);
  _tiltTt = time.tt;
  return _tilt = EarthTilt(dpsi, deps, dpsi * math.cos(mobl * _deg) / 15, mobl, mobl + deps / 3600);
}

_Rot _precessionRot(double tt, {required bool from2000}) {
  final t = tt / 36525;
  var eps0 = 84381.406;
  var psia = (((((-0.0000000951 * t + 0.000132851) * t - 0.00114045) * t - 1.0790069) * t + 5038.481507) * t);
  var omegaa = (((((0.0000003337 * t - 0.000000467) * t - 0.00772503) * t + 0.0512623) * t - 0.025754) * t + eps0);
  var chia = (((((-0.0000000560 * t + 0.000170663) * t - 0.00121197) * t - 2.3814292) * t + 10.556403) * t);
  eps0 *= _asec2rad;
  psia *= _asec2rad;
  omegaa *= _asec2rad;
  chia *= _asec2rad;

  final sa = math.sin(eps0), ca = math.cos(eps0);
  final sb = math.sin(-psia), cb = math.cos(-psia);
  final sc = math.sin(-omegaa), cc = math.cos(-omegaa);
  final sd = math.sin(chia), cd = math.cos(chia);

  final xx = cd * cb - sb * sd * cc;
  final yx = cd * sb * ca + sd * cc * cb * ca - sa * sd * sc;
  final zx = cd * sb * sa + sd * cc * cb * sa + ca * sd * sc;
  final xy = -sd * cb - sb * cd * cc;
  final yy = -sd * sb * ca + cd * cc * cb * ca - sa * cd * sc;
  final zy = -sd * sb * sa + cd * cc * cb * sa + ca * cd * sc;
  final xz = sb * sc;
  final yz = -sc * cb * ca - sa * cc;
  final zz = -sc * cb * sa + cc * ca;

  return from2000
      ? _Rot([
          [xx, xy, xz],
          [yx, yy, yz],
          [zx, zy, zz],
        ])
      : _Rot([
          [xx, yx, zx],
          [xy, yy, zy],
          [xz, yz, zz],
        ]);
}

_Rot _nutationRot(AstroTime time, {required bool from2000}) {
  final tilt = earthTilt(time);
  final oblm = tilt.mobl * _deg, oblt = tilt.tobl * _deg, psi = tilt.dpsi * _asec2rad;
  final cobm = math.cos(oblm), sobm = math.sin(oblm);
  final cobt = math.cos(oblt), sobt = math.sin(oblt);
  final cpsi = math.cos(psi), spsi = math.sin(psi);

  final xx = cpsi;
  final yx = -spsi * cobm;
  final zx = -spsi * sobm;
  final xy = spsi * cobt;
  final yy = cpsi * cobm * cobt + sobm * sobt;
  final zy = cpsi * sobm * cobt - cobm * sobt;
  final xz = spsi * sobt;
  final yz = cpsi * cobm * sobt - sobm * cobt;
  final zz = cpsi * sobm * sobt + cobm * cobt;

  return from2000
      ? _Rot([
          [xx, xy, xz],
          [yx, yy, yz],
          [zx, zy, zz],
        ])
      : _Rot([
          [xx, yx, zx],
          [xy, yy, zy],
          [xz, yz, zz],
        ]);
}

/// J2000 mean equator (EQJ) to true equator and equinox of date (EQD).
Vec3 eqjToEqd(Vec3 v, AstroTime time) =>
    _nutationRot(time, from2000: true).apply(_precessionRot(time.tt, from2000: true).apply(v));

/// True equator of date (EQD) to J2000 mean equator (EQJ).
Vec3 eqdToEqj(Vec3 v, AstroTime time) =>
    _precessionRot(time.tt, from2000: false).apply(_nutationRot(time, from2000: false).apply(v));

double _era(AstroTime time) {
  final thet1 = 0.7790572732640 + 0.00273781191135448 * time.ut;
  final thet3 = time.ut % 1;
  final theta = 360 * ((thet1 + thet3) % 1);
  return theta < 0 ? theta + 360 : theta;
}

/// Greenwich apparent sidereal time, degrees.
double siderealDegrees(AstroTime time) {
  final t = time.tt / 36525;
  final eqeq = 15 * earthTilt(time).ee;
  final st =
      (eqeq +
      0.014506 +
      ((((-0.0000000368 * t - 0.000029956) * t - 0.00000044) * t + 1.3915817) * t + 4612.156534) * t);
  return norm360(st / 3600 + _era(time));
}

/// Converts an equator-of-date vector to true ecliptic of date (lon, lat, r).
(double, double, double) eqdToEcliptic(Vec3 v, AstroTime time) {
  final ob = earthTilt(time).tobl * _deg;
  final c = math.cos(ob), s = math.sin(ob);
  final ex = v.x;
  final ey = v.y * c + v.z * s;
  final ez = -v.y * s + v.z * c;
  final xy = math.sqrt(ex * ex + ey * ey);
  final lon = xy > 0 ? norm360(_rad * math.atan2(ey, ex)) : 0.0;
  return (lon, _rad * math.atan2(ez, xy), math.sqrt(xy * xy + ez * ez));
}

/// Right ascension (degrees) and declination of an equatorial vector.
(double, double) vectorToRaDec(Vec3 v) {
  final xy = math.sqrt(v.x * v.x + v.y * v.y);
  final ra = xy > 0 ? norm360(_rad * math.atan2(v.y, v.x)) : 0.0;
  return (ra, _rad * math.atan2(v.z, xy));
}

// ---------------------------------------------------------------------------
// VSOP87 planets.

const _daysPerMillennium = 365250.0;

double _vsopFormula(List<List<double>> formula, double t, bool clampAngle, double cutoff) {
  var tpower = 1.0;
  var coord = 0.0;
  for (final series in formula) {
    var sum = 0.0;
    for (var i = 0; i < series.length; i += 3) {
      if (series[i] < cutoff) break; // terms are sorted by amplitude
      sum += series[i] * math.cos(series[i + 1] + t * series[i + 2]);
    }
    var incr = tpower * sum;
    if (clampAngle) incr %= _pi2;
    coord += incr;
    tpower *= t;
  }
  return coord;
}

double _vsopDeriv(List<List<double>> formula, double t, double cutoff) {
  var tpower = 1.0, dpower = 0.0, deriv = 0.0;
  var s = 0;
  for (final series in formula) {
    var sinSum = 0.0, cosSum = 0.0;
    for (var i = 0; i < series.length; i += 3) {
      if (series[i] < cutoff) break;
      final angle = series[i + 1] + t * series[i + 2];
      sinSum += series[i] * series[i + 2] * math.sin(angle);
      if (s > 0) cosSum += series[i] * math.cos(angle);
    }
    deriv += (s * dpower * cosSum) - (tpower * sinSum);
    dpower = tpower;
    tpower *= t;
    s++;
  }
  return deriv;
}

/// VSOP87 J2000 ecliptic to J2000 mean equator.
Vec3 _vsopRotate(double x, double y, double z) => Vec3(
  x + 0.000000440360 * y - 0.000000190919 * z,
  -0.000000479966 * x + 0.917482137087 * y - 0.397776982902 * z,
  0.397776982902 * y + 0.917482137087 * z,
);

Vec3 _calcVsop(List<List<List<double>>> model, double tt, {double cutoff = 0}) {
  final t = tt / _daysPerMillennium;
  final lon = _vsopFormula(model[0], t, true, cutoff);
  final lat = _vsopFormula(model[1], t, false, cutoff);
  final rad = _vsopFormula(model[2], t, false, cutoff);
  final rc = rad * math.cos(lat);
  return _vsopRotate(rc * math.cos(lon), rc * math.sin(lon), rad * math.sin(lat));
}

class _State {
  _State(this.tt, this.r, this.v);
  final double tt;
  Vec3 r, v;
}

_State _calcVsopPosVel(List<List<List<double>>> model, double tt, {double cutoff = 0}) {
  final t = tt / _daysPerMillennium;
  final lon = _vsopFormula(model[0], t, true, cutoff);
  final lat = _vsopFormula(model[1], t, false, cutoff);
  final rad = _vsopFormula(model[2], t, false, cutoff);
  final dlon = _vsopDeriv(model[0], t, cutoff);
  final dlat = _vsopDeriv(model[1], t, cutoff);
  final drad = _vsopDeriv(model[2], t, cutoff);
  final cl = math.cos(lon), sl = math.sin(lon), cb = math.cos(lat), sb = math.sin(lat);
  final vx = drad * cb * cl - rad * sb * cl * dlat - rad * cb * sl * dlon;
  final vy = drad * cb * sl - rad * sb * sl * dlat + rad * cb * cl * dlon;
  final vz = drad * sb + rad * cb * dlat;
  final rc = rad * cb;
  return _State(
    tt,
    _vsopRotate(rc * cl, rc * sl, rad * sb),
    _vsopRotate(vx / _daysPerMillennium, vy / _daysPerMillennium, vz / _daysPerMillennium),
  );
}

// ---------------------------------------------------------------------------
// Pluto: numerical integration between tabulated states (Astronomy Engine).

const _plutoTimeStep = 29200.0;
const _plutoDt = 146.0;
const _plutoNSteps = 201;
// The giant planets only steer Pluto's integration, so small terms can go.
const _gravCutoff = 1e-6;

class _MajorBodies {
  _MajorBodies(double tt) {
    var r = const Vec3(0, 0, 0), v = const Vec3(0, 0, 0);
    _State adjust(List<List<List<double>>> model, double gm) {
      final p = _calcVsopPosVel(model, tt, cutoff: _gravCutoff);
      final shift = gm / (gm + _sunGm);
      r = r + p.r * shift;
      v = v + p.v * shift;
      return p;
    }

    jupiter = adjust(vsopJupiter, _jupiterGm);
    saturn = adjust(vsopSaturn, _saturnGm);
    uranus = adjust(vsopUranus, _uranusGm);
    neptune = adjust(vsopNeptune, _neptuneGm);
    for (final b in [jupiter, saturn, uranus, neptune]) {
      b.r = b.r - r;
      b.v = b.v - v;
    }
    sun = _State(tt, -r, -v);
  }

  late final _State jupiter, saturn, uranus, neptune, sun;

  static Vec3 _inc(Vec3 small, double gm, Vec3 major) {
    final d = major - small;
    final r2 = d.dot(d);
    return d * (gm / (r2 * math.sqrt(r2)));
  }

  Vec3 acceleration(Vec3 pos) =>
      _inc(pos, _sunGm, sun.r) +
      _inc(pos, _jupiterGm, jupiter.r) +
      _inc(pos, _saturnGm, saturn.r) +
      _inc(pos, _uranusGm, uranus.r) +
      _inc(pos, _neptuneGm, neptune.r);
}

class _Grav {
  _Grav(this.tt, this.r, this.v, this.a);
  final double tt;
  Vec3 r, v, a;
}

Vec3 _updatePosition(double dt, Vec3 r, Vec3 v, Vec3 a) =>
    Vec3(r.x + dt * (v.x + dt * a.x / 2), r.y + dt * (v.y + dt * a.y / 2), r.z + dt * (v.z + dt * a.z / 2));

(_MajorBodies, _Grav) _gravSim(double tt2, _Grav c1) {
  final dt = tt2 - c1.tt;
  final bary2 = _MajorBodies(tt2);
  final approx = _updatePosition(dt, c1.r, c1.v, c1.a);
  final meanAcc = bary2.acceleration(approx).mean(c1.a);
  final pos = _updatePosition(dt, c1.r, c1.v, meanAcc);
  final vel = c1.v + meanAcc * dt;
  return (bary2, _Grav(tt2, pos, vel, bary2.acceleration(pos)));
}

(_MajorBodies, _Grav) _gravFromState(List<double> e) {
  final bary = _MajorBodies(e[0]);
  final r = Vec3(e[1], e[2], e[3]) + bary.sun.r;
  final v = Vec3(e[4], e[5], e[6]) + bary.sun.v;
  return (bary, _Grav(e[0], r, v, bary.acceleration(r)));
}

final _plutoCache = <int, List<_Grav>>{};

int _clampIndex(double frac, int n) {
  final i = frac.floor();
  return i < 0 ? 0 : (i >= n ? n - 1 : i);
}

List<_Grav>? _plutoSegment(double tt) {
  final t0 = plutoStateTable.first[0];
  if (tt < t0 || tt > plutoStateTable.last[0]) return null;
  final index = _clampIndex((tt - t0) / _plutoTimeStep, plutoStateTable.length - 1);
  return _plutoCache.putIfAbsent(index, () {
    final seg = List<_Grav?>.filled(_plutoNSteps, null);
    seg[0] = _gravFromState(plutoStateTable[index]).$2;
    seg[_plutoNSteps - 1] = _gravFromState(plutoStateTable[index + 1]).$2;
    var stepTt = seg[0]!.tt;
    for (var i = 1; i < _plutoNSteps - 1; i++) {
      seg[i] = _gravSim(stepTt += _plutoDt, seg[i - 1]!).$2;
    }
    stepTt = seg[_plutoNSteps - 1]!.tt;
    final reverse = List<_Grav?>.filled(_plutoNSteps, null);
    reverse[_plutoNSteps - 1] = seg[_plutoNSteps - 1];
    for (var i = _plutoNSteps - 2; i > 0; i--) {
      reverse[i] = _gravSim(stepTt -= _plutoDt, reverse[i + 1]!).$2;
    }
    for (var i = _plutoNSteps - 2; i > 0; i--) {
      final ramp = i / (_plutoNSteps - 1);
      final s = seg[i]!, r = reverse[i]!;
      s.r = s.r * (1 - ramp) + r.r * ramp;
      s.v = s.v * (1 - ramp) + r.v * ramp;
      s.a = s.a * (1 - ramp) + r.a * ramp;
    }
    return seg.cast<_Grav>();
  });
}

/// Heliocentric J2000 equatorial position of Pluto.
Vec3 _helioPluto(double tt) {
  Vec3 r;
  _MajorBodies? bary;
  final seg = _plutoSegment(tt);
  if (seg == null) {
    final before = tt < plutoStateTable.first[0];
    var sim = _gravFromState(before ? plutoStateTable.first : plutoStateTable.last);
    final dt = before ? -_plutoDt : _plutoDt;
    final n = ((tt - sim.$2.tt) / dt).ceil();
    for (var i = 0; i < n; i++) {
      sim = _gravSim(i + 1 == n ? tt : sim.$2.tt + dt, sim.$2);
    }
    r = sim.$2.r;
    bary = sim.$1;
  } else {
    final left = _clampIndex((tt - seg[0].tt) / _plutoDt, _plutoNSteps - 1);
    final s1 = seg[left], s2 = seg[left + 1];
    final acc = s1.a.mean(s2.a);
    final ra = _updatePosition(tt - s1.tt, s1.r, s1.v, acc);
    final rb = _updatePosition(tt - s2.tt, s2.r, s2.v, acc);
    final ramp = (tt - s1.tt) / _plutoDt;
    r = ra * (1 - ramp) + rb * ramp;
  }
  bary ??= _MajorBodies(tt);
  return r - bary.sun.r;
}

// ---------------------------------------------------------------------------
// The Moon (Astronomy Engine's port of Montenbruck & Pfleger's series).

class _MoonPos {
  const _MoonPos(this.lon, this.lat, this.distAu);

  /// Geocentric ecliptic longitude and latitude, mean equinox of date, radians.
  final double lon, lat;
  final double distAu;
}

_MoonPos _calcMoon(double tt) {
  final t = tt / 36525;
  final t2 = t * t;
  double sine(double phi) => math.sin(_pi2 * phi);

  var dlam = 0.0, ds = 0.0, gam1c = 0.0, sinpi = 3422.7000;

  final s1 = sine(0.19833 + 0.05611 * t);
  final s2 = sine(0.27869 + 0.04508 * t);
  final s3 = sine(0.16827 - 0.36903 * t);
  final s4 = sine(0.34734 - 5.37261 * t);
  final s5 = sine(0.10498 - 5.37899 * t);
  final s6 = sine(0.42681 - 0.41855 * t);
  final s7 = sine(0.14943 - 5.37511 * t);
  final dl0 = 0.84 * s1 + 0.31 * s2 + 14.27 * s3 + 7.26 * s4 + 0.28 * s5 + 0.24 * s6;
  final dl = 2.94 * s1 + 0.31 * s2 + 14.27 * s3 + 9.34 * s4 + 1.12 * s5 + 0.83 * s6;
  final dls = -6.40 * s1 - 1.89 * s6;
  final df = 0.21 * s1 + 0.31 * s2 + 14.27 * s3 - 88.70 * s4 - 15.30 * s5 + 0.24 * s6 - 1.86 * s7;
  final dd = dl0 - dls;
  final dgam =
      (-3332E-9 * sine(0.59734 - 5.37261 * t) - 539E-9 * sine(0.35498 - 5.37899 * t) - 64E-9 * sine(0.39943 - 5.37511 * t));

  final l0 = _pi2 * _frac(0.60643382 + 1336.85522467 * t - 0.00000313 * t2) + dl0 / _arc;
  final l = _pi2 * _frac(0.37489701 + 1325.55240982 * t + 0.00002565 * t2) + dl / _arc;
  final ls = _pi2 * _frac(0.99312619 + 99.99735956 * t - 0.00000044 * t2) + dls / _arc;
  final f = _pi2 * _frac(0.25909118 + 1342.22782980 * t - 0.00000892 * t2) + df / _arc;
  final d = _pi2 * _frac(0.82736186 + 1236.85308708 * t - 0.00000397 * t2) + dd / _arc;

  // co[i][j+6], si[i][j+6]: cos/sin of j times argument i (i = 1..4).
  final co = List.generate(5, (_) => List<double>.filled(13, 0));
  final si = List.generate(5, (_) => List<double>.filled(13, 0));
  for (var i = 1; i <= 4; i++) {
    final (arg, max, fac) = switch (i) {
      1 => (l, 4, 1.000002208),
      2 => (ls, 3, 0.997504612 - 0.002495388 * t),
      3 => (f, 4, 1.000002708 + 139.978 * dgam),
      _ => (d, 6, 1.0),
    };
    co[i][6] = 1;
    si[i][6] = 0;
    co[i][7] = math.cos(arg) * fac;
    si[i][7] = math.sin(arg) * fac;
    for (var j = 2; j <= max; j++) {
      final c1 = co[i][j - 1 + 6], s1 = si[i][j - 1 + 6], c2 = co[i][7], s2 = si[i][7];
      co[i][j + 6] = c1 * c2 - s1 * s2;
      si[i][j + 6] = s1 * c2 + c1 * s2;
    }
    for (var j = 1; j <= max; j++) {
      co[i][-j + 6] = co[i][j + 6];
      si[i][-j + 6] = -si[i][j + 6];
    }
  }

  (double, double) term(int p, int q, int r, int s) {
    var x = 1.0, y = 0.0;
    final idx = [0, p, q, r, s];
    for (var k = 1; k <= 4; k++) {
      if (idx[k] != 0) {
        final c = co[k][idx[k] + 6], sn = si[k][idx[k] + 6];
        final nx = x * c - y * sn;
        final ny = y * c + x * sn;
        x = nx;
        y = ny;
      }
    }
    return (x, y);
  }

  for (final a in _moonSolarTerms) {
    final (x, y) = term(a[4].toInt(), a[5].toInt(), a[6].toInt(), a[7].toInt());
    dlam += a[0] * y;
    ds += a[1] * y;
    gam1c += a[2] * x;
    sinpi += a[3] * x;
  }

  var n = 0.0;
  for (final a in _moonNTerms) {
    n += a[0] * term(a[1].toInt(), a[2].toInt(), a[3].toInt(), a[4].toInt()).$2;
  }

  dlam +=
      0.82 * sine(0.7736 - 62.5512 * t) +
      0.31 * sine(0.0466 - 125.1025 * t) +
      0.35 * sine(0.5785 - 25.1042 * t) +
      0.66 * sine(0.4591 + 1335.8075 * t) +
      0.64 * sine(0.3130 - 91.5680 * t) +
      1.14 * sine(0.1480 + 1331.2898 * t) +
      0.21 * sine(0.5918 + 1056.5859 * t) +
      0.44 * sine(0.5784 + 1322.8595 * t) +
      0.24 * sine(0.2275 - 5.7374 * t) +
      0.28 * sine(0.2965 + 2.6929 * t) +
      0.33 * sine(0.3132 + 6.3368 * t);

  final s = f + ds / _arc;
  final latSeconds =
      (1.000002708 + 139.978 * dgam) * (18518.511 + 1.189 + gam1c) * math.sin(s) - 6.24 * math.sin(3 * s) + n;

  return _MoonPos(
    _pi2 * _frac((l0 + dlam / _arc) / _pi2),
    (math.pi / (180 * 3600)) * latSeconds,
    (_arc * _earthEquatorialRadiusAu) / (0.999953253 * sinpi),
  );
}

// coeffl, coeffs, coeffg, coeffp, p, q, r, s
const _moonSolarTerms = <List<double>>[
  [13.9020, 14.0600, -0.0010, 0.2607, 0, 0, 0, 4],
  [0.4030, -4.0100, 0.3940, 0.0023, 0, 0, 0, 3],
  [2369.9120, 2373.3600, 0.6010, 28.2333, 0, 0, 0, 2],
  [-125.1540, -112.7900, -0.7250, -0.9781, 0, 0, 0, 1],
  [1.9790, 6.9800, -0.4450, 0.0433, 1, 0, 0, 4],
  [191.9530, 192.7200, 0.0290, 3.0861, 1, 0, 0, 2],
  [-8.4660, -13.5100, 0.4550, -0.1093, 1, 0, 0, 1],
  [22639.5000, 22609.0700, 0.0790, 186.5398, 1, 0, 0, 0],
  [18.6090, 3.5900, -0.0940, 0.0118, 1, 0, 0, -1],
  [-4586.4650, -4578.1300, -0.0770, 34.3117, 1, 0, 0, -2],
  [3.2150, 5.4400, 0.1920, -0.0386, 1, 0, 0, -3],
  [-38.4280, -38.6400, 0.0010, 0.6008, 1, 0, 0, -4],
  [-0.3930, -1.4300, -0.0920, 0.0086, 1, 0, 0, -6],
  [-0.2890, -1.5900, 0.1230, -0.0053, 0, 1, 0, 4],
  [-24.4200, -25.1000, 0.0400, -0.3000, 0, 1, 0, 2],
  [18.0230, 17.9300, 0.0070, 0.1494, 0, 1, 0, 1],
  [-668.1460, -126.9800, -1.3020, -0.3997, 0, 1, 0, 0],
  [0.5600, 0.3200, -0.0010, -0.0037, 0, 1, 0, -1],
  [-165.1450, -165.0600, 0.0540, 1.9178, 0, 1, 0, -2],
  [-1.8770, -6.4600, -0.4160, 0.0339, 0, 1, 0, -4],
  [0.2130, 1.0200, -0.0740, 0.0054, 2, 0, 0, 4],
  [14.3870, 14.7800, -0.0170, 0.2833, 2, 0, 0, 2],
  [-0.5860, -1.2000, 0.0540, -0.0100, 2, 0, 0, 1],
  [769.0160, 767.9600, 0.1070, 10.1657, 2, 0, 0, 0],
  [1.7500, 2.0100, -0.0180, 0.0155, 2, 0, 0, -1],
  [-211.6560, -152.5300, 5.6790, -0.3039, 2, 0, 0, -2],
  [1.2250, 0.9100, -0.0300, -0.0088, 2, 0, 0, -3],
  [-30.7730, -34.0700, -0.3080, 0.3722, 2, 0, 0, -4],
  [-0.5700, -1.4000, -0.0740, 0.0109, 2, 0, 0, -6],
  [-2.9210, -11.7500, 0.7870, -0.0484, 1, 1, 0, 2],
  [1.2670, 1.5200, -0.0220, 0.0164, 1, 1, 0, 1],
  [-109.6730, -115.1800, 0.4610, -0.9490, 1, 1, 0, 0],
  [-205.9620, -182.3600, 2.0560, 1.4437, 1, 1, 0, -2],
  [0.2330, 0.3600, 0.0120, -0.0025, 1, 1, 0, -3],
  [-4.3910, -9.6600, -0.4710, 0.0673, 1, 1, 0, -4],
  [0.2830, 1.5300, -0.1110, 0.0060, 1, -1, 0, 4],
  [14.5770, 31.7000, -1.5400, 0.2302, 1, -1, 0, 2],
  [147.6870, 138.7600, 0.6790, 1.1528, 1, -1, 0, 0],
  [-1.0890, 0.5500, 0.0210, 0.0000, 1, -1, 0, -1],
  [28.4750, 23.5900, -0.4430, -0.2257, 1, -1, 0, -2],
  [-0.2760, -0.3800, -0.0060, -0.0036, 1, -1, 0, -3],
  [0.6360, 2.2700, 0.1460, -0.0102, 1, -1, 0, -4],
  [-0.1890, -1.6800, 0.1310, -0.0028, 0, 2, 0, 2],
  [-7.4860, -0.6600, -0.0370, -0.0086, 0, 2, 0, 0],
  [-8.0960, -16.3500, -0.7400, 0.0918, 0, 2, 0, -2],
  [-5.7410, -0.0400, 0.0000, -0.0009, 0, 0, 2, 2],
  [0.2550, 0.0000, 0.0000, 0.0000, 0, 0, 2, 1],
  [-411.6080, -0.2000, 0.0000, -0.0124, 0, 0, 2, 0],
  [0.5840, 0.8400, 0.0000, 0.0071, 0, 0, 2, -1],
  [-55.1730, -52.1400, 0.0000, -0.1052, 0, 0, 2, -2],
  [0.2540, 0.2500, 0.0000, -0.0017, 0, 0, 2, -3],
  [0.0250, -1.6700, 0.0000, 0.0031, 0, 0, 2, -4],
  [1.0600, 2.9600, -0.1660, 0.0243, 3, 0, 0, 2],
  [36.1240, 50.6400, -1.3000, 0.6215, 3, 0, 0, 0],
  [-13.1930, -16.4000, 0.2580, -0.1187, 3, 0, 0, -2],
  [-1.1870, -0.7400, 0.0420, 0.0074, 3, 0, 0, -4],
  [-0.2930, -0.3100, -0.0020, 0.0046, 3, 0, 0, -6],
  [-0.2900, -1.4500, 0.1160, -0.0051, 2, 1, 0, 2],
  [-7.6490, -10.5600, 0.2590, -0.1038, 2, 1, 0, 0],
  [-8.6270, -7.5900, 0.0780, -0.0192, 2, 1, 0, -2],
  [-2.7400, -2.5400, 0.0220, 0.0324, 2, 1, 0, -4],
  [1.1810, 3.3200, -0.2120, 0.0213, 2, -1, 0, 2],
  [9.7030, 11.6700, -0.1510, 0.1268, 2, -1, 0, 0],
  [-0.3520, -0.3700, 0.0010, -0.0028, 2, -1, 0, -1],
  [-2.4940, -1.1700, -0.0030, -0.0017, 2, -1, 0, -2],
  [0.3600, 0.2000, -0.0120, -0.0043, 2, -1, 0, -4],
  [-1.1670, -1.2500, 0.0080, -0.0106, 1, 2, 0, 0],
  [-7.4120, -6.1200, 0.1170, 0.0484, 1, 2, 0, -2],
  [-0.3110, -0.6500, -0.0320, 0.0044, 1, 2, 0, -4],
  [0.7570, 1.8200, -0.1050, 0.0112, 1, -2, 0, 2],
  [2.5800, 2.3200, 0.0270, 0.0196, 1, -2, 0, 0],
  [2.5330, 2.4000, -0.0140, -0.0212, 1, -2, 0, -2],
  [-0.3440, -0.5700, -0.0250, 0.0036, 0, 3, 0, -2],
  [-0.9920, -0.0200, 0.0000, 0.0000, 1, 0, 2, 2],
  [-45.0990, -0.0200, 0.0000, -0.0010, 1, 0, 2, 0],
  [-0.1790, -9.5200, 0.0000, -0.0833, 1, 0, 2, -2],
  [-0.3010, -0.3300, 0.0000, 0.0014, 1, 0, 2, -4],
  [-6.3820, -3.3700, 0.0000, -0.0481, 1, 0, -2, 2],
  [39.5280, 85.1300, 0.0000, -0.7136, 1, 0, -2, 0],
  [9.3660, 0.7100, 0.0000, -0.0112, 1, 0, -2, -2],
  [0.2020, 0.0200, 0.0000, 0.0000, 1, 0, -2, -4],
  [0.4150, 0.1000, 0.0000, 0.0013, 0, 1, 2, 0],
  [-2.1520, -2.2600, 0.0000, -0.0066, 0, 1, 2, -2],
  [-1.4400, -1.3000, 0.0000, 0.0014, 0, 1, -2, 2],
  [0.3840, -0.0400, 0.0000, 0.0000, 0, 1, -2, -2],
  [1.9380, 3.6000, -0.1450, 0.0401, 4, 0, 0, 0],
  [-0.9520, -1.5800, 0.0520, -0.0130, 4, 0, 0, -2],
  [-0.5510, -0.9400, 0.0320, -0.0097, 3, 1, 0, 0],
  [-0.4820, -0.5700, 0.0050, -0.0045, 3, 1, 0, -2],
  [0.6810, 0.9600, -0.0260, 0.0115, 3, -1, 0, 0],
  [-0.2970, -0.2700, 0.0020, -0.0009, 2, 2, 0, -2],
  [0.2540, 0.2100, -0.0030, 0.0000, 2, -2, 0, -2],
  [-0.2500, -0.2200, 0.0040, 0.0014, 1, 3, 0, -2],
  [-3.9960, 0.0000, 0.0000, 0.0004, 2, 0, 2, 0],
  [0.5570, -0.7500, 0.0000, -0.0090, 2, 0, 2, -2],
  [-0.4590, -0.3800, 0.0000, -0.0053, 2, 0, -2, 2],
  [-1.2980, 0.7400, 0.0000, 0.0004, 2, 0, -2, 0],
  [0.5380, 1.1400, 0.0000, -0.0141, 2, 0, -2, -2],
  [0.2630, 0.0200, 0.0000, 0.0000, 1, 1, 2, 0],
  [0.4260, 0.0700, 0.0000, -0.0006, 1, 1, -2, -2],
  [-0.3040, 0.0300, 0.0000, 0.0003, 1, -1, 2, 0],
  [-0.3720, -0.1900, 0.0000, -0.0027, 1, -1, -2, 2],
  [0.4180, 0.0000, 0.0000, 0.0000, 0, 0, 4, 0],
  [-0.3300, -0.0400, 0.0000, 0.0000, 3, 0, 2, 0],
];

// coeffn, p, q, r, s
const _moonNTerms = <List<double>>[
  [-526.069, 0, 0, 1, -2],
  [-3.352, 0, 0, 1, -4],
  [44.297, 1, 0, 1, -2],
  [-6.000, 1, 0, 1, -4],
  [20.599, -1, 0, 1, 0],
  [-30.598, -1, 0, 1, -2],
  [-24.649, -2, 0, 1, 0],
  [-2.000, -2, 0, 1, -2],
  [-22.571, 0, 1, 1, -2],
  [10.985, 0, -1, 1, -2],
];

/// Geocentric Moon, J2000 mean equator (EQJ), AU, geometric.
Vec3 geoMoon(AstroTime time) {
  final m = _calcMoon(time.tt);
  final dc = m.distAu * math.cos(m.lat);
  final ecl = Vec3(dc * math.cos(m.lon), dc * math.sin(m.lon), m.distAu * math.sin(m.lat));
  // Mean ecliptic of date -> mean equator of date -> J2000.
  final ob = _meanObliq(time.tt) * _deg;
  final c = math.cos(ob), s = math.sin(ob);
  final eqm = Vec3(ecl.x, ecl.y * c - ecl.z * s, ecl.y * s + ecl.z * c);
  return _precessionRot(time.tt, from2000: false).apply(eqm);
}

// ---------------------------------------------------------------------------
// Bodies.

enum Body { sun, moon, mercury, venus, earth, mars, jupiter, saturn, uranus, neptune, pluto }

List<List<List<double>>>? _model(Body b) => switch (b) {
  Body.mercury => vsopMercury,
  Body.venus => vsopVenus,
  Body.earth => vsopEarth,
  Body.mars => vsopMars,
  Body.jupiter => vsopJupiter,
  Body.saturn => vsopSaturn,
  Body.uranus => vsopUranus,
  Body.neptune => vsopNeptune,
  _ => null,
};

/// Heliocentric J2000 equatorial position at terrestrial time [tt].
Vec3 helioVector(Body body, double tt) {
  final m = _model(body);
  if (m != null) return _calcVsop(m, tt);
  return switch (body) {
    Body.sun => const Vec3(0, 0, 0),
    Body.pluto => _helioPluto(tt),
    Body.moon => _calcVsop(vsopEarth, tt) + geoMoon(AstroTime._(tt, tt)),
    _ => throw ArgumentError(body),
  };
}

/// Apparent geocentric J2000 equatorial vector (light-time and aberration).
Vec3 geoVector(Body body, AstroTime time) {
  switch (body) {
    case Body.earth:
      return const Vec3(0, 0, 0);
    case Body.moon:
      // The Moon travels with the Earth, so its apparent place is simply its
      // geometric place one light-time earlier.
      final m = geoMoon(time);
      return geoMoon(AstroTime._(time.ut, time.tt - m.length / _cAuDay));
    case Body.sun:
      return -_calcVsop(vsopEarth, time.tt - 1 / _cAuDay);
    default:
      var ltt = time.tt;
      for (var iter = 0; iter < 10; iter++) {
        final pos = helioVector(body, ltt) - _calcVsop(vsopEarth, ltt);
        final ltt2 = time.tt - pos.length / _cAuDay;
        if ((ltt2 - ltt).abs() < 1e-9) return pos;
        ltt = ltt2;
      }
      return helioVector(body, ltt) - _calcVsop(vsopEarth, ltt);
  }
}

/// Apparent geocentric ecliptic longitude, latitude and distance (AU),
/// referred to the true equinox and ecliptic of date.
(double, double, double) eclipticOfDate(Body body, AstroTime time) =>
    eqdToEcliptic(eqjToEqd(geoVector(body, time), time), time);

// ---------------------------------------------------------------------------
// Lunar nodes.

/// Mean node (Meeus, Astronomical Algorithms 47.7), mean equinox of date.
double meanNodeLongitude(AstroTime time) {
  final t = time.tt / 36525;
  return norm360(125.0445479 - 1934.1362891 * t + 0.0020754 * t * t + t * t * t / 467441 - t * t * t * t / 60616000);
}

/// Osculating ("true") node: where the plane of the Moon's instantaneous
/// geocentric orbit crosses the ecliptic of date.
double trueNodeLongitude(AstroTime time) {
  // Moon position and velocity in the mean ecliptic of date.
  Vec3 ecl(double tt) {
    final m = _calcMoon(tt);
    final dc = m.distAu * math.cos(m.lat);
    return Vec3(dc * math.cos(m.lon), dc * math.sin(m.lon), m.distAu * math.sin(m.lat));
  }

  const h = 0.01;
  final r = ecl(time.tt);
  final v = (ecl(time.tt + h) - ecl(time.tt - h)) * (1 / (2 * h));
  final n = r.cross(v); // orbit normal
  return norm360(_rad * math.atan2(n.x, -n.y));
}

// ---------------------------------------------------------------------------
// Observer on the Earth.

/// Observer position in the true equator of date frame, AU.
Vec3 observerOfDate(AstroTime time, double latitude, double longitude, {double heightM = 0}) {
  final phi = latitude * _deg;
  final sinphi = math.sin(phi), cosphi = math.cos(phi);
  final c = 1 / math.sqrt(cosphi * cosphi + _earthFlattening * _earthFlattening * sinphi * sinphi);
  final s = _earthFlattening2 * c;
  final htKm = heightM / 1000;
  final ach = earthEquatorialRadiusKm * c + htKm;
  final ash = earthEquatorialRadiusKm * s + htKm;
  final st = (siderealDegrees(time) + longitude) * _deg;
  return Vec3(
    ach * cosphi * math.cos(st) / kmPerAu,
    ach * cosphi * math.sin(st) / kmPerAu,
    ash * sinphi / kmPerAu,
  );
}

/// Topocentric apparent position of [body] in the true equator of date, AU.
Vec3 topocentricOfDate(Body body, AstroTime time, double latitude, double longitude) =>
    eqjToEqd(geoVector(body, time), time) - observerOfDate(time, latitude, longitude);

/// Geometric (unrefracted) altitude of an equator-of-date vector, degrees.
double altitudeOf(Vec3 eqd, AstroTime time, double latitude, double longitude) {
  final (ra, dec) = vectorToRaDec(eqd);
  final ha = (siderealDegrees(time) + longitude - ra) * _deg;
  final lat = latitude * _deg;
  final s = math.sin(lat) * math.sin(dec * _deg) + math.cos(lat) * math.cos(dec * _deg) * math.cos(ha);
  return _rad * math.asin(s.clamp(-1.0, 1.0));
}

/// Atmospheric refraction (degrees) for an object at true altitude [h]:
/// Saemundsson's formula, scaled from its 1010 hPa / 10 C to [pressure] and
/// [tempC]. The final 0.996 matches the horizon refraction (about 33.8') the
/// app has always used for rise and set times.
double refractionAtTrue(double h, {double pressure = 1013.25, double tempC = 15}) {
  if (h < -5) return 0;
  final r = 1.02 / math.tan((h + 10.3 / (h + 5.11)) * _deg) / 60;
  return math.max(0.0, r * (pressure / 1010) * (283 / (273 + tempC)) * 0.996);
}

// ---------------------------------------------------------------------------
// Root finding.

/// Finds a root of [f] between [a] and [b] (f(a) and f(b) of opposite sign)
/// to [tol] days.
double bisectRoot(double Function(double) f, double a, double b, {double tol = 1e-7}) {
  var fa = f(a);
  var lo = a, hi = b;
  for (var i = 0; i < 80 && hi - lo > tol; i++) {
    final mid = (lo + hi) / 2;
    final fm = f(mid);
    if ((fm < 0) == (fa < 0)) {
      lo = mid;
      fa = fm;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2;
}

/// Golden-section search for the minimum of [f] in [a, b].
double minimize(double Function(double) f, double a, double b, {double tol = 1e-7}) {
  const g = 0.6180339887498949;
  var c = b - g * (b - a), d = a + g * (b - a);
  var fc = f(c), fd = f(d);
  while (b - a > tol) {
    if (fc < fd) {
      b = d;
      d = c;
      fd = fc;
      c = b - g * (b - a);
      fc = f(c);
    } else {
      a = c;
      c = d;
      fc = fd;
      d = a + g * (b - a);
      fd = f(d);
    }
  }
  return (a + b) / 2;
}

// ---------------------------------------------------------------------------
// Eclipse geometry.

class Shadow {
  const Shadow(this.jd, this.u, this.r, this.k, this.p, this.target, this.dir);
  final double jd;

  /// Distance along the shadow axis, in units of the body-to-Sun distance.
  final double u;

  /// Distance of the target from the shadow axis, km.
  final double r;

  /// Umbra and penumbra radius at the target's distance, km.
  final double k, p;
  final Vec3 target, dir;
}

Shadow _calcShadow(double bodyRadiusKm, double jd, Vec3 target, Vec3 dir) {
  final u = dir.dot(target) / dir.dot(dir);
  final d = dir * u - target;
  final r = kmPerAu * d.length;
  final k = sunRadiusKm - (1.0 + u) * (sunRadiusKm - bodyRadiusKm);
  final p = -sunRadiusKm + (1.0 + u) * (sunRadiusKm + bodyRadiusKm);
  return Shadow(jd, u, r, k, p, target, dir);
}

/// The Earth's shadow at the Moon. [earthRadiusKm] includes the usual
/// enlargement for the atmosphere.
Shadow earthShadow(double jd, {required double earthRadiusKm}) {
  final time = AstroTime.jd(jd);
  final s = geoVector(Body.sun, time);
  final m = geoMoon(time);
  return _calcShadow(earthRadiusKm, jd, m, -s);
}

/// The Moon's shadow at the Earth's centre.
Shadow moonShadow(double jd) {
  final time = AstroTime.jd(jd);
  final s = geoVector(Body.sun, time);
  final m = geoMoon(time);
  return _calcShadow(moonMeanRadiusKm, jd, -m, m - s);
}

/// Area of the first disc covered by the second, as a fraction.
double discObscuration(double a, double b, double c) {
  if (c >= a + b) return 0;
  if (c <= (a - b).abs()) return a <= b ? 1 : (b * b) / (a * a);
  final x = (a * a - b * b + c * c) / (2 * c);
  final y = math.sqrt(math.max(0, a * a - x * x));
  final lens1 = a * a * math.acos((x / a).clamp(-1.0, 1.0)) - x * y;
  final lens2 = b * b * math.acos(((c - x) / b).clamp(-1.0, 1.0)) - (c - x) * y;
  return (lens1 + lens2) / (math.pi * a * a);
}

/// Where the Moon's shadow axis meets the Earth's surface at [jd], as a
/// vector from the Moon (J2000, AU), or null when the axis misses the Earth.
Vec3? shadowAxisOnEarth(Shadow shadow) {
  final time = AstroTime.jd(shadow.jd);
  final v0 = eqjToEqd(shadow.dir, time);
  final e0 = eqjToEqd(shadow.target, time);
  final v = Vec3(v0.x * kmPerAu, v0.y * kmPerAu, v0.z * kmPerAu / _earthFlattening);
  final e = Vec3(e0.x * kmPerAu, e0.y * kmPerAu, e0.z * kmPerAu / _earthFlattening);
  const rr = earthEquatorialRadiusKm;
  final a = v.dot(v);
  final b = -2.0 * v.dot(e);
  final c = e.dot(e) - rr * rr;
  final radic = b * b - 4 * a * c;
  if (radic <= 0) return null;
  final u = (-b - math.sqrt(radic)) / (2 * a);
  final px = u * v.x - e.x, py = u * v.y - e.y, pz = (u * v.z - e.z) * _earthFlattening;
  final o = eqdToEqj(Vec3(px / kmPerAu, py / kmPerAu, pz / kmPerAu), time);
  return o + shadow.target;
}

/// Umbra radius (km) at the surface point [o] (vector from the Moon): positive
/// means the Moon covers the Sun there (total), negative means annular.
double umbraAtSurface(Shadow shadow, Vec3 o) => _calcShadow(moonPolarRadiusKm, shadow.jd, o, shadow.dir).k;

// ---------------------------------------------------------------------------
// Rising and setting.

/// Apparent angular radius of [body] seen from [distanceAu], degrees.
double angularRadius(Body body, double distanceAu) {
  final km = body == Body.moon ? moonMeanRadiusKm : sunRadiusKm;
  return _rad * math.asin(km / (distanceAu * kmPerAu));
}

/// Apparent altitude of the upper limb of [body] (refraction included).
double upperLimbAltitude(Body body, double jd, double latitude, double longitude) {
  final time = AstroTime.jd(jd);
  final v = topocentricOfDate(body, time, latitude, longitude);
  final h = altitudeOf(v, time, latitude, longitude) + angularRadius(body, v.length);
  return h + refractionAtTrue(h);
}

/// Next time after [jdStart] when the upper limb of [body] rises (or sets)
/// on the sea horizon at the place, or null if it does not within
/// [maxDays] (polar day or night).
double? nextRiseSet(Body body, double jdStart, double latitude, double longitude, {required bool rise, double maxDays = 1.5}) {
  double f(double jd) => upperLimbAltitude(body, jd, latitude, longitude);
  final step = body == Body.moon ? 1 / 48 : 1 / 24;
  var t0 = jdStart;
  var f0 = f(t0);
  for (var t1 = jdStart + step; t1 <= jdStart + maxDays + 1e-9; t1 += step) {
    final f1 = f(t1);
    if (rise ? (f0 < 0 && f1 >= 0) : (f0 >= 0 && f1 < 0)) return bisectRoot(f, t0, t1, tol: 1e-6);
    t0 = t1;
    f0 = f1;
  }
  return null;
}
