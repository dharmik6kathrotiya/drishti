import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/astro/vedic/festivals.dart';
import '../core/models/app_settings.dart';
import '../core/services/ads_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/store_service.dart';
import '../core/services/telemetry_service.dart';
import '../core/services/widget_service.dart';
import '../features/festivals/festival_texts.dart';
import '../features/panchang/panchang_screen.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';

/// Keeps reminders, the home-screen widget and ads in sync with the user's
/// settings, profile and Panchang place. Refreshes are debounced and run after
/// the first frame so they never delay app start.
class BackgroundRefresh extends ConsumerStatefulWidget {
  const BackgroundRefresh({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<BackgroundRefresh> createState() => _BackgroundRefreshState();
}

class _BackgroundRefreshState extends ConsumerState<BackgroundRefresh> with WidgetsBindingObserver {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _schedule(const Duration(seconds: 2)));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule(const Duration(seconds: 2));
  }

  void _schedule([Duration delay = const Duration(milliseconds: 800)]) {
    _debounce?.cancel();
    _debounce = Timer(delay, _run);
  }

  Future<void> _run() async {
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    if (!settings.onboardingDone) return;
    final l = AppLocalizations.of(context);
    final profile = ref.read(activeProfileProvider);
    final place = ref.read(panchangPlaceProvider);
    // Each step is independent: a failure in one must never block the others.
    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
      } catch (e, s) {
        debugPrint('Background refresh ($name) failed: $e\n$s');
      }
    }

    await step('ads', () => AdsService.instance.init(teen: settings.isTeen));
    await step(
      'telemetry',
      () async => Telemetry.instance.apply(
        allowed: settings.diagnostics,
        teen: settings.isTeen,
        adConsent: await AdsService.instance.hasConsent,
      ),
    );
    // Not awaited: a Play update can take minutes to download.
    unawaited(StoreService.instance.checkForUpdate(readyText: l.updateReady, restartText: l.updateRestart));
    await step('widget', () => WidgetService.refresh(profile: profile, place: place, calc: settings.calc, l: l, theme: settings.theme));
    await step('notifications', () async {
      // Festivals and vrats (all monthly vrats, not only annual festivals)
      // for the festival, Ekadashi and Pradosh reminders.
      var festivals = const <FestivalReminder>[];
      final wanted = {NotificationType.festivals, NotificationType.ekadashi, NotificationType.pradosh};
      if (settings.notifications.any(wanted.contains)) {
        final calc = FestivalCalculator(
          latitude: place.latitude,
          longitude: place.longitude,
          timezoneId: place.timezoneId,
          ayanamsa: settings.calc.ayanamsa,
        );
        final now = DateTime.now();
        final until = now.add(const Duration(days: 60));
        final texts = FestivalTexts.of(l.localeName);
        festivals = [
          for (final year in {now.year, until.year})
            for (final f in calc.year(year))
              if ((f.type == FestivalType.festival || f.type == FestivalType.vrat) &&
                  f.date.isAfter(now) &&
                  f.date.isBefore(until))
                (date: f.date, id: f.id, name: texts.name(f), type: f.type),
        ];
      }
      await NotificationService.instance.reschedule(
        settings: settings,
        profile: profile,
        place: place,
        l: l,
        festivals: festivals,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (_, _) => _schedule());
    ref.listen(activeProfileProvider, (_, _) => _schedule());
    ref.listen(panchangPlaceProvider, (_, _) => _schedule());
    return widget.child;
  }
}
