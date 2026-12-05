import 'package:drishti/app/providers.dart';
import 'package:drishti/core/feed/feed_service.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/baby_names/baby_names_screen.dart';
import 'package:drishti/features/learn/learn_screen.dart';
import 'package:drishti/features/learn/learn_store.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ephemeris_setup.dart';

const _languages = ['en', 'hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml'];

final _baby = Profile(
  id: 'b',
  name: 'Baby',
  birthDate: DateTime(2026, 5, 10),
  birthHour: 6,
  birthMinute: 15,
  timeAccuracy: TimeAccuracy.exact,
  place: const Place(name: 'Pune', latitude: 18.5204, longitude: 73.8567, timezoneId: 'Asia/Kolkata'),
);

class _Settings extends SettingsNotifier {
  _Settings(this.value);
  final AppSettings value;
  @override
  AppSettings build() => value;
}

class _Profiles extends ProfilesNotifier {
  @override
  List<Profile> build() => [_baby];
}

class _Progress extends LearnProgressNotifier {
  @override
  Future<Set<String>> build() async => {'sky'};
}

Future<void> _pump(WidgetTester tester, String lang, Widget home, {AppSettings? settings}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsProvider.overrideWith(() => _Settings(settings ?? const AppSettings(activeProfileId: 'b'))),
        profilesProvider.overrideWith(_Profiles.new),
        learnProgressProvider.overrideWith(_Progress.new),
        dailyFeedProvider.overrideWith(
          (ref) async => DailyFeed(
            date: '2026-12-01',
            announcements: const [],
            raw: const {},
            lessons: [FeedLesson(id: 'extra', lang: lang, title: 'Feed lesson $lang', body: 'One.\n\nTwo.')],
          ),
        ),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  expect(tester.takeException(), isNull);
}

/// Scrolls the screen's list until [f] is built, then brings it fully into view.
Future<void> _reveal(WidgetTester tester, Finder f, {bool up = false}) async {
  await tester.scrollUntilVisible(f, up ? -200 : 200, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(setUpEphemeris);

  for (final lang in _languages) {
    testWidgets('[$lang] baby names: profile, by hand, filters', (tester) async {
      await _pump(tester, lang, const BabyNamesScreen());
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.text(l.babyNamesSyllable), findsOneWidget);
      await _reveal(tester, find.text(l.babyNamesTradition));
      expect(find.text(l.babyNamesTradition), findsOneWidget);
      await _reveal(tester, find.text(l.babyNamesByHand), up: true);

      await tester.tap(find.text(l.babyNamesByHand));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('2').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$lang] baby names: common, nearest-sound and empty syllables', (tester) async {
      final l = lookupAppLocalizations(Locale(lang));
      // Ña (Uttara Bhadrapada 4, no names), Ḍa (Pushya 4, nearest sound Da), Ka (Mrigashira 3).
      for (final (nak, pada) in [(25, 4), (7, 4), (4, 3)]) {
        await _pump(tester, lang, BabyNamesScreen(key: ValueKey('$nak$pada'), nakshatra: nak, pada: pada));
        expect(find.text(l.babyNamesSyllable), findsOneWidget);
        if (nak == 25) {
          await _reveal(tester, find.text(l.babyNamesNone));
        }
      }
      final girls = find.text(l.babyNamesFilterGirl);
      await _reveal(tester, girls);
      await tester.tap(girls);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$lang] learn: today, lessons, glossary, lesson page', (tester) async {
      await _pump(tester, lang, const LearnScreen());
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.text(l.learnLessonOfDay), findsOneWidget);

      await tester.tap(find.text(l.learnTabLessons));
      await tester.pumpAndSettle();
      expect(find.text('Feed lesson $lang'), findsOneWidget);
      expect(find.text(l.learnBeginner), findsOneWidget);

      await tester.tap(find.text(l.learnTabGlossary));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text(l.learnNoResults), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'lagna');
      await tester.pumpAndSettle();
      expect(find.text(l.learnNoResults), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('[$lang] lesson pages render', (tester) async {
      await _pump(tester, lang, const LessonScreen(id: 'evidence'));
      expect(find.text(lookupAppLocalizations(Locale(lang)).learnLessonN(30)), findsOneWidget);
      await _pump(tester, lang, const LessonScreen(id: 'feed:extra'));
      expect(find.text('Feed lesson $lang'), findsOneWidget);
    });
  }

  testWidgets('teen mode hides the baby name tool', (tester) async {
    await _pump(
      tester,
      'en',
      const BabyNamesScreen(),
      settings: const AppSettings(activeProfileId: 'b', ageGroup: AgeGroup.teen),
    );
    expect(find.text(lookupAppLocalizations(const Locale('en')).babyNamesAdultsOnly), findsOneWidget);
  });
}
