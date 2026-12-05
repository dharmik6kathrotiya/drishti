import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/providers.dart';
import '../../core/astro/vedic/panchang.dart';
import '../../core/astro/vedic/panchang_extras.dart';
import '../../core/i18n/astro_names.dart';
import '../../core/models/profile.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets/common.dart';
import '../profiles/place_search_sheet.dart';
import '../../ui/widgets/tool_info_button.dart';

/// Place used for daily timings: chosen Panchang place, else the user's own
/// birthplace, else New Delhi.
final panchangPlaceProvider = Provider<Place>((ref) {
  final chosen = ref.watch(settingsProvider.select((s) => s.panchangPlace));
  if (chosen != null) return chosen;
  final self = ref.watch(profilesProvider).where((p) => p.isSelf && p.place != null).firstOrNull;
  // Daily timings belong to where the user is now. Keep the birthplace when it
  // shares the phone's timezone (more precise); otherwise use the largest city
  // in the phone's timezone (e.g. an NRI living abroad).
  final deviceTz = ref.watch(deviceTimezoneProvider);
  if (self?.place != null && self!.place!.timezoneId == deviceTz) return self.place!;
  final local = ref.watch(placeDatabaseProvider).value?.largestInTimezone(deviceTz);
  if (local != null) return local;
  return self?.place ??
      const Place(
        name: 'New Delhi',
        region: 'Delhi',
        countryCode: 'IN',
        latitude: 28.6139,
        longitude: 77.2090,
        timezoneId: 'Asia/Kolkata',
      );
});

/// UTC offset of [place] on the civil [date] (taken at noon, so a DST change
/// at night does not matter).
Duration panchangUtcOffset(Place place, DateTime date) =>
    tz.TZDateTime(tz.getLocation(place.timezoneId), date.year, date.month, date.day, 12).timeZoneOffset;

final panchangProvider = Provider.family<Panchang, DateTime>((ref, date) {
  final place = ref.watch(panchangPlaceProvider);
  final ayanamsa = ref.watch(settingsProvider.select((s) => s.calc.ayanamsa));
  return PanchangCalculator.compute(
    date: date,
    latitude: place.latitude,
    longitude: place.longitude,
    utcOffset: panchangUtcOffset(place, date),
    ayanamsa: ayanamsa,
  );
});

/// Panchaka, Ganda Moola, special yogas and the Udaya Lagna table for a day.
final panchangExtrasProvider = Provider.family<PanchangExtras, DateTime>((ref, date) {
  final place = ref.watch(panchangPlaceProvider);
  final ayanamsa = ref.watch(settingsProvider.select((s) => s.calc.ayanamsa));
  return PanchangExtrasCalculator.compute(
    ref.watch(panchangProvider(date)),
    latitude: place.latitude,
    longitude: place.longitude,
    utcOffset: panchangUtcOffset(place, date),
    ayanamsa: ayanamsa,
  );
});

DateTime todayAt(Place place) {
  final now = tz.TZDateTime.now(tz.getLocation(place.timezoneId));
  return DateTime(now.year, now.month, now.day);
}

/// The Panchang for one day. As a tab it starts on today; pushed from the
/// Hindu calendar ([standalone]) it starts on [initialDate] and can show
/// extra content for the day above the Panchang ([header], e.g. festivals).
class PanchangScreen extends ConsumerStatefulWidget {
  const PanchangScreen({super.key, this.initialDate, this.standalone = false, this.header});

  final DateTime? initialDate;
  final bool standalone;
  final Widget Function(BuildContext context, DateTime date)? header;

  @override
  ConsumerState<PanchangScreen> createState() => _PanchangScreenState();
}

class _PanchangScreenState extends ConsumerState<PanchangScreen> {
  late DateTime? _date = widget.initialDate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final place = ref.watch(panchangPlaceProvider);
    final date = _date ?? todayAt(place);
    final p = ref.watch(panchangProvider(date));
    final extras = ref.watch(panchangExtrasProvider(date));
    final tzId = place.timezoneId;
    // Show the date too when a time falls on another day (e.g. a tithi that
    // ends after midnight).
    String t(DateTime? d) {
      if (d == null) return '—';
      final local = Fmt.toLocal(d, tzId);
      final sameDay = local.year == date.year && local.month == date.month && local.day == date.day;
      return sameDay ? Fmt.time(d, tzId) : '${DateFormat.MMMd().format(local)}, ${Fmt.time(d, tzId)}';
    }

    final nowUtc = DateTime.now().toUtc();
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final tithi = '${names.pakshaFromEnglish(p.paksha)} ${names.tithi(p.tithi.index)}';

