import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/astro/constants.dart';
import '../../core/i18n/astro_names.dart';
import '../../core/models/app_settings.dart';
import '../../core/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/profile_switcher.dart';
import '../../ui/widgets/tool_info_button.dart';
import '../panchang/panchang_screen.dart';

/// Turns notification [type] on or off, asking the OS for permission first
/// when turning it on.
Future<void> setNotification(BuildContext context, WidgetRef ref, NotificationType type, bool on) async {
  if (on && !await NotificationService.instance.requestPermission()) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).notificationsDenied)));
    }
    return;
  }
  ref
      .read(settingsProvider.notifier)
      .update((x) => x.copyWith(notifications: on ? {...x.notifications, type} : ({...x.notifications}..remove(type))));
}

/// Optional alerts for sky events, vrats and the selected profile's dasha
/// and Sade Sati. Every switch is off until the user turns it on.
class SkyAlertsScreen extends ConsumerWidget {
  const SkyAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final place = ref.watch(panchangPlaceProvider);
    final profile = ref.watch(activeProfileProvider);
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final theme = Theme.of(context);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(text, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
    );
    Widget toggle(NotificationType t, String title, String subtitle, {bool enabled = true}) => SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: s.notifications.contains(t),
      onChanged: enabled ? (on) => setNotification(context, ref, t, on) : null,
    );

    final planets = alertPlanetChoices(s.calc.system).where(s.alertPlanets.contains).toList();
    final hasBirth = profile != null && profile.hasDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.skyAlerts),
        actions: const [
          ProfileSwitcherButton(),
          ToolInfoButton(toolId: 'sky_alerts'),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(l.skyAlertsIntro(place.name), style: theme.textTheme.bodySmall),
          ),
          header(l.skyAlertsSky),
          toggle(NotificationType.eclipses, l.alertEclipses, l.alertEclipsesDesc),
          toggle(NotificationType.transitAlerts, l.alertTransits, l.alertTransitsDesc),
          ListTile(
            enabled: s.notifications.contains(NotificationType.transitAlerts),
            contentPadding: const EdgeInsets.only(left: 32, right: 16),
            leading: const Icon(Icons.public),
            title: Text(l.alertPlanets),
            subtitle: Text(planets.map(names.planet).join(', ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickPlanets(context, ref),
          ),
          header(l.skyAlertsVrats),
          toggle(NotificationType.ekadashi, l.alertEkadashi, l.alertEkadashiDesc),
          toggle(NotificationType.pradosh, l.alertPradosh, l.alertPradoshDesc),
          if (profile != null) header(l.skyAlertsFor(profile.name)) else const SizedBox(height: 20),
          if (!hasBirth)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                profile == null ? l.skyAlertsNoProfile : l.skyAlertsNoBirthDate(profile.name),
                style: theme.textTheme.bodySmall,
              ),
            ),
          toggle(NotificationType.dashaChange, l.alertDasha, l.alertDashaDesc, enabled: hasBirth),
          toggle(NotificationType.sadeSati, l.alertSadeSati, l.alertSadeSatiDesc, enabled: hasBirth),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _pickPlanets(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final s = ref.read(settingsProvider);
    final choices = alertPlanetChoices(s.calc.system);
    var picked = {...s.alertPlanets};
    final result = await showDialog<Set<Planet>>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.alertPlanets),
          contentPadding: const EdgeInsets.only(top: 12),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(l.alertPlanetsRecommended, style: Theme.of(c).textTheme.bodySmall),
                ),
                for (final p in choices)
                  CheckboxListTile(
                    title: Text(names.planet(p)),
                    value: picked.contains(p),
                    onChanged: (v) => setState(() => v == true ? picked.add(p) : picked.remove(p)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => setState(() => picked = {...defaultAlertPlanets}),
              child: Text(l.alertPlanetsReset),
            ),
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
            FilledButton(
              onPressed: () => Navigator.pop(c, picked),
              child: Text(MaterialLocalizations.of(c).okButtonLabel),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    // Keep choices for the other system (outer planets) as they were.
    final others = s.alertPlanets.where((p) => !choices.contains(p));
    ref.read(settingsProvider.notifier).update((x) => x.copyWith(alertPlanets: {...others, ...result}));
  }
}
