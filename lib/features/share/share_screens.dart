import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/services/ads_service.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/providers.dart';
import '../../core/models/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/tool_info_button.dart';

/// Profiles are shared phone-to-phone as a compact code (QR or text). Nothing
/// passes through a server. Notes, life events and life situation are never
/// included.
class ProfileCodec {
  ProfileCodec._();
  static const prefix = 'DRISHTI1:';

  static String encode(Profile p) {
    final json = p.toJson()
      ..remove('id')
      ..remove('self')
      ..remove('notes')
      ..remove('events')
      ..remove('rel')
      ..remove('rs')
      ..remove('ws');
    return prefix + base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  }

  static Profile? decode(String code) {
    final c = code.trim();
    final i = c.indexOf(prefix);
    if (i < 0) return null;
    var body = c.substring(i + prefix.length).split(RegExp(r'\s')).first;
    body = body.padRight((body.length + 3) ~/ 4 * 4, '=');
    try {
      final map = jsonDecode(utf8.decode(base64Url.decode(body))) as Map;
      // A code comes from someone else: keep only the fields a share carries,
      // so it can't mark itself as "me" or bring hidden notes or life events.
      for (final k in const ['self', 'notes', 'events', 'rel', 'rs', 'ws']) {
        map.remove(k);
      }
      map['id'] = ProfilesNotifier.newId();
      final p = Profile.fromJson(map);
      return isSafe(p) ? p : null;
    } catch (_) {
      return null;
    }
  }

  /// Values the editor itself could produce. Anything else (an unknown time
  /// zone, an impossible hour, a latitude of 1000) would break the screens
  /// that calculate from the profile, so such a code is rejected.
  static bool isSafe(Profile p) {
    final name = p.name.trim();
    if (name.isEmpty || name.length > 100) return false;
    final d = p.birthDate;
    if (d != null && (d.isBefore(DateTime(1800)) || d.isAfter(DateTime(2100, 12, 31)))) return false;
    final h = p.birthHour, m = p.birthMinute;
    if (h != null && (h < 0 || h > 23)) return false;
    if (m != null && (m < 0 || m > 59)) return false;
    if (p.birthSecond < 0 || p.birthSecond > 59) return false;
    final off = p.utcOffsetOverrideMinutes;
    if (off != null && off.abs() > 14 * 60) return false;
    final place = p.place;
    if (place != null) {
      if (place.name.length > 200 || place.region.length > 200 || place.countryCode.length > 3) return false;
      if (!place.latitude.isFinite || place.latitude.abs() > 90) return false;
      if (!place.longitude.isFinite || place.longitude.abs() > 180) return false;
      try {
        tz.getLocation(place.timezoneId);
      } catch (_) {
        return false;
      }
    }
    return true;
  }
}

class ShareProfileScreen extends ConsumerWidget {
  const ShareProfileScreen({super.key, required this.profileId});
  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = profileById(ref.watch(profilesProvider), profileId);
    if (profile == null) return Scaffold(appBar: AppBar());
    final code = ProfileCodec.encode(profile);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.shareProfileTitle),
        actions: const [ToolInfoButton(toolId: 'share_qr')],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l.shareProfileBody(profile.name), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: QrImageView(data: code, size: 240, backgroundColor: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(profile.name, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          Text(Fmt.birthSummary(profile), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.share),
            label: Text(l.shareAsText),
            onPressed: () {
              AdsService.instance.skipNextAppOpen();
              SharePlus.instance.share(ShareParams(text: l.shareText(profile.name, code)));
            },
          ),
          const SizedBox(height: 12),
          SourceNote(l.sharePrivacyNote),
        ],
      ),
    );
  }
}

class ScanProfileScreen extends StatefulWidget {
  const ScanProfileScreen({super.key});

  @override
  State<ScanProfileScreen> createState() => _ScanProfileScreenState();
}

class _ScanProfileScreenState extends State<ScanProfileScreen> {
  bool _done = false;

  void _open(Profile p) {
    if (_done) return;
    _done = true;
    context.pushReplacement('/profile/new', extra: p);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.scanProfile),
        actions: [
          const ToolInfoButton(toolId: 'share_qr'),
          TextButton.icon(
            icon: const Icon(Icons.content_paste),
            label: Text(l.pasteCode),
            onPressed: () async {
              final controller = TextEditingController();
              final text = await showDialog<String>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(l.pasteCode),
                  content: TextField(
                    controller: controller,
                    maxLines: 4,
                    decoration: InputDecoration(hintText: ProfileCodec.prefix),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
                    FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(l.continueLabel)),
                  ],
                ),
              );
              if (text == null || !context.mounted) return;
              final p = ProfileCodec.decode(text);
              if (p == null) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invalidCode)));
              } else {
                _open(p);
              }
            },
          ),
        ],
      ),
      body: MobileScanner(
        onDetect: (capture) {
          for (final b in capture.barcodes) {
            final p = b.rawValue == null ? null : ProfileCodec.decode(b.rawValue!);
            if (p != null) {
              _open(p);
              break;
            }
          }
        },
      ),
    );
  }
}
