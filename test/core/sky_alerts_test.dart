import 'package:drishti/core/astro/constants.dart';
import 'package:drishti/core/astro/ephemeris.dart';
import 'package:drishti/core/astro/settings.dart';
import 'package:drishti/core/astro/vedic/dasha.dart';
import 'package:drishti/core/astro/vedic/festivals.dart';
import 'package:drishti/core/horoscope/sky_events.dart';
import 'package:drishti/core/models/app_settings.dart';
import 'package:drishti/core/models/profile.dart';
import 'package:drishti/core/services/notification_service.dart';
import 'package:drishti/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers/ephemeris_setup.dart';

const _delhi = Place(
  name: 'New Delhi',
  region: 'Delhi',
  countryCode: 'IN',
  latitude: 28.6139,
  longitude: 77.2090,
  timezoneId: 'Asia/Kolkata',
);

/// UTC to Indian Standard Time.
DateTime _ist(DateTime utc) => utc.add(const Duration(hours: 5, minutes: 30));

void expectNear(DateTime? got, DateTime expected, Duration tolerance, String what) {
  expect(got, isNotNull, reason: what);
  expect(
    got!.difference(expected).abs() <= tolerance,
    isTrue,
    reason: '$what: got $got, expected $expected ± $tolerance',
  );
}

