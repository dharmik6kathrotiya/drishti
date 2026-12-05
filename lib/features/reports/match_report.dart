import 'package:flutter/material.dart';

import '../../app/providers.dart';
import '../../core/astro/constants.dart';
import '../../core/astro/settings.dart';
import '../../core/astro/vedic/doshas.dart';
import '../../core/astro/vedic/match_advice.dart';
import '../../core/astro/vedic/matching.dart';
import '../../core/astro/vedic/porutham.dart';
import '../../core/astro/western/aspects.dart';
import '../../core/i18n/engine_texts.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../matching/porutham_result.dart';
import 'kundli_report.dart';
import 'report_layout.dart';

/// The match report: what the matching screen shows for the pair, as pages.
/// Vedic mode: Ashtakoot total, the advice, the koota table, exceptions and
/// Mangal dosha. Western mode: the advice and the synastry aspects. Both end
/// with the matching disclaimer and the honest note. Null when a chart cannot
/// be cast (no birth date).
ReportDoc? matchReport({
  required Profile boy,
  required Profile girl,
  required CalcSettings calc,
  required AppLocalizations l,
  DateTime? now,
  bool porutham = false,
}) {
  final at = (now ?? DateTime.now()).toLocal();
  final vedic = calc.system == AstroSystem.vedic;
  final blocks = !vedic
      ? _western(boy, girl, calc, l)
      : porutham
      ? _porutham(boy, girl, calc, l)
      : _vedic(boy, girl, calc, l);
  if (blocks == null) return null;
  return ReportDoc(
    title: l.reportMatchTitle,
    person: l.reportPair(boy.name, girl.name),
    madeOn: l.reportMadeOn(Fmt.date(at)),
    blocks: [
      ReportBlock(
        ReportTitleBlock(
          title: l.reportMatchTitle,
          name: l.reportPair(boy.name, girl.name),
          lines: [
            '${vedic ? l.groom : boy.name}: ${vedic ? '${boy.name} · ' : ''}${Fmt.birthSummary(boy)}',
            '${vedic ? l.bride : girl.name}: ${vedic ? '${girl.name} · ' : ''}${Fmt.birthSummary(girl)}',
          ],
        ),
      ),
      ReportBlock(ReportText(l.reportPrivacy, small: true), gapBefore: 4),
      ...blocks,
      ReportBlock(ReportNote(vedic && porutham ? l.poruDisclaimer : l.matchDisclaimer), gapBefore: 14),
      if (vedic && (!boy.hasTime || !girl.hasTime)) ReportBlock(ReportNote(l.matchApproxNote), gapBefore: 4),
      ...honestBlocks(l),
    ],
  );
}

String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// The advice card's text: summary, strengths, cautions, steps, remedies and
/// the reasons behind each point.
List<ReportBlock> _adviceBlocks(MatchAdvice advice, AppLocalizations l, EngineTexts et) {
  final reasons = [...advice.strengths, ...advice.cautions].where((p) => p.why.isNotEmpty).toList();
  return [
    ReportBlock.heading(l.matchAdviceTitle),
    ReportBlock(ReportText(et.ref(advice.summary), bold: true)),
    if (advice.strengths.isNotEmpty)
      ...bulletBlocks(l.matchAdviceStrengths, [for (final p in advice.strengths) et.ref(p.text)]),
    if (advice.cautions.isNotEmpty)
      ...bulletBlocks(l.matchAdviceCautions, [for (final p in advice.cautions) et.ref(p.text)]),
    ...bulletBlocks(l.matchAdviceSteps, [for (final s in advice.steps) et.ref(s)]),
    if (advice.remedies.isNotEmpty)
      ...bulletBlocks(l.matchAdviceRemedies, [for (final r in advice.remedies) et.ref(r)]),
    if (reasons.isNotEmpty) ReportBlock(ReportSubheading(l.aiWhy), keepWithNext: true),
    for (final p in reasons)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportText(et.ref(p.text), bold: true),
            ReportBullets([for (final w in p.why) et.ref(w)], small: true),
          ],
        ),
        gapBefore: 4,
      ),
  ];
}

