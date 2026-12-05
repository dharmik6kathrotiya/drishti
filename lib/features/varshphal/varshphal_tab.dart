import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/astro/chart.dart';
import '../../core/astro/settings.dart';
import '../../core/astro/vedic/varshphal.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/charts/chart_diagram.dart';
import '../../ui/format.dart';
import '../../ui/i18n.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/tool_info_button.dart';
import '../profiles/place_search_sheet.dart';

/// Varshphal: the Tajik annual chart for a chosen year of life.
class VarshphalTab extends ConsumerStatefulWidget implements HasToolGuide {
  @override
  String get toolGuideId => 'varshphal';

  const VarshphalTab({super.key, required this.chart, required this.profile});
  final Chart chart;
  final Profile profile;

  @override
  ConsumerState<VarshphalTab> createState() => _VarshphalTabState();
}

class _VarshphalTabState extends ConsumerState<VarshphalTab> {
  /// Completed years at the start of the shown Varsha; null = the current one.
  int? _age;

  /// A place other than the birthplace, if chosen.
  Place? _place;

  (int, Place?, double)? _key;
  VarshphalResult? _result;

  int get _currentAge => Varshphal.ageAt(widget.chart, widget.profile.birthUtc()!, DateTime.now().toUtc());

  VarshphalResult _compute(int age) {
    final key = (age, _place, widget.chart.jd + widget.chart.ayanamsaValue);
    if (_key != key || _result == null) {
      _result = Varshphal.compute(
        widget.chart,
        widget.profile.birthUtc()!,
        age,
        latitude: _place?.latitude,
        longitude: _place?.longitude,
      );
      _key = key;
    }
    return _result!;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = context.names;
    final locale = context.languageCode;
    final settings = ref.watch(settingsProvider);
    final style = settings.chartStyle == ChartStyle.westernWheel ? ChartStyle.northIndian : settings.chartStyle;
    final current = _currentAge;
    final age = _age ?? current;
    final v = _compute(age);
    final tzId = (_place ?? widget.profile.place)?.timezoneId;
    final now = DateTime.now().toUtc();
    String date(DateTime utc) => Fmt.date(utc.toLocal(), locale);
    String one(double x) => x.toStringAsFixed(1);

    String office(TajikOffice o) => switch (o) {
      TajikOffice.janmaLagnaLord => l.varshOfficeJanma,
      TajikOffice.varshaLagnaLord => l.varshOfficeVarsha,
      TajikOffice.munthaLord => l.varshOfficeMuntha,
      TajikOffice.triRashiLord => l.varshOfficeTriRashi,
      TajikOffice.dinaRatriLord => v.dayReturn ? l.varshOfficeDinaRatriDay : l.varshOfficeDinaRatriNight,
    };
    String angle(int a) => switch (a) {
      0 => l.varshAngle0,
      60 => l.varshAngle60,
      90 => l.varshAngle90,
      120 => l.varshAngle120,
      _ => l.varshAngle180,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: l.varshTab,
          icon: Icons.cake_outlined,
          trailing: const ToolInfoButton(toolId: 'varshphal', compact: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: age > 0 ? () => setState(() => _age = age - 1) : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(l.varshYear('${age + 1}'), style: theme.textTheme.titleMedium),
                        Text(
                          l.varshYearRange(date(v.returnUtc), date(v.nextReturnUtc)),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: age < 119 ? () => setState(() => _age = age + 1) : null,
                  ),
                ],
              ),
              if (age != current)
                Center(
                  child: TextButton(onPressed: () => setState(() => _age = null), child: Text(l.varshCurrent)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshReturn,
          icon: Icons.wb_sunny_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshReturnMoment(Fmt.dateTime(v.returnUtc, tzId, locale)), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(l.varshPlace((_place ?? widget.profile.place)?.displayName ?? ''), style: theme.textTheme.bodySmall),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.place_outlined),
                    label: Text(l.varshChangePlace),
                    onPressed: () async {
                      final p = await showPlaceSearch(context);
                      if (p != null) setState(() => _place = p);
                    },
                  ),
                  if (_place != null)
                    TextButton(onPressed: () => setState(() => _place = null), child: Text(l.varshUseBirthplace)),
                ],
              ),
              Text(l.varshPlaceNote, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshChart,
          icon: Icons.grid_view,
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, c) => Center(
                  child: ChartDiagram(chart: v.chart, style: style, size: c.maxWidth.clamp(240, 420)),
                ),
              ),
              const SizedBox(height: 6),
              Text(v.dayReturn ? l.varshDay : l.varshNight, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshMuntha,
          icon: Icons.adjust,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshMunthaIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              KeyValueRow(l.varshSign, names.rashi(v.muntha), highlight: true),
              KeyValueRow(l.varshHouse, '${v.munthaHouse}'),
              KeyValueRow(l.varshLord, names.planet(v.munthaLord)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshOffices,
          icon: Icons.groups_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshOfficesIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              for (final b in v.officeBearers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(office(b.office), style: theme.textTheme.bodyMedium)),
                          Text(
                            names.planet(b.planet),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: b.planet == v.yearLord ? theme.colorScheme.primary : null,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${b.aspectsLagna ? l.varshAspectsLagna : l.varshNoAspectLagna} · '
                        '${l.varshStrength(one(b.strength))}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              const Divider(),
              KeyValueRow(l.varshYearLord, names.planet(v.yearLord), highlight: true),
              const SizedBox(height: 4),
              Text(
                v.yearLordByAspect ? l.varshYearLordRule : l.varshYearLordFallback,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(l.varshYearLordNote, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshMudda,
          icon: Icons.timeline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshMuddaIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              for (final m in v.mudda)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.contains(now) ? '${names.planet(m.lord)} · ${l.varshNow}' : names.planet(m.lord),
                          style: m.contains(now)
                              ? theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)
                              : theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(l.varshYearRange(date(m.start), date(m.end)), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: l.varshAspects,
          icon: Icons.compare_arrows,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varshAspectsIntro, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              if (v.aspects.isEmpty) Text(l.varshNoAspects),
              for (final a in v.aspects)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${names.planet(a.a)} – ${names.planet(a.b)}: ${angle(a.angle)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        '${a.applying ? l.varshApplying : l.varshSeparating} · ${l.varshOrb(one(a.orb))}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: a.applying ? theme.colorScheme.primary : null,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SourceNote(l.varshNote),
      ],
    );
  }
}
