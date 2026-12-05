import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/vedic/panchang.dart';
import 'package:drishti/core/astro/vedic/panchang_extras.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

// Reference values are from Drik Panchang day pages (drikpanchang.com), read
// on 2026-12-01, for New Delhi (28°38′08″ N, 77°13′28″ E) unless noted, and
// for Mumbai (19°04′22″ N, 72°52′57″ E). Drik shows whole minutes, so times
// are compared within 2 minutes.

const ist = Duration(hours: 5, minutes: 30);
const delhi = (28.6356, 77.2244);
const mumbai = (19.0728, 72.8825);

void main() {
  setUpAll(setUpEphemeris);

  (Panchang, PanchangExtras) at((double, double) place, int y, int m, int d) {
    final p = PanchangCalculator.compute(
      date: DateTime(y, m, d),
      latitude: place.$1,
      longitude: place.$2,
      utcOffset: ist,
    );
    return (p, PanchangExtrasCalculator.compute(p, latitude: place.$1, longitude: place.$2, utcOffset: ist));
  }

  void near(DateTime actualUtc, DateTime expectedIst, {int minutes = 2}) {
    final local = actualUtc.add(ist);
    final want = DateTime.utc(
      expectedIst.year,
      expectedIst.month,
      expectedIst.day,
      expectedIst.hour,
      expectedIst.minute,
    );
    expect(local.difference(want).inSeconds.abs(), lessThanOrEqualTo(minutes * 60), reason: 'got $local, want $want');
  }

  List<SpecialYogaSpan> yogas(PanchangExtras x, SpecialYoga y) => x.yogas.where((s) => s.yoga == y).toList();

  test('Delhi 29 Dec 2025: Panchaka ends 07:41, Ganda Moola to 06:04, no special yoga', () {
    final (p, x) = at(delhi, 2025, 12, 29);
    near(p.sunrise, DateTime(2025, 12, 29, 7, 13));
    // Drik: "Panchaka 07:13 AM to 07:41 AM" (the day's part of the period that
    // began on Wednesday 24 Dec at 19:46, so it has no special name).
    final pk = x.panchaka!;
    near(pk.start, DateTime(2025, 12, 24, 19, 46));
    near(pk.end, DateTime(2025, 12, 29, 7, 41));
    expect(pk.startVara, 3);
    expect(pk.kind, isNull);
    // Drik: "Ganda Moola 07:13 AM to 06:04 AM, Dec 30" (Revati then Ashwini).
    expect(x.gandaMoola.map((n) => n.index), [26, 0]);
    near(x.gandaMoola.first.start, DateTime(2025, 12, 29, 7, 13));
    near(x.gandaMoola.last.end, DateTime(2025, 12, 30, 6, 4));
    expect(x.yogas, isEmpty);
  });

  test('Delhi 29 Dec 2025: Udaya Lagna table matches Drik', () {
    final (p, x) = at(delhi, 2025, 12, 29);
    // Lagna changes taken from Drik's Panchaka Rahita Muhurta list.
    const ends = [
      (12, 29, 8, 23),
      (12, 29, 10, 5),
      (12, 29, 11, 32),
      (12, 29, 12, 57),
      (12, 29, 14, 32),
      (12, 29, 16, 28),
      (12, 29, 18, 43),
      (12, 29, 21, 3),
      (12, 29, 23, 20),
      (12, 30, 1, 37),
      (12, 30, 3, 56),
      (12, 30, 6, 15),
    ];
    expect(x.lagnas.first.sign, Sign.sagittarius);
    expect(x.lagnas.first.start, p.sunrise);
    expect(x.lagnas.last.end, p.nextSunrise);
    for (var i = 0; i < ends.length; i++) {
      final (mo, d, h, mi) = ends[i];
      near(x.lagnas[i].end, DateTime(2025, mo, d, h, mi));
      expect(x.lagnas[i + 1].sign, Sign.values[(Sign.sagittarius.index + i + 1) % 12]);
    }
  });

  test('Mumbai 10 Jan 2025: Udaya Lagna table matches Drik', () {
    final (_, x) = at(mumbai, 2025, 1, 10);
    const ends = [
      (1, 10, 7, 34),
      (1, 10, 9, 23),
      (1, 10, 11, 0),
      (1, 10, 12, 34),
      (1, 10, 14, 17),
      (1, 10, 16, 17),
      (1, 10, 18, 30),
      (1, 10, 20, 43),
      (1, 10, 22, 51),
      (1, 11, 0, 58),
      (1, 11, 3, 9),
      (1, 11, 5, 24),
    ];
    expect(x.lagnas.first.sign, Sign.sagittarius);
    for (var i = 0; i < ends.length; i++) {
      final (mo, d, h, mi) = ends[i];
      near(x.lagnas[i].end, DateTime(2025, mo, d, h, mi));
    }
    expect(x.panchaka, isNull);
    expect(x.yogas, isEmpty);
    expect(x.gandaMoola, isEmpty);
  });

  test('Delhi 5 Jan 2025 (Sunday): Tripushkara 20:15-20:18, Sarvartha Siddhi from 20:18, Panchaka all day', () {
    final (p, x) = at(delhi, 2025, 1, 5);
    final tri = yogas(x, SpecialYoga.tripushkara).single;
    near(tri.start, DateTime(2025, 1, 5, 20, 15));
    near(tri.end, DateTime(2025, 1, 5, 20, 18));
    expect(tri.tithi, 7); // Shukla Saptami
    expect(tri.nakshatra, 24); // Purva Bhadrapada
    final ssy = yogas(x, SpecialYoga.sarvarthaSiddhi).single;
    near(ssy.start, DateTime(2025, 1, 5, 20, 18));
    expect(ssy.end, p.nextSunrise);
    expect(ssy.nakshatra, 25); // Uttara Bhadrapada
    expect(x.panchaka!.start.isBefore(p.sunrise), isTrue);
    expect(x.panchaka!.end.isAfter(p.nextSunrise), isTrue);
    expect(yogas(x, SpecialYoga.dwipushkara), isEmpty);
  });

  test('Delhi 4 Feb 2025 (Tuesday, Ashwini): Sarvartha and Amrita Siddhi to 21:49, Visha tithi flagged', () {
    final (_, x) = at(delhi, 2025, 2, 4);
    for (final y in [SpecialYoga.sarvarthaSiddhi, SpecialYoga.amritaSiddhi]) {
      final s = yogas(x, y).single;
      near(s.start, DateTime(2025, 2, 4, 7, 8));
      near(s.end, DateTime(2025, 2, 4, 21, 49));
    }
    // Tuesday + Ashwini on Saptami: Muhurta Chintamani's Visha exception.
    expect(yogas(x, SpecialYoga.amritaSiddhi).single.vishaTithi, 7);
    near(x.gandaMoola.single.end, DateTime(2025, 2, 4, 21, 49));
  });

  test('Delhi 24 Jul 2025 (Thursday): Guru Pushya from 16:43, Sarvartha Siddhi whole day', () {
    final (p, x) = at(delhi, 2025, 7, 24);
    final gp = yogas(x, SpecialYoga.guruPushya).single;
    near(gp.start, DateTime(2025, 7, 24, 16, 43));
    near(gp.end, DateTime(2025, 7, 25, 5, 39));
    final amrita = yogas(x, SpecialYoga.amritaSiddhi).single;
    near(amrita.start, DateTime(2025, 7, 24, 16, 43));
    // Punarvasu then Pushya: both Sarvartha Siddhi on Thursday, shown as one.
    final ssy = yogas(x, SpecialYoga.sarvarthaSiddhi).single;
    expect(ssy.start, p.sunrise);
    expect(ssy.end, p.nextSunrise);
    expect(yogas(x, SpecialYoga.raviPushya), isEmpty);
  });

  test('Delhi 16 Mar 2025 (Sunday): Dwipushkara 11:45-16:58, Amrita and Sarvartha Siddhi to 11:45', () {
    final (_, x) = at(delhi, 2025, 3, 16);
    final dwi = yogas(x, SpecialYoga.dwipushkara).single;
    near(dwi.start, DateTime(2025, 3, 16, 11, 45));
    near(dwi.end, DateTime(2025, 3, 16, 16, 58));
    expect(dwi.nakshatra, 13); // Chitra
    expect(dwi.tithi, 17); // Krishna Dwitiya
    for (final y in [SpecialYoga.amritaSiddhi, SpecialYoga.sarvarthaSiddhi]) {
      final s = yogas(x, y).single;
      near(s.start, DateTime(2025, 3, 16, 6, 30));
      near(s.end, DateTime(2025, 3, 16, 11, 45));
    }
    expect(yogas(x, SpecialYoga.amritaSiddhi).single.vishaTithi, isNull);
  });

  test('Spans cover the day without gaps', () {
    final (p, x) = at(delhi, 2025, 6, 1);
    for (final list in [
      [for (final n in x.nakshatras) (n.start, n.end)],
      [for (final n in x.tithis) (n.start, n.end)],
      [for (final n in x.lagnas) (n.start, n.end)],
    ]) {
      expect(list.first.$1, p.sunrise);
      expect(list.last.$2, p.nextSunrise);
      for (var i = 1; i < list.length; i++) {
        expect(list[i].$1, list[i - 1].$2);
      }
    }
  });

  test('Panchaka kind follows the starting weekday', () {
    expect(PanchakaKind.forVara(0), PanchakaKind.roga);
    expect(PanchakaKind.forVara(1), PanchakaKind.raja);
    expect(PanchakaKind.forVara(2), PanchakaKind.agni);
    expect(PanchakaKind.forVara(3), isNull);
    expect(PanchakaKind.forVara(4), isNull);
    expect(PanchakaKind.forVara(5), PanchakaKind.chora);
    expect(PanchakaKind.forVara(6), PanchakaKind.mrityu);
  });

  test('Adhika month: both halves keep the adhika name in Purnimanta (2023 Adhika Shravana)', () {
    Panchang day(int m, int d) =>
        PanchangCalculator.compute(date: DateTime(2023, m, d), latitude: delhi.$1, longitude: delhi.$2, utcOffset: ist);
    final krishna = day(8, 5); // Adhika Shravana Krishna paksha
    expect(krishna.isAdhikaMasa, isTrue);
    expect(krishna.lunarMonthAmanta, 'Adhika Shravana');
    expect(krishna.lunarMonthPurnimanta, 'Adhika Shravana');
    expect(krishna.amantaMonthIndex, 4);
    expect(krishna.purnimantaMonthIndex, 4);
    final before = day(7, 10); // Ashadha Krishna (amanta) = Shravana Krishna (purnimanta)
    expect(before.lunarMonthAmanta, 'Ashadha');
    expect(before.lunarMonthPurnimanta, 'Shravana');
    final after = day(9, 5); // Shravana Krishna (amanta) = Bhadrapada Krishna (purnimanta)
    expect(after.lunarMonthAmanta, 'Shravana');
    expect(after.lunarMonthPurnimanta, 'Bhadrapada');
  });
}