/// The ten-porutham result, as the Match tab shows it when the user chose
/// that method.
List<ReportBlock>? _porutham(Profile groom, Profile bride, CalcSettings calc, AppLocalizations l) {
  final vedicCalc = calc.copyWith(system: AstroSystem.vedic);
  final gc = chartForProfile(groom, vedicCalc);
  final bc = chartForProfile(bride, vedicCalc);
  if (gc == null || bc == null) return null;
  final et = EngineTexts.of(l.localeName);
  final r = Porutham.match(
    groom: MatchInput(moonLongitude: gc.moon.longitude),
    bride: MatchInput(moonLongitude: bc.moon.longitude),
  );
  final rajjuOk = r.byId('rajju').level != PoruthamLevel.none;
  final vedhaOk = r.byId('vedha').level != PoruthamLevel.none;
  String level(PoruthamLevel v) => switch (v) {
    PoruthamLevel.match => l.poruLevelMatch,
    PoruthamLevel.partial => l.poruLevelPartial,
    PoruthamLevel.none => l.poruLevelNone,
  };
  return [
    ReportBlock(
      ReportScore(
        score: _fmt(r.score),
        max: 10,
        verdict: rajjuOk && vedhaOk ? l.poruKeyOk : l.poruKeyFail(rajjuOk ? 'vedha' : (vedhaOk ? 'rajju' : 'both')),
      ),
      gapBefore: 12,
    ),
    if (r.partials > 0) ReportBlock(ReportText(l.poruPartialNote, small: true), gapBefore: 4),
    ReportBlock.heading(l.poruTen),
    // The reasons name stars and signs, which need the page's own context.
    ReportBlock(
      Builder(
        builder: (context) => ReportTable(
          headers: [l.reportColKoota, l.reportColPoints, ''],
          rows: [
            for (final p in r.items)
              [
                p.isKey ? '${poruthamName(l, p.id)} (${l.poruKeyTag})' : poruthamName(l, p.id),
                level(p.level),
                poruthamReason(context, p),
              ],
          ],
          flex: const [2, 1.4, 4],
        ),
      ),
    ),
    // The Moon positions behind the poruthams.
    ReportBlock(
      ReportTable(
        headers: ['', l.rashi, l.nakshatra],
        rows: [
          for (final (p, c) in [(groom, gc), (bride, bc)])
            [p.name, et.names.rashi(c.moon.sign), '${et.names.nakshatraOf(c.moon.nakshatra)} ${l.pada} ${c.moon.pada}'],
        ],
        flex: const [2, 2, 2.4],
      ),
      gapBefore: 12,
    ),
  ];
}

List<ReportBlock>? _vedic(Profile boy, Profile girl, CalcSettings calc, AppLocalizations l) {
  final vedicCalc = calc.copyWith(system: AstroSystem.vedic);
  final bc = chartForProfile(boy, vedicCalc);
  final gc = chartForProfile(girl, vedicCalc);
  if (bc == null || gc == null) return null;
  final et = EngineTexts.of(l.localeName);
  final r = Ashtakoot.match(
    boy: MatchInput(moonLongitude: bc.moon.longitude),
    girl: MatchInput(moonLongitude: gc.moon.longitude),
  );
  final bm = Doshas.manglik(bc), gm = Doshas.manglik(gc);
  final advice = MatchAdvice.vedic(
    r,
    groomMoon: bc.moon.sign,
    brideMoon: gc.moon.sign,
    groomManglik: bm.present,
    brideManglik: gm.present,
    groomManglikWhy: bm.factorRefs,
    brideManglikWhy: gm.factorRefs,
  );

  return [
    ReportBlock(ReportScore(score: _fmt(r.total), max: 36, verdict: et.verdict(r.total)), gapBefore: 12),
    ..._adviceBlocks(advice, l, et),
    ReportBlock.heading(l.matchWhatItMeans),
    ...bulletBlocks(null, [for (final k in r.kootas) _plain(l, k)]),
    ReportBlock.heading(l.kootaDetails),
    ReportBlock(
      ReportTable(
        headers: [l.reportColKoota, l.groom, l.bride, l.reportColPoints],
        rows: [
          for (final k in r.kootas)
            [
              '${et.kootaName(k)}\n${et.kootaMeaning(k)}',
              et.kootaValue(k, boy: true),
              et.kootaValue(k, boy: false),
              '${_fmt(k.score)} / ${_fmt(k.max)}',
            ],
          [l.reportTotal, '', '', '${_fmt(r.total)} / 36'],
        ],
        flex: const [3.6, 1.6, 1.6, 1],
        emphasis: {r.kootas.length},
      ),
    ),
    if (r.noteRefs.isNotEmpty)
      ReportBlock(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportSubheading(l.traditionalExceptions),
            ReportBullets([for (final n in r.noteRefs) et.ref(n)]),
          ],
        ),
      ),
    ReportBlock.heading(l.manglikComparison),
    ReportBlock(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportKeyValues([
            (boy.name, bm.present ? l.present : l.notPresent),
            (girl.name, gm.present ? l.present : l.notPresent),
          ]),
          ReportText(bm.present == gm.present ? l.manglikBalanced : l.manglikUnbalanced, small: true),
        ],
      ),
    ),
    for (final (p, m) in [(boy, bm), (girl, gm)])
      if (m.factorRefs.isNotEmpty)
        ReportBlock(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [ReportText(p.name, bold: true), ReportBullets(et.doshaFactors(m), small: true)],
          ),
        ),
    // The Moon positions behind the kootas.
    ReportBlock(
      ReportTable(
        headers: ['', l.rashi, l.nakshatra],
        rows: [
          for (final (p, c) in [(boy, bc), (girl, gc)])
            [p.name, et.names.rashi(c.moon.sign), '${et.names.nakshatraOf(c.moon.nakshatra)} ${l.pada} ${c.moon.pada}'],
        ],
        flex: const [2, 2, 2.4],
      ),
      gapBefore: 12,
    ),
  ];
}

