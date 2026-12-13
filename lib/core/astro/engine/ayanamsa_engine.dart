// Ayanamsa: the angle between the tropical zero point (the vernal equinox)
// and the sidereal zero point.
//
// Two kinds are used:
// * Fixed ayanamsas are defined by their value on one date; on other dates
//   they move with the general precession in longitude (IAU 2006, Capitaine
//   et al. 2003).
// * "True" ayanamsas keep one star at a fixed sidereal longitude, so they
//   follow that star's apparent place (proper motion, aberration, precession
//   and nutation included).

import 'dart:math' as math;

import 'astro_engine.dart';
import 'vsop87_data.dart';

const _deg = math.pi / 180;

/// General precession in longitude since J2000.0, arcseconds.
double generalPrecession(double tt) {
  final t = tt / 36525;
  return ((((-0.0000000383 * t - 0.000023857) * t + 0.00007964) * t + 1.1054348) * t + 5028.796195) * t;
}

/// A fixed ayanamsa worth [degreesAtEpoch] at Julian day [epochJd] (TT).
class FixedAyanamsa {
  const FixedAyanamsa(this.epochJd, this.degreesAtEpoch);
  final double epochJd;
  final double degreesAtEpoch;

  /// Mean value (no nutation) at [time].
  double mean(AstroTime time) =>
      degreesAtEpoch + (generalPrecession(time.tt) - generalPrecession(epochJd - 2451545.0)) / 3600;
}

/// A star from the Hipparcos catalogue (ICRS, epoch J2000).
class CatalogStar {
  const CatalogStar({
    required this.raHours,
    required this.decDegrees,
    required this.pmRaMas,
    required this.pmDecMas,
    required this.radialKmS,
    required this.parallaxMas,
  });

  final double raHours, decDegrees;

  /// Proper motion in mas/year (right ascension already times cos(dec)).
  final double pmRaMas, pmDecMas;
  final double radialKmS;
  final double parallaxMas;

  /// Apparent geocentric ecliptic longitude of date, degrees.
  double apparentLongitude(AstroTime time) {
    final ra = raHours * 15 * _deg, dec = decDegrees * _deg;
    final distAu = 1000 / parallaxMas * 206264.80624709636;
    final u = Vec3(math.cos(dec) * math.cos(ra), math.cos(dec) * math.sin(ra), math.sin(dec));
    // Unit vectors towards increasing RA and Dec.
    final e = Vec3(-math.sin(ra), math.cos(ra), 0);
    final n = Vec3(-math.sin(dec) * math.cos(ra), -math.sin(dec) * math.sin(ra), math.cos(dec));
    const masToRad = math.pi / (180 * 3600 * 1000);
    const kmsToAuPerYear = 365.25 * 86400 / 1.4959787069098932e+8;
    final years = time.tt / 365.25;
    final velocity =
        e * (pmRaMas * masToRad * distAu) + n * (pmDecMas * masToRad * distAu) + u * (radialKmS * kmsToAuPerYear);
    var p = u * distAu + velocity * years;
    p = p * (1 / p.length);
    // Annual aberration from the Earth's velocity.
    final earthVelocity = _earthVelocity(time.tt);
    const cAuDay = 173.1446326846693;
    p = p + earthVelocity * (1 / cAuDay);
    return eqdToEcliptic(eqjToEqd(p, time), time).$1;
  }
}

Vec3 _earthVelocity(double tt) {
  // Numerical derivative of the VSOP87 Earth, J2000 equatorial, AU/day.
  Vec3 at(double t) {
    final tm = t / 365250.0;
    double series(List<List<double>> f, {bool angle = false}) {
      var tp = 1.0, sum = 0.0;
      for (final s in f) {
        var x = 0.0;
        for (var i = 0; i < s.length; i += 3) {
          if (s[i] < 1e-6) break;
          x += s[i] * math.cos(s[i + 1] + tm * s[i + 2]);
        }
        sum += tp * x;
        tp *= tm;
      }
      return sum;
    }

    final lon = series(vsopEarth[0]), lat = series(vsopEarth[1]), r = series(vsopEarth[2]);
    final rc = r * math.cos(lat);
    final x = rc * math.cos(lon), y = rc * math.sin(lon), z = r * math.sin(lat);
    return Vec3(
      x + 0.000000440360 * y - 0.000000190919 * z,
      -0.000000479966 * x + 0.917482137087 * y - 0.397776982902 * z,
      0.397776982902 * y + 0.917482137087 * z,
    );
  }

  const h = 0.05;
  return (at(tt + h) - at(tt - h)) * (1 / (2 * h));
}

/// Spica (alpha Virginis), the star of Chitra.
const spica = CatalogStar(
  raHours: 13 + 25 / 60 + 11.57937 / 3600,
  decDegrees: -(11 + 9 / 60 + 40.7501 / 3600),
  pmRaMas: -42.35,
  pmDecMas: -30.67,
  radialKmS: 1,
  parallaxMas: 13.06,
);

/// Zeta Piscium, the star of Revati.
const zetaPiscium = CatalogStar(
  raHours: 1 + 13 / 60 + 43.88735 / 3600,
  decDegrees: 7 + 34 / 60 + 31.2745 / 3600,
  pmRaMas: 145,
  pmDecMas: -55.69,
  radialKmS: 15,
  parallaxMas: 18.76,
);

/// Delta Cancri (Asellus Australis), the star of Pushya.
const deltaCancri = CatalogStar(
  raHours: 8 + 44 / 60 + 41.09921 / 3600,
  decDegrees: 18 + 9 / 60 + 15.5034 / 3600,
  pmRaMas: -17.67,
  pmDecMas: -229.26,
  radialKmS: 17.14,
  parallaxMas: 24.98,
);
