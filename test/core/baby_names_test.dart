import 'package:drishti/core/astro/chart.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/content/baby_names/naming.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

const _langs = ['hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml'];

/// The first-sound key of a Devanagari name, the way names are grouped:
/// first consonant (conjuncts skipped) plus the vowel class of the first
/// syllable; short and long vowels, e/ai and o/au count together.
String groupOf(String name) {
  const vowels = {
    'अ': 'a', 'आ': 'a', 'इ': 'i', 'ई': 'i', 'उ': 'u', 'ऊ': 'u', 'ए': 'e', 'ऐ': 'e', 'ओ': 'o', 'औ': 'o', //
    'ऋ': 'ri',
  };
  const consonants = {
    'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ng', 'च': 'ch', 'छ': 'chh', 'ज': 'j', 'झ': 'jh', 'ञ': 'ny', //
    'ट': 'tt', 'ठ': 'tth', 'ड': 'dd', 'ढ': 'ddh', 'ण': 'nn', 'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
    'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm', 'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v', 'श': 'sh',
    'ष': 'ss', 'स': 's', 'ह': 'h',
  };
  const signs = {'ा': 'a', 'ि': 'i', 'ी': 'i', 'ु': 'u', 'ू': 'u', 'े': 'e', 'ै': 'e', 'ो': 'o', 'ौ': 'o'};
  final chars = name.split('');
  if (vowels.containsKey(chars[0])) return vowels[chars[0]]!;
  final first = consonants[chars[0]]!;
  var i = 1;
  if (i < chars.length && chars[i] == '़') i++; // nukta
  while (i + 1 < chars.length && chars[i] == '्' && consonants.containsKey(chars[i + 1])) {
    i += 2; // conjunct: the vowel comes after the last consonant
  }
  final vowel = i < chars.length ? (signs[chars[i]] ?? 'a') : 'a';
  return '$first$vowel';
}

void main() {
  test('108 syllables, the standard table at the known corners', () {
    expect(namingSyllables.length, 27);
    expect(namingSyllables.every((r) => r.length == 4), isTrue);
    String latin(int n, int p) => syllableFor(n, p).latin;
    expect([for (var p = 1; p <= 4; p++) latin(0, p)], ['Chu', 'Che', 'Cho', 'La']); // Ashwini
    expect([for (var p = 1; p <= 4; p++) latin(2, p)], ['A', 'I', 'U', 'E']); // Krittika
    expect([for (var p = 1; p <= 4; p++) latin(3, p)], ['O', 'Va', 'Vi', 'Vu']); // Rohini
    expect([for (var p = 1; p <= 4; p++) latin(9, p)], ['Ma', 'Mi', 'Mu', 'Me']); // Magha
    expect([for (var p = 1; p <= 4; p++) latin(16, p)], ['Na', 'Ni', 'Nu', 'Ne']); // Anuradha
    expect([for (var p = 1; p <= 4; p++) latin(26, p)], ['De', 'Do', 'Cha', 'Chi']); // Revati
    expect(syllableFor(12, 2).devanagari, 'ष'); // Hasta pada 2
    expect(syllableFor(25, 4).devanagari, 'ञ'); // Uttara Bhadrapada pada 4
  });

  test('every syllable key and its Devanagari agree', () {
    for (final row in namingSyllables) {
      for (final s in row) {
        expect(groupOf(s.devanagari), s.key, reason: s.latin);
        if (s.near != null) expect(syllableByKey(s.near!), isNotNull, reason: s.key);
      }
    }
  });

  test('every name starts with the sound of its group', () {
    final keys = {for (final row in namingSyllables) ...row.map((s) => s.key), ...nearSyllables.keys};
    final ids = <String>{};
    for (final n in babyNames) {
      expect(ids.add(n.id), isTrue, reason: 'duplicate ${n.id}');
      expect(keys, contains(n.group), reason: n.id);
      expect(groupOf(n.devanagari), n.group, reason: '${n.id} ${n.devanagari}');
      expect(n.meaning.trim(), isNotEmpty, reason: n.id);
    }
    expect(babyNames.length, greaterThan(400));
  });

  test('names are translated in every language', () {
    for (final lang in _langs) {
      for (final n in babyNames) {
        final t = babyNameText(lang, n);
        expect(t.meaning, isNot(n.meaning), reason: '$lang ${n.id} meaning untranslated');
        expect(t.name.trim(), isNotEmpty, reason: '$lang ${n.id}');
        expect(t.name, isNot(n.latin), reason: '$lang ${n.id} name not in script');
        if (lang == 'hi' || lang == 'mr') expect(t.name, n.devanagari, reason: '$lang ${n.id}');
      }
    }
    expect(babyNameText('en', babyNames.first).name, babyNames.first.latin);
  });

  test('syllables are written in each script', () {
    final s = syllableFor(0, 1);
    expect(syllableInScript('en', s), 'Chu');
    expect(syllableInScript('hi', s), 'चू');
    expect(syllableInScript('ta', s), 'சூ');
    expect(syllableInScript('te', s), 'చూ');
    expect(syllableInScript('kn', s), 'ಚೂ');
    expect(syllableInScript('ml', s), 'ചൂ');
    expect(syllableInScript('bn', s), 'চূ');
    expect(syllableInScript('bn', syllableFor(3, 2)), 'বা'); // Va
  });

  test('the list filter only narrows by usual use', () {
    final ka = syllableFor(4, 3); // Ka
    final all = namesForSyllable(ka, NameFilter.all).names;
    final boys = namesForSyllable(ka, NameFilter.boy).names;
    final girls = namesForSyllable(ka, NameFilter.girl).names;
    expect(boys.every((n) => n.gender != NameGender.girl), isTrue);
    expect(girls.every((n) => n.gender != NameGender.boy), isTrue);
    expect({...boys, ...girls}, all.toSet());
    expect(all.where((n) => n.gender == NameGender.both), isNotEmpty); // Kanak, Kanchan
  });

  test('rare retroflex sounds use the nearest sound', () {
    final dda = syllableFor(7, 4); // Pushya pada 4: Ḍa
    final r = namesForSyllable(dda, NameFilter.all);
    expect(r.usedNear, isTrue);
    expect(r.names.every((n) => n.group == 'da'), isTrue);
    expect(namesForSyllable(syllableFor(9, 1), NameFilter.all).usedNear, isFalse);
  });

  group('Moon syllable', () {
    setUpAll(setUpEphemeris);

    test('follows the Moon pada of a cast chart', () {
      final p = Profile(
        id: 'p',
        name: 'Test',
        birthDate: DateTime(1990, 8, 15),
        birthHour: 10,
        birthMinute: 30,
        timeAccuracy: TimeAccuracy.exact,
        place: const Place(name: 'Mumbai', latitude: 19.076, longitude: 72.8777, timezoneId: 'Asia/Kolkata'),
      );
      final chart = ChartCalculator.cast(
        utc: p.birthUtc()!,
        settings: const CalcSettings(system: AstroSystem.vedic),
        latitude: 19.076,
        longitude: 72.8777,
      );
      final (nak, pada, s) = moonSyllable(chart);
      final lon = chart.moon.longitude;
      expect(nak, (lon / (360 / 27)).floor());
      expect(pada, ((lon % (360 / 27)) / (360 / 108)).floor() + 1);
      expect(s, same(namingSyllables[nak][pada - 1]));
    });
  });
}
