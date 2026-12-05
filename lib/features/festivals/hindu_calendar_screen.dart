import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/providers.dart';
import '../../core/astro/vedic/festivals.dart';
import '../../core/astro/vedic/hindu_calendar.dart';
import '../../core/astro/vedic/panchang.dart';
import '../../core/i18n/astro_names.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/option_picker.dart';
import '../../ui/widgets/tool_info_button.dart';
import '../panchang/panchang_screen.dart';
import 'festival_calendar_screen.dart';
import 'festival_texts.dart';

/// One civil month of the Hindu calendar: the Panchang of every day (taken
/// at sunrise at the Panchang place) and the festivals that fall in it.
class HinduCalendarMonth {
  const HinduCalendarMonth(this.month, this.days, this.events);

  /// First day of the civil month.
  final DateTime month;

  /// One Panchang per day, day 1 first.
  final List<Panchang> days;
  final Map<DateTime, List<FestivalEvent>> events;
}

/// A month is computed one day at a time, yielding to the UI between days so
/// scrolling and paging stay smooth, and is then kept in memory (the family
/// is not auto-disposed), so paging back and forth is instant.
final hinduCalendarMonthProvider = FutureProvider.family<HinduCalendarMonth, DateTime>((ref, month) async {
  final place = ref.watch(panchangPlaceProvider);
  final ayanamsa = ref.watch(settingsProvider.select((s) => s.calc.ayanamsa));
  final festivals = ref.watch(festivalYearProvider(month.year).future);
  final count = DateUtils.getDaysInMonth(month.year, month.month);
  final days = <Panchang>[];
  for (var d = 1; d <= count; d++) {
    await Future<void>.delayed(Duration.zero);
    if (!ref.mounted) break;
    final date = DateTime(month.year, month.month, d);
    days.add(
      PanchangCalculator.compute(
        date: date,
        latitude: place.latitude,
        longitude: place.longitude,
        utcOffset: panchangUtcOffset(place, date),
        ayanamsa: ayanamsa,
      ),
    );
  }
  final events = <DateTime, List<FestivalEvent>>{};
  for (final e in await festivals) {
    if (e.date.year == month.year && e.date.month == month.month) events.putIfAbsent(e.date, () => []).add(e);
  }
  return HinduCalendarMonth(month, days, events);
});

/// The user's Amanta/Purnimanta choice; null until chosen (then the regional
/// default applies). Kept on the phone only.
class MonthSystemNotifier extends Notifier<MonthSystem?> {
  static const _key = 'hinduCalendar.monthSystem';

  @override
  MonthSystem? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    try {
      final name = (await SharedPreferences.getInstance()).getString(_key);
      if (name != null && ref.mounted) state = MonthSystem.values.asNameMap()[name];
    } catch (_) {
      // No stored choice (or no storage in tests): keep the default.
    }
  }

  Future<void> set(MonthSystem system) async {
    state = system;
    try {
      await (await SharedPreferences.getInstance()).setString(_key, system.name);
    } catch (_) {}
  }
}

final monthSystemChoiceProvider = NotifierProvider<MonthSystemNotifier, MonthSystem?>(MonthSystemNotifier.new);

/// The regional default for the Panchang place and app language.
MonthSystem recommendedMonthSystemFor(WidgetRef ref, BuildContext context) {
  final place = ref.watch(panchangPlaceProvider);
  return recommendedMonthSystem(
    countryCode: place.countryCode,
    region: place.region,
    languageCode: Localizations.localeOf(context).languageCode,
  );
}

// Pages are months from January 1800 (index 0) to December 2399.
const _firstYear = 1800;
const _pageCount = (2400 - _firstYear) * 12;
int _pageOf(DateTime m) => (m.year - _firstYear) * 12 + m.month - 1;
DateTime _monthOf(int page) => DateTime(_firstYear + page ~/ 12, page % 12 + 1);

class HinduCalendarScreen extends ConsumerStatefulWidget {
  const HinduCalendarScreen({super.key});

