import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../../ui/theme/app_themes.dart';
import '../astro/settings.dart';
import '../astro/vedic/panchang.dart';
import '../horoscope/horoscope_generator.dart';
import '../i18n/astro_names.dart';
import '../models/app_settings.dart';
import '../models/profile.dart';

/// Pushes pre-computed content to the Android home-screen widgets:
/// - "Today": a week of Panchang lines and one-line readings, keyed by date;
/// - "Timings": choghadiya and Rahu Kaal spans with exact start and end times,
///   which the native side turns into live countdowns.
/// Both stay correct for several days even if the app is not opened.
class WidgetService {
  WidgetService._();

  // The Kotlin package differs from the application id, so use the full names.
  static const _qualifiedAndroidName = 'com.kaal.drishti.TodayWidgetProvider';
  static const _timingsAndroidName = 'com.kaal.drishti.TimingsWidgetProvider';

  /// Removes the stored readings (used by "Delete all data").
  static Future<void> clear() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await HomeWidget.saveWidgetData<String>('days', null);
    await HomeWidget.saveWidgetData<String>('timings', null);
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedAndroidName);
    await HomeWidget.updateWidget(qualifiedAndroidName: _timingsAndroidName);
  }

  static Future<void> refresh({
    required Profile? profile,
    required Place place,
    required CalcSettings calc,
    required AppLocalizations l,
    AppThemeId theme = AppThemeId.cosmic,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    final loc = tz.getLocation(place.timezoneId);
    final now = tz.TZDateTime.now(loc);
    final days = <String, Map<String, String>>{};
    final names = AstroNames.of(l.localeName);
    String hm(DateTime utc) {
      final t = tz.TZDateTime.from(utc, loc);
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }

    // Yesterday's night choghadiya runs until this morning's sunrise.
    final panchangs = <Panchang>[];
    for (var d = -1; d < 7; d++) {
      final date = DateTime(now.year, now.month, now.day).add(Duration(days: d));
      final offset = tz.TZDateTime(loc, date.year, date.month, date.day, 12).timeZoneOffset;
      final p = PanchangCalculator.compute(
        date: date,
        latitude: place.latitude,
        longitude: place.longitude,
        utcOffset: offset,
        ayanamsa: calc.ayanamsa,
      );
      panchangs.add(p);
      if (d < 0) continue;
      var reading = '';
      if (profile != null && profile.hasDate) {
        final h = generate(
          subject: HoroscopeSubject.fromProfile(profile),
          period: HoroscopePeriod.daily,
          date: date,
          settings: calc,
          utcOffset: offset,
          languageCode: l.localeName,
        );
        reading = h.summary.split(RegExp(r'(?<=[.!?।])\s')).first;
      }
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      days[key] = {
        'title': '${names.vara(p.vara)} · ${names.pakshaFromEnglish(p.paksha)} ${names.tithi(p.tithi.index)}',
        'line1': reading.isEmpty ? '${l.nakshatra}: ${names.nakshatra(p.nakshatra.index)}' : reading,
        'line2': '${names.nakshatra(p.nakshatra.index)} · ${l.sunrise} ${hm(p.sunrise)} · ${place.name}',
        'line3': '${l.rahuKaal} ${hm(p.rahuKaal.start)}–${hm(p.rahuKaal.end)}',
      };
    }
    final timings = timingsData(panchangs: panchangs, place: place, l: l, names: names, theme: theme, hm: hm);
    await HomeWidget.saveWidgetData<String>('days', jsonEncode(days));
    await HomeWidget.saveWidgetData<String>('timings', jsonEncode(timings));
    await HomeWidget.saveWidgetData<String>('fallback', l.widgetOpenApp);
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedAndroidName);
    await HomeWidget.updateWidget(qualifiedAndroidName: _timingsAndroidName);
  }

  /// The JSON the native Timings widget reads: every choghadiya span (sorted,
  /// with its localised name, whether it is good, and the "until" and "next"
  /// labels), the Rahu Kaal spans, labels and theme colours. Times are epoch
  /// milliseconds, so the native side needs no timezone logic.
  @visibleForTesting
  static Map<String, Object> timingsData({
    required List<Panchang> panchangs,
    required Place place,
    required AppLocalizations l,
    required AstroNames names,
    required AppThemeId theme,
    required String Function(DateTime utc) hm,
  }) {
    final spans = [
      for (final p in panchangs) ...[...p.dayChoghadiya, ...p.nightChoghadiya],
    ]..sort((a, b) => a.start.compareTo(b.start));
    final slots = <Map<String, Object>>[];
    for (var i = 0; i < spans.length; i++) {
      final s = spans[i];
      final next = i + 1 < spans.length ? spans[i + 1] : null;
      slots.add({
        's': s.start.millisecondsSinceEpoch,
        'e': s.end.millisecondsSinceEpoch,
        'n': names.choghadiyaFromEnglish(s.label),
        'g': s.good ?? true,
        'u': l.widgetTimingsUntil(hm(s.end)),
        if (next != null) 'x': l.widgetTimingsNextIn(names.choghadiyaFromEnglish(next.label)),
      });
    }
    final scheme = AppThemes.of(theme).colorScheme;
    return {
      'title': l.widgetTimingsTitle(place.name),
      'good': l.widgetTimingsGood,
      'avoid': l.widgetTimingsAvoid,
      'rahuStarts': l.widgetRahuStartsIn,
      'rahuEnds': l.widgetRahuEndsIn,
      'slots': slots,
      'rahu': [
        for (final p in panchangs)
          {'s': p.rahuKaal.start.millisecondsSinceEpoch, 'e': p.rahuKaal.end.millisecondsSinceEpoch},
      ],
      'colors': {
        'bg': scheme.surfaceContainerLowest.withValues(alpha: 0.95).toARGB32(),
        'fg': scheme.onSurface.toARGB32(),
        'muted': Color.alphaBlend(scheme.onSurface.withValues(alpha: 0.7), scheme.surfaceContainerLowest).toARGB32(),
        'accent': scheme.primary.toARGB32(),
        'good': scheme.secondary.toARGB32(),
        'bad': scheme.error.toARGB32(),
        'outline': scheme.outline.toARGB32(),
      },
    };
  }
}
