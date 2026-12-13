import 'constants.dart';
import 'engine/astro_engine.dart' as eng;
import 'engine/ayanamsa_engine.dart';
import 'engine/houses_engine.dart' as hs;
import 'settings.dart';

/// Planet positions, houses, rise/set and crossings, from Drishti's built-in
/// astronomy engine (lib/core/astro/engine).
///
/// All times are UT Julian days. Positions are apparent geocentric places
/// (light-time, aberration and nutation included) referred to the true
/// equinox of date; sidereal ones subtract the true ayanamsa.
class Ephemeris {
  Ephemeris._();

  static bool _ready = false;
  static bool get isReady => _ready;

  /// Nothing to load any more; kept so start-up code reads the same.
  static Future<void> init() async => _ready = true;

  /// Version of the engine, shown on the About page.
  static const version = '2.0';

  static double julianDay(DateTime utc) {
    final u = utc.toUtc();
    var y = u.year, m = u.month;
    final hours = u.hour + u.minute / 60 + (u.second + u.millisecond / 1000 + u.microsecond / 1e6) / 3600;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + u.day + b - 1524.5 + hours / 24;
  }

  static DateTime dateTimeFromJd(double jd) =>
      DateTime.fromMicrosecondsSinceEpoch(((jd - 2440587.5) * 86400e6).round(), isUtc: true);

  /// Day of the week at [jd]: 0 = Monday ... 6 = Sunday.
  static int dayOfWeek(double jd) => (jd + 0.5).floor() % 7;

  static const _j1900 = 2415020.0;

  // Fixed ayanamsas: value at an epoch (TT), moved by general precession.
  // The values include sub-arcsecond offsets that keep them identical to
  // earlier versions of the app.
  static final _fixed = <Ayanamsa, FixedAyanamsa>{
    Ayanamsa.faganBradley: const FixedAyanamsa(2433282.42346, 24.042044444 - 0.41 / 3600),
    Ayanamsa.lahiri: const FixedAyanamsa(2435553.5, 23.250182778 - 0.004658035 + 0.133 / 3600),
    Ayanamsa.raman: const FixedAyanamsa(_j1900, 360 - 338.98556 - 0.825 / 3600),
    Ayanamsa.kp: const FixedAyanamsa(_j1900, 360 - 337.636111 - 0.825 / 3600),
    Ayanamsa.yukteshwar: const FixedAyanamsa(_j1900, 360 - 338.917778 + 0.003 / 3600),
    Ayanamsa.jnBhasin: const FixedAyanamsa(_j1900, 360 - 338.634444 + 0.003 / 3600),
  };

  /// True ayanamsa (nutation included) at [jd].
  static double ayanamsa(double jd, Ayanamsa a) {
    final t = eng.AstroTime.jd(jd);
    return switch (a) {
      Ayanamsa.trueChitra => norm360(spica.apparentLongitude(t) - 180),
      Ayanamsa.trueRevati => norm360(zetaPiscium.apparentLongitude(t) - (359 + 50 / 60)),
      Ayanamsa.truePushya => norm360(deltaCancri.apparentLongitude(t) - 106),
      _ => _fixed[a]!.mean(t) + eng.earthTilt(t).dpsi / 3600,
    };
  }

  static eng.Body _body(Planet p) => switch (p) {
    Planet.sun => eng.Body.sun,
    Planet.moon => eng.Body.moon,
    Planet.mars => eng.Body.mars,
    Planet.mercury => eng.Body.mercury,
    Planet.jupiter => eng.Body.jupiter,
    Planet.venus => eng.Body.venus,
    Planet.saturn => eng.Body.saturn,
    Planet.uranus => eng.Body.uranus,
    Planet.neptune => eng.Body.neptune,
    Planet.pluto => eng.Body.pluto,
    Planet.rahu || Planet.ketu => throw ArgumentError('Nodes are not bodies'),
  };

  /// Tropical longitude, latitude and distance (AU) at [jd].
  static (double, double, double) _tropical(double jd, Planet planet, NodeType node) {
    final t = eng.AstroTime.jd(jd);
    if (planet == Planet.rahu || planet == Planet.ketu) {
      final mean = node == NodeType.mean ? eng.meanNodeLongitude(t) : eng.trueNodeLongitude(t);
      final lon = norm360(mean + eng.earthTilt(t).dpsi / 3600);
      return planet == Planet.ketu ? (norm360(lon + 180), 0.0, 0.0) : (lon, 0.0, 0.0);
    }
    return eng.eclipticOfDate(_body(planet), t);
  }

  static double _speedStep(Planet p) => switch (p) {
    Planet.moon => 0.01,
    Planet.rahu || Planet.ketu => 0.05,
    _ => 0.02,
  };

