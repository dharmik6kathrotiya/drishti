import 'festivals.dart';
import 'panchang.dart';

/// Helpers for the month-grid Hindu calendar: day markers, the lunar month
/// system and the header (lunar months and Samvat years of a civil month).

/// How lunar months are counted.
enum MonthSystem {
  /// The month ends on the new moon (Amavasya): Gujarat, Maharashtra, Goa,
  /// Karnataka, Andhra Pradesh, Telangana, and the lunar months used with the
  /// Tamil, Kerala, Bengali and Assamese solar calendars.
  amanta,

  /// The month ends on the full moon (Purnima): most of North India and
  /// Nepal.
  purnimanta,
}

/// Indian states and territories where the Purnimanta month is the usual one.
const _purnimantaRegions = {
  'Uttar Pradesh',
  'Bihar',
  'Madhya Pradesh',
  'Rajasthan',
  'Delhi',
  'Haryana',
  'Punjab',
  'Himachal Pradesh',
  'Uttarakhand',
  'Jharkhand',
  'Chhattisgarh',
  'Jammu and Kashmir',
  'Ladakh',
  'Chandigarh',
  'Odisha',
};

/// The popular default for a place: Purnimanta in North India and Nepal,
/// Amanta in the rest of India. Outside India it follows the app language
/// (Hindi or English: Purnimanta, the other Indian languages: Amanta).
MonthSystem recommendedMonthSystem({
  required String countryCode,
  required String region,
  required String languageCode,
}) {
  if (countryCode == 'NP') return MonthSystem.purnimanta;
  if (countryCode == 'IN' && region.isNotEmpty) {
    return _purnimantaRegions.contains(region) ? MonthSystem.purnimanta : MonthSystem.amanta;
  }
  return languageCode == 'hi' || languageCode == 'en' ? MonthSystem.purnimanta : MonthSystem.amanta;
}

/// Marker shown in a calendar cell.
enum DayMark { festival, ekadashi, pradosh, purnima, amavasya, sankranti, eclipse, vrat }

DayMark dayMarkOf(FestivalEvent e) => switch (e.type) {
  FestivalType.festival => DayMark.festival,
  FestivalType.sankranti => DayMark.sankranti,
  FestivalType.eclipse => DayMark.eclipse,
  FestivalType.vrat when e.id.startsWith('ekadashi_') => DayMark.ekadashi,
  FestivalType.vrat when e.id == 'pradosh' => DayMark.pradosh,
  FestivalType.vrat when e.id == 'purnima' => DayMark.purnima,
  FestivalType.vrat when e.id == 'amavasya' => DayMark.amavasya,
  FestivalType.vrat => DayMark.vrat,
};

/// Distinct markers for a day's events, in [DayMark] order.
List<DayMark> dayMarks(Iterable<FestivalEvent> events) {
  final set = {for (final e in events) dayMarkOf(e)};
  return [
    for (final m in DayMark.values)
      if (set.contains(m)) m,
  ];
}

/// A lunar month as shown in a header.
class LunarMonthLabel {
  const LunarMonthLabel(this.index, {this.adhika = false});

  /// 0 = Chaitra ... 11 = Phalguna.
  final int index;
  final bool adhika;

  @override
  bool operator ==(Object other) => other is LunarMonthLabel && other.index == index && other.adhika == adhika;

  @override
  int get hashCode => Object.hash(index, adhika);
}

/// Lunar months and Samvat years covering a run of days.
class MonthHeader {
  const MonthHeader({required this.lunarMonths, required this.vikram, required this.shaka});

  /// In order of appearance, without repeats.
  final List<LunarMonthLabel> lunarMonths;
  final List<int> vikram;
  final List<int> shaka;

  static MonthHeader of(List<Panchang> days, MonthSystem system) {
    final months = <LunarMonthLabel>[];
    final vikram = <int>[];
    final shaka = <int>[];
    for (final p in days) {
      final m = LunarMonthLabel(
        system == MonthSystem.amanta ? p.amantaMonthIndex : p.purnimantaMonthIndex,
        adhika: p.isAdhikaMasa,
      );
      if (months.isEmpty || months.last != m) months.add(m);
      if (!vikram.contains(p.vikramSamvat)) vikram.add(p.vikramSamvat);
      if (!shaka.contains(p.shakaSamvat)) shaka.add(p.shakaSamvat);
    }
    return MonthHeader(lunarMonths: months, vikram: vikram, shaka: shaka);
  }
}
