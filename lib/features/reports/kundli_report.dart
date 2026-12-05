import 'package:flutter/material.dart';

import '../../core/astro/chart.dart';
import '../../core/astro/constants.dart';
import '../../core/astro/settings.dart';
import '../../core/astro/vedic/dasha.dart';
import '../../core/astro/vedic/divisional.dart';
import '../../core/astro/vedic/doshas.dart';
import '../../core/astro/vedic/yogas.dart';
import '../../core/astro/western/aspects.dart';
import '../../core/i18n/engine_texts.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/charts/chart_diagram.dart';
import '../../ui/format.dart';
import 'report_layout.dart';

/// The Kundli (birth chart) report of one person, made from the same
/// calculations and chart painters as the chart screen. Vedic mode: birth
/// details, D1 and D9, planets, Vimshottari dasha, yogas and doshas. Western
/// mode: the wheel, planets and aspects. Both end with the honest note.
ReportDoc kundliReport({
  required Profile profile,
  required Chart chart,
  required AppSettings settings,
  required AppLocalizations l,
  DateTime? now,
}) {
  final at = (now ?? DateTime.now()).toUtc();
  final vedic = settings.calc.system == AstroSystem.vedic;
  final et = EngineTexts.of(l.localeName);
  final title = vedic ? l.reportKundliTitle : l.reportChartTitle;
  final blocks = <ReportBlock>[
    ..._titleBlocks(profile, chart, settings, l, et, title, vedic),
    ..._chartBlocks(chart, settings, l, et, vedic),
    ..._planetBlocks(chart, l, et, vedic),
    if (vedic) ..._dashaBlocks(profile, chart, l, et, at),
    if (vedic) ..._yogaBlocks(chart, l, et),
    if (vedic) ..._doshaBlocks(profile, chart, settings, l, et, at),
    if (!vedic) ..._aspectBlocks(chart, l, et),
    ...honestBlocks(l),
  ];
  return ReportDoc(title: title, person: profile.name, madeOn: l.reportMadeOn(Fmt.date(at.toLocal())), blocks: blocks);
}

/// The closing note every report ends with.
List<ReportBlock> honestBlocks(AppLocalizations l) => [
  ReportBlock.heading(l.reportHonestTitle),
  ReportBlock(ReportNote(l.reportHonestBody)),
];

List<ReportBlock> _titleBlocks(
  Profile p,
  Chart chart,
  AppSettings settings,
  AppLocalizations l,
  EngineTexts et,
  String title,
  bool vedic,
) {
  final names = et.names;
  final calc = settings.calc;
  return [
    ReportBlock(
      ReportTitleBlock(
        title: title,
        name: p.name,
        lines: [
          '${l.birthDetails}: ${Fmt.birthSummary(p)}',
          vedic
              ? '${l.ayanamsaLabel}: ${et.ayanamsaLabel(calc.ayanamsa)} ${formatDms(chart.ayanamsaValue)}'
              : '${l.houseSystem}: ${et.houseLabel(calc.westernHouses)}',
        ],
      ),
    ),
    if (!p.canCastFullChart) ReportBlock(ReportNote(p.hasDate && !p.hasTime ? l.unknownTimeNote : l.noPlaceNote)),
    ReportBlock.heading(l.keyFacts),
    ReportBlock(
      ReportKeyValues(
        [
          if (chart.ascendant != null)
            (
              vedic ? l.lagna : l.ascendant,
              '${names.signDisplay(chart.ascendantSign!, vedic: vedic)} ${formatDms(chart.ascendant! % 30, seconds: false)}',
            ),
          (vedic ? l.rashi : l.sunSign, names.signDisplay(vedic ? chart.moon.sign : chart.sun.sign, vedic: vedic)),
          if (!vedic) (l.moonSign, names.signDisplay(chart.moon.sign, vedic: false)),
          if (vedic) (l.nakshatra, '${names.nakshatraOf(chart.moon.nakshatra)} · ${l.pada} ${chart.moon.pada}'),
          if (vedic) (l.nakshatraLord, names.planet(chart.moon.nakshatra.lord)),
          if (vedic) (l.sunSignSidereal, names.signDisplay(chart.sun.sign, vedic: true)),
        ],
        highlight: {0, if (chart.ascendant != null) 1},
      ),
    ),
    ReportBlock(ReportText(l.reportPrivacy, small: true)),
  ];
}

/// D1 and D9 in the chart style the user picked, or the Western wheel.
List<ReportBlock> _chartBlocks(Chart chart, AppSettings settings, AppLocalizations l, EngineTexts et, bool vedic) {
  if (!vedic) {
    return [
      ReportBlock.heading(l.tabChart),
      ReportBlock(
        Center(
          child: ChartDiagram(chart: chart, style: ChartStyle.westernWheel, size: 360),
        ),
      ),
    ];
  }
  // Same rule as the chart screen: the wheel is not an Indian style.
  final style = settings.chartStyle == ChartStyle.westernWheel ? ChartStyle.northIndian : settings.chartStyle;
  Widget one(Varga v) => Builder(
    builder: (context) {
      final s = ReportStyles.of(context);
      return Column(
        children: [
          ChartDiagram(chart: chart, style: style, varga: v, size: 250),
          const SizedBox(height: 4),
          Text('${v.code} · ${et.vargaName(v)}', style: s.strong, textAlign: TextAlign.center),
          Text(et.vargaSignifies(v), style: s.small, textAlign: TextAlign.center),
        ],
      );
    },
  );
  return [
    ReportBlock.heading('${l.tabChart} · ${et.chartStyleLabel(style)}'),
    ReportBlock(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: one(Varga.d1)),
          const SizedBox(width: 16),
          Expanded(child: one(Varga.d9)),
        ],
      ),
    ),
  ];
}