  /// Geocentric ecliptic position. Sidereal when [ayanamsa] is given.
  static BodyPosition position(double jd, Planet planet, {Ayanamsa? ayanamsa, NodeType node = NodeType.mean}) {
    double lonAt(double t) {
      final lon = _tropical(t, planet, node).$1;
      return ayanamsa == null ? lon : norm360(lon - Ephemeris.ayanamsa(t, ayanamsa));
    }

    final (lon0, lat, dist) = _tropical(jd, planet, node);
    final lon = ayanamsa == null ? lon0 : norm360(lon0 - Ephemeris.ayanamsa(jd, ayanamsa));
    final h = _speedStep(planet);
    final ahead = lonAt(jd + h), behind = lonAt(jd - h);
    final speed = (norm360(ahead - behind + 180) - 180) / (2 * h);
    return BodyPosition(longitude: lon, latitude: lat, distance: dist, speed: speed);
  }

  /// Apparent geocentric right ascension and declination of date, degrees.
  static (double, double) equatorial(double jd, Planet planet) {
    final t = eng.AstroTime.jd(jd);
    return eng.vectorToRaDec(eng.eqjToEqd(eng.geoVector(_body(planet), t), t));
  }

  /// True obliquity of the ecliptic at [jd], degrees.
  static double obliquity(double jd) => eng.earthTilt(eng.AstroTime.jd(jd)).tobl;

  static hs.HouseMethod _method(HouseSystem h) => switch (h) {
    HouseSystem.wholeSign => hs.HouseMethod.wholeSign,
    HouseSystem.placidus || HouseSystem.placidusKp => hs.HouseMethod.placidus,
    HouseSystem.koch => hs.HouseMethod.koch,
    HouseSystem.equal => hs.HouseMethod.equal,
    HouseSystem.porphyry => hs.HouseMethod.porphyry,
    HouseSystem.regiomontanus => hs.HouseMethod.regiomontanus,
    HouseSystem.campanus => hs.HouseMethod.campanus,
    HouseSystem.sripati => hs.HouseMethod.sripati,
  };

  /// House cusps (index 0 = 1st house) plus angles.
  static HouseData houses(double jd, double latitude, double longitude, HouseSystem system, {Ayanamsa? ayanamsa}) {
    final t = eng.AstroTime.jd(jd);
    final armc = norm360(eng.siderealDegrees(t) + longitude);
    return housesFromArmc(
      armc,
      latitude,
      eng.earthTilt(t).tobl,
      system,
      offset: ayanamsa == null ? 0 : Ephemeris.ayanamsa(jd, ayanamsa),
    );
  }

  /// Houses for a given sidereal angle [armc] (degrees) and obliquity [eps].
  /// [offset] (the ayanamsa) is subtracted for sidereal houses.
  static HouseData housesFromArmc(double armc, double latitude, double eps, HouseSystem system, {double offset = 0}) {
    final method = _method(system);
    final c = hs.housesFromArmc(armc, latitude, eps, method == hs.HouseMethod.wholeSign ? hs.HouseMethod.equal : method);
    final asc = norm360(c.ascendant - offset);
    final cusps = method == hs.HouseMethod.wholeSign
        ? [for (var i = 0; i < 12; i++) norm360((asc / 30).floor() * 30.0 + 30 * i)]
        : [for (final x in c.cusps) norm360(x - offset)];
    return HouseData(
      cusps: cusps,
      ascendant: asc,
      midheaven: norm360(c.midheaven - offset),
      armc: c.armc,
      vertex: norm360(c.vertex - offset),
    );
  }

  /// Next rise or set of [planet] after [jdStart] (UT). Null if it does not
  /// rise (or set) within a day and a half (polar day or night).
  static double? riseSet(double jdStart, Planet planet, double latitude, double longitude, {required bool rise}) =>
      eng.nextRiseSet(_body(planet), jdStart, latitude, longitude, rise: rise);

  /// Next time (UT) at or after [jdStart] when [planet] reaches [target].
  static double _crossing(Planet planet, double target, double jdStart, Ayanamsa? ayanamsa, double meanSpeed) {
    double lon(double jd) => position(jd, planet, ayanamsa: ayanamsa).longitude;
    var t = jdStart + norm360(target - lon(jdStart)) / meanSpeed;
    for (var i = 0; i < 30; i++) {
      final p = position(t, planet, ayanamsa: ayanamsa);
      final diff = norm360(target - p.longitude + 180) - 180;
      if (diff.abs() < 1e-9) break;
      t += diff / p.speed;
    }
    return t;
  }

  /// Next time (UT) the Sun reaches tropical/sidereal longitude [target].
  static double sunCrossing(double target, double jdStart, {Ayanamsa? ayanamsa}) =>
      _crossing(Planet.sun, target, jdStart, ayanamsa, 0.9856);

  /// Next time (UT) the Moon reaches longitude [target].
  static double moonCrossing(double target, double jdStart, {Ayanamsa? ayanamsa}) =>
      _crossing(Planet.moon, target, jdStart, ayanamsa, 13.176);
}

class BodyPosition {
  const BodyPosition({required this.longitude, required this.latitude, required this.distance, required this.speed});

  final double longitude;
  final double latitude;
  final double distance;

  /// Degrees per day; negative = retrograde.
  final double speed;

  bool get isRetrograde => speed < 0;
}

class HouseData {
  const HouseData({
    required this.cusps,
    required this.ascendant,
    required this.midheaven,
    required this.armc,
    required this.vertex,
  });

  final List<double> cusps;
  final double ascendant;
  final double midheaven;
  final double armc;
  final double vertex;
}
