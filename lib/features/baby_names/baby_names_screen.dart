import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/astro/settings.dart';
import '../../core/content/baby_names/naming.dart';
import '../../core/i18n/astro_names.dart';
import '../../core/models/profile.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/profile_switcher.dart';
import '../../ui/widgets/tool_info_button.dart';

/// Baby name ideas: the traditional first syllable of the Moon's nakshatra
/// pada and well-known names that begin with it. The boy/girl filter is only
/// a list filter the parent chooses; nothing about a baby is read from a chart.
class BabyNamesScreen extends ConsumerStatefulWidget {
  const BabyNamesScreen({super.key, this.nakshatra, this.pada});

  /// Opens with this nakshatra (0..26) and pada (1..4) picked by hand.
  final int? nakshatra;
  final int? pada;

  @override
  ConsumerState<BabyNamesScreen> createState() => _BabyNamesScreenState();
}

class _BabyNamesScreenState extends ConsumerState<BabyNamesScreen> {
  /// False: take the nakshatra from a profile; true: picked by hand.
  late bool _byHand = widget.nakshatra != null;

  /// The profile picked here; null follows the selected profile.
  String? _personId;
  late int _nakshatra = widget.nakshatra ?? 0;
  late int _pada = widget.pada ?? 1;
  NameFilter _filter = NameFilter.all;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = AstroNames.of(lang);
    final settings = ref.watch(settingsProvider);
    final profiles = ref.watch(profilesProvider).where((p) => p.hasDate).toList();
    final active = ref.watch(activeProfileProvider);
    // A new selection in the app bar switcher becomes this screen's person.
    ref.listen(activeProfileProvider, (_, _) => setState(() => _personId = null));

    Profile? person;
    if (!_byHand) {
      final id = _personId ?? (active != null && active.hasDate ? active.id : null);
      person = profiles.where((p) => p.id == id).firstOrNull ?? profiles.firstOrNull;
    }
    final byHand = _byHand || profiles.isEmpty;

    var nakshatra = _nakshatra, pada = _pada;
    if (!byHand && person != null) {
      final chart = chartForProfile(person, settings.calc.copyWith(system: AstroSystem.vedic));
      if (chart != null) (nakshatra, pada, _) = moonSyllable(chart);
    }
    final syllable = syllableFor(nakshatra, pada);

    Widget body;
    if (settings.isTeen) {
      body = EmptyState(icon: Icons.badge_outlined, title: l.babyNamesTitle, message: l.babyNamesAdultsOnly);
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SourceNote(l.babyNamesIntro),
          const SizedBox(height: 12),
          if (profiles.isNotEmpty)
            // Switching to "by hand" starts from the profile's nakshatra and pada.
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (hand, label, icon) in [
                  (false, l.babyNamesFromProfile, Icons.person_outline),
                  (true, l.babyNamesByHand, Icons.edit_outlined),
                ])
                  ChoiceChip(
                    avatar: Icon(icon, size: 18),
                    label: Text(label),
                    selected: byHand == hand,
                    onSelected: (_) => setState(() {
                      _byHand = hand;
                      _nakshatra = nakshatra;
                      _pada = pada;
                    }),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (!byHand && person != null)
            DropdownButtonFormField<String>(
              key: ValueKey('person|${person.id}'),
              isExpanded: true,
              initialValue: person.id,
              decoration: InputDecoration(labelText: l.babyNamesPerson),
              items: [
                for (final p in profiles)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text('${p.name} · ${Fmt.birthSummary(p)}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _personId = v),
            )
          else ...[
            DropdownButtonFormField<int>(
              key: ValueKey('nak|$nakshatra'),
              isExpanded: true,
              initialValue: nakshatra,
              decoration: InputDecoration(labelText: l.babyNamesNakshatra),
              items: [
                for (var i = 0; i < 27; i++) DropdownMenuItem(value: i, child: Text('${i + 1}. ${names.nakshatra(i)}')),
              ],
              onChanged: (v) => setState(() => _nakshatra = v ?? 0),
            ),
            const SizedBox(height: 12),
            Text(l.babyNamesPada, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<int>(
              segments: [for (var p = 1; p <= 4; p++) ButtonSegment(value: p, label: Text('$p'))],
              selected: {pada},
              onSelectionChanged: (s) => setState(() => _pada = s.first),
            ),
          ],
          const SizedBox(height: 16),
          _SyllableCard(
            lang: lang,
            syllable: syllable,
            moonLine: l.babyNamesMoonIn(names.nakshatra(nakshatra), pada),
            approximate: !byHand && person != null && !person.hasTime,
            others: [
              for (var p = 1; p <= 4; p++)
                if (p != pada) (p, syllableFor(nakshatra, p)),
            ],
            onOther: (p) => setState(() {
              _byHand = true;
              _nakshatra = nakshatra;
              _pada = p;
            }),
          ),
          const SizedBox(height: 12),
          _NamesCard(lang: lang, syllable: syllable, filter: _filter, onFilter: (f) => setState(() => _filter = f)),
          const SizedBox(height: 12),
          SourceNote(l.babyNamesVowelNote),
          const SizedBox(height: 6),
          SourceNote(l.babyNamesTradition),
          const BannerSlot(),
        ],
      );
    }

    return InterstitialOnLeave(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.babyNamesTitle),
          actions: const [
            ProfileSwitcherButton(),
            ToolInfoButton(toolId: 'baby_names'),
          ],
        ),
        body: body,
      ),
    );
  }
}