List<ReportBlock> _planetBlocks(Chart chart, AppLocalizations l, EngineTexts et, bool vedic) {
  final names = et.names;
  String sign(double lon) => names.signDisplay(Sign.fromLongitude(lon), vedic: vedic);
  final rows = <List<String>>[
    if (chart.ascendant != null)
      [
        vedic ? l.lagna : l.ascendant,
        sign(chart.ascendant!),
        formatDms(chart.ascendant! % 30, seconds: false),
        if (vedic)
          '${names.nakshatraOf(Nakshatra.fromLongitude(chart.ascendant!))} ${Nakshatra.padaOf(chart.ascendant!)}',
        '1',
        '',
      ],
    for (final p in chart.planets.values)
      [
        names.planet(p.planet),
        sign(p.longitude),
        formatDms(p.longitude % 30, seconds: false),
        if (vedic) '${names.nakshatraOf(p.nakshatra)} ${p.pada}',
        p.house?.toString() ?? '–',
        [
          if (p.isRetrograde && !p.planet.isNode) '℞ ${l.retrograde}',
          if (p.isExalted) l.exalted,
          if (p.isDebilitated) l.debilitated,
          if (p.isOwnSign) l.ownSign,
        ].join(', '),
      ],
  ];
  return [
    ReportBlock.heading(l.tabPlanets),
    ReportBlock(
      ReportTable(
        headers: [
          l.planet,
          l.reportColSign,
          l.reportColDegree,
          if (vedic) '${l.nakshatra} (${l.pada})',
          l.house,
          l.reportColNotes,
        ],
        rows: rows,
        flex: vedic ? const [1.7, 2.1, 1.1, 2.3, 0.9, 1.9] : const [1.8, 2.3, 1.2, 0.9, 2.2],
      ),
    ),
    ReportBlock(ReportText(l.planetsFootnote, small: true)),
  ];
}

List<ReportBlock> _dashaBlocks(Profile profile, Chart chart, AppLocalizations l, EngineTexts et, DateTime now) {
  final birth = profile.birthUtc()!;
  final moon = chart.moon.longitude;
  final system = Vimshottari();
  String name(DashaPeriod p) => et.names.planet(p.lord);
  String chain(DashaPeriod p) => [for (DashaPeriod? x = p; x != null; x = x.parent) name(x)].reversed.join(' / ');
  final running = system.runningAt(birth, moon, now);
  final coming = [
    for (final p in system.upcoming(birth, moon, now, level: 3)) (l.pratyantardasha, p),
    for (final p in system.upcoming(birth, moon, now, level: 2, count: 1)) (l.antardasha, p),
    for (final p in system.upcoming(birth, moon, now, level: 1, count: 1)) (l.mahadasha, p),
  ];
  final mahas = system.mahadashas(birth, moon).where((m) => m.end.isAfter(now) && m.end.isAfter(birth)).toList();
  final current = mahas.where((m) => m.contains(now)).firstOrNull;
  final subs = current == null ? <DashaPeriod>[] : system.subPeriods(current);
  return [
    ReportBlock.heading('${l.tabDasha} · ${et.dashaName('Vimshottari')}'),
    ReportBlock(ReportText(et.dashaDesc('Vimshottari'), small: true)),
    if (!profile.hasTime) ReportBlock(ReportNote(l.dashaApproxNote)),
    if (running.isNotEmpty)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(l.runningNow),
            ReportKeyValues(
              [
                for (final p in running)
                  (
                    [l.mahadasha, l.antardasha, l.pratyantardasha][p.level - 1],
                    '${name(p)} · ${l.untilDate(Fmt.date(p.end))}',
                  ),
              ],
              highlight: const {0},
            ),
          ],
        ),
      ),
    if (coming.isNotEmpty)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(l.dashaComingNext),
            ReportKeyValues([
              for (final (label, p) in coming) (label, '${chain(p)} · ${l.dashaFromDate(Fmt.date(p.start))}'),
            ]),
          ],
        ),
      ),
    if (mahas.isNotEmpty)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(l.reportMainPeriods),
            const SizedBox(height: 3),
            ReportTable(
              headers: [l.mahadasha, l.reportColFrom, l.reportColTo],
              rows: [
                for (final m in mahas) [name(m), Fmt.date(m.start.isBefore(birth) ? birth : m.start), Fmt.date(m.end)],
              ],
              flex: const [2, 1.5, 1.5],
              emphasis: {
                for (final (i, m) in mahas.indexed)
                  if (m.contains(now)) i,
              },
            ),
          ],
        ),
      ),
    if (current != null)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(l.reportSubPeriodsOf(name(current))),
            const SizedBox(height: 3),
            ReportTable(
              headers: [l.antardasha, l.reportColFrom, l.reportColTo],
              rows: [
                for (final a in subs) ['${name(current)} / ${name(a)}', Fmt.date(a.start), Fmt.date(a.end)],
              ],
              flex: const [2, 1.5, 1.5],
              emphasis: {
                for (final (i, a) in subs.indexed)
                  if (a.contains(now)) i,
              },
            ),
          ],
        ),
      ),
  ];
}

