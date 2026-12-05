import 'package:drishti/app/providers.dart';
import 'package:drishti/core/astro/chart.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/matching/porutham_result.dart';
import 'package:drishti/features/varshphal/varshphal_tab.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();
}

void main() {
  setUpAll(setUpEphemeris);

  const mumbai = Place(name: 'Mumbai', latitude: 19.076, longitude: 72.8777, timezoneId: 'Asia/Kolkata');
  final groom = Profile(
    id: 'g',
    name: 'Arun',
    gender: Gender.male,
    birthDate: DateTime(1990, 8, 15),
    birthHour: 10,
    birthMinute: 30,
    timeAccuracy: TimeAccuracy.exact,
    place: mumbai,
  );
  final bride = Profile(
    id: 'b',
    name: 'Meena',
    gender: Gender.female,
    birthDate: DateTime(1992, 3, 2),
    birthHour: 6,
    birthMinute: 15,
    timeAccuracy: TimeAccuracy.exact,
    place: mumbai,
  );

  Future<void> pump(WidgetTester tester, Widget child, String lang) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith(_Settings.new)],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('[$lang] porutham result renders', (t) async {
      await pump(
        t,
        SingleChildScrollView(
          child: PoruthamResultView(groom: groom, bride: bride, calc: const CalcSettings()),
        ),
        lang,
      );
      expect(find.byType(ExpansionTile), findsWidgets);
    });

    testWidgets('[$lang] varshphal tab renders', (t) async {
      final chart = ChartCalculator.cast(
        utc: groom.birthUtc()!,
        settings: const CalcSettings(),
        latitude: mumbai.latitude,
        longitude: mumbai.longitude,
      );
      await pump(t, VarshphalTab(chart: chart, profile: groom), lang);
      await t.tap(find.byIcon(Icons.chevron_left));
      await t.pump();
      expect(t.takeException(), isNull);
    });
  }
}