void main() {
  setUpAll(setUpEphemeris);

  group('Eclipses of 2027', () {
    late List<SkyEvent> events;
    setUpAll(() {
      events = SkyEvents.eclipses(
        DateTime.utc(2027),
        DateTime.utc(2028),
        latitude: _delhi.latitude,
        longitude: _delhi.longitude,
      );
    });

    // NASA eclipse catalogue (Espenak), greatest eclipse in TD; TD - UT is
    // about 70 s in 2027, so a 3-minute tolerance covers both.
    test('match the NASA list (dates, times, kinds)', () {
      final expected = [
        (SkyEventType.solarEclipse, DateTime.utc(2027, 2, 6, 16, 0, 47), 'annular'),
        (SkyEventType.lunarEclipse, DateTime.utc(2027, 2, 20, 23, 14, 6), 'penumbral'),
        (SkyEventType.lunarEclipse, DateTime.utc(2027, 7, 18, 16, 4, 9), 'penumbral'),
        (SkyEventType.solarEclipse, DateTime.utc(2027, 8, 2, 10, 7, 49), 'total'),
        (SkyEventType.lunarEclipse, DateTime.utc(2027, 8, 17, 7, 14, 59), 'penumbral'),
      ];
      expect(events.length, expected.length);
      for (var i = 0; i < expected.length; i++) {
        final (type, time, kind) = expected[i];
        expect(events[i].type, type);
        expect(events[i].eclipseKind, kind);
        expectNear(events[i].time, time, const Duration(minutes: 3), 'eclipse $i');
        expect(events[i].start!.isBefore(events[i].time) && events[i].end!.isAfter(events[i].time), isTrue);
      }
    });

    // Local circumstances for New Delhi from timeanddate.com.
    test('2 Aug 2027 solar eclipse is a small partial eclipse in New Delhi', () {
      final v = events[3].visibility!;
      expect(v.visible, isTrue);
      expect(v.kind, 'partial');
      expectNear(_ist(v.start!), DateTime.utc(2027, 8, 2, 15, 53), const Duration(minutes: 2), 'begins');
      expectNear(_ist(v.maximum!), DateTime.utc(2027, 8, 2, 16, 29), const Duration(minutes: 3), 'maximum');
      expectNear(_ist(v.end!), DateTime.utc(2027, 8, 2, 17, 2), const Duration(minutes: 2), 'ends');
      expect(v.magnitude, closeTo(0.169, 0.01));
    });

    test('20-21 Feb 2027 penumbral lunar eclipse is seen from New Delhi', () {
      final v = events[1].visibility!;
      expect(v.visible, isTrue);
      expectNear(_ist(v.start!), DateTime.utc(2027, 2, 21, 2, 42), const Duration(minutes: 2), 'begins');
      expectNear(_ist(v.maximum!), DateTime.utc(2027, 2, 21, 4, 42), const Duration(minutes: 3), 'maximum');
      expectNear(_ist(v.end!), DateTime.utc(2027, 2, 21, 6, 43), const Duration(minutes: 2), 'ends');
    });

    test('daytime eclipses are not visible from New Delhi', () {
      expect(events[0].visibility!.visible, isFalse, reason: '6 Feb annular, after sunset in India');
      expect(events[4].visibility!.visible, isFalse, reason: '17 Aug penumbral, Moon below the horizon');
    });

    test('18 Jul 2027 penumbral eclipse is very shallow', () {
      // NASA lists it as penumbral; timeanddate calls it an "almost" eclipse.
      expect(events[2].visibility!.magnitude ?? 0, lessThan(0.01));
    });

    test('without a place there is no visibility', () {
      expect(SkyEvents.eclipses(DateTime.utc(2027), DateTime.utc(2028)).every((e) => e.visibility == null), isTrue);
    });
  });

  group('Vrats of 2027, New Delhi', () {
    late List<FestivalEvent> year;
    setUpAll(() {
      year = FestivalCalculator(
        latitude: _delhi.latitude,
        longitude: _delhi.longitude,
        timezoneId: _delhi.timezoneId,
      ).year(2027);
    });

    void compare(List<DateTime> got, List<(int, int)> published, Set<int> oneDayOff) {
      expect(got.length, published.length);
      for (var i = 0; i < published.length; i++) {
        final want = DateTime(2027, published[i].$1, published[i].$2);
        final diff = got[i].difference(want).inDays.abs();
        expect(diff, lessThanOrEqualTo(oneDayOff.contains(i) ? 1 : 0), reason: 'got ${got[i]}, expected $want');
      }
    }

    // drikpanchang.com Ekadashi list for New Delhi, 2027 (Smarta dates).
    test('Ekadashi dates match Drik Panchang', () {
      final got = [
        for (final e in year)
          if (e.id.startsWith('ekadashi_')) e.date,
      ];
      compare(
        got,
        const [
          (1, 3), (1, 18), (2, 2), (2, 17), (3, 4), (3, 18), (4, 2), (4, 17), (5, 2), (5, 16), (6, 1), (6, 14), //
          (6, 30), (7, 14), (7, 29), (8, 12), (8, 28), (9, 11), (9, 26), (10, 11), (10, 25), (11, 10), (11, 24),
          (12, 9), (12, 23),
        ],
        // Pausha Putrada: Ekadashi touches the 19 Jan sunrise by about half
        // an hour; Drik keeps 18 Jan for Smarta and 19 Jan for Vaishnava.
        // Vijaya: Ekadashi covers both sunrises (vriddhi); this app keeps
        // the first day, Drik the second.
        {1, 4},
      );
    });

    // drikpanchang.com Pradosh list for New Delhi, 2027.
    test('Pradosh dates match Drik Panchang', () {
      final got = [
        for (final e in year)
          if (e.id == 'pradosh') e.date,
      ];
      compare(
        got,
        const [
          (1, 5), (1, 20), (2, 3), (2, 18), (3, 5), (3, 20), (4, 4), (4, 18), (5, 3), (5, 17), (6, 2), (6, 16), //
          (7, 1), (7, 15), (7, 31), (8, 14), (8, 29), (9, 13), (9, 27), (10, 12), (10, 27), (11, 11), (11, 25),
          (12, 11), (12, 25),
        ],
        // 4-5 Jan: Trayodashi begins 39 min into the 4 Jan pradosh and fills
        // the whole 5 Jan pradosh; Drik picks the second evening.
        {0},
      );
    });
  });

  group('Personal events', () {
    test('Sade Sati changes when Saturn enters sidereal Pisces (29 Mar 2025)', () {
      final from = DateTime.utc(2025, 1, 1), to = DateTime.utc(2025, 6, 1);
      final pisces = DateTime.utc(2025, 3, 29);
      // Aries Moon: Pisces is the 12th sign, so Sade Sati begins.
      final aries = SkyEvents.sadeSatiChanges(Sign.aries, from, to, Ayanamsa.lahiri);
      expect(aries.single.phase, 1);
      expect(aries.single.previousPhase, 0);
      expectNear(aries.single.time, pisces, const Duration(days: 1), 'Aries');
      // Aquarius Moon: from the 1st to the 2nd sign, the last phase.
      final aquarius = SkyEvents.sadeSatiChanges(Sign.aquarius, from, to, Ayanamsa.lahiri);
      expect((aquarius.single.previousPhase, aquarius.single.phase), (2, 3));
      // Capricorn Moon: Saturn leaves the 2nd sign, so Sade Sati ends.
      final capricorn = SkyEvents.sadeSatiChanges(Sign.capricorn, from, to, Ayanamsa.lahiri);
      expect((capricorn.single.previousPhase, capricorn.single.phase), (3, 0));
      // Leo Moon: Pisces is the 8th sign, no Sade Sati change.
      expect(SkyEvents.sadeSatiChanges(Sign.leo, from, to, Ayanamsa.lahiri), isEmpty);
    });

    test('dasha starts agree with the Vimshottari table', () {
      final birth = DateTime.utc(1990, 8, 15, 5);
      final moon = Ephemeris.position(Ephemeris.julianDay(birth), Planet.moon, ayanamsa: Ayanamsa.lahiri).longitude;
      final from = DateTime.utc(2020), to = DateTime.utc(2040);
      final starts = SkyEvents.dashaStarts(birth, moon, from, to);
      final antar = Vimshottari().between(birth, moon, from, to, depth: 2).where((p) => !p.start.isBefore(from));
      final mahaStarts = starts.where((p) => p.level == 1).map((p) => p.start).toSet();
      // Every antardasha start is listed once: as itself, or as the
      // mahadasha that begins at the same moment.
      for (final a in antar) {
        final asSelf = starts.any((p) => p.level == 2 && p.start == a.start && p.lord == a.lord);
        expect(asSelf || mahaStarts.contains(a.start), isTrue, reason: '${a.lord} ${a.start}');
      }
      expect(starts.length, antar.length);
      expect(starts.every((p) => !p.start.isBefore(from) && p.start.isBefore(to)), isTrue);
      for (var i = 1; i < starts.length; i++) {
        expect(starts[i].start.isAfter(starts[i - 1].start), isTrue);
      }
    });
  });

  group('Notification plan', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final profile = Profile(
      id: 'p1',
      name: 'Asha',
      birthDate: DateTime(1990, 8, 15),
      birthHour: 10,
      birthMinute: 30,
      timeAccuracy: TimeAccuracy.exact,
      place: _delhi,
    );

    test('id ranges do not overlap and stay far below Android\'s 500 alarms', () {
      final ranges = NotificationService.idRanges.values.toList()..sort((a, b) => a.$1.compareTo(b.$1));
      for (var i = 1; i < ranges.length; i++) {
        expect(ranges[i - 1].$1 + ranges[i - 1].$2, lessThanOrEqualTo(ranges[i].$1));
      }
      expect(NotificationService.idRanges.keys.toSet(), NotificationType.values.toSet());
      expect(NotificationService.maxPending, lessThan(250));
    });

    List<PlannedAlert> planAll({Set<Planet> planets = defaultAlertPlanets}) {
      final now = tz.TZDateTime(tz.getLocation('Asia/Kolkata'), 2027, 1, 1, 9);
      final calc = FestivalCalculator(
        latitude: _delhi.latitude,
        longitude: _delhi.longitude,
        timezoneId: 'Asia/Kolkata',
      );
      final festivals = [
        for (final f in calc.year(2027))
          if ((f.type == FestivalType.festival || f.type == FestivalType.vrat) && f.date.isBefore(DateTime(2027, 3)))
            (date: f.date, id: f.id, name: f.id, type: f.type),
      ];
      return NotificationService.plan(
        settings: AppSettings(notifications: NotificationType.values.toSet(), alertPlanets: planets),
        profile: profile,
        place: _delhi,
        l: l,
        now: now,
        festivals: festivals,
      );
    }

    test('every type stays inside its own id range, ids are unique', () {
      final alerts = planAll();
      expect(alerts.map((a) => a.id).toSet().length, alerts.length);
      for (final a in alerts) {
        final (base, cap) = NotificationService.idRanges[a.type]!;
        expect(a.id, inInclusiveRange(base, base + cap - 1), reason: a.type.name);
      }
      expect(alerts.length, lessThanOrEqualTo(NotificationService.maxPending));
      for (final t in [
        NotificationType.eclipses,
        NotificationType.ekadashi,
        NotificationType.pradosh,
        NotificationType.festivals,
        NotificationType.transitAlerts,
      ]) {
        expect(alerts.any((a) => a.type == t), isTrue, reason: '${t.name} planned');
      }
    });

    test('eclipse alert comes the evening before and says where it is seen', () {
      final lunar = planAll().firstWhere((a) => a.type == NotificationType.eclipses && a.title.contains('lunar'));
      expect((lunar.when.month, lunar.when.day, lunar.when.hour), (2, 20, 18));
      expect(lunar.body, contains('New Delhi'));
      expect(lunar.body, contains('02:4'));
      expect(lunar.body, contains('astronomy engine'));
      final annular = planAll().firstWhere((a) => a.type == NotificationType.eclipses);
      expect((annular.when.month, annular.when.day), (2, 5));
      expect(annular.body, contains('Not visible'));
    });

    test('Ekadashi and Pradosh come the evening before and are not repeated as festivals', () {
      final alerts = planAll();
      final saphala = alerts.firstWhere((a) => a.type == NotificationType.ekadashi);
      expect((saphala.when.month, saphala.when.day, saphala.when.hour), (1, 2, 18));
      expect(saphala.title, contains('ekadashi_saphala'));
      final festivalBodies = alerts.where((a) => a.type == NotificationType.festivals).map((a) => a.body);
      expect(festivalBodies.any((b) => b.contains('ekadashi_') || b.contains('pradosh')), isFalse);
      // Other vrats (Purnima, Sankashti ...) still come with festivals.
      expect(festivalBodies.any((b) => b.contains('purnima') || b.contains('sankashti')), isTrue);
    });

    test('transit alerts follow the chosen planets and give the source', () {
      final alerts = planAll(planets: {Planet.mercury}).where((a) => a.type == NotificationType.transitAlerts);
      expect(alerts, isNotEmpty);
      expect(alerts.every((a) => a.body.contains('Mercury') && a.body.contains('Lahiri')), isTrue);
    });

    test('dasha and Sade Sati alerts follow the event lists, at 08:00 on the day', () {
      // A birth whose Moon gives a dasha change and a Sade Sati change in
      // the next 400 days is found by trying a few birth dates.
      final now = tz.TZDateTime(tz.getLocation('Asia/Kolkata'), 2027, 1, 1, 9);
      final from = now.toUtc(), to = from.add(const Duration(days: 400));
      for (var m = 1; m <= 12; m++) {
        final p = Profile(id: 'x', name: 'Ravi', birthDate: DateTime(1985, m, 10), birthHour: 6, place: _delhi);
        final birth = p.birthUtc()!;
        final moon = Ephemeris.position(Ephemeris.julianDay(birth), Planet.moon, ayanamsa: Ayanamsa.lahiri).longitude;
        final dashas = SkyEvents.dashaStarts(birth, moon, from, to);
        final sade = SkyEvents.sadeSatiChanges(Sign.fromLongitude(moon), from, to, Ayanamsa.lahiri);
        if (dashas.isEmpty) continue;
        final alerts = NotificationService.plan(
          settings: const AppSettings(notifications: {NotificationType.dashaChange, NotificationType.sadeSati}),
          profile: p,
          place: _delhi,
          l: l,
          now: now,
        );
        final d = alerts.where((a) => a.type == NotificationType.dashaChange).toList();
        expect(d.length, dashas.length);
        for (var i = 0; i < d.length; i++) {
          final day = _ist(dashas[i].start);
          expect((d[i].when.year, d[i].when.month, d[i].when.day, d[i].when.hour), (day.year, day.month, day.day, 8));
          expect(d[i].body, contains('Ravi'));
          expect(d[i].body, contains('Vimshottari'));
        }
        expect(alerts.where((a) => a.type == NotificationType.sadeSati).length, sade.length);
        return;
      }
      fail('no test birth gave a dasha change');
    });

    test('no fear words in any alert', () {
      const words = ['danger', 'beware', 'bad luck', 'malefic', 'afraid', 'fear', 'unlucky', 'warning', 'curse'];
      for (final a in planAll()) {
        final text = '${a.title} ${a.body}'.toLowerCase();
        for (final w in words) {
          expect(text.contains(w), isFalse, reason: '"$w" in ${a.type.name}: $text');
        }
      }
    });
  });

  test('settings keep the chosen alert planets', () {
    final s = AppSettings.fromJson(
      const AppSettings(
        alertPlanets: {Planet.mercury, Planet.saturn},
        notifications: {NotificationType.eclipses},
      ).toJson(),
    );
    expect(s.alertPlanets, {Planet.mercury, Planet.saturn});
    expect(s.notifications, {NotificationType.eclipses});
    expect(AppSettings.fromJson(const {}).alertPlanets, defaultAlertPlanets);
  });
}