  @override
  ConsumerState<HinduCalendarScreen> createState() => _HinduCalendarScreenState();
}

class _HinduCalendarScreenState extends ConsumerState<HinduCalendarScreen> {
  late final PageController _pages;
  late int _page;

  @override
  void initState() {
    super.initState();
    final today = todayAt(ref.read(panchangPlaceProvider));
    _page = _pageOf(today);
    _pages = PageController(initialPage: _page);
    _prefetchAround(_page);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Warms the cache one month either side, one month at a time, so a swipe
  /// usually lands on a month that is already computed.
  Future<void> _prefetchAround(int page) async {
    for (final p in [page, page + 1, page - 1]) {
      if (!mounted || _page != page) return;
      if (p < 0 || p >= _pageCount) continue;
      try {
        await ref.read(hinduCalendarMonthProvider(_monthOf(p)).future);
      } catch (_) {
        return;
      }
    }
  }

  void _goTo(int page) =>
      _pages.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final place = ref.watch(panchangPlaceProvider);
    final todayPage = _pageOf(todayAt(place));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.calTitle),
        actions: [
          const ToolInfoButton(toolId: 'hindu_calendar'),
          IconButton(tooltip: l.calToday, icon: const Icon(Icons.today_outlined), onPressed: () => _goTo(todayPage)),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: _pageCount,
        onPageChanged: (p) {
          _page = p;
          _prefetchAround(p);
        },
        itemBuilder: (context, page) => _MonthPage(
          month: _monthOf(page),
          onPrev: page > 0 ? () => _goTo(page - 1) : null,
          onNext: page + 1 < _pageCount ? () => _goTo(page + 1) : null,
        ),
      ),
    );
  }
}

class _MonthPage extends ConsumerWidget {
  const _MonthPage({required this.month, required this.onPrev, required this.onNext});

  final DateTime month;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final place = ref.watch(panchangPlaceProvider);
    final data = ref.watch(hinduCalendarMonthProvider(month));

    final title = Row(
      children: [
        IconButton(icon: const Icon(Icons.chevron_left), tooltip: loc.previousMonthTooltip, onPressed: onPrev),
        Expanded(
          child: Text(loc.formatMonthYear(month), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        ),
        IconButton(icon: const Icon(Icons.chevron_right), tooltip: loc.nextMonthTooltip, onPressed: onNext),
      ],
    );

    return data.when(
      skipLoadingOnReload: true,
      loading: () => Column(
        children: [
          title,
          const Spacer(),
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(l.calLoading),
          const Spacer(flex: 2),
        ],
      ),
      error: (e, _) => Column(
        children: [
          title,
          Expanded(child: Center(child: Text('$e'))),
        ],
      ),
      data: (m) {
        final today = todayAt(place);
        final texts = FestivalTexts.of(Localizations.localeOf(context).languageCode);
        final all = [for (final d in m.events.keys.toList()..sort()) ...m.events[d]!];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            title,
            _Header(month: m),
            Text(l.festCalculatedFor(place.displayName), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            _Grid(
              month: m,
              today: today,
              onTap: (d) => context.push('/festivals/calendar/day', extra: d),
            ),
            const SizedBox(height: 8),
            const _Legend(),
            const SizedBox(height: 6),
            Text(l.calCellHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Text(l.calThisMonth, style: theme.textTheme.titleSmall),
            if (all.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.festNoEventsMonth))
            else
              for (final e in all) CalendarEventTile(event: e, texts: texts, showDate: true),
            const SizedBox(height: 12),
            SourceNote(l.festDisclaimer),
            const BannerSlot(),
          ],
        );
      },
    );
  }
}

/// Lunar month(s) in the chosen system, and the Vikram and Shaka years.
class _Header extends ConsumerWidget {
  const _Header({required this.month});
  final HinduCalendarMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final recommended = recommendedMonthSystemFor(ref, context);
    final system = ref.watch(monthSystemChoiceProvider) ?? recommended;
    final h = MonthHeader.of(month.days, system);
    final systemName = system == MonthSystem.amanta ? l.amanta : l.purnimanta;
    final lunar = h.lunarMonths.map((m) => names.month(m.index, adhika: m.adhika)).join(' – ');

