import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/i18n/astro_names.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/common.dart';
import '../panchang/panchang_screen.dart';
import 'moon_phase_disc.dart';
import 'sky_now.dart';
import 'sky_now_screen.dart';

/// Compact "Sky today" card for the Today screen; opens the Sky now screen.
class SkyTodayCard extends ConsumerWidget {
  const SkyTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final place = ref.watch(panchangPlaceProvider);
    final vedic = ref.watch(settingsProvider.select((s) => s.calc.sidereal));
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    // Shared for a quarter of an hour so rebuilds stay cheap.
    final at = skyMoment(DateTime.now(), minutes: 15);
    final moon = ref.watch(skyMoonProvider(at));
    final retro = SkyNowCalculator.retrogradeAt(at, vedic: vedic);
    final now = DateTime.now().toUtc();
    final voc = moon.voidOfCourse;
    final showVoid = voc.activeAt(now) || voc.start.difference(now).inHours < 12;

    return SectionCard(
      title: l.skyTodayTitle,
      icon: Icons.nightlight_outlined,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/sky'),
      child: Row(
        children: [
          MoonPhaseDisc(
            elongation: moon.elongation,
            size: 56,
            southern: place.latitude < 0,
            label: moonPhaseLabel(l, moon.phase),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${moonPhaseLabel(l, moon.phase)} · ${l.skyLit((moon.illumination * 100).round().toString())}',
                  style: theme.textTheme.titleSmall,
                ),
                Text(l.skyMoonInSign(names.signDisplay(moon.sign, vedic: vedic))),
                if (showVoid) Text(voidStatus(l, voc, now, place.timezoneId), style: theme.textTheme.bodySmall),
                Text(
                  retro.isEmpty ? l.skyNoRetroShort : l.skyRetroList(retro.map(names.planet).join(', ')),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
