import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_localizations.dart';
import 'report_layout.dart';

/// Print resolution: 200 dots per inch. A PDF point is 1/72 inch.
const reportPixelRatio = 200 / 72;

/// Turns a report into an A4 PDF.
///
/// The `pdf` package cannot shape Devanagari, Tamil and the other Indic
/// scripts (conjuncts and vowel signs come out wrong), so every page is laid
/// out with ordinary Flutter widgets in an offscreen tree, where Flutter's own
/// text engine shapes the text exactly as on screen. Each page is captured as
/// an image at print resolution, and the PDF only holds those images.
class ReportRenderer {
  ReportRenderer({required this.view, required this.locale, required this.theme, this.pixelRatio = reportPixelRatio});

  /// Any view of the app; only needed to create the offscreen render tree.
  final ui.FlutterView view;
  final Locale locale;
  final ThemeData theme;
  final double pixelRatio;

  /// Splits [doc] into A4 pages and renders them one at a time. Each page
  /// image is handed to [onPage] and disposed after it returns, so only one
  /// page is held in memory.
  Future<void> renderPages(ReportDoc doc, Future<void> Function(ui.Image page, int index, int count) onPage) async {
    final pages = await paginate(doc);
    final offscreen = _Offscreen(view, reportPageSize);
    try {
      for (var i = 0; i < pages.length; i++) {
        await offscreen.show(_wrap(ReportPage(doc: doc, blocks: pages[i], pageNumber: i + 1, pageCount: pages.length)));
        final image = await offscreen.capture(pixelRatio);
        try {
          await onPage(image, i, pages.length);
        } finally {
          image.dispose();
        }
      }
    } finally {
      offscreen.dispose();
    }
  }

  /// Packs the blocks onto pages: each block is measured at the page's text
  /// width, then pages are filled in order. A heading never ends a page.
  Future<List<List<ReportBlock>>> paginate(ReportDoc doc) async {
    final heights = List<double>.filled(doc.blocks.length, 0);
    final offscreen = _Offscreen(view, Size(reportContentWidth, 20000));
    try {
      await offscreen.show(
        _wrap(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: reportContentWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, b) in doc.blocks.indexed)
                    _MeasureBox(onSize: (s) => heights[i] = s.height, child: b.child),
                ],
              ),
            ),
          ),
        ),
        paint: false,
      );
    } finally {
      offscreen.dispose();
    }
    return packBlocks(doc.blocks, heights, reportContentHeight);
  }

  /// The app's theme, language and text settings around a page. Text size
  /// follows the report, not the phone's font-size setting.
  Widget _wrap(Widget child) => MediaQuery(
    data: MediaQueryData(size: reportPageSize, textScaler: TextScaler.noScaling),
    child: Localizations(
      locale: locale,
      delegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: theme,
          child: Material(color: Colors.white, child: child),
        ),
      ),
    ),
  );
}

/// Greedy page filling. Each block gets [ReportBlock.gapBefore] above it
/// unless it starts a page; a block marked keepWithNext moves to the next
/// page when the block after it would not fit beside it.
List<List<ReportBlock>> packBlocks(List<ReportBlock> blocks, List<double> heights, double pageHeight) {
  final pages = <List<ReportBlock>>[];
  var page = <ReportBlock>[];
  var used = 0.0;
  double need(int i, bool first) => heights[i] + (first ? 0 : blocks[i].gapBefore);
  for (var i = 0; i < blocks.length; i++) {
    var fits = used + need(i, page.isEmpty) <= pageHeight;
    if (fits && blocks[i].keepWithNext && i + 1 < blocks.length && page.isNotEmpty) {
      fits = used + need(i, false) + need(i + 1, false) <= pageHeight;
    }
    if (!fits && page.isNotEmpty) {
      pages.add(page);
      page = [];
      used = 0;
    }
    used += need(i, page.isEmpty);
    page.add(blocks[i]);
  }
  if (page.isNotEmpty) pages.add(page);
  return pages;
}

/// One page image as plain bytes, so it can be sent to another isolate.
class PageBitmap {
  const PageBitmap(this.rgba, this.width, this.height);
  final Uint8List rgba;
  final int width;
  final int height;
}