    return Column(
      children: [
        Center(
          child: ActionChip(
            avatar: const Icon(Icons.brightness_3_outlined, size: 18),
            label: Text('$lunar ($systemName)', textAlign: TextAlign.center),
            tooltip: l.calMonthSystem,
            onPressed: () async {
              final v = await showOptionPicker<MonthSystem>(
                context,
                title: l.calMonthSystem,
                subtitle: l.calMonthSystemNote,
                selected: system,
                options: [
                  PickOption(
                    value: MonthSystem.purnimanta,
                    label: l.purnimanta,
                    description: l.calPurnimantaInfo,
                    recommended: recommended == MonthSystem.purnimanta,
                  ),
                  PickOption(
                    value: MonthSystem.amanta,
                    label: l.amanta,
                    description: l.calAmantaInfo,
                    recommended: recommended == MonthSystem.amanta,
                  ),
                ],
              );
              if (v != null) await ref.read(monthSystemChoiceProvider.notifier).set(v);
            },
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${names.vikram} ${h.vikram.join('–')} · ${names.shaka} ${h.shaka.join('–')}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.month, required this.today, required this.onTap});

  final HinduCalendarMonth month;
  final DateTime today;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final firstDow = loc.firstDayOfWeekIndex; // 0 = Sunday
    final first = month.month;
    final lead = (first.weekday % 7 - firstDow) % 7;
    final days = month.days.length;
    final rows = ((lead + days) / 7).ceil();

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(loc.narrowWeekdays[(firstDow + i) % 7], style: Theme.of(context).textTheme.labelSmall),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: () {
                    final n = r * 7 + c - lead + 1;
                    if (n < 1 || n > days) return const SizedBox(height: _DayCell.height);
                    final d = DateTime(first.year, first.month, n);
                    return _DayCell(
                      panchang: month.days[n - 1],
                      events: month.events[d] ?? const [],
                      isToday: d == today,
                      onTap: () => onTap(d),
                    );
                  }(),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.panchang, required this.events, required this.isToday, required this.onTap});

  static const height = 78.0;

  final Panchang panchang;
  final List<FestivalEvent> events;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final names = AstroNames.of(Localizations.localeOf(context).languageCode);
    final p = panchang;
    final t = p.tithi.index;
    final tithi = t == 15 || t == 30
        ? names.tithi(t)
        : '${t <= 15 ? l.calShuklaShort : l.calKrishnaShort} ${names.tithi(t)}';
    final marks = dayMarks(events);
    final festival = marks.contains(DayMark.festival);
    // A Purnima or Amavasya that holds at no sunrise (kshaya) still gets its
    // moon on the day it is observed.
    final moon = t == 15 || marks.contains(DayMark.purnima)
        ? DayMark.purnima
        : t == 30 || marks.contains(DayMark.amavasya)
        ? DayMark.amavasya
        : null;
    final small = theme.textTheme.labelSmall?.copyWith(fontSize: 9.5, height: 1.1);
    final texts = FestivalTexts.of(Localizations.localeOf(context).languageCode);

