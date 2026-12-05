import 'package:drishti/app/providers.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/festivals/hindu_calendar_screen.dart';
import 'package:drishti/features/panchang/panchang_screen.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();
}

const _delhi = Place(
  name: 'New Delhi',
  region: 'Delhi',
  countryCode: 'IN',
  latitude: 28.6139,
  longitude: 77.2090,
  timezoneId: 'Asia/Kolkata',
);

Widget _app(Widget home, {String lang = 'en'}) => ProviderScope(
  overrides: [settingsProvider.overrideWith(_Settings.new), panchangPlaceProvider.overrideWithValue(_delhi)],
  child: MaterialApp(
    locale: Locale(lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  setUpAll(setUpEphemeris);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final lang in ['en', 'hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml']) {
    testWidgets('[$lang] calendar month grid renders on a small phone', (tester) async {
      tester.view.physicalSize = const Size(720, 1520); // 360 x 760 dp
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const HinduCalendarScreen(), lang: lang));
      await settle(tester);
      expect(tester.takeException(), isNull);
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.text(l.calTitle), findsOneWidget);
      expect(find.text(l.calLoading), findsNothing);
      // Day 15 is in every month.
      expect(find.text('15'), findsWidgets);
    });
  }

  for (final lang in ['en', 'ml']) {
    testWidgets('[$lang] Panchang shows the special yogas section and Udaya Lagna', (tester) async {
      tester.view.physicalSize = const Size(720, 1520);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      // 16 Mar 2025: Dwipushkara, Amrita and Sarvartha Siddhi in Delhi.
      await tester.pumpWidget(_app(PanchangScreen(initialDate: DateTime(2025, 3, 16), standalone: true), lang: lang));
      await tester.pump();
      final l = lookupAppLocalizations(Locale(lang));
      await tester.scrollUntilVisible(find.text(l.peDwipushkara), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text(l.peSectionTitle), findsOneWidget);
      expect(find.text(l.peAmritaSiddhi), findsOneWidget);
      expect(find.text(l.peSarvarthaSiddhi), findsOneWidget);
      await tester.scrollUntilVisible(find.text(l.peUdayaLagna), 300, scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }
}
