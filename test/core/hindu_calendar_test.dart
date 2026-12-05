import 'package:drishti/core/astro/vedic/festivals.dart';
import 'package:drishti/core/astro/vedic/hindu_calendar.dart';
import 'package:drishti/core/astro/vedic/panchang.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

const ist = Duration(hours: 5, minutes: 30);

void main() {
  setUpAll(setUpEphemeris);

  List<Panchang> month(int y, int m) => [
    for (var d = 1; d <= DateTime(y, m + 1, 0).day; d++)
      PanchangCalculator.compute(date: DateTime(y, m, d), latitude: 28.6356, longitude: 77.2244, utcOffset: ist),
  ];

  test('recommended month system by region, country and language', () {
    MonthSystem r(String cc, String region, [String lang = 'en']) =>
        recommendedMonthSystem(countryCode: cc, region: region, languageCode: lang);
    expect(r('IN', 'Delhi'), MonthSystem.purnimanta);
    expect(r('IN', 'Uttar Pradesh', 'mr'), MonthSystem.purnimanta);
    expect(r('IN', 'Maharashtra', 'hi'), MonthSystem.amanta);
    expect(r('IN', 'Gujarat'), MonthSystem.amanta);
    expect(r('IN', 'Tamil Nadu'), MonthSystem.amanta);
    expect(r('NP', 'Bagmati'), MonthSystem.purnimanta);
    expect(r('US', 'California', 'hi'), MonthSystem.purnimanta);
    expect(r('US', 'California', 'te'), MonthSystem.amanta);
  });

  test('day markers', () {
    FestivalEvent e(String id, FestivalType t) =>
        FestivalEvent(id: id, date: DateTime(2025), type: t, rule: const ObservanceRule());
    expect(dayMarkOf(e('diwali', FestivalType.festival)), DayMark.festival);
    expect(dayMarkOf(e('ekadashi_nirjala', FestivalType.vrat)), DayMark.ekadashi);
    expect(dayMarkOf(e('pradosh', FestivalType.vrat)), DayMark.pradosh);
    expect(dayMarkOf(e('purnima', FestivalType.vrat)), DayMark.purnima);
    expect(dayMarkOf(e('amavasya', FestivalType.vrat)), DayMark.amavasya);
    expect(dayMarkOf(e('sankashti_chaturthi', FestivalType.vrat)), DayMark.vrat);
    expect(dayMarkOf(e('sankranti_capricorn', FestivalType.sankranti)), DayMark.sankranti);
    expect(dayMarkOf(e('solar_eclipse', FestivalType.eclipse)), DayMark.eclipse);
    expect(dayMarks([e('purnima', FestivalType.vrat), e('diwali', FestivalType.festival), e('x', FestivalType.vrat)]), [
      DayMark.festival,
      DayMark.purnima,
      DayMark.vrat,
    ]);
  });

  // Drik Panchang (New Delhi): December 2025 is Margashirsha then Pausha in
  // both systems, Vikram 2082, Shaka 1947. Purnima runs 08:37 on 4 Dec to
  // 04:43 on 5 Dec, so it holds at no sunrise (kshaya): 4 Dec shows
  // Chaturdashi and 5 Dec Krishna Pratipada. 29 Dec: Shukla Navami, Revati.
  test('December 2025 header and cells', () {
    final days = month(2025, 12);
    for (final system in MonthSystem.values) {
      final h = MonthHeader.of(days, system);
      expect(h.lunarMonths, const [LunarMonthLabel(8), LunarMonthLabel(9)]);
      expect(h.vikram, [2082]);
      expect(h.shaka, [1947]);
    }
    expect(days[3].tithi.index, 14);
    expect(days[4].tithi.index, 16);
    // Purnimanta Pausha starts the day after Purnima; Amanta Pausha after Amavasya.
    expect(days[4].purnimantaMonthIndex, 9);
    expect(days[4].amantaMonthIndex, 8);
    expect(days[28].tithi.index, 9);
    expect(days[28].nakshatra.index, 26);
  });

  // Chaitra Shukla Pratipada 2026 falls on 19 March: the Samvat years change.
  test('March 2026 crosses the Vikram and Shaka new year', () {
    final h = MonthHeader.of(month(2026, 3), MonthSystem.amanta);
    expect(h.vikram, [2082, 2083]);
    expect(h.shaka, [1947, 1948]);
    expect(h.lunarMonths, const [LunarMonthLabel(11), LunarMonthLabel(0)]);
  });
}
