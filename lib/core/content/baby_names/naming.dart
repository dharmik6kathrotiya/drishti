import '../../astro/chart.dart';
import 'baby_names.dart';
import 'naming_syllables.dart';

export 'baby_names.dart';
export 'naming_syllables.dart';

/// The naming syllable for [nakshatra] (0 = Ashwini .. 26 = Revati) and
/// [pada] (1..4).
NamingSyllable syllableFor(int nakshatra, int pada) => namingSyllables[nakshatra % 27][(pada - 1).clamp(0, 3)];

/// The syllable of the Moon's nakshatra pada in a sidereal [chart].
(int nakshatra, int pada, NamingSyllable syllable) moonSyllable(Chart chart) {
  final moon = chart.moon;
  return (moon.nakshatra.index, moon.pada, syllableFor(moon.nakshatra.index, moon.pada));
}

/// Any syllable by its key, including sounds used only as a nearest sound.
NamingSyllable? syllableByKey(String key) {
  for (final row in namingSyllables) {
    for (final s in row) {
      if (s.key == key) return s;
    }
  }
  return nearSyllables[key];
}

/// The syllable written in the script of [lang]: Latin for English,
/// Devanagari for Hindi and Marathi, and the language's own letters otherwise.
String syllableInScript(String lang, NamingSyllable s) => switch (lang) {
  'en' => s.latin,
  'hi' || 'mr' => s.devanagari,
  _ => syllableScripts[lang]?[s.key] ?? s.latin,
};

/// Which names a parent asked to see. The filter is only a list filter.
enum NameFilter { all, boy, girl }

/// The names to show for [s]: its own names, or, for a rare retroflex sound
/// with no names, those of the nearest sound (then [usedNear] is true).
({List<BabyName> names, bool usedNear}) namesForSyllable(NamingSyllable s, NameFilter filter) {
  var list = babyNamesFor(s.key);
  var usedNear = false;
  if (list.isEmpty && s.near != null) {
    list = babyNamesFor(s.near!);
    usedNear = true;
  }
  bool keep(BabyName n) => switch (filter) {
    NameFilter.all => true,
    NameFilter.boy => n.gender != NameGender.girl,
    NameFilter.girl => n.gender != NameGender.boy,
  };
  return (names: list.where(keep).toList(), usedNear: usedNear);
}
