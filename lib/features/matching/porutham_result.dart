import 'package:flutter/material.dart';

import '../../app/providers.dart';
import '../../core/astro/constants.dart';
import '../../core/astro/settings.dart';
import '../../core/astro/vedic/matching.dart';
import '../../core/astro/vedic/porutham.dart';
import '../../core/i18n/engine_texts.dart';
import '../../core/models/profile.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/i18n.dart';
import '../../ui/widgets/common.dart';
import 'match_checks.dart';

/// The South Indian ten-porutham result for a couple, with the Papasamya and
/// Dasha Sandhi checks.
class PoruthamResultView extends StatelessWidget {
  const PoruthamResultView({super.key, required this.groom, required this.bride, required this.calc});
  final Profile groom;
  final Profile bride;
  final CalcSettings calc;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vedicCalc = calc.copyWith(system: AstroSystem.vedic);
    final gc = chartForProfile(groom, vedicCalc)!;
    final bc = chartForProfile(bride, vedicCalc)!;
    final r = Porutham.match(
      groom: MatchInput(moonLongitude: gc.moon.longitude),
      bride: MatchInput(moonLongitude: bc.moon.longitude),
    );
    final rajjuOk = r.byId('rajju').level != PoruthamLevel.none;
    final vedhaOk = r.byId('vedha').level != PoruthamLevel.none;
    final score = r.score == r.score.roundToDouble() ? r.score.toStringAsFixed(0) : r.score.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          child: Column(
            children: [
              Text(
                l.poruScore(score),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 8),
              // The text above already says the score; the bar would add a stray "45%".
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: r.score / 10,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              if (r.partials > 0) ...[
                const SizedBox(height: 6),
                Text(l.poruPartialNote, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 10),
              Text(
                rajjuOk && vedhaOk ? l.poruKeyOk : l.poruKeyFail(rajjuOk ? 'vedha' : (vedhaOk ? 'rajju' : 'both')),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: l.poruTen,
          icon: Icons.checklist,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.poruTapHint, style: theme.textTheme.bodySmall),
              for (final p in r.items) _PoruthamTile(p: p),
            ],
          ),
        ),
        const NativeSlot(medium: false),
        const SizedBox(height: 10),
        MatchChecks(groom: groom, bride: bride, groomChart: gc, brideChart: bc),
        const SizedBox(height: 10),
        Card(
          child: ExpansionTile(
            shape: const Border(),
            leading: const Icon(Icons.manage_search),
            title: Text(l.aiWhy, style: theme.textTheme.titleSmall),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final (p, c) in [(groom, gc), (bride, bc)]) ...[
                Text(p.name, style: theme.textTheme.titleSmall),
                KeyValueRow(l.rashi, context.names.rashi(c.moon.sign)),
                KeyValueRow(l.nakshatra, '${context.names.nakshatraOf(c.moon.nakshatra)} ${l.pada} ${c.moon.pada}'),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SourceNote(l.poruDisclaimer),
        if (!groom.hasTime || !bride.hasTime) ...[const SizedBox(height: 6), SourceNote(l.matchApproxNote)],
      ],
    );
  }
}

class _PoruthamTile extends StatelessWidget {
  const _PoruthamTile({required this.p});
  final PoruthamResult p;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (icon, color, label) = switch (p.level) {
      PoruthamLevel.match => (Icons.check_circle_outline, theme.colorScheme.primary, l.poruLevelMatch),
      PoruthamLevel.partial => (Icons.adjust, theme.colorScheme.secondary, l.poruLevelPartial),
      PoruthamLevel.none => (Icons.error_outline, theme.colorScheme.error, l.poruLevelNone),
    };
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      shape: const Border(),
      leading: Icon(icon, color: color),
      title: Wrap(
        spacing: 6,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(poruthamName(l, p.id), style: theme.textTheme.titleSmall),
          if (p.isKey)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l.poruKeyTag,
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onTertiaryContainer),
              ),
            ),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color)),
        ],
      ),
      subtitle: Text(poruthamReason(context, p), style: theme.textTheme.bodySmall),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.only(left: 40, bottom: 8),
      children: [
        Text(_about(l, p.id), style: theme.textTheme.bodyMedium),
        if (p.exceptions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.poruExceptions, style: theme.textTheme.titleSmall),
          for (final e in p.exceptions)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    e.applies ? Icons.check : Icons.remove,
                    size: 18,
                    color: e.applies ? theme.colorScheme.primary : theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_exception(l, e.id)}: ${e.applies ? l.kootaApplies : l.kootaNotApplies}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(l.poruExcNote, style: theme.textTheme.bodySmall),
        ] else if (p.level == PoruthamLevel.none) ...[
          const SizedBox(height: 6),
          Text(l.poruNoExceptions, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }

  static String _about(AppLocalizations l, String id) => switch (id) {
    'dina' => l.poruAboutDina,
    'gana' => l.poruAboutGana,
    'mahendra' => l.poruAboutMahendra,
    'streeDeergha' => l.poruAboutStree,
    'yoni' => l.poruAboutYoni,
    'rasi' => l.poruAboutRasi,
    'rasiAdhipati' => l.poruAboutRasiAdhipati,
    'vasya' => l.poruAboutVasya,
    'rajju' => l.poruAboutRajju,
    _ => l.poruAboutVedha,
  };

  static String _exception(AppLocalizations l, String id) => switch (id) {
    'lordsFriendly' => l.poruExcLordsFriendly,
    'starCountOver14' => l.poruExcStarCountOver14,
    _ => l.poruExcSameSign,
  };
}

