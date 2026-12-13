// Checks Drishti's astronomy engine against reference values from an
// independent ephemeris (see test/fixtures/engine_reference.json).
import 'dart:convert';
import 'dart:io';

import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/engine/eclipse_engine.dart';
import 'package:drishti/core/astro/ephemeris.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

/// Signed difference a - b in arcseconds, wrapped to +-180 degrees.
double arcsec(double a, double b) => ((a - b + 540) % 360 - 180) * 3600;

List<double> nums(Object? x) => (x as List).map((v) => (v as num).toDouble()).toList();

void main() {
  final ref = jsonDecode(File('test/fixtures/engine_reference.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(setUpEphemeris);

  void checkPositions(String key, Map<Planet, double> limits) {
    for (final m in (ref[key] as List).cast<Map<String, dynamic>>()) {
      final jd = (m['jd'] as num).toDouble();
      for (final e in limits.entries) {
        final r = nums(m[e.key.name]);
        final p = Ephemeris.position(jd, e.key);
        expect(arcsec(p.longitude, r[0]).abs(), lessThan(e.value), reason: '${e.key.name} longitude at $jd');
        expect(arcsec(p.latitude, r[1]).abs(), lessThan(e.value), reason: '${e.key.name} latitude at $jd');
      }
      final t = nums(m['trueNode']);
      expect(arcsec(Ephemeris.position(jd, Planet.rahu, node: NodeType.trueNode).longitude, t[0]).abs(), lessThan(40));
    }
  }

  test('planet positions 1900-2100 are within a few arcseconds', () {
    checkPositions('positionsNear', {
      Planet.sun: 2,
      Planet.moon: 6,
      Planet.mercury: 2,
      Planet.venus: 2,
      Planet.mars: 3,
      Planet.jupiter: 2,
      Planet.saturn: 3,
      Planet.uranus: 4,
      Planet.neptune: 4,
      Planet.pluto: 12,
      Planet.rahu: 1,
    });
  });

  test('planet positions 1800-2400 stay within half an arcminute', () {
    checkPositions('positionsFar', {
      Planet.sun: 2,
      Planet.moon: 30,
      Planet.mercury: 2,
      Planet.venus: 2,
      Planet.mars: 6,
      Planet.jupiter: 2,
      Planet.saturn: 3,
      Planet.uranus: 6,
      Planet.neptune: 8,
      Planet.pluto: 60,
      Planet.rahu: 2,
    });
  });

  test('ayanamsas and sidereal positions', () {
    for (final m in [...ref['positionsNear'] as List, ...ref['positionsFar'] as List].cast<Map<String, dynamic>>()) {
      final jd = (m['jd'] as num).toDouble();
      final aya = m['aya'] as Map<String, dynamic>;
      for (final a in Ayanamsa.values) {
        final limit = a.name.startsWith('true') ? 4.0 : 0.6;
        expect(arcsec(Ephemeris.ayanamsa(jd, a), (aya[a.name] as num).toDouble()).abs(), lessThan(limit), reason: a.name);
      }
      final moon = Ephemeris.position(jd, Planet.moon, ayanamsa: Ayanamsa.lahiri).longitude;
      expect(arcsec(moon, (m['moonLahiri'] as num).toDouble()).abs(), lessThan(30));
    }
  });

  test('house cusps in every system, including polar latitudes', () {
    for (final m in (ref['houses'] as List).cast<Map<String, dynamic>>()) {
      final jd = (m['jd'] as num).toDouble(), lat = (m['lat'] as num).toDouble(), lon = (m['lon'] as num).toDouble();
      for (final system in HouseSystem.values) {
        final r = nums(m[system.name]);
        final h = Ephemeris.houses(jd, lat, lon, system);
        for (var i = 0; i < 12; i++) {
          expect(arcsec(h.cusps[i], r[i]).abs(), lessThan(10), reason: '${system.name} cusp ${i + 1} at lat $lat');
        }
        expect(arcsec(h.ascendant, r[12]).abs(), lessThan(10));
        expect(arcsec(h.midheaven, r[13]).abs(), lessThan(10));
        expect(arcsec(h.vertex, r[15]).abs(), lessThan(15));
      }
      final s = nums(m['placidusLahiri']);
      final h = Ephemeris.houses(jd, lat, lon, HouseSystem.placidus, ayanamsa: Ayanamsa.lahiri);
      expect(arcsec(h.cusps[0], s[0]).abs(), lessThan(10));
    }
  });

  test('sunrise, sunset, moonrise and moonset within a few seconds', () {
    for (final m in (ref['riseSet'] as List).cast<Map<String, dynamic>>()) {
      final jd = (m['jd'] as num).toDouble(), lat = (m['lat'] as num).toDouble(), lon = (m['lon'] as num).toDouble();
      for (final (key, planet, rise) in [
        ('sunRise', Planet.sun, true),
        ('sunSet', Planet.sun, false),
        ('moonRise', Planet.moon, true),
        ('moonSet', Planet.moon, false),
      ]) {
        final r = (m[key] as num?)?.toDouble();
        final mine = Ephemeris.riseSet(jd, planet, lat, lon, rise: rise);
        expect(mine == null, r == null, reason: key);
        if (r != null) expect((mine! - r).abs() * 86400, lessThan(4), reason: '$key at $jd');
      }
    }
  });

  String kind(int v) {
    if (v & EclipseKind.hybrid != 0) return 'hybrid';
    if (v & EclipseKind.total != 0) return 'total';
    if (v & EclipseKind.annular != 0) return 'annular';
    if (v & EclipseKind.penumbral != 0) return 'penumbral';
    return 'partial';
  }

  test('every solar eclipse 2000-2050, with its kind and times', () {
    var t = 2451544.5;
    for (final e in (ref['solar'] as List).cast<Map<String, dynamic>>()) {
      final x = nums(e['times']);
      final mine = nextSolarEclipse(t);
      expect((mine.maximum - x[0]).abs() * 86400, lessThan(20), reason: 'maximum near ${x[0]}');
      expect(kind(mine.kind), kind(e['type'] as int), reason: 'kind at ${x[0]}');
      if (x[2] > 0) expect((mine.begin - x[2]).abs() * 86400, lessThan(240));
      if (x[3] > 0) expect((mine.end - x[3]).abs() * 86400, lessThan(240));
      t = mine.maximum + 20;
    }
  });

  test('every lunar eclipse 2000-2050, with its kind and contacts', () {
    var t = 2451544.5;
    for (final e in (ref['lunar'] as List).cast<Map<String, dynamic>>()) {
      final x = nums(e['times']);
      final mine = nextLunarEclipse(t);
      expect((mine.maximum - x[0]).abs() * 86400, lessThan(20), reason: 'maximum near ${x[0]}');
      expect(kind(mine.kind), kind(e['type'] as int), reason: 'kind at ${x[0]}');
      expect((mine.penumbralBegin - x[6]).abs() * 86400, lessThan(90));
      expect((mine.penumbralEnd - x[7]).abs() * 86400, lessThan(90));
      if (x[2] > 0) {
        expect((mine.partialBegin - x[2]).abs() * 86400, lessThan(30));
        expect((mine.partialEnd - x[3]).abs() * 86400, lessThan(30));
      }
      t = mine.maximum + 20;
    }
  });

  test('how an eclipse looks from a place', () {
    for (final h in (ref['how'] as List).cast<Map<String, dynamic>>()) {
      final solar = h['solar'] as bool;
      final a = nums(h['attr']);
      final type = h['type'] as int;
      final jd = (h['jd'] as num).toDouble(), lat = (h['lat'] as num).toDouble(), lon = (h['lon'] as num).toDouble();
      final mine = solar ? solarEclipseAt(jd, lat, lon) : lunarEclipseAt(jd, lat, lon);
      final refSeen = type & 0x7c != 0 && a[6] > 0 && (solar ? a[0] : a[1]) > 0;
      final mineSeen =
          mine.kind & 0x7c != 0 && mine.altitude > 0 && (solar ? mine.magnitude : mine.penumbralMagnitude) > 0;
      expect(mineSeen, refSeen, reason: 'visibility at $jd ($lat, $lon)');
      if (refSeen) expect((mine.magnitude - a[0]).abs(), lessThan(0.005));
    }
  });

  test('calendar helpers', () {
    expect(Ephemeris.julianDay(DateTime.utc(2000, 1, 1, 12)), 2451545.0);
    expect(Ephemeris.julianDay(DateTime.utc(1987, 6, 19, 12)), 2446966.0);
    expect(Ephemeris.dateTimeFromJd(2451545.25), DateTime.utc(2000, 1, 1, 18));
    expect(Ephemeris.dayOfWeek(2451545.0), 5); // Saturday 1 January 2000
  });
}