/// The starting syllable in the app's script and in Latin letters.
class _SyllableCard extends StatelessWidget {
  const _SyllableCard({
    required this.lang,
    required this.syllable,
    required this.moonLine,
    required this.approximate,
    required this.others,
    required this.onOther,
  });

  final String lang;
  final NamingSyllable syllable;
  final String moonLine;
  final bool approximate;
  final List<(int, NamingSyllable)> others;
  final ValueChanged<int> onOther;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final main = syllableInScript(lang, syllable);
    // English shows the Devanagari too, as the syllable is traditionally written.
    final second = lang == 'en' ? syllable.devanagari : syllable.latin;
    return SectionCard(
      title: l.babyNamesSyllable,
      icon: Icons.record_voice_over_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(main, style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.primary)),
              Text(second, style: theme.textTheme.headlineSmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(moonLine),
          if (approximate) ...[const SizedBox(height: 6), SourceNote(l.babyNamesApproxNote)],
          const SizedBox(height: 12),
          Text(l.babyNamesOtherPadas, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (p, s) in others)
                ActionChip(
                  label: Text('$p · ${syllableInScript(lang, s)}${lang == 'en' ? '' : ' (${s.latin})'}'),
                  onPressed: () => onOther(p),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Name ideas for the syllable, with the parent's own list filter.
class _NamesCard extends StatelessWidget {
  const _NamesCard({required this.lang, required this.syllable, required this.filter, required this.onFilter});

  final String lang;
  final NamingSyllable syllable;
  final NameFilter filter;
  final ValueChanged<NameFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = namesForSyllable(syllable, NameFilter.all);
    final shown = namesForSyllable(syllable, filter);
    final near = syllable.near == null ? null : syllableByKey(syllable.near!);

    String tag(NameGender g) => switch (g) {
      NameGender.boy => l.babyNamesTagBoy,
      NameGender.girl => l.babyNamesTagGirl,
      NameGender.both => l.babyNamesTagBoth,
    };

    return SectionCard(
      title: l.babyNamesIdeas,
      icon: Icons.format_list_bulleted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (all.names.isEmpty)
            Text(l.babyNamesNone)
          else ...[
            if (all.usedNear && near != null) ...[
              Text(l.babyNamesNearest('${syllableInScript(lang, near)}${lang == 'en' ? '' : ' (${near.latin})'}')),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (f, label) in [
                  (NameFilter.all, l.babyNamesFilterAll),
                  (NameFilter.boy, l.babyNamesFilterBoy),
                  (NameFilter.girl, l.babyNamesFilterGirl),
                ])
                  ChoiceChip(label: Text(label), selected: filter == f, onSelected: (_) => onFilter(f)),
              ],
            ),
            const SizedBox(height: 6),
            SourceNote(l.babyNamesFilterNote),
            const SizedBox(height: 8),
            if (shown.names.isEmpty) Text(l.babyNamesNoneFiltered),
            for (final n in shown.names)
              Builder(
                builder: (context) {
                  final t = babyNameText(lang, n);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: t.name, style: theme.textTheme.titleMedium),
                          if (lang != 'en')
                            TextSpan(
                              text: '  ${n.latin}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                            ),
                        ],
                      ),
                    ),
                    subtitle: Text(t.meaning),
                    trailing: Text(tag(n.gender), style: theme.textTheme.labelSmall),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}