    return Semantics(
      button: true,
      label: [
        MaterialLocalizations.of(context).formatFullDate(p.date),
        names.tithiFull(t),
        names.nakshatra(p.nakshatra.index),
        for (final e in events) texts.name(e),
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: height,
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.fromLTRB(2, 3, 2, 2),
          decoration: BoxDecoration(
            color: festival
                ? scheme.primary.withValues(alpha: 0.10)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
            border: isToday ? Border.all(color: scheme.primary, width: 1.5) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${p.date.day}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: festival ? FontWeight.w800 : FontWeight.w600,
                      color: p.vara == 0 ? scheme.error : null,
                    ),
                  ),
                  if (moon != null) ...[
                    const SizedBox(width: 2),
                    Icon(_markIcon(moon), size: 8, color: _markColor(scheme, moon)),
                  ],
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tithi, maxLines: 1, style: small),
              ),
              // One word per line, each shrunk to fit, so long names such as
              // "Purva Bhadrapada" never break inside a word.
              Expanded(
                child: Column(
                  children: [
                    for (final word in _twoLines(names.nakshatra(p.nakshatra.index)))
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          word,
                          maxLines: 1,
                          style: small?.copyWith(color: scheme.onSurface.withValues(alpha: 0.7)),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final m in marks.where((m) => m != DayMark.purnima && m != DayMark.amavasya).take(4))
                      Icon(_markIcon(m), size: 9, color: _markColor(scheme, m)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _markIcon(DayMark m) => switch (m) {
  DayMark.festival => Icons.star,
  DayMark.ekadashi => Icons.spa,
  DayMark.pradosh => Icons.nights_stay,
  DayMark.purnima => Icons.circle,
  DayMark.amavasya => Icons.circle_outlined,
  DayMark.sankranti => Icons.wb_sunny,
  DayMark.eclipse => Icons.brightness_2,
  DayMark.vrat => Icons.self_improvement,
};

Color _markColor(ColorScheme s, DayMark m) => switch (m) {
  DayMark.festival => s.primary,
  DayMark.ekadashi => s.secondary,
  DayMark.pradosh => s.tertiary,
  DayMark.purnima => const Color(0xFFF2B84B),
  DayMark.amavasya => s.onSurface,
  DayMark.sankranti => const Color(0xFFE8833A),
  DayMark.eclipse => s.error,
  DayMark.vrat => s.secondary,
};

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall;
    String label(DayMark m) => switch (m) {
      DayMark.festival => l.calMarkFestival,
      DayMark.ekadashi => l.calMarkEkadashi,
      DayMark.pradosh => l.calMarkPradosh,
      DayMark.purnima => l.calMarkPurnima,
      DayMark.amavasya => l.calMarkAmavasya,
      DayMark.sankranti => l.calMarkSankranti,
      DayMark.eclipse => l.calMarkEclipse,
      DayMark.vrat => l.calMarkVrat,
    };
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final m in DayMark.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_markIcon(m), size: 11, color: _markColor(scheme, m)),
              const SizedBox(width: 4),
              Text(label(m), style: style),
            ],
          ),
      ],
    );
  }
}

/// A festival or vrat in a list; opens its detail page.
class CalendarEventTile extends StatelessWidget {
  const CalendarEventTile({super.key, required this.event, required this.texts, this.showDate = false});
  final FestivalEvent event;
  final FestivalTexts texts;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final loc = MaterialLocalizations.of(context);
    final m = dayMarkOf(event);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(_markIcon(m), color: _markColor(scheme, m)),
      title: Text(texts.name(event)),
      subtitle: showDate ? Text(loc.formatMediumDate(event.date)) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/festivals/event', extra: event),
    );
  }
}

/// The full Panchang of a day opened from the calendar, with that day's
/// festivals and vrats on top.
class CalendarDayScreen extends StatelessWidget {
  const CalendarDayScreen({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) => PanchangScreen(
    initialDate: date,
    standalone: true,
    header: (context, d) => _DayFestivals(date: d),
  );
}

class _DayFestivals extends ConsumerWidget {
  const _DayFestivals({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final texts = FestivalTexts.of(Localizations.localeOf(context).languageCode);
    final year = ref.watch(festivalYearProvider(date.year));
    final day = DateTime(date.year, date.month, date.day);
    return SectionCard(
      title: l.calThisDay,
      icon: Icons.celebration_outlined,
      child: year.when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text('$e'),
        data: (all) {
          final events = all.where((e) => e.date == day).toList();
          if (events.isEmpty) return Text(l.festNoEventsDay);
          return Column(
            children: [for (final e in events) CalendarEventTile(event: e, texts: texts)],
          );
        },
      ),
    );
  }
}

/// A name as at most two lines, split at the first space.
List<String> _twoLines(String name) {
  final i = name.indexOf(' ');
  return i < 0 ? [name] : [name.substring(0, i), name.substring(i + 1)];
}
