import 'package:flutter/material.dart';

import '../../core/astro/chart.dart';
import '../../core/astro/vedic/papasamya.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/i18n.dart';
import '../../ui/widgets/common.dart';

/// Papasamya and Dasha Sandhi for a couple (Vedic charts), shown with
/// either matching method.
class MatchChecks extends StatelessWidget {
  const MatchChecks({
    super.key,
    required this.groom,
    required this.bride,
    required this.groomChart,
    required this.brideChart,
  });
  final Profile groom;
  final Profile bride;
  final Chart groomChart;
  final Chart brideChart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = context.names;
    final locale = context.languageCode;
    final papa = Papasamya.compare(groom: groomChart, bride: brideChart);
    final sandhi = DashaSandhi.check(
      groomBirthUtc: groom.birthUtc()!,
      groomMoon: groomChart.moon.longitude,
      brideBirthUtc: bride.birthUtc()!,
      brideMoon: brideChart.moon.longitude,
      now: DateTime.now().toUtc(),
    );
    String num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
    String pts(double v) => l.poruPapaPoints(num(v));
    String from(String f) => switch (f) {
      'lagna' => l.poruFromLagna,
      'moon' => l.poruFromMoon,
      _ => l.poruFromVenus,
    };
    String change(Profile p, DashaChange c) =>
        l.poruSandhiChange(p.name, names.planet(c.from), names.planet(c.to), Fmt.date(c.at.toLocal(), locale));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: l.poruPapaTitle,
          icon: Icons.balance,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.poruPapaIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              for (final (p, side) in [(groom, papa.groom), (bride, papa.bride)])
                Theme(
                  data: theme.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(p.name, style: theme.textTheme.titleSmall),
                    trailing: Text(pts(side.total), style: theme.textTheme.titleSmall),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    children: [
                      for (final x in side.points)
                        Text(
                          '• ${l.poruPapaPoint(names.planet(x.planet), '${x.house}', from(x.from))} (+${num(x.points)})',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(papa.balanced ? l.poruPapaBalanced : l.poruPapaUnbalanced, style: theme.textTheme.bodyMedium),
              if (!papa.withLagna) ...[
                const SizedBox(height: 6),
                Text(l.poruPapaNoLagna, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: l.poruSandhiTitle,
          icon: Icons.swap_calls,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.poruSandhiIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              if (sandhi.flagged) ...[
                Text(l.poruSandhiFound, style: theme.textTheme.bodyMedium),
                for (final (g, b) in sandhi.close) ...[
                  const SizedBox(height: 6),
                  Text('• ${change(groom, g)}', style: theme.textTheme.bodySmall),
                  Text('  ${change(bride, b)}', style: theme.textTheme.bodySmall),
                ],
              ] else ...[
                Text(l.poruSandhiNone, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(l.poruSandhiNext, style: theme.textTheme.titleSmall),
                for (final (p, list) in [(groom, sandhi.groomChanges), (bride, sandhi.brideChanges)])
                  if (list.isNotEmpty) Text('• ${change(p, list.first)}', style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 6),
              Text(l.poruChecksNote, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
