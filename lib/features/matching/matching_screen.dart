import '../../ui/widgets/reward_gate.dart';
import '../../core/services/ads_service.dart';

import 'package:flutter/material.dart';

import 'koota_detail_sheet.dart';
import 'match_advice_card.dart';
import 'match_checks.dart';
import 'porutham_result.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../reports/report_share.dart';
import '../../app/shell_back.dart';
import '../../core/astro/constants.dart';
import '../../core/astro/settings.dart';
import '../../core/astro/vedic/doshas.dart';
import '../../core/astro/vedic/match_advice.dart';
import '../../core/astro/vedic/matching.dart';
import '../../core/astro/western/aspects.dart';
import '../../core/i18n/engine_texts.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/option_picker.dart';
import '../../ui/widgets/tool_info_button.dart';

class MatchingScreen extends ConsumerStatefulWidget {
  const MatchingScreen({super.key});

  @override
  ConsumerState<MatchingScreen> createState() => _MatchingScreenState();
}

/// The Vedic matching method shown on the Match tab.
enum MatchMethod { ashtakoot, porutham }

class _MatchingScreenState extends ConsumerState<MatchingScreen> {
  String? _boyId;
  String? _girlId;

  /// Chosen matching method; null follows the app language's default.
  MatchMethod? _method;

  /// Porutham is the custom in Tamil Nadu, Andhra, Telangana, Karnataka and
  /// Kerala; Ashtakoot elsewhere.
  static MatchMethod recommendedFor(String languageCode) =>
      const {'ta', 'te', 'kn', 'ml'}.contains(languageCode) ? MatchMethod.porutham : MatchMethod.ashtakoot;

  /// The pair whose result was unlocked with a rewarded ad.
  String? _shownPair;

  /// A result is on screen, so back returns to the form first.
  bool _resultVisible = false;

  bool _back() {
    if (!_resultVisible) return false;
    setState(() => _shownPair = null);
    return true;
  }

  @override
  void initState() {
    super.initState();
    ShellBack.add(3, _back); // the Match tab
    // The selected profile starts on their side (by gender, when known).
    final p = ref.read(activeProfileProvider);
    if (p != null && p.hasDate) {
      if (p.gender == Gender.female) {
        _girlId = p.id;
      } else if (p.gender == Gender.male) {
        _boyId = p.id;
      }
    }
  }

  @override
  void dispose() {
    ShellBack.remove(_back);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final profiles = ref.watch(profilesProvider).where((p) => p.hasDate).toList();

    Widget body;
    _resultVisible = false;
    // The pair whose result is on screen, for the PDF report.
    (Profile, Profile)? shown;
    if (settings.isTeen) {
      body = EmptyState(icon: Icons.favorite_border, title: l.matchTeenTitle, message: l.matchTeenBody);
    } else if (profiles.length < 2) {
      body = EmptyState(
        icon: Icons.people_outline,
        title: l.matchNeedProfilesTitle,
        message: l.matchNeedProfilesBody,
        action: FilledButton(onPressed: () => context.push('/profile/new'), child: Text(l.addProfile)),
      );
    } else {
      final boy = profiles.where((p) => p.id == _boyId).firstOrNull;
      final girl = profiles.where((p) => p.id == _girlId).firstOrNull;
      _resultVisible = boy != null && girl != null && _shownPair == '${boy.id}|${girl.id}';
      if (_resultVisible) shown = (boy!, girl!);
      final vedic = settings.calc.system == AstroSystem.vedic;
      final recommended = recommendedFor(Localizations.localeOf(context).languageCode);
      final method = _method ?? recommended;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l.matchIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          _PersonPicker(
            label: l.groom,
            // One person cannot be matched with themselves.
            profiles: [
              for (final p in profiles)
                if (p.id != _girlId) p,
            ],
            selected: boy,
            onChanged: (p) => setState(() => _boyId = p?.id),
          ),
          const SizedBox(height: 8),
          _PersonPicker(
            label: l.bride,
            profiles: [
              for (final p in profiles)
                if (p.id != _boyId) p,
            ],
            selected: girl,
            onChanged: (p) => setState(() => _girlId = p?.id),
          ),
          if (vedic) ...[
            const SizedBox(height: 8),
            _MethodPicker(method: method, recommended: recommended, onChanged: (m) => setState(() => _method = m)),
          ],
          const SizedBox(height: 16),
          if (boy != null && girl != null && _shownPair != '${boy.id}|${girl.id}')
            FilledButton.icon(
              icon: const Icon(Icons.favorite_outline),
              label: Text(l.rewardShowResult),
              onPressed: () async {
                if (!await watchAdToContinue(context)) return;
                setState(() => _shownPair = '${boy.id}|${girl.id}');
              },
            )
          else if (boy != null && girl != null)
            !vedic
                ? _WesternResult(a: boy, b: girl, calc: settings.calc)
                : method == MatchMethod.porutham
                ? PoruthamResultView(groom: boy, bride: girl, calc: settings.calc)
                : _VedicResult(boy: boy, girl: girl, calc: settings.calc),
          const BannerSlot(),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l.matchTitle),
        actions: [
          if (shown != null)
            Builder(
              // Anchors the iPad share sheet to this button.
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.picture_as_pdf_outlined),
                tooltip: l.reportSharePdf,
                onPressed: () => shareMatchReport(
                  ctx,
                  ref,
                  shown!.$1,
                  shown.$2,
                  porutham:
                      (_method ?? recommendedFor(Localizations.localeOf(ctx).languageCode)) == MatchMethod.porutham,
                ),
              ),
            ),
          const ToolInfoButton(toolId: 'matching'),
        ],
      ),
      body: body,
    );
  }
}

