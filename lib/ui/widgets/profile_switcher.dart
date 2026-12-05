import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import 'reward_gate.dart';

/// Makes [profile] the selected profile, which Today, numerology, remedies,
/// tarot and the AI guide follow. Switching to someone else offers the
/// rewarded ad first; going back to your own ("Me") profile is always free.
/// True when [profile] is now selected.
Future<bool> selectProfile(BuildContext context, WidgetRef ref, Profile profile) async {
  final current = ref.read(activeProfileProvider);
  if (current?.id == profile.id) return true;
  if (!profile.isSelf && !await watchAdToContinue(context)) return false;
  ref.read(settingsProvider.notifier).update((s) => s.copyWith(activeProfileId: () => profile.id));
  return true;
}

/// A compact chip for app bars: the selected profile's initial and name.
/// Tapping it opens [showProfilePicker].
class ProfileSwitcherButton extends ConsumerWidget {
  const ProfileSwitcherButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Tooltip(
        message: l.switchProfile,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showProfilePicker(context),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 140),
            padding: const EdgeInsets.fromLTRB(4, 4, 6, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfileAvatar(profile: profile, radius: 12),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(profile.name, style: theme.textTheme.labelLarge, overflow: TextOverflow.ellipsis),
                ),
                const Icon(Icons.arrow_drop_down, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile's first letter in a tinted circle.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.radius = 20});
  final Profile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
      child: Text(
        profile.name.isEmpty ? '?' : profile.name.characters.first.toUpperCase(),
        style: TextStyle(color: theme.colorScheme.primary, fontSize: radius, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Bottom sheet listing every profile; tapping one selects it.
Future<void> showProfilePicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _ProfilePickerSheet(),
);

class _ProfilePickerSheet extends ConsumerWidget {
  const _ProfilePickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profiles = ref.watch(profilesProvider);
    final activeId = ref.watch(activeProfileProvider)?.id;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(l.selectProfile, style: theme.textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l.selectProfileInfo, style: theme.textTheme.bodySmall),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in profiles)
                    ListTile(
                      leading: ProfileAvatar(profile: p),
                      title: Row(
                        children: [
                          Flexible(child: Text(p.name, overflow: TextOverflow.ellipsis)),
                          if (p.isSelf) ...[
                            const SizedBox(width: 6),
                            Chip(label: Text(l.me), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        Fmt.birthSummary(p).isEmpty ? l.onlyName : Fmt.birthSummary(p),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      selected: p.id == activeId,
                      trailing: p.id == activeId ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
                      onTap: () async {
                        if (await selectProfile(context, ref, p) && context.mounted) Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text(l.addProfile),
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/profile/new');
                      },
                    ),
                  ),
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.manage_accounts_outlined),
                      label: Text(l.manageProfiles),
                      onPressed: () {
                        Navigator.pop(context);
                        context.go('/kundli');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