Future<PageBitmap> pageBitmap(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return PageBitmap(data!.buffer.asUint8List(), image.width, image.height);
}

/// Encodes one page as a JPEG on a background isolate. Pages are white and
/// mostly text, so quality 90 with full colour resolution keeps text sharp
/// while a page stays a few hundred kilobytes.
Future<Uint8List> encodePageJpeg(PageBitmap page) => Isolate.run(() {
  final image = img.Image.fromBytes(
    width: page.width,
    height: page.height,
    bytes: page.rgba.buffer,
    bytesOffset: page.rgba.offsetInBytes,
    numChannels: 4,
  );
  return img.encodeJpg(image, quality: 90);
});

/// Puts JPEG page images onto A4 pages, one image filling each page.
Future<Uint8List> assemblePdf(List<Uint8List> jpegPages, {required String title, required String author}) async {
  final doc = pw.Document(title: title, author: author, creator: 'Drishti', producer: 'Drishti');
  for (final jpeg in jpegPages) {
    final image = PdfImage.jpeg(doc.document, image: jpeg);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.SizedBox.expand(child: pw.Image(pw.ImageProxy(image), fit: pw.BoxFit.fill)),
      ),
    );
  }
  return doc.save();
}

/// Renders [doc] and returns the finished PDF. [onProgress] gets 0..1.
Future<Uint8List> buildReportPdf(
  ReportRenderer renderer,
  ReportDoc doc, {
  void Function(double progress)? onProgress,
}) async {
  final jpegs = <Uint8List>[];
  await renderer.renderPages(doc, (image, i, count) async {
    jpegs.add(await encodePageJpeg(await pageBitmap(image)));
    onProgress?.call((i + 1) / count);
  });
  return assemblePdf(jpegs, title: doc.title, author: doc.person);
}

/// A widget tree that is laid out and painted outside the app's own screen.
class _Offscreen {
  _Offscreen(ui.FlutterView view, Size size) {
    _renderView = RenderView(
      view: view,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(size),
        physicalConstraints: BoxConstraints.tight(size),
      ),
      child: RenderPositionedBox(alignment: Alignment.topLeft, child: _boundary),
    );
    _pipeline.rootNode = _renderView;
    _renderView.prepareInitialFrame();
  }

  final _boundary = RenderRepaintBoundary();
  final _pipeline = PipelineOwner();
  final _focus = FocusManager();
  late final _build = BuildOwner(focusManager: _focus, onBuildScheduled: () => _dirty = true);
  late final RenderView _renderView;
  RenderObjectToWidgetElement<RenderBox>? _root;
  bool _dirty = false;

  /// Builds and lays out [widget]. A widget that finishes loading later
  /// (such as localizations) gets a few more passes.
  Future<void> show(Widget widget, {bool paint = true}) async {
    _root = RenderObjectToWidgetAdapter<RenderBox>(
      container: _boundary,
      child: widget,
    ).attachToRenderTree(_build, _root);
    for (var pass = 0; pass < 4; pass++) {
      _dirty = false;
      _build.buildScope(_root!);
      _build.finalizeTree();
      _pipeline.flushLayout();
      if (paint) {
        _pipeline.flushCompositingBits();
        _pipeline.flushPaint();
      }
      if (!_dirty) break;
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<ui.Image> capture(double pixelRatio) => _boundary.toImage(pixelRatio: pixelRatio);

  void dispose() {
    if (_root != null) {
      RenderObjectToWidgetAdapter<RenderBox>(container: _boundary).attachToRenderTree(_build, _root);
      _build.buildScope(_root!);
      _build.finalizeTree();
    }
    _pipeline.rootNode = null;
    _renderView.dispose();
    _pipeline.dispose();
    _focus.dispose();
  }
}

/// Reports its child's laid-out size.
class _MeasureBox extends SingleChildRenderObjectWidget {
  const _MeasureBox({required this.onSize, required super.child});
  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasure(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) => renderObject.onSize = onSize;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onSize);
  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}
