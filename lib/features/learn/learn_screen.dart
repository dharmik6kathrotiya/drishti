import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/content/learn/learn_content.dart';
import '../../core/feed/feed_service.dart';
import '../../core/services/ads_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/common.dart';
import '../../ui/widgets/tool_info_button.dart';
import 'learn_store.dart';

/// Route of one lesson; feed lessons use the id `feed:<id>`.
String lessonRoute(String id) => '/learn/lesson/${Uri.encodeComponent(id)}';

String _lang(BuildContext context) => Localizations.localeOf(context).languageCode;

/// Extra lessons from the optional daily feed in the app language.
List<FeedLesson> _feedLessons(WidgetRef ref, String lang) {
  final seen = <String>{};
  return [
    for (final l in ref.watch(dailyFeedProvider).value?.lessons ?? const <FeedLesson>[])
      if (l.lang == lang && !lessonIds.contains(l.id) && seen.add(l.id)) l,
  ];
}

/// Learn astrology: the lesson of the day, all lessons and a glossary.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.learnTitle),
          actions: const [ToolInfoButton(toolId: 'learn')],
          bottom: TabBar(
            tabs: [
              Tab(text: l.learnTabToday),
              Tab(text: l.learnTabLessons),
              Tab(text: l.learnTabGlossary),
            ],
          ),
        ),
        body: const TabBarView(children: [_TodayTab(), _LessonsTab(), _GlossaryTab()]),
      ),
    );
  }
}

class _TodayTab extends ConsumerWidget {
  const _TodayTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final done = ref.watch(learnProgressProvider).value ?? const <String>{};
    final count = lessonIds.where(done.contains).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SourceNote(l.learnIntro),
        const SizedBox(height: 12),
        LessonCard(id: lessonOfTheDay(DateTime.now()), full: true),
        const SizedBox(height: 16),
        Text(l.learnProgress(count, lessonIds.length), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: count / lessonIds.length),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.list_alt),
          label: Text(l.learnBrowseAll),
          onPressed: () => DefaultTabController.of(context).animateTo(1),
        ),
        const BannerSlot(),
      ],
    );
  }
}

/// The lesson of the day (or any lesson [id]) as a card. With [full] the whole
/// lesson is shown with its done button; otherwise a short preview that opens
/// the lesson, which suits a card on another screen.
class LessonCard extends ConsumerWidget {
  const LessonCard({super.key, required this.id, this.full = false});

  final String id;
  final bool full;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = lessonText(_lang(context), id);
    final done = ref.watch(learnProgressProvider).value?.contains(id) ?? false;
    final paragraphs = t.body.split('\n\n');
    return SectionCard(
      title: l.learnLessonOfDay,
      icon: Icons.school_outlined,
      trailing: done ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
      onTap: full ? null : () => context.push(lessonRoute(id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (full) ...[
            for (final p in paragraphs) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(p)),
            _Note(t.note),
            const SizedBox(height: 12),
            _DoneButton(id: id),
          ] else ...[
            Text(paragraphs.first, maxLines: 3, overflow: TextOverflow.ellipsis),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => context.push(lessonRoute(id)), child: Text(l.learnRead)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "astronomy and tradition" note of a lesson.
class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.balance, size: 18, color: theme.colorScheme.secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(AppLocalizations.of(context).learnAstronomyTradition, style: theme.textTheme.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _DoneButton extends ConsumerWidget {
  const _DoneButton({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final done = ref.watch(learnProgressProvider).value?.contains(id) ?? false;
    void toggle() => ref.read(learnProgressProvider.notifier).setDone(id, !done);
    return done
        ? OutlinedButton.icon(icon: const Icon(Icons.undo), label: Text(l.learnMarkNotDone), onPressed: toggle)
        : FilledButton.tonalIcon(icon: const Icon(Icons.check), label: Text(l.learnMarkDone), onPressed: toggle);
  }
}

class _LessonsTab extends ConsumerWidget {
  const _LessonsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = _lang(context);
    final done = ref.watch(learnProgressProvider).value ?? const <String>{};
    final feed = _feedLessons(ref, lang);
    final count = lessonIds.where(done.contains).length;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );

    Widget tile(String id, String title, Widget leading) => Card(
      child: ListTile(
        leading: leading,
        title: Text(title),
        trailing: done.contains(id)
            ? Icon(Icons.check_circle, color: theme.colorScheme.primary, semanticLabel: l.learnDone)
            : const Icon(Icons.chevron_right),
        onTap: () => context.push(lessonRoute(id)),
      ),
    );

    Widget number(int n) => CircleAvatar(radius: 16, child: Text('$n', style: theme.textTheme.labelLarge));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(l.learnProgress(count, lessonIds.length), style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: count / lessonIds.length),
        if (feed.isNotEmpty) ...[
          heading(l.learnFromFeed),
          for (final f in feed) tile('feed:${f.id}', f.title, const Icon(Icons.fiber_new_outlined)),
        ],
        heading(l.learnBeginner),
        for (var i = 0; i < beginnerLessonCount; i++)
          tile(lessonIds[i], lessonText(lang, lessonIds[i]).title, number(i + 1)),
        heading(l.learnIntermediate),
        for (var i = beginnerLessonCount; i < lessonIds.length; i++)
          tile(lessonIds[i], lessonText(lang, lessonIds[i]).title, number(i + 1)),
        const BannerSlot(),
      ],
    );
  }
}

class _GlossaryTab extends StatefulWidget {
  const _GlossaryTab();

  @override
  State<_GlossaryTab> createState() => _GlossaryTabState();
}

class _GlossaryTabState extends State<_GlossaryTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = _lang(context);
    final ids = searchGlossary(lang, _query);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.learnSearchHint),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ids.isEmpty
              ? Center(child: Text(l.learnNoResults))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: ids.length + 1,
                  itemBuilder: (context, i) {
                    if (i == ids.length) return const BannerSlot();
                    final t = glossaryText(lang, ids[i]);
                    final english = learnFor('en').glossary[ids[i]]!.term;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.term, style: theme.textTheme.titleMedium),
                            if (lang != 'en' && english != t.term)
                              Text(english, style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                            const SizedBox(height: 6),
                            Text(t.definition),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// One lesson on its own page, bundled or from the feed (`feed:<id>`).
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = _lang(context);
    final index = lessonIds.indexOf(id);
    String? title, body, note;
    if (index >= 0) {
      final t = lessonText(lang, id);
      (title, body, note) = (t.title, t.body, t.note);
    } else if (id.startsWith('feed:')) {
      final f = _feedLessons(ref, lang).where((f) => 'feed:${f.id}' == id).firstOrNull;
      (title, body) = (f?.title, f?.body);
    }

    return InterstitialOnLeave(
      child: Scaffold(
        appBar: AppBar(
          title: Text(index >= 0 ? l.learnLessonN(index + 1) : l.learnFromFeed),
          actions: const [ToolInfoButton(toolId: 'learn')],
        ),
        body: title == null || body == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Text(title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  for (final p in body.split('\n\n'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(p, style: theme.textTheme.bodyLarge),
                    ),
                  if (note != null) _Note(note),
                  const SizedBox(height: 16),
                  _DoneButton(id: id),
                  if (index >= 0 && index + 1 < lessonIds.length) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(l.learnNext),
                      onPressed: () => context.pushReplacement(lessonRoute(lessonIds[index + 1])),
                    ),
                  ],
                  const BannerSlot(),
                ],
              ),
      ),
    );
  }
}
