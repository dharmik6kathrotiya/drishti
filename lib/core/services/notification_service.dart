import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../astro/constants.dart';
import '../astro/ephemeris.dart';
import '../astro/settings.dart';
import '../astro/vedic/festivals.dart';
import '../astro/vedic/panchang.dart';
import '../horoscope/horoscope_generator.dart';
import '../horoscope/sky_events.dart';
import '../i18n/astro_names.dart';
import '../i18n/engine_texts.dart';
import '../models/app_settings.dart';
import '../models/profile.dart';

/// A festival or vrat day to remind about, with its name in the app language.
typedef FestivalReminder = ({DateTime date, String id, String name, FestivalType type});

/// One notification ready to be scheduled.
class PlannedAlert {
  const PlannedAlert(this.id, this.type, this.when, this.title, this.body);
  final int id;
  final NotificationType type;
  final tz.TZDateTime when;
  final String title;
  final String body;
}

/// Opt-in local reminders. Everything is computed on the phone and scheduled
/// ahead of time (a week of daily items, weeks to a year of sky alerts); the
/// app refreshes the schedule whenever it is opened or settings change.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'drishti_daily',
    'Daily reminders',
    channelDescription: 'Horoscope, Panchang and timing reminders you turned on',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    styleInformation: BigTextStyleInformation(''),
  );
  static const _details = NotificationDetails(android: _channel, iOS: DarwinNotificationDetails());

  /// Id range per notification type: (first id, most pending at once). Each
  /// type owns its own thousand, so ranges never overlap, and the caps add
  /// up to [maxPending], far below Android's limit of 500 alarms per app.
  static const idRanges = <NotificationType, (int, int)>{
    NotificationType.dailyHoroscope: (1000, 7),
    NotificationType.panchang: (2000, 7),
    NotificationType.rahuKaal: (3000, 7),
    NotificationType.transitAlerts: (4000, 30),
    NotificationType.festivals: (5000, 60),
    NotificationType.eclipses: (6000, 12),
    NotificationType.ekadashi: (7000, 8),
    NotificationType.pradosh: (8000, 8),
    NotificationType.dashaChange: (9000, 10),
    NotificationType.sadeSati: (10000, 6),
  };

  /// Most notifications that can be pending at once.
  static int get maxPending => idRanges.values.fold(0, (sum, r) => sum + r.$2);

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// Asks the OS for permission (Android 13+, iOS). Only called when the user
  /// turns a reminder on.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, sound: true) ?? false;
    return true;
  }

  /// Cancels every scheduled reminder (used by "Delete all data").
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
  }

  /// Rebuilds the whole schedule from the current settings.
  Future<void> reschedule({
    required AppSettings settings,
    required Profile? profile,
    required Place place,
    required AppLocalizations l,
    List<FestivalReminder> festivals = const [],
  }) async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAllPendingNotifications();
    if (settings.notifications.isEmpty) return;
    final alerts = plan(
      settings: settings,
      profile: profile,
      place: place,
      l: l,
      festivals: festivals,
      now: tz.TZDateTime.now(tz.getLocation(place.timezoneId)),
    );
    for (final a in alerts) {
      await _plugin.zonedSchedule(
        id: a.id,
        scheduledDate: a.when,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: a.title,
        body: a.body,
      );
    }
  }

  /// Works out every notification to schedule from [now] on, without
  /// touching the plugin (so it can be tested).
  static List<PlannedAlert> plan({
    required AppSettings settings,
    required Profile? profile,
    required Place place,
    required AppLocalizations l,
    required tz.TZDateTime now,
    List<FestivalReminder> festivals = const [],
  }) {
    final enabled = settings.notifications;
    final out = <PlannedAlert>[];
    if (enabled.isEmpty) return out;

    final loc = now.location;
    final today = DateTime(now.year, now.month, now.day);
    final names = AstroNames.of(l.localeName);
    final counts = <NotificationType, int>{};

    // Adds an alert in [type]'s id range; false once the range is full.
    bool add(NotificationType type, tz.TZDateTime when, String title, String body) {
      final (base, cap) = idRanges[type]!;
      final i = counts[type] ?? 0;
      if (i >= cap) return false;
      if (!when.isAfter(now)) return true;
      out.add(PlannedAlert(base + i, type, when, title, body));
      counts[type] = i + 1;
      return true;
    }

    tz.TZDateTime local(DateTime d, int hour) => tz.TZDateTime(loc, d.year, d.month, d.day, hour);
    tz.TZDateTime eveBefore(DateTime d) => local(d.subtract(const Duration(days: 1)), 18);
    // A personal or sky event shown on its day: at 08:00, or at the event
    // itself if 08:00 has already passed.
    tz.TZDateTime onTheDay(DateTime utc) {
      final t = tz.TZDateTime.from(utc, loc);
      final morning = local(t, 8);
      return morning.isAfter(now) ? morning : t;
    }

    for (var d = 0; d < 7; d++) {
      final date = today.add(Duration(days: d));
      final offset = tz.TZDateTime(loc, date.year, date.month, date.day, 12).timeZoneOffset;
      final p = PanchangCalculator.compute(
        date: date,
        latitude: place.latitude,
        longitude: place.longitude,
        utcOffset: offset,
        ayanamsa: settings.calc.ayanamsa,
      );
      final sunrise = tz.TZDateTime.from(p.sunrise, loc);
      final morning = local(date, 7);
      final morningTime = sunrise.isAfter(morning) ? sunrise : morning;

      if (enabled.contains(NotificationType.panchang)) {
        add(
          NotificationType.panchang,
          morningTime,
          l.notifPanchangTitle(names.vara(p.vara)),
          '${names.pakshaFromEnglish(p.paksha)} ${names.tithi(p.tithi.index)} · ${names.nakshatra(p.nakshatra.index)} · ${l.rahuKaal} '
          '${_hm(tz.TZDateTime.from(p.rahuKaal.start, loc))}–${_hm(tz.TZDateTime.from(p.rahuKaal.end, loc))}',
        );
      }
      if (enabled.contains(NotificationType.rahuKaal)) {
        final start = tz.TZDateTime.from(p.rahuKaal.start, loc);
        add(
          NotificationType.rahuKaal,
          start.subtract(const Duration(minutes: 5)),
          l.notifRahuKaalTitle,
          l.notifRahuKaalBody(_hm(start), _hm(tz.TZDateTime.from(p.rahuKaal.end, loc))),
        );
      }
      if (enabled.contains(NotificationType.dailyHoroscope) && profile != null && profile.hasDate) {
        final h = generate(
          subject: HoroscopeSubject.fromProfile(profile),
          period: HoroscopePeriod.daily,
          date: date,
          settings: settings.calc,
          utcOffset: offset,
          languageCode: l.localeName,
        );
        add(
          NotificationType.dailyHoroscope,
          morningTime.add(const Duration(minutes: 1)),
          l.notifHoroscopeTitle(profile.name),
          h.summary,
        );
      }
    }

    final from = now.toUtc();
    final ayanamsaName = EngineTexts.of(l.localeName).ayanamsaLabel(settings.calc.ayanamsa);

    if (enabled.contains(NotificationType.transitAlerts)) {
      final to = from.add(const Duration(days: 45));
      final ayan = settings.calc.system == AstroSystem.vedic ? settings.calc.ayanamsa : null;
      final zodiac = ayan != null ? l.alertZodiacSidereal(ayanamsaName) : l.alertZodiacTropical;
      final planets = alertPlanetChoices(settings.calc.system).where(settings.alertPlanets.contains).toList();
      final events = [
        ...SkyEvents.ingresses(from, to, planets, ayanamsa: ayan, node: settings.calc.nodeType),
        ...SkyEvents.stations(from, to, ayanamsa: ayan, planets: planets),
      ]..sort((a, b) => a.time.compareTo(b.time));
      for (final e in events) {
        final at = tz.TZDateTime.from(e.time, loc);
        // Late-night and early-morning events are announced at a waking hour
        // the same day; the body gives the exact time.
        final when = at.hour < 7
            ? local(at, 8)
            : at.hour >= 22
            ? local(at, 20)
            : at;
        final planet = e.planet == null ? '' : names.planet(e.planet!);
        final sign = e.sign == null ? '' : (ayan != null ? names.rashi(e.sign!) : names.sign(e.sign!));
        final what = switch (e.type) {
          SkyEventType.ingress => l.notifIngress(planet, sign),
          SkyEventType.stationRetrograde => l.notifRetro(planet, sign),
          SkyEventType.stationDirect => l.notifDirect(planet, sign),
          _ => '',
        };
        if (what.isEmpty) continue;
        if (!add(
          NotificationType.transitAlerts,
          when,
          l.notifTransitTitle,
          '$what\n${l.alertTransitSource(_hm(at), zodiac)}',
        )) {
          break;
        }
      }
    }

    if (enabled.contains(NotificationType.eclipses)) {
      final events = SkyEvents.eclipses(
        from,
        from.add(const Duration(days: 400)),
        latitude: place.latitude,
        longitude: place.longitude,
      );
      for (final e in events) {
        final solar = e.type == SkyEventType.solarEclipse;
        final kind = e.eclipseKind ?? 'partial';
        final v = e.visibility ?? EclipseVisibility.none;
        final title = l.alertEclipseTitle(solar ? l.alertSolarEclipse(kind) : l.alertLunarEclipse(kind));
        final lines = <String>[
          if (v.visible)
            l.alertEclipseSeen(
              place.name,
              v.kind ?? kind,
              _hm(tz.TZDateTime.from(v.start!, loc)),
              _hm(tz.TZDateTime.from(v.end!, loc)),
              _hm(tz.TZDateTime.from(v.maximum!, loc)),
            )
          else
            l.alertEclipseNotSeen(place.name, _hm(tz.TZDateTime.from(e.time, loc))),
          if (kind == 'penumbral') l.alertPenumbralNote,
          l.alertEclipseSource,
        ];
        final day = tz.TZDateTime.from(v.visible ? v.start! : e.time, loc);
        if (!add(NotificationType.eclipses, eveBefore(day), title, lines.join('\n'))) break;
      }
    }

    // Festival and vrat days (the list covers the next weeks).
    for (final f in festivals) {
      final isEkadashi = f.id.startsWith('ekadashi_');
      final isPradosh = f.id == 'pradosh';
      if (isEkadashi && enabled.contains(NotificationType.ekadashi)) {
        add(NotificationType.ekadashi, eveBefore(f.date), l.alertVratTitle(f.name), l.alertEkadashiBody(place.name));
      } else if (isPradosh && enabled.contains(NotificationType.pradosh)) {
        add(NotificationType.pradosh, eveBefore(f.date), l.alertVratTitle(f.name), l.alertPradoshBody(place.name));
      } else if (enabled.contains(NotificationType.festivals) &&
          (f.type == FestivalType.festival || f.type == FestivalType.vrat)) {
        final eve = tz.TZDateTime(loc, f.date.year, f.date.month, f.date.day).subtract(const Duration(hours: 5));
        add(NotificationType.festivals, eve, l.notifFestivalTitle, l.notifFestivalBody(f.name));
      }
    }

    // Personal alerts for the selected profile (sidereal, Vimshottari).
    final birth = profile?.hasDate == true ? profile!.birthUtc() : null;
    if (birth != null &&
        (enabled.contains(NotificationType.dashaChange) || enabled.contains(NotificationType.sadeSati))) {
      final ayanamsa = settings.calc.ayanamsa;
      final moon = Ephemeris.position(Ephemeris.julianDay(birth), Planet.moon, ayanamsa: ayanamsa).longitude;
      final to = from.add(const Duration(days: 400));
      if (enabled.contains(NotificationType.dashaChange)) {
        for (final p in SkyEvents.dashaStarts(birth, moon, from, to)) {
          final body = p.level == 1
              ? l.alertMahadashaBody(profile!.name, names.planet(p.lord))
              : l.alertAntardashaBody(profile!.name, names.planet(p.parent!.lord), names.planet(p.lord));
          if (!add(
            NotificationType.dashaChange,
            onTheDay(p.start),
            l.alertDashaTitle,
            '$body\n${l.alertDashaSource}',
          )) {
            break;
          }
        }
      }
      if (enabled.contains(NotificationType.sadeSati)) {
        for (final c in SkyEvents.sadeSatiChanges(Sign.fromLongitude(moon), from, to, ayanamsa)) {
          final sign = names.rashi(c.sign);
          final body = c.phase > 0
              ? l.alertSadeSatiPhase(profile!.name, sign, c.phase)
              : l.alertSadeSatiEnd(profile!.name, sign);
          final text = '$body\n${l.alertSadeSatiSource(ayanamsaName)}';
          if (!add(NotificationType.sadeSati, onTheDay(c.time), l.alertSadeSatiTitle, text)) break;
        }
      }
    }

    return out;
  }

  static String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