    return Scaffold(
      backgroundColor: widget.standalone ? null : Colors.transparent,
      appBar: AppBar(
        backgroundColor: widget.standalone ? null : Colors.transparent,
        title: Text(l.navPanchang),
        actions: [
          const ToolInfoButton(toolId: 'panchang'),
          if (!widget.standalone)
            IconButton(
              tooltip: l.calTitle,
              icon: const Icon(Icons.calendar_month_outlined),
              onPressed: () => context.push('/festivals/calendar'),
            ),
          IconButton(
            tooltip: l.changePlace,
            icon: const Icon(Icons.place_outlined),
            onPressed: () async {
              final np = await showPlaceSearch(context);
              if (np != null) {
                ref.read(settingsProvider.notifier).update((s) => s.copyWith(panchangPlace: () => np));
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _date = date.subtract(const Duration(days: 1))),
              ),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(1800),
                      lastDate: DateTime(2399),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                  child: Column(
                    children: [
                      Text(Fmt.date(date), style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        place.displayName,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _date = date.add(const Duration(days: 1))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.header != null) ...[widget.header!(context, date), const SizedBox(height: 10)],
          SectionCard(
            title: '${names.vara(p.vara)} · $tithi',
            icon: Icons.brightness_3_outlined,
            child: Column(
              children: [
                KeyValueRow(l.tithi, '$tithi · ${l.untilDate(t(p.tithi.endsAt))}', highlight: true),
                KeyValueRow(
                  l.nakshatra,
                  '${names.nakshatra(p.nakshatra.index)} · ${l.untilDate(t(p.nakshatra.endsAt))}',
                ),
                KeyValueRow(l.yoga, '${names.yoga(p.yoga.index)} · ${l.untilDate(t(p.yoga.endsAt))}'),
                KeyValueRow(l.karana, '${names.karana(p.karana.index)} · ${l.untilDate(t(p.karana.endsAt))}'),
                KeyValueRow(l.moonSign, names.rashi(p.moonSign)),
                KeyValueRow(l.sunSign, names.rashi(p.sunSign)),
                KeyValueRow(
                  l.lunarMonth,
                  '${names.monthFromEnglish(p.lunarMonthAmanta)} (${l.amanta}) · ${names.monthFromEnglish(p.lunarMonthPurnimanta)} (${l.purnimanta})',
                ),
                KeyValueRow(l.samvat, '${names.vikram} ${p.vikramSamvat} · ${names.shaka} ${p.shakaSamvat}'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SectionCard(
            title: l.sunMoon,
            icon: Icons.wb_twilight,
            child: Column(
              children: [
                KeyValueRow(l.sunrise, t(p.sunrise)),
                KeyValueRow(l.sunset, t(p.sunset)),
                KeyValueRow(l.moonrise, t(p.moonrise)),
                KeyValueRow(l.moonset, t(p.moonset)),
              ],
            ),
          ),
          const NativeSlot(medium: false),
          const SizedBox(height: 10),
          SectionCard(
            title: l.timings,
            icon: Icons.schedule,
            child: Column(
              children: [
                if (p.abhijit != null) _SpanRow(span: p.abhijit!, tzId: tzId, label: l.abhijit, now: nowUtc),
                _SpanRow(span: p.rahuKaal, tzId: tzId, label: l.rahuKaal, now: nowUtc),
                _SpanRow(span: p.yamaganda, tzId: tzId, label: l.yamaganda, now: nowUtc),
                _SpanRow(span: p.gulika, tzId: tzId, label: l.gulika, now: nowUtc),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SpecialYogasCard(panchang: p, extras: extras, tzId: tzId, format: t, now: nowUtc),
          const SizedBox(height: 10),
          _ExpandableSpans(
            title: l.dayChoghadiya,
            spans: p.dayChoghadiya,
            tzId: tzId,
            now: nowUtc,
            labelOf: (s) => names.choghadiyaFromEnglish(s.label),
          ),
          const SizedBox(height: 10),
          _ExpandableSpans(
            title: l.nightChoghadiya,
            spans: p.nightChoghadiya,
            tzId: tzId,
            now: nowUtc,
            labelOf: (s) => names.choghadiyaFromEnglish(s.label),
          ),
          const SizedBox(height: 10),
          _ExpandableSpans(
            title: l.hora,
            spans: p.horas,
            tzId: tzId,
            now: nowUtc,
            labelOf: (s) => names.horaFromEnglish(s.label),
          ),
          const SizedBox(height: 10),
          _ExpandableSpans(
            title: l.peUdayaLagna,
            info: l.peLagnaInfo,
            spans: [for (final g in extras.lagnas) TimeSpan(g.start, g.end, names.rashi(g.sign))],
            tzId: tzId,
            now: nowUtc,
          ),
          const SizedBox(height: 12),
          SourceNote(l.panchangNote),
          const BannerSlot(),
        ],
      ),
    );
  }
}

/// "Special yogas and cautions": Panchaka, Ganda Moola and the vara +
/// nakshatra yogas of the day, each with a short explanation.
class SpecialYogasCard extends StatelessWidget {
  const SpecialYogasCard({
    super.key,
    required this.panchang,
    required this.extras,
    required this.tzId,
    required this.format,
    required this.now,
  });

  final Panchang panchang;
  final PanchangExtras extras;
  final String tzId;

  /// Formats a time, adding the date when it is not on the Panchang day.
  final String Function(DateTime?) format;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final p = panchang;
    String range(DateTime s, DateTime e) =>
        !s.isAfter(p.sunrise) && !e.isBefore(p.nextSunrise) ? l.peWholeDay : l.peFromTo(format(s), format(e));

    final rows = <Widget>[];

    final pk = extras.panchaka;
    if (pk != null) {
      final kind = switch (pk.kind) {
        PanchakaKind.roga => l.pePanchakaRoga,
        PanchakaKind.raja => l.pePanchakaRaja,
        PanchakaKind.agni => l.pePanchakaAgni,
        PanchakaKind.chora => l.pePanchakaChora,
        PanchakaKind.mrityu => l.pePanchakaMrityu,
        null => l.pePanchaka,
      };
      rows.add(
        _ExtraRow(
          good: false,
          title: kind,
          detail: l.peFromTo(format(pk.start), format(pk.end)),
          info: l.pePanchakaInfo,
          active: !now.isBefore(pk.start) && now.isBefore(pk.end),
        ),
      );
    }

    if (extras.gandaMoola.isNotEmpty) {
      final g = extras.gandaMoola;
      rows.add(
        _ExtraRow(
          good: false,
          title: l.peGandaMoola,
          detail: '${g.map((n) => names.nakshatra(n.index)).join(', ')} · ${range(g.first.start, g.last.end)}',
          info: l.peGandaMoolaInfo,
          active: g.any((n) => !now.isBefore(n.start) && now.isBefore(n.end)),
        ),
      );
    }

    for (final y in extras.yogas) {
      final (title, info) = switch (y.yoga) {
        SpecialYoga.sarvarthaSiddhi => (l.peSarvarthaSiddhi, l.peSarvarthaInfo),
        SpecialYoga.amritaSiddhi => (l.peAmritaSiddhi, l.peAmritaInfo),
        SpecialYoga.raviPushya => (l.peRaviPushya, l.pePushyaInfo),
        SpecialYoga.guruPushya => (l.peGuruPushya, l.pePushyaInfo),
        SpecialYoga.dwipushkara => (l.peDwipushkara, l.pePushkaraInfo),
        SpecialYoga.tripushkara => (l.peTripushkara, l.pePushkaraInfo),
      };
      final detail = StringBuffer(range(y.start, y.end));
      if (y.vishaTithi != null) {
        detail.write('\n${l.peVishaNote(names.tithiFull(y.vishaTithi!))}');
      }
      rows.add(
        _ExtraRow(
          good: true,
          title: title,
          detail: detail.toString(),
          info: info,
          active: !now.isBefore(y.start) && now.isBefore(y.end),
        ),
      );
    }

    return SectionCard(
      title: l.peSectionTitle,
      icon: Icons.auto_awesome_outlined,
      trailing: const ToolInfoButton(toolId: 'panchang', compact: true),
      child: rows.isEmpty
          ? Text(l.peNone, style: Theme.of(context).textTheme.bodyMedium)
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows),
    );
  }
}

class _ExtraRow extends StatelessWidget {
  const _ExtraRow({
    required this.good,
    required this.title,
    required this.detail,
    required this.info,
    required this.active,
  });

  final bool good;
  final String title;
  final String detail;
  final String info;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weight = active ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Icon(
              good ? Icons.check_circle_outline : Icons.warning_amber_outlined,
              size: 16,
              color: good ? scheme.secondary : scheme.error,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: weight)),
                  Text(detail, style: theme.textTheme.bodySmall?.copyWith(fontWeight: active ? FontWeight.w700 : null)),
                ],
              ),
            ),
          ),
          _InfoIcon(title: title, info: info),
        ],
      ),
    );
  }
}