/// One koota as a life area and how well it matches (as on the screen).
String _plain(AppLocalizations l, KootaResult k) {
  final area = switch (k.id) {
    'varna' => l.matchAreaVarna,
    'vashya' => l.matchAreaVashya,
    'tara' => l.matchAreaTara,
    'yoni' => l.matchAreaYoni,
    'maitri' => l.matchAreaMaitri,
    'gana' => l.matchAreaGana,
    'bhakoot' => l.matchAreaBhakoot,
    _ => l.matchAreaNadi,
  };
  if (k.score >= k.max) return l.matchLevelGood(area);
  return k.score > 0 ? l.matchLevelPart(area) : l.matchLevelLow(area);
}

List<ReportBlock>? _western(Profile a, Profile b, CalcSettings calc, AppLocalizations l) {
  final westCalc = calc.copyWith(system: AstroSystem.western);
  final ca = chartForProfile(a, westCalc);
  final cb = chartForProfile(b, westCalc);
  if (ca == null || cb == null) return null;
  final et = EngineTexts.of(l.localeName);
  final names = et.names;
  const personal = {Planet.sun, Planet.moon, Planet.mercury, Planet.venus, Planet.mars, Planet.jupiter, Planet.saturn};
  final aspects = aspectsBetween(
    ca.planets,
    cb.planets,
  ).where((x) => personal.contains(x.a) && personal.contains(x.b)).toList();
  final harmonious = aspects.where((x) => x.type == AspectType.trine || x.type == AspectType.sextile).length;
  final challenging = aspects.where((x) => x.type == AspectType.square || x.type == AspectType.opposition).length;

  return [
    ..._adviceBlocks(MatchAdvice.western(aspects, nameA: a.name, nameB: b.name), l, et),
    ReportBlock.heading(l.synastry),
    ReportBlock(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportText(
            harmonious > challenging
                ? l.matchLevelGood(l.synastry)
                : (harmonious == challenging ? l.matchLevelPart(l.synastry) : l.matchLevelLow(l.synastry)),
            bold: true,
          ),
          ReportKeyValues(
            [
              (l.harmoniousAspects, '$harmonious'),
              (l.challengingAspects, '$challenging'),
              (l.conjunctions, '${aspects.where((x) => x.type == AspectType.conjunction).length}'),
            ],
            highlight: const {0},
          ),
        ],
      ),
    ),
    ReportBlock(ReportSubheading(l.aspectList), keepWithNext: true, gapBefore: 12),
    for (final chunk in chunked(aspects, 20))
      ReportBlock(
        ReportTable(
          headers: [a.name, l.reportColAspect, b.name, l.reportColOrb],
          rows: [
            for (final x in chunk)
              [
                names.planet(x.a),
                '${x.type.symbol} ${aspectName(l, x.type)}'.trim(),
                names.planet(x.b),
                '${x.orb.toStringAsFixed(1)}°',
              ],
          ],
          flex: const [2, 2.4, 2, 1],
        ),
        gapBefore: 4,
      ),
  ];
}
