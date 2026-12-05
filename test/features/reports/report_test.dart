import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drishti/app/providers.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/reports/kundli_report.dart';
import 'package:drishti/features/reports/match_report.dart';
import 'package:drishti/features/reports/report_layout.dart';
import 'package:drishti/features/reports/report_render.dart';
import 'package:drishti/features/reports/report_share.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../helpers/ephemeris_setup.dart';

/// No birth date: no chart can be cast.
final _noDate = Profile(id: 'n', name: 'Ravi', gender: Gender.male);

final _aarav = Profile(
  id: 'b',
  name: 'Aarav',
  gender: Gender.male,
  birthDate: DateTime(1992, 8, 15),
  birthHour: 10,
  birthMinute: 30,
  timeAccuracy: TimeAccuracy.exact,
  place: const Place(name: 'Mumbai', latitude: 19.07, longitude: 72.88, timezoneId: 'Asia/Kolkata'),
);

final _meera = Profile(
  id: 'g',
  name: 'Meera',
  gender: Gender.female,
  birthDate: DateTime(1994, 3, 2),
  birthHour: 6,
  birthMinute: 45,
  timeAccuracy: TimeAccuracy.exact,
  place: const Place(name: 'Chennai', latitude: 13.08, longitude: 80.27, timezoneId: 'Asia/Kolkata'),
);

final _now = DateTime.utc(2026, 12, 1);

/// Real Indic fonts, so the page images show real shaping. Tests use a box
/// font by default; on Windows the system's Nirmala UI covers Latin and all
/// Indian scripts. Elsewhere the test still runs, without the preview images.
Future<bool> _loadFonts() async {
  final symbols = File('assets/fonts/NotoSansSymbols-Regular.ttf');
  await (FontLoader('NotoSansSymbols')..addFont(symbols.readAsBytes().then(ByteData.sublistView))).load();
  final nirmala = File('C:/Windows/Fonts/Nirmala.ttc');
  if (!nirmala.existsSync()) return false;
  // The app theme's text uses the platform family, Roboto on Android.
  await (FontLoader('Roboto')..addFont(nirmala.readAsBytes().then(ByteData.sublistView))).load();
  return true;
}

Future<void> _useLanguage(String lang) async {
  await initializeDateFormatting(lang);
  Intl.defaultLocale = lang;
}

/// Renders every page; writes the images to build/report_preview when real
/// fonts are available, for checking the script shaping by eye.
Future<int> _renderAll(WidgetTester tester, ReportDoc doc, String lang, String name, {required bool preview}) async {
  final renderer = ReportRenderer(view: tester.view, locale: Locale(lang), theme: reportTheme(), pixelRatio: 1.6);
  var pages = 0;
  await renderer.renderPages(doc, (image, i, count) async {
    expect(image.width, (reportPageSize.width * 1.6).round());
    pages = count;
    if (preview) {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('build/report_preview/${name}_${lang}_${i + 1}.png');
      await out.parent.create(recursive: true);
      await out.writeAsBytes(png!.buffer.asUint8List());
    }
  });
  return pages;
}

void main() {
  var realFonts = false;
  setUpAll(() async {
    await setUpEphemeris();
    realFonts = await _loadFonts();
  });

  group('packBlocks', () {
    ReportBlock b({bool keep = false}) => ReportBlock(const SizedBox(), keepWithNext: keep, gapBefore: 10);

    test('fills pages in order and starts a page without a gap', () {
      final blocks = [b(), b(), b(), b()];
      final pages = packBlocks(blocks, [40, 40, 40, 40], 100);
      // 40 + (10 + 40) = 90 fits; a third would need 140.
      expect(pages.map((p) => p.length), [2, 2]);
    });

    test('a heading never ends a page', () {
      final blocks = [b(), b(keep: true), b()];
      final pages = packBlocks(blocks, [50, 20, 40], 100);
      // The heading (20) would fit after the first block, but its next block would not.
      expect(pages.map((p) => p.length), [1, 2]);
    });

    test('a block taller than a page gets a page of its own', () {
      final pages = packBlocks([b(), b(), b()], [30, 300, 30], 100);
      expect(pages.map((p) => p.length), [1, 1, 1]);
    });
  });

  test('match report needs both birth dates', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(matchReport(boy: _noDate, girl: _meera, calc: const CalcSettings(), l: l), isNull);
  });

  for (final lang in ['en', 'hi', 'ta']) {
    testWidgets('Kundli report renders in $lang', (tester) async {
      await tester.runAsync(() async {
        await _useLanguage(lang);
        final l = lookupAppLocalizations(Locale(lang));
        const settings = AppSettings(chartStyle: ChartStyle.southIndian);
        final chart = chartForProfile(_aarav, settings.calc)!;
        final doc = kundliReport(profile: _aarav, chart: chart, settings: settings, l: l, now: _now);
        expect(doc.title, l.reportKundliTitle);
        final pages = await _renderAll(tester, doc, lang, 'kundli', preview: realFonts);
        expect(pages, inInclusiveRange(3, 8));
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('match report renders in $lang', (tester) async {
      await tester.runAsync(() async {
        await _useLanguage(lang);
        final l = lookupAppLocalizations(Locale(lang));
        final doc = matchReport(boy: _aarav, girl: _meera, calc: const CalcSettings(), l: l, now: _now)!;
        expect(doc.person, l.reportPair('Aarav', 'Meera'));
        final pages = await _renderAll(tester, doc, lang, 'match', preview: realFonts);
        expect(pages, inInclusiveRange(2, 6));
      });
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Western chart report and the finished PDF', (tester) async {
    await tester.runAsync(() async {
      await _useLanguage('en');
      final l = lookupAppLocalizations(const Locale('en'));
      const settings = AppSettings(calc: CalcSettings(system: AstroSystem.western));
      final chart = chartForProfile(_meera, settings.calc)!;
      final doc = kundliReport(profile: _meera, chart: chart, settings: settings, l: l, now: _now);
      expect(doc.title, l.reportChartTitle);
      await _renderAll(tester, doc, 'en', 'western', preview: realFonts);

      final renderer = ReportRenderer(
        view: tester.view,
        locale: const Locale('en'),
        theme: reportTheme(),
        pixelRatio: 1,
      );
      final progress = <double>[];
      final pdf = await buildReportPdf(renderer, doc, onProgress: progress.add);
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      expect(progress.last, 1.0);
      // One /Page object per rendered page.
      final text = latin1.decode(pdf, allowInvalid: true);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, progress.length);
    });
    expect(tester.takeException(), isNull);
  });
}
