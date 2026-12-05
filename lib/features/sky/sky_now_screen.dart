import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/astro/constants.dart';
import '../../core/horoscope/sky_events.dart';
import '../../core/i18n/astro_names.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/tool_info_button.dart';
import '../panchang/panchang_screen.dart';
import 'moon_phase_disc.dart';
import 'sky_now.dart';

/// Rounds down to [minutes] so repeated builds share one calculation.
DateTime skyMoment(DateTime t, {int minutes = 1}) {
  final u = t.toUtc();
  return DateTime.utc(u.year, u.month, u.day, u.hour, u.minute - u.minute % minutes);
}

/// The Moon at a moment, in the user's zodiac (sidereal for Vedic).
final skyMoonProvider = Provider.autoDispose.family<MoonNow, DateTime>((ref, at) {
  final calc = ref.watch(settingsProvider.select((s) => s.calc));
  return SkyNowCalculator.moon(at, ayanamsa: calc.sidereal ? calc.ayanamsa : null);
});

/// Retrogrades with station dates and the next 30 days of events (slower).
final skyPlanetsProvider = FutureProvider.autoDispose.family<PlanetsNow, DateTime>((ref, at) async {
  final calc = ref.watch(settingsProvider.select((s) => s.calc));
  // Let the page paint before the station search runs.
  await Future<void>.delayed(const Duration(milliseconds: 32));
  return SkyNowCalculator.planets(at, ayanamsa: calc.sidereal ? calc.ayanamsa : null, node: calc.nodeType);
});

String moonPhaseLabel(AppLocalizations l, MoonPhaseName p) => switch (p) {
  MoonPhaseName.newMoon => l.skyPhaseNew,
  MoonPhaseName.waxingCrescent => l.skyPhaseWaxingCrescent,
  MoonPhaseName.firstQuarter => l.skyPhaseFirstQuarter,
  MoonPhaseName.waxingGibbous => l.skyPhaseWaxingGibbous,
  MoonPhaseName.fullMoon => l.skyPhaseFull,
  MoonPhaseName.waningGibbous => l.skyPhaseWaningGibbous,
  MoonPhaseName.lastQuarter => l.skyPhaseLastQuarter,
  MoonPhaseName.waningCrescent => l.skyPhaseWaningCrescent,
};

String majorAspectLabel(AppLocalizations l, MajorAspect a) => switch (a) {
  MajorAspect.conjunction => l.skyAspectConjunction,
  MajorAspect.sextile => l.skyAspectSextile,
  MajorAspect.square => l.skyAspectSquare,
  MajorAspect.trine => l.skyAspectTrine,
  MajorAspect.opposition => l.skyAspectOpposition,
};

/// One line describing the void-of-course Moon (now, or the next one).
String voidStatus(AppLocalizations l, VoidOfCourse v, DateTime now, String tzId) => v.activeAt(now)
    ? l.skyVoidNow(Fmt.dateTime(v.end, tzId))
    : l.skyVoidNext(Fmt.dateTime(v.start, tzId), Fmt.dateTime(v.end, tzId));

class SkyNowScreen extends ConsumerStatefulWidget {
  const SkyNowScreen({super.key});

  @override
  ConsumerState<SkyNowScreen> createState() => _SkyNowScreenState();
}

class _SkyNowScreenState extends ConsumerState<SkyNowScreen> {
  DateTime _at = skyMoment(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final place = ref.watch(panchangPlaceProvider);
    final calc = ref.watch(settingsProvider.select((s) => s.calc));
    final vedic = calc.sidereal;
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final tzId = place.timezoneId;
    final moon = ref.watch(skyMoonProvider(_at));
    final planets = ref.watch(skyPlanetsProvider(_at));
    String sign(Sign s) => names.signDisplay(s, vedic: vedic);
    // Inside a sentence that already has brackets: one name only.
    String plainSign(Sign s) => vedic || !names.isEnglish ? names.rashi(s) : names.sign(s);
    String when(DateTime utc) => Fmt.dateTime(utc, tzId);
    final voc = moon.voidOfCourse;

    return InterstitialOnLeave(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.skyNowTitle),
          actions: [
            const ToolInfoButton(toolId: 'sky_now'),
            IconButton(
              tooltip: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() => _at = skyMoment(DateTime.now())),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text('${l.skyTimesFor(place.name)} · ${Fmt.dateTime(_at, tzId)}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            SectionCard(
              title: l.skyMoonPhase,
              icon: Icons.brightness_3_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MoonPhaseDisc(
                        elongation: moon.elongation,
                        southern: place.latitude < 0,
                        label: moonPhaseLabel(l, moon.phase),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(moonPhaseLabel(l, moon.phase), style: theme.textTheme.titleLarge),
                            Text(l.skyLit((moon.illumination * 100).round().toString())),
                            const SizedBox(height: 8),
                            Text(l.skyMoonInSign(sign(moon.sign)), style: theme.textTheme.titleSmall),
                            Text(l.skyMoonEnters(sign(moon.nextSign), when(moon.signEnds))),
                            Text(vedic ? l.skyZodiacSidereal : l.skyZodiacTropical, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(l.skyNextPhases, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  for (final (p, t) in moon.nextPhases) KeyValueRow(moonPhaseLabel(l, p), when(t)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: l.skyVoidTitle,
              icon: Icons.radio_button_unchecked,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voidStatus(l, voc, DateTime.now().toUtc(), tzId),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: voc.activeAt(DateTime.now().toUtc()) ? theme.colorScheme.primary : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (voc.planet != null)
                    Text(l.skyVoidLastAspect(majorAspectLabel(l, voc.aspect!), names.planet(voc.planet!)))
                  else
                    Text(l.skyVoidWholeSign),
                  Text('${sign(voc.sign)} → ${sign(voc.nextSign)}', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  SourceNote(l.skyVoidExplain),
                ],
              ),
            ),
            const SizedBox(height: 12),
            planets.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('$e'),
              data: (data) => Column(
                children: [
                  SectionCard(
                    title: l.skyRetroTitle,
                    icon: Icons.u_turn_left,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (data.retrogrades.isEmpty) Text(l.skyRetroNone),
                        for (final r in data.retrogrades) ...[
                          Text('${names.planet(r.planet)} · ${sign(r.sign)}', style: theme.textTheme.titleSmall),
                          if (r.stationedRetrograde != null) Text(l.skyRetroSince(when(r.stationedRetrograde!))),
                          if (r.stationsDirect != null) Text(l.skyRetroUntil(when(r.stationsDirect!))),
                          const SizedBox(height: 8),
                        ],
                        SourceNote(l.skyRetroExplain),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    title: l.skyUpcomingTitle,
                    icon: Icons.event_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (data.upcoming.isEmpty) Text(l.skyUpcomingNone),
                        // The event text is long and the date short, so the
                        // text gets most of the width.
                        for (final e in data.upcoming)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: Text(_eventText(l, names, e, plainSign))),
                                const SizedBox(width: 12),
                                Text(when(e.time), style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SourceNote(l.skyNote),
            const BannerSlot(),
          ],
        ),
      ),
    );
  }

  static String _eventText(AppLocalizations l, AstroNames names, SkyEvent e, String Function(Sign) sign) {
    final planet = names.planet(e.planet!);
    final s = sign(e.sign!);
    return switch (e.type) {
      SkyEventType.stationRetrograde => l.skyEventRetro(planet, s),
      SkyEventType.stationDirect => l.skyEventDirect(planet, s),
      _ => l.skyEventIngress(planet, s),
    };
  }
}
