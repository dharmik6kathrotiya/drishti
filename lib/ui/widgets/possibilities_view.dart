import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/horoscope/possibilities.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';

String possibilityLabel(AppLocalizations l, SituationGroup g) => switch (g) {
  SituationGroup.married => l.possMarried,
  SituationGroup.partnered => l.possPartnered,
  SituationGroup.single => l.possSingle,
  SituationGroup.unmarried => l.possUnmarried,
  SituationGroup.job => l.possJob,
  SituationGroup.business => l.possBusiness,
  SituationGroup.student => l.possStudent,
  SituationGroup.homemaker => l.possHomemaker,
  SituationGroup.retired => l.possRetired,
  SituationGroup.seeking => l.possSeeking,
  SituationGroup.home => l.possHome,
};

String relationshipLabel(AppLocalizations l, RelationshipStatus r) => switch (r) {
  RelationshipStatus.married => l.possMarried,
  RelationshipStatus.partnered => l.possPartnered,
  RelationshipStatus.single => l.possSingle,
};

String workLabel(AppLocalizations l, WorkStatus w) => switch (w) {
  WorkStatus.job => l.possJob,
  WorkStatus.business => l.possBusiness,
  WorkStatus.student => l.possStudent,
  WorkStatus.homemaker => l.possHomemaker,
  WorkStatus.retired => l.possRetired,
  WorkStatus.seeking => l.possSeeking,
};

/// "If you are married / in a job…" lines that fit [profile]'s life
/// situation (all of them while it is not set), then one "Be careful" line.
class PossibilitiesView extends ConsumerWidget {
  const PossibilitiesView({super.key, required this.profile, required this.possibilities, this.careful, this.title});

  final Profile? profile;
  final List<Possibility> possibilities;
  final String? careful;

  /// Header above the lines; defaults to "What it could mean".
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final teen = ref.watch(settingsProvider.select((s) => s.isTeen));
    // The latest saved copy, so a change in the sheet shows at once.
    final p = profile == null ? null : (profileById(ref.watch(profilesProvider), profile!.id) ?? profile);
    final situation = LifeSituation.of(p, teenUser: teen);
    final shown = situation.filter(possibilities);
    if (shown.isEmpty && careful == null) return const SizedBox.shrink();
    final unknown = shown.any((x) => !situation.knows(x.kind));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shown.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(title ?? l.possTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final x in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${possibilityLabel(l, x.group)}: ',
                      style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                    ),
                    TextSpan(text: x.text),
                  ],
                ),
              ),
            ),
        ],
        if (careful != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: theme.colorScheme.tertiary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l.possBeCareful}: ',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: careful),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (p != null && shown.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
              icon: Icon(unknown ? Icons.person_search_outlined : Icons.edit_outlined, size: 18),
              label: Text(unknown ? l.possSetSituation : l.possChangeSituation),
              onPressed: () => showLifeSituationSheet(context, p),
            ),
          ),
      ],
    );
  }
}

/// Bottom sheet to set a profile's optional life situation. Saves at once.
Future<void> showLifeSituationSheet(BuildContext context, Profile profile) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _LifeSituationSheet(profileId: profile.id),
);

class _LifeSituationSheet extends ConsumerWidget {
  const _LifeSituationSheet({required this.profileId});
  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = profileById(ref.watch(profilesProvider), profileId);
    if (p == null) return const SizedBox.shrink();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${l.possLifeSituation} · ${p.name}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            LifeSituationPicker(profile: p, onChanged: (updated) => ref.read(profilesProvider.notifier).save(updated)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.possDone)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chips for relationship and work status. Tapping a selected chip clears
/// it. Relationship is not asked for minors.
class LifeSituationPicker extends ConsumerWidget {
  const LifeSituationPicker({super.key, required this.profile, required this.onChanged});
  final Profile profile;
  final ValueChanged<Profile> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final teen = ref.watch(settingsProvider.select((s) => s.isTeen));
    final minor = profile.isMinorAt(DateTime.now()) || (profile.isSelf && teen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.possLifeSituationInfo, style: theme.textTheme.bodySmall),
        if (!minor) ...[
          const SizedBox(height: 12),
          Text(l.possRelationship, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final r in RelationshipStatus.values)
                ChoiceChip(
                  label: Text(relationshipLabel(l, r)),
                  selected: profile.relationship == r,
                  onSelected: (v) => onChanged(profile.copyWith(relationship: () => v ? r : null)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(l.possWork, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final w in WorkStatus.values)
              ChoiceChip(
                label: Text(workLabel(l, w)),
                selected: profile.work == w,
                onSelected: (v) => onChanged(profile.copyWith(work: () => v ? w : null)),
              ),
          ],
        ),
      ],
    );
  }
}
