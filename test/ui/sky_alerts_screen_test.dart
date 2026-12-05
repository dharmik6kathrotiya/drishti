import 'package:drishti/app/providers.dart';
import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/panchang/panchang_screen.dart';
import 'package:drishti/features/settings/sky_alerts_screen.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _place = Place(
  name: 'Pune',
  region: 'Maharashtra',
  countryCode: 'IN',
  latitude: 18.52,
  longitude: 73.86,
  timezoneId: 'Asia/Kolkata',
);

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings(notifications: {NotificationType.transitAlerts});

  @override
  void update(AppSettings Function(AppSettings) change) => state = change(state);
}

class _Profiles extends ProfilesNotifier {
  _Profiles(this.list);
  final List<Profile> list;
  @override
  List<Profile> build() => list;
}

void main() {
  Future<ProviderContainer> pump(WidgetTester tester, List<Profile> profiles, {String lang = 'en'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(_Settings.new),
        profilesProvider.overrideWith(() => _Profiles(profiles)),
        panchangPlaceProvider.overrideWithValue(_place),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SkyAlertsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('shows every alert, off except the one turned on, and the place', (tester) async {
    await pump(tester, [Profile(id: 'a', name: 'Asha', birthDate: DateTime(1990, 8, 15), place: _place)]);
    expect(tester.takeException(), isNull);
    final l = lookupAppLocalizations(const Locale('en'));
    for (final t in [l.alertEclipses, l.alertTransits, l.alertEkadashi, l.alertPradosh, l.alertDasha]) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text(l.skyAlertsIntro('Pune')), findsOneWidget);
    expect(find.text(l.skyAlertsFor('Asha')), findsOneWidget);
    final on = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).where((s) => s.value);
    expect(on.length, 1);
  });

  testWidgets('planet picker saves the choice', (tester) async {
    final c = await pump(tester, const []);
    final l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.skyAlertsNoProfile), findsOneWidget);
    await tester.tap(find.text(l.alertPlanets));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercury'));
    await tester.tap(find.text('Mars'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final picked = c.read(settingsProvider).alertPlanets;
    expect(picked.contains(Planet.mercury), isTrue);
    expect(picked.contains(Planet.mars), isFalse);
    expect(picked.contains(Planet.saturn), isTrue);
  });

  for (final lang in ['hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml']) {
    testWidgets('[$lang] renders', (tester) async {
      await pump(tester, [Profile(id: 'a', name: 'Asha', birthDate: DateTime(1990, 8, 15), place: _place)], lang: lang);
      expect(tester.takeException(), isNull);
      expect(find.text(lookupAppLocalizations(Locale(lang)).skyAlerts), findsOneWidget);
    });
  }
}
