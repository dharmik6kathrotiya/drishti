import 'package:drishti/app/providers.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/panchang/panchang_screen.dart';
import 'package:drishti/features/sky/sky_now_screen.dart';
import 'package:drishti/features/sky/sky_today_card.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ephemeris_setup.dart';

class _Settings extends SettingsNotifier {
  _Settings(this.initial);
  final AppSettings initial;

  @override
  AppSettings build() => initial;
}

void main() {
  setUpAll(setUpEphemeris);

  const languages = ['en', 'hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml'];
  const place = Place(name: 'Mumbai', latitude: 19.076, longitude: 72.8777, timezoneId: 'Asia/Kolkata');

  Future<void> pump(WidgetTester tester, String lang, AstroSystem system, Widget child) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _Settings(AppSettings(calc: CalcSettings(system: system)))),
          panchangPlaceProvider.overrideWithValue(place),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    // The station search runs after a short delay.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final t in find.byType(Text).evaluate()) {
      final s = (t.widget as Text).data ?? '';
      expect(s, isNot(contains('{')), reason: '$lang: $s');
    }
  }

  for (final lang in languages) {
    for (final system in AstroSystem.values) {
      testWidgets('[$lang/${system.name}] Sky now screen and Today card render', (tester) async {
        await pump(tester, lang, system, const SkyNowScreen());
        final l = lookupAppLocalizations(Locale(lang));
        expect(find.text(l.skyNowTitle), findsOneWidget);
        expect(find.text(l.skyVoidTitle), findsOneWidget);
        await tester.scrollUntilVisible(find.text(l.skyUpcomingTitle), 300);
        expect(find.text(l.skyUpcomingTitle), findsOneWidget);

        await pump(tester, lang, system, const Scaffold(body: SkyTodayCard()));
        expect(find.text(l.skyTodayTitle), findsOneWidget);
      });
    }
  }
}