/// Small "What's this?" button that shows a short explanation.
class _InfoIcon extends StatelessWidget {
  const _InfoIcon({required this.title, required this.info});
  final String title;
  final String info;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return IconButton(
      tooltip: l.whatsThis,
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.info_outline),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(info)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpanRow extends StatelessWidget {
  const _SpanRow({required this.span, required this.tzId, required this.label, required this.now});
  final TimeSpan span;
  final String tzId;
  final String label;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = span.good == null ? null : (span.good! ? scheme.secondary : scheme.error);
    final active = span.contains(now);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(span.good == false ? Icons.remove_circle_outline : Icons.check_circle_outline, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: TextStyle(fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ),
          Text(
            '${Fmt.time(span.start, tzId)} – ${Fmt.time(span.end, tzId)}',
            style: TextStyle(fontWeight: active ? FontWeight.w700 : FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _ExpandableSpans extends StatelessWidget {
  const _ExpandableSpans({
    required this.title,
    required this.spans,
    required this.tzId,
    required this.now,
    this.labelOf,
    this.info,
  });
  final String title;
  final List<TimeSpan> spans;
  final String tzId;
  final DateTime now;
  final String Function(TimeSpan)? labelOf;

  /// Optional explanation behind an info button next to the title.
  final String? info;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        title: Row(
          children: [
            Flexible(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            if (info != null) _InfoIcon(title: title, info: info!),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [for (final s in spans) _SpanRow(span: s, tzId: tzId, label: labelOf?.call(s) ?? s.label, now: now)],
      ),
    );
  }
}
