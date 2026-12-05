import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// An A4 page in PDF points (1/72 inch).
const reportPageSize = Size(595, 842);

const _margin = EdgeInsets.fromLTRB(36, 28, 36, 22);
const _headerHeight = 24.0;
const _footerHeight = 30.0;
const _bandGap = 10.0;

/// Width and height left for the report's own content on each page.
final reportContentWidth = reportPageSize.width - _margin.horizontal;
final reportContentHeight = reportPageSize.height - _margin.vertical - _headerHeight - _footerHeight - 2 * _bandGap;

/// A finished report: what goes on the pages, in order.
class ReportDoc {
  const ReportDoc({required this.title, required this.person, required this.madeOn, required this.blocks});

  /// Shown in each page's header, e.g. "Kundli report".
  final String title;

  /// Whose report it is (for a match, both names); shown in the footer.
  final String person;

  /// "Made on 1 Dec 2026", shown in the header.
  final String madeOn;

  final List<ReportBlock> blocks;
}

/// The unit of pagination: a block is never split across pages.
class ReportBlock {
  const ReportBlock(this.child, {this.keepWithNext = false, this.gapBefore = 8});

  /// A section heading: more space above, and never the last thing on a page.
  ReportBlock.heading(String text) : this(ReportHeading(text), keepWithNext: true, gapBefore: 16);

  final Widget child;
  final bool keepWithNext;
  final double gapBefore;
}

/// Text sizes for print. The app's own sizes are made for a phone held in the
/// hand; on A4 they would look oversized.
class ReportStyles {
  ReportStyles.of(BuildContext context) : theme = Theme.of(context) {
    final base = theme.textTheme.bodyMedium!.copyWith(color: Colors.black87, height: 1.35);
    body = base.copyWith(fontSize: 9.5);
    small = base.copyWith(fontSize: 7.8, color: Colors.black54);
    label = base.copyWith(fontSize: 9.5, color: Colors.black54);
    strong = body.copyWith(fontWeight: FontWeight.w700);
    heading = base.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700, color: theme.colorScheme.primary);
    subheading = base.copyWith(fontSize: 10.5, fontWeight: FontWeight.w700);
    title = base.copyWith(fontSize: 24, fontWeight: FontWeight.w700, color: theme.colorScheme.primary, height: 1.2);
  }

  final ThemeData theme;
  late final TextStyle body, small, label, strong, heading, subheading, title;

  Color get accent => theme.colorScheme.primary;
  Color get rule => Colors.black12;
}

/// One A4 page: header, the page's blocks and the footer.
class ReportPage extends StatelessWidget {
  const ReportPage({
    super.key,
    required this.doc,
    required this.blocks,
    required this.pageNumber,
    required this.pageCount,
  });

  final ReportDoc doc;
  final List<ReportBlock> blocks;
  final int pageNumber;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ReportStyles.of(context);
    return Container(
      width: reportPageSize.width,
      height: reportPageSize.height,
      color: Colors.white,
      padding: _margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: _headerHeight,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: s.accent, width: 1)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    doc.title,
                    style: s.small.copyWith(color: s.accent, fontWeight: FontWeight.w700, fontSize: 8.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(doc.madeOn, style: s.small),
              ],
            ),
          ),
          const SizedBox(height: _bandGap),
          SizedBox(
            height: reportContentHeight,
            // A block taller than a page is cut off rather than breaking the
            // layout; blocks are kept small enough that this does not happen.
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, b) in blocks.indexed) ...[if (i > 0) SizedBox(height: b.gapBefore), b.child],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: _bandGap),
          Container(
            height: _footerHeight,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: s.rule, width: 0.8)),
            ),
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Drishti · ${doc.person}',
                        style: s.small.copyWith(fontSize: 7.2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(l.reportPageOf(pageNumber, pageCount), style: s.small.copyWith(fontSize: 7.2)),
                  ],
                ),
                Text(
                  l.reportTagline,
                  textAlign: TextAlign.center,
                  style: s.small.copyWith(fontSize: 7.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The first block of a report: what it is, for whom, and the birth details.
class ReportTitleBlock extends StatelessWidget {
  const ReportTitleBlock({super.key, required this.title, required this.name, this.lines = const []});
  final String title;
  final String name;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: s.title),
        const SizedBox(height: 2),
        Text(name, style: s.subheading.copyWith(fontSize: 15)),
        const SizedBox(height: 4),
        for (final line in lines) Text(line, style: s.body),
      ],
    );
  }
}

