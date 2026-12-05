import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/profile.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme/app_themes.dart';
import '../../ui/widgets/reward_gate.dart';
import 'kundli_report.dart';
import 'match_report.dart';
import 'report_layout.dart';
import 'report_render.dart';

/// Reports are printed in one light theme whatever the app's theme is: dark
/// pages waste ink and do not photocopy.
ThemeData reportTheme() => AppThemes.of(AppThemeId.devotional);

/// Makes the Kundli report of [profile] (birth chart, dasha, yogas, doshas)
/// as an A4 PDF and opens the share sheet. Uses the current calculation
/// settings and chart style, like the chart screen.
Future<void> shareKundliReport(BuildContext context, WidgetRef ref, Profile profile) async {
  final settings = ref.read(settingsProvider);
  final chart = chartForProfile(profile, settings.calc);
  if (chart == null) return;
  if (!await watchAdToContinue(context) || !context.mounted) return;
  await _makeAndShare(
    context,
    fileStem: '${AppLocalizations.of(context).reportKundliTitle} ${profile.name}',
    build: (l) => kundliReport(profile: profile, chart: chart, settings: settings, l: l),
  );
}

/// Makes the match report of [boy] and [girl] (the result the matching screen
/// shows) as an A4 PDF and opens the share sheet. Adult-only, like matching:
/// does nothing in teen mode.
Future<void> shareMatchReport(
  BuildContext context,
  WidgetRef ref,
  Profile boy,
  Profile girl, {
  bool porutham = false,
}) async {
  final settings = ref.read(settingsProvider);
  if (settings.isTeen || !boy.hasDate || !girl.hasDate) return;
  if (!await watchAdToContinue(context) || !context.mounted) return;
  await _makeAndShare(
    context,
    fileStem: '${AppLocalizations.of(context).reportMatchTitle} ${boy.name} ${girl.name}',
    build: (l) => matchReport(boy: boy, girl: girl, calc: settings.calc, l: l, porutham: porutham),
  );
}

Future<void> _makeAndShare(
  BuildContext context, {
  required String fileStem,
  required ReportDoc? Function(AppLocalizations l) build,
}) async {
  final l = AppLocalizations.of(context);
  final renderer = ReportRenderer(
    view: View.of(context),
    locale: Localizations.localeOf(context),
    theme: reportTheme(),
  );
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.maybeOf(context);
  // iPads anchor the share sheet to the button that was tapped.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
  final progress = ValueNotifier<double?>(null);

  unawaited(
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => _ProgressDialog(progress: progress, label: l.reportMaking),
    ),
  );

  ReportDoc? doc;
  File? file;
  try {
    // Let the dialog appear before the work starts.
    await Future<void>.delayed(const Duration(milliseconds: 120));
    doc = build(l);
    if (doc != null) {
      final pdf = await buildReportPdf(renderer, doc, onProgress: (v) => progress.value = v);
      final dir = Directory(p.join((await getTemporaryDirectory()).path, 'reports'));
      // Only the latest report is kept on the phone.
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      file = File(p.join(dir.path, '${_safeFileName(fileStem)}.pdf'));
      await file.writeAsBytes(pdf, flush: true);
    }
  } catch (e, st) {
    debugPrint('Report failed: $e\n$st');
    file = null;
  } finally {
    navigator.pop();
  }

  if (file == null || doc == null) {
    messenger?.showSnackBar(SnackBar(content: Text(l.reportFailed)));
    return;
  }
  AdsService.instance.skipNextAppOpen();
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/pdf')],
      subject: '${doc.title} · ${doc.person}',
      sharePositionOrigin: origin,
    ),
  );
}

/// Letters (in any script) and digits are kept; anything a file system or a
/// chat app might trip over becomes an underscore.
String _safeFileName(String s) {
  final cleaned = s.trim().replaceAll(RegExp(r'[\\/:*?"<>|\s.]+'), '_');
  final short = cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
  return short.isEmpty ? 'Drishti' : short;
}

class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.progress, required this.label});
  final ValueNotifier<double?> progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              CircularProgressIndicator(value: value),
              const SizedBox(height: 16),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