/// Ashtakoot or 10 Porutham, with the recommended one tagged and a guide.
class _MethodPicker extends StatelessWidget {
  const _MethodPicker({required this.method, required this.recommended, required this.onChanged});
  final MatchMethod method;
  final MatchMethod recommended;
  final ValueChanged<MatchMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String label(MatchMethod m) => m == MatchMethod.porutham ? l.poruMethodPorutham : l.poruMethodAshtakoot;
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final m = await showOptionPicker<MatchMethod>(
            context,
            title: l.poruMethod,
            selected: method,
            options: [
              for (final m in MatchMethod.values)
                PickOption(
                  value: m,
                  label: label(m),
                  description: m == MatchMethod.porutham ? l.poruMethodPoruthamDesc : l.poruMethodAshtakootDesc,
                  recommended: m == recommended,
                ),
            ],
          );
          if (m != null) onChanged(m);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
          child: Row(
            children: [
              const Icon(Icons.rule, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.poruMethod, style: theme.textTheme.bodySmall),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(label(method), style: theme.textTheme.titleSmall),
                        if (method == recommended)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l.recommended,
                              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more),
              const ToolInfoButton(toolId: 'porutham', compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonPicker extends StatelessWidget {
  const _PersonPicker({required this.label, required this.profiles, required this.selected, required this.onChanged});
  final String label;
  final List<Profile> profiles;
  final Profile? selected;
  final ValueChanged<Profile?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selected?.id,
      // Without this the longest "name · birth details" item sets the width
      // and overflows on phones.
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final p in profiles)
          DropdownMenuItem(
            value: p.id,
            child: Text('${p.name} · ${Fmt.birthSummary(p)}', overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (id) => onChanged(profiles.where((p) => p.id == id).firstOrNull),
    );
  }
}

class _VedicResult extends StatelessWidget {
  const _VedicResult({required this.boy, required this.girl, required this.calc});
  final Profile boy;
  final Profile girl;
  final CalcSettings calc;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vedicCalc = calc.copyWith(system: AstroSystem.vedic);
    final bc = chartForProfile(boy, vedicCalc)!;
    final gc = chartForProfile(girl, vedicCalc)!;
    final r = Ashtakoot.match(
      boy: MatchInput(moonLongitude: bc.moon.longitude),
      girl: MatchInput(moonLongitude: gc.moon.longitude),
    );
    final bm = Doshas.manglik(bc), gm = Doshas.manglik(gc);
    final et = EngineTexts.of(Localizations.localeOf(context).languageCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          child: Column(
            children: [
              Text(
                '${_fmt(r.total)} / 36',
                style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 4),
              Text(et.verdict(r.total), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: r.total / 36, minHeight: 8, borderRadius: BorderRadius.circular(8)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MatchAdviceCard(
          advice: MatchAdvice.vedic(
            r,
            groomMoon: bc.moon.sign,
            brideMoon: gc.moon.sign,
            groomManglik: bm.present,
            brideManglik: gm.present,
            groomManglikWhy: bm.factorRefs,
            brideManglikWhy: gm.factorRefs,
          ),
        ),
        const SizedBox(height: 10),
        // What each part of the match means in life, without positions.
        SectionCard(
          title: l.matchWhatItMeans,
          icon: Icons.favorite_outline,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(l.kootaTapHint, style: theme.textTheme.bodySmall),
              ),
              for (final k in r.kootas)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showKootaDetail(context, k),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          k.score >= k.max
                              ? Icons.check_circle_outline
                              : (k.score > 0 ? Icons.adjust : Icons.error_outline),
                          size: 20,
                          color: k.score >= k.max
                              ? theme.colorScheme.primary
                              : (k.score > 0 ? theme.colorScheme.secondary : theme.colorScheme.error),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_plain(l, k))),
                        const Icon(Icons.chevron_right, size: 20),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const NativeSlot(medium: false),
        const SizedBox(height: 10),
        SectionCard(
          title: l.manglikComparison,
          icon: Icons.brightness_5_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KeyValueRow(boy.name, bm.present ? l.present : l.notPresent),
              KeyValueRow(girl.name, gm.present ? l.present : l.notPresent),
              const SizedBox(height: 6),
              Text(
                bm.present == gm.present ? l.manglikBalanced : l.manglikUnbalanced,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MatchChecks(groom: boy, bride: girl, groomChart: bc, brideChart: gc),
        const SizedBox(height: 10),
        // The chart reasons: Moon positions, each koota's values and score,
        // exceptions and the Manglik factors.
        Card(
          child: ExpansionTile(
            shape: const Border(),
            leading: const Icon(Icons.manage_search),
            title: Text(l.aiWhy, style: theme.textTheme.titleSmall),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final (p, c) in [(boy, bc), (girl, gc)]) ...[
                Text(p.name, style: theme.textTheme.titleSmall),
                KeyValueRow(l.rashi, et.names.rashi(c.moon.sign)),
                KeyValueRow(l.nakshatra, '${et.names.nakshatraOf(c.moon.nakshatra)} ${l.pada} ${c.moon.pada}'),
                const SizedBox(height: 8),
              ],
              Text(l.kootaDetails, style: theme.textTheme.titleSmall),
              for (final k in r.kootas)
                InkWell(
                  onTap: () => showKootaDetail(context, k),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(et.kootaName(k), style: theme.textTheme.titleSmall)),
                            Text(
                              '${_fmt(k.score)} / ${_fmt(k.max)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: k.score == 0 ? theme.colorScheme.error : theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${l.groom}: ${et.kootaValue(k, boy: true)} · ${l.bride}: ${et.kootaValue(k, boy: false)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(et.kootaMeaning(k), style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              if (r.noteRefs.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l.traditionalExceptions, style: theme.textTheme.titleSmall),
                for (final n in r.noteRefs) Text('• ${et.ref(n)}', style: theme.textTheme.bodySmall),
              ],
              for (final (p, m) in [(boy, bm), (girl, gm)])
                if (m.factorRefs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('${l.manglikComparison} · ${p.name}', style: theme.textTheme.titleSmall),
                  for (final f in et.doshaFactors(m)) Text('• $f', style: theme.textTheme.bodySmall),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SourceNote(l.matchDisclaimer),
        if (!boy.hasTime || !girl.hasTime) ...[const SizedBox(height: 6), SourceNote(l.matchApproxNote)],
      ],
    );
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  /// One koota as a life area and how well it matches.
  static String _plain(AppLocalizations l, KootaResult k) {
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
}

class _WesternResult extends StatelessWidget {
  const _WesternResult({required this.a, required this.b, required this.calc});
  final Profile a;
  final Profile b;
  final CalcSettings calc;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final westCalc = calc.copyWith(system: AstroSystem.western);
    final ca = chartForProfile(a, westCalc)!;
    final cb = chartForProfile(b, westCalc)!;
    const personal = {
      Planet.sun,
      Planet.moon,
      Planet.mercury,
      Planet.venus,
      Planet.mars,
      Planet.jupiter,
      Planet.saturn,
    };
    final aspects = aspectsBetween(
      ca.planets,
      cb.planets,
    ).where((x) => personal.contains(x.a) && personal.contains(x.b)).toList();
    final harmonious = aspects.where((x) => x.type == AspectType.trine || x.type == AspectType.sextile).length;
    final challenging = aspects.where((x) => x.type == AspectType.square || x.type == AspectType.opposition).length;
    final names = EngineTexts.of(Localizations.localeOf(context).languageCode).names;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MatchAdviceCard(
          advice: MatchAdvice.western(aspects, nameA: a.name, nameB: b.name),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: l.synastry,
          icon: Icons.all_inclusive,
          child: Column(
            children: [
              Text(
                harmonious > challenging
                    ? l.matchLevelGood(l.synastry)
                    : (harmonious == challenging ? l.matchLevelPart(l.synastry) : l.matchLevelLow(l.synastry)),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              KeyValueRow(l.harmoniousAspects, '$harmonious', highlight: true),
              KeyValueRow(l.challengingAspects, '$challenging'),
              KeyValueRow(l.conjunctions, '${aspects.where((x) => x.type == AspectType.conjunction).length}'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ExpansionTile(
            shape: const Border(),
            leading: const Icon(Icons.manage_search),
            title: Text(l.aiWhy, style: theme.textTheme.titleSmall),
            subtitle: Text(l.aspectList),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final x in aspects)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          names.isEnglish
                              ? '${a.name}\'s ${names.planet(x.a)} ${x.type.symbol} ${b.name}\'s ${names.planet(x.b)}'
                              : '${a.name}: ${names.planet(x.a)} ${x.type.symbol} ${b.name}: ${names.planet(x.b)}',
                        ),
                      ),
                      Text('${x.orb.toStringAsFixed(1)}°', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SourceNote(l.matchDisclaimer),
      ],
    );
  }
}
