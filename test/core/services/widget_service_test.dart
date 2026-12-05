import 'package:drishti/core/astro/vedic/panchang.dart';
import 'package:drishti/core/i18n/astro_names.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/core/services/widget_service.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ephemeris_setup.dart';

const _delhi = Place(
  name: 'New Delhi',
  region: 'Delhi',
  countryCode: 'IN',
  latitude: 28.6139,
  longitude: 77.2090,
  timezoneId: 'Asia/Kolkata',
);

void main() {
  setUpAll(setUpEphemeris);

  List<Panchang> days(DateTime first, int count) => [
    for (var d = 0; d < count; d++)
      PanchangCalculator.compute(
        date: first.add(Duration(days: d)),
        latitude: _delhi.latitude,
        longitude: _delhi.longitude,
        utcOffset: const Duration(hours: 5, minutes: 30),
      ),
  ];

  Map<String, Object> build(String lang, List<Panchang> panchangs, {AppThemeId theme = AppThemeId.cosmic}) =>
      WidgetService.timingsData(
        panchangs: panchangs,
        place: _delhi,
        l: lookupAppLocalizations(Locale(lang)),
        names: AstroNames.of(lang),
        theme: theme,
        hm: (utc) => '${utc.hour}:${utc.minute}',
      );

  test('choghadiya spans are continuous, labelled and cover every moment', () {
    final panchangs = days(DateTime(2027, 3, 9), 3);
    final data = build('en', panchangs);
    final slots = (data['slots']! as List).cast<Map<String, Object>>();
    expect(slots.length, 3 * 16);
    for (var i = 0; i + 1 < slots.length; i++) {
      // Each span ends where the next begins (night ends at next sunrise).
      expect(((slots[i + 1]['s']! as int) - (slots[i]['e']! as int)).abs(), lessThan(60 * 1000), reason: 'gap at $i');
      expect(slots[i]['x'], startsWith('Next: '));
    }
    expect(slots.last.containsKey('x'), isFalse);
    expect(slots.map((s) => s['n']).toSet(), {'Amrit', 'Shubh', 'Labh', 'Char', 'Udveg', 'Kaal', 'Rog'});
    // Tuesday 9 March 2027 starts with Rog (the weekday's own cycle).
    expect(slots.first['n'], 'Rog');
    expect(slots.first['g'], isFalse);
    expect((data['rahu']! as List).length, 3);
  });

  test('labels follow the app language and colours follow the theme', () {
    final panchangs = days(DateTime(2027, 3, 9), 1);
    final hi = build('hi', panchangs, theme: AppThemeId.devotional);
    final slots = (hi['slots']! as List).cast<Map<String, Object>>();
    expect(slots.first['n'], 'रोग');
    expect(hi['title'], contains('New Delhi'));
    expect(hi['rahuStarts'], isNot('Rahu Kaal starts in'));
    final cosmic = build('en', panchangs)['colors']! as Map;
    final devotional = hi['colors']! as Map;
    expect(devotional['accent'], isNot(cosmic['accent']));
    expect(cosmic['accent'], 0xFFE8C26E);
  });
}