class ReportHeading extends StatelessWidget {
  const ReportHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Container(
      padding: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: s.accent.withValues(alpha: 0.4))),
      ),
      child: Text(text, style: s.heading),
    );
  }
}

class ReportSubheading extends StatelessWidget {
  const ReportSubheading(this.text, {super.key, this.trailing});
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(text, style: s.subheading)),
        if (trailing != null) Text(trailing!, style: s.subheading.copyWith(color: s.accent)),
      ],
    );
  }
}

/// Plain paragraph text; [small] for notes and sources.
class ReportText extends StatelessWidget {
  const ReportText(this.text, {super.key, this.small = false, this.bold = false});
  final String text;
  final bool small;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Text(text, style: small ? s.small : (bold ? s.strong : s.body));
  }
}

class ReportBullets extends StatelessWidget {
  const ReportBullets(this.items, {super.key, this.small = false});
  final List<String> items;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    final style = small ? s.small : s.body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: style),
                Expanded(child: Text(item, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A shaded note, used for the honest framing and approximation warnings.
class ReportNote extends StatelessWidget {
  const ReportNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: s.accent.withValues(alpha: 0.06),
        border: Border(left: BorderSide(color: s.accent.withValues(alpha: 0.5), width: 2)),
      ),
      child: Text(text, style: s.small.copyWith(color: Colors.black87)),
    );
  }
}

/// Label and value rows, two columns.
class ReportKeyValues extends StatelessWidget {
  const ReportKeyValues(this.rows, {super.key, this.highlight = const {}});
  final List<(String, String)> rows;

  /// Indexes of rows whose value is emphasised.
  final Set<int> highlight;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (label, value)) in rows.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: Text(label, style: s.label)),
                Expanded(
                  flex: 3,
                  child: Text(value, style: highlight.contains(i) ? s.strong.copyWith(color: s.accent) : s.body),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A ruled table. [flex] sets the relative column widths.
class ReportTable extends StatelessWidget {
  const ReportTable({super.key, required this.headers, required this.rows, this.flex, this.emphasis = const {}});
  final List<String> headers;
  final List<List<String>> rows;
  final List<double>? flex;

  /// Indexes of rows shown in bold (for example the period running now).
  final Set<int> emphasis;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    final widths = {for (var i = 0; i < headers.length; i++) i: FlexColumnWidth(flex == null ? 1 : flex![i])};
    Widget cell(String text, TextStyle style) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Text(text, style: style),
    );
    return Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      border: TableBorder(horizontalInside: BorderSide(color: s.rule, width: 0.6)),
      children: [
        TableRow(
          decoration: BoxDecoration(color: s.accent.withValues(alpha: 0.10)),
          children: [for (final h in headers) cell(h, s.strong.copyWith(fontSize: 8.5))],
        ),
        for (final (i, r) in rows.indexed)
          TableRow(
            children: [
              for (final c in r)
                cell(c, emphasis.contains(i) ? s.strong.copyWith(fontSize: 9) : s.body.copyWith(fontSize: 9)),
            ],
          ),
      ],
    );
  }
}

/// A score with a bar, for the match total.
class ReportScore extends StatelessWidget {
  const ReportScore({super.key, required this.score, required this.max, required this.verdict});
  final String score;
  final double max;
  final String verdict;

  @override
  Widget build(BuildContext context) {
    final s = ReportStyles.of(context);
    final value = (double.tryParse(score) ?? 0) / max;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: s.accent.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text('$score / ${max.toStringAsFixed(0)}', style: s.title.copyWith(fontSize: 28)),
          Text(verdict, style: s.subheading),
          const SizedBox(height: 8),
          Container(
            height: 7,
            decoration: BoxDecoration(color: s.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0, 1).toDouble(),
              child: Container(
                decoration: BoxDecoration(color: s.accent, borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [list] in pieces of at most [size], for tables that may outgrow a page.
List<List<T>> chunked<T>(List<T> list, int size) => [
  for (var i = 0; i < list.length; i += size) list.sublist(i, i + size > list.length ? list.length : i + size),
];

/// A list as one block per item, so a long list can continue on the next
/// page. The optional [title] stays with the first item.
List<ReportBlock> bulletBlocks(String? title, List<String> items, {bool small = false}) => [
  if (title != null) ReportBlock(ReportSubheading(title), keepWithNext: true),
  for (final (i, item) in items.indexed)
    ReportBlock(ReportBullets([item], small: small), gapBefore: i == 0 && title == null ? 8 : 1.5),
];