/// Localized name of a porutham.
String poruthamName(AppLocalizations l, String id) => switch (id) {
  'dina' => l.poruNameDina,
  'gana' => l.poruNameGana,
  'mahendra' => l.poruNameMahendra,
  'streeDeergha' => l.poruNameStree,
  'yoni' => l.poruNameYoni,
  'rasi' => l.poruNameRasi,
  'rasiAdhipati' => l.poruNameRasiAdhipati,
  'vasya' => l.poruNameVasya,
  'rajju' => l.poruNameRajju,
  _ => l.poruNameVedha,
};

/// The one-line reason for a porutham's result, in the app's language.
String poruthamReason(BuildContext context, PoruthamResult p) {
  final l = AppLocalizations.of(context);
  final names = context.names;
  final et = EngineTexts.of(context.languageCode);
  final n = '${p.n}';
  String gana(int g) => et.t('match.gana.$g');
  String yoni(int y) => et.t('match.yoni.$y');
  String rajju(int r) => switch (r) {
    0 => l.poruRajju0,
    1 => l.poruRajju1,
    2 => l.poruRajju2,
    3 => l.poruRajju3,
    _ => l.poruRajju4,
  };
  String sign(int i) => names.rashi(Sign.values[i]);
  String planet(int i) => names.planet(Planet.values[i]);
  return switch (p.reason) {
    'dinaGood' => l.poruDinaGood(n),
    'dinaBad' => l.poruDinaBad(n),
    'dinaSameStar' => switch (p.level) {
      PoruthamLevel.match => l.poruDinaSameGood(names.nakshatra(p.a)),
      PoruthamLevel.partial => l.poruDinaSamePartial(names.nakshatra(p.a)),
      PoruthamLevel.none => l.poruDinaSameBad(names.nakshatra(p.a)),
    },
    'ganaSame' => l.poruGanaSame(gana(p.a)),
    'ganaBothRakshasa' => l.poruGanaBothRakshasa,
    'ganaDevaManushya' => l.poruGanaDevaManushya(gana(p.a), gana(p.b)),
    'ganaRakshasa' => l.poruGanaRakshasa(gana(p.a), gana(p.b)),
    'mahendraGood' => l.poruMahendraGood(n),
    'mahendraBad' => l.poruMahendraBad(n),
    'streeGood' => l.poruStreeGood(n),
    'streePartial' => l.poruStreePartial(n),
    'streeBad' => l.poruStreeBad(n),
    'yoniSame' => l.poruYoniSame(yoni(p.a)),
    'yoniOk' => l.poruYoniOk(yoni(p.a), yoni(p.b)),
    'yoniEnemy' => l.poruYoniEnemy(yoni(p.a), yoni(p.b)),
    'rasiSame' => l.poruRasiSame(sign(p.a)),
    'rasiSeventh' => l.poruRasiSeventh,
    'rasiSeventhBad' => l.poruRasiSeventhBad,
    'rasiGood' => l.poruRasiGood(n),
    'rasiPartial' => l.poruRasiPartial(n),
    'rasiSixEight' => l.poruRasiSixEight(n),
    'rasiTwoTwelve' => l.poruRasiTwoTwelve(n),
    'lordSame' => l.poruLordSame(planet(p.a)),
    'lordFriends' => l.poruLordFriends(planet(p.a), planet(p.b)),
    'lordNeutral' => l.poruLordNeutral(planet(p.a), planet(p.b)),
    'lordEnemies' => l.poruLordEnemies(planet(p.a), planet(p.b)),
    'vasyaGood' => l.poruVasyaGood(sign(p.a), sign(p.b)),
    'vasyaReverse' => l.poruVasyaReverse(sign(p.a), sign(p.b)),
    'vasyaNone' => l.poruVasyaNone(sign(p.a), sign(p.b)),
    'rajjuDifferent' => l.poruRajjuDifferent(rajju(p.a), rajju(p.b)),
    'rajjuSame' => l.poruRajjuSame(rajju(p.a)),
    'vedhaPair' => l.poruVedhaPair(names.nakshatra(p.a), names.nakshatra(p.b)),
    _ => l.poruVedhaNone(names.nakshatra(p.a), names.nakshatra(p.b)),
  };
}