List<ReportBlock> _yogaBlocks(Chart chart, AppLocalizations l, EngineTexts et) {
  final yogas = YogaDetector.detect(chart);
  return [
    ReportBlock.heading(l.tabYogas),
    ReportBlock(ReportText(l.yogasIntro, small: true)),
    ReportBlock(ReportText(et.raw('yoga.fewer'), small: true), gapBefore: 3),
    if (yogas.isEmpty) ReportBlock(ReportText(l.noYogasFound)),
    for (final y in yogas)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(et.yogaName(y)),
            ReportText(et.yogaMeaning(y)),
            if (et.yogaNote(y) != null) ReportText(et.yogaNote(y)!, small: true),
            ReportText('${l.aiWhy} ${et.yogaReason(y)}', small: true),
          ],
        ),
      ),
  ];
}

List<ReportBlock> _doshaBlocks(
  Profile profile,
  Chart chart,
  AppSettings settings,
  AppLocalizations l,
  EngineTexts et,
  DateTime now,
) {
  final ayanamsa = settings.calc.ayanamsa;
  final sadeSati = Doshas.sadeSati(chart.moon.sign, now, ayanamsa);
  final periods = Doshas.sadeSatiPeriods(chart.moon.sign, profile.birthUtc()!, DateTime.utc(now.year + 40), ayanamsa);
  ReportBlock dosha(DoshaReport r) {
    final mitigations = et.doshaMitigations(r);
    return ReportBlock(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSubheading(et.doshaName(r), trailing: r.present ? l.present : l.notPresent),
          ReportText(et.doshaSummary(r)),
          ReportBullets(et.doshaFactors(r)),
          if (mitigations.isNotEmpty) ...[
            const SizedBox(height: 3),
            ReportText(l.mitigatingFactors, bold: true),
            ReportBullets(mitigations),
          ],
          if (r.source.isNotEmpty) ReportText(et.doshaSource(r), small: true),
        ],
      ),
    );
  }

  return [
    ReportBlock.heading(l.tabDoshas),
    ReportBlock(ReportText(l.doshaIntro, small: true)),
    dosha(Doshas.manglik(chart)),
    ReportBlock(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSubheading(l.sadeSati, trailing: sadeSati.running ? l.present : l.notPresent),
          ReportText(
            sadeSati.running
                ? l.sadeSatiRunning(sadeSati.phase, et.names.rashi(sadeSati.saturnSign))
                : l.sadeSatiNotRunning(et.names.rashi(sadeSati.saturnSign), sadeSati.houseFromMoon),
          ),
          if (sadeSati.smallPanoti) ReportText(l.dhaiyaNote(sadeSati.houseFromMoon)),
          const SizedBox(height: 3),
          ReportText(l.sadeSatiPeriods, bold: true),
          ReportBullets([for (final (s, e) in periods) '${Fmt.dateShort(s)} → ${Fmt.dateShort(e)}']),
          ReportText(l.sadeSatiSource, small: true),
        ],
      ),
    ),
    dosha(Doshas.kaalSarp(chart)),
  ];
}

/// Name of a major aspect in the app's language.
String aspectName(AppLocalizations l, AspectType t) => switch (t) {
  AspectType.conjunction => l.reportAspectConjunction,
  AspectType.sextile => l.reportAspectSextile,
  AspectType.square => l.reportAspectSquare,
  AspectType.trine => l.reportAspectTrine,
  AspectType.opposition => l.reportAspectOpposition,
  // Minor aspects have no translated name; their symbol stands alone.
  _ => '',
};

List<ReportBlock> _aspectBlocks(Chart chart, AppLocalizations l, EngineTexts et) {
  final aspects = aspectsBetween(chart.planets, null, orbs: const AspectOrbs(includeMinor: false));
  final names = et.names;
  return [
    ReportBlock.heading(l.reportAspectsHeading),
    ReportBlock(ReportText(l.reportAspectsNote, small: true)),
    for (final chunk in chunked(aspects, 20))
      ReportBlock(
        ReportTable(
          headers: [l.planet, l.reportColAspect, l.planet, l.reportColOrb],
          rows: [
            for (final a in chunk)
              [
                names.planet(a.a),
                '${a.type.symbol} ${aspectName(l, a.type)}',
                names.planet(a.b),
                '${a.orb.toStringAsFixed(1)}°',
              ],
          ],
          flex: const [2, 2.4, 2, 1],
        ),
        gapBefore: 4,
      ),
  ];
}
