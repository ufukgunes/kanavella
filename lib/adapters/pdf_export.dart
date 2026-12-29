import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../catalog/demo_names.dart';
import '../domain/fabric.dart';
import '../domain/grid.dart';
import '../domain/project.dart';
import '../domain/symbols.dart';

/// PDF metinleri (yerelleştirilmiş, arayüzden verilir).
class PdfStrings {
  const PdfStrings({
    required this.patternSize,
    required this.fabricSize,
    required this.shoppingSize,
    required this.fabricCount,
    required this.stitches,
    required this.colors,
    required this.key,
    required this.symbol,
    required this.brand,
    required this.code,
    required this.name,
    required this.pageOf,
    required this.chartPage,
    required this.columnsRows,
    required this.pageMap,
    required this.demoWarning,
    required this.screenWarning,
    required this.pageShort,
    required this.createdWith,
    required this.highlightOf,
    required this.unitLabel,
    required this.stitchesUnit,
    this.decimalSeparator = '.',
    this.lang = 'en',
  });

  /// Demo renk adlarının dili.
  final String lang;

  final String patternSize;
  final String fabricSize;
  final String shoppingSize;
  final String fabricCount;
  final String stitches;
  final String colors;
  final String key;
  final String symbol;
  final String brand;
  final String code;
  final String name;

  /// "{n} / {total}" şablonu.
  final String Function(int page, int total) pageOf;
  final String Function(int index, int total) chartPage;
  final String Function(int c0, int c1, int r0, int r1) columnsRows;
  final String pageMap;
  final String demoWarning;
  final String screenWarning;
  final String Function(int page) pageShort;
  final String createdWith;
  final String Function(String color) highlightOf;
  final String unitLabel;
  final String stitchesUnit;

  /// Ölçülerde ondalık ayırıcı (TR/DE/ES/PT: virgül).
  final String decimalSeparator;

  /// Testler için İngilizce varsayılanlar.
  static PdfStrings english() => PdfStrings(
    patternSize: 'Pattern size',
    fabricSize: 'Fabric to cut',
    shoppingSize: 'Suggested purchase',
    fabricCount: 'Fabric count',
    stitches: 'Stitches',
    colors: 'Colors',
    key: 'Key',
    symbol: 'Symbol',
    brand: 'Brand',
    code: 'Code',
    name: 'Name',
    pageOf: (p, t) => 'Page $p of $t',
    chartPage: (i, t) => 'Chart $i / $t',
    columnsRows: (c0, c1, r0, r1) => 'Columns $c0–$c1 · Rows $r0–$r1',
    pageMap: 'Chart pages',
    demoWarning: 'DEMO colors: not purchasable thread codes.',
    screenWarning: 'Screen and printed colors can differ from real thread.',
    pageShort: (p) => 'p. $p',
    createdWith: 'Created with Kanavella',
    highlightOf: (c) => 'Highlighted: $c',
    unitLabel: 'cm',
    stitchesUnit: 'stitches',
  );
}

class PdfOptions {
  const PdfOptions({this.format = PdfPageFormat.a4, this.cellsPerPage = 40, this.colorCells = false, this.highlightColor, this.unit = LengthUnit.cm});

  final PdfPageFormat format;

  /// Sayfa başına net hücre (kenar). Büyük baskı için daha küçük değer.
  final int cellsPerPage;

  /// Hücreleri açık renk zeminle göster (Pro ek sayfa seçeneği).
  final bool colorCells;

  /// Renk başına vurgulu çıktı (Pro).
  final int? highlightColor;
  final LengthUnit unit;
}

class ChartBlock {
  const ChartBlock(this.index, this.x0, this.y0, this.x1, this.y1);
  final int index; // 0'dan
  final int x0, y0, x1, y1; // [x0, x1) × [y0, y1)
  int get width => x1 - x0;
  int get height => y1 - y0;
}

class ChartPlan {
  ChartPlan(this.pageCols, this.pageRows, this.blocks);
  final int pageCols;
  final int pageRows;
  final List<ChartBlock> blocks;

  ChartBlock? at(int px, int py) {
    if (px < 0 || py < 0 || px >= pageCols || py >= pageRows) return null;
    return blocks[py * pageCols + px];
  }
}

/// Grid'i net [per] × [per] hücrelik sayfalara böler. Her ana hücre tam bir kez yer alır.
ChartPlan planChart(int cols, int rows, int per) {
  final pc = (cols / per).ceil();
  final pr = (rows / per).ceil();
  final blocks = <ChartBlock>[];
  for (var py = 0; py < pr; py++) {
    for (var px = 0; px < pc; px++) {
      blocks.add(ChartBlock(blocks.length, px * per, py * per, math.min(cols, (px + 1) * per), math.min(rows, (py + 1) * per)));
    }
  }
  return ChartPlan(pc, pr, blocks);
}

enum PdfExportError { missingGlyph, duplicateSymbol, emptyPattern }

class PdfExportException implements Exception {
  const PdfExportException(this.error, [this.detail]);
  final PdfExportError error;
  final String? detail;
  @override
  String toString() => 'PdfExportException($error${detail == null ? '' : ': $detail'})';
}

class PdfBuildResult {
  PdfBuildResult({required this.bytes, required this.plan, required this.totalPages, required this.keyPages});
  final Uint8List bytes;
  final ChartPlan plan;
  final int totalPages;
  final int keyPages;
  int get chartPages => plan.blocks.length;
}

/// Sembollerin fontta bulunduğunu ve tekil olduğunu doğrular; aksi halde dışa aktarım durur.
void validateSymbolsForFont(List<String> symbols, Uint8List fontBytes) {
  final dup = validateSymbols(symbols);
  if (dup.isNotEmpty) throw PdfExportException(PdfExportError.duplicateSymbol, dup.join(', '));
  final parser = TtfParser(ByteData.sublistView(fontBytes));
  for (final s in symbols) {
    for (final r in s.runes) {
      if (!parser.charToGlyphIndexMap.containsKey(r)) {
        throw PdfExportException(PdfExportError.missingGlyph, s);
      }
    }
  }
}

const int _keyRowsPerPage = 26;

PdfColor _pdfColor(int rgb) => PdfColor.fromInt(0xFF000000 | rgb);

PdfColor _tint(int rgb, double t) {
  final r = ((rgb >> 16) & 0xFF) / 255, g = ((rgb >> 8) & 0xFF) / 255, b = (rgb & 0xFF) / 255;
  return PdfColor(r + (1 - r) * t, g + (1 - g) * t, b + (1 - b) * t);
}

/// Kapaktaki sayfa haritasının kutu genişliği ve yüksekliği. Çok sayfalı desende
/// (500 × 500, büyük baskı = 400 sayfa) harita kapağa sığacak kadar küçülür.
(double, double) pageMapBox(ChartPlan plan, {double maxWidth = 500, double maxHeight = 150}) {
  final w = math.min(26.0, maxWidth / plan.pageCols);
  final h = math.min(w * 0.75, maxHeight / plan.pageRows);
  return (w, h);
}

/// Sembollü PDF şeması üretir: kapak, anahtar ve net bölünmüş şema sayfaları.
/// Varsayılan PDF'de kaynak fotoğraf, konum ve özel notlar yoktur.
Future<PdfBuildResult> buildPatternPdf({
  required String title,
  required PatternRevision revision,
  required Uint8List regularFont,
  required Uint8List boldFont,
  required PdfStrings strings,
  PdfOptions options = const PdfOptions(),
  bool demoCatalog = true,
}) async {
  final grid = revision.grid;
  final palette = revision.palette;
  if (grid.stitchCount == 0) throw const PdfExportException(PdfExportError.emptyPattern);
  final symbols = [for (final p in palette) p.symbol];
  validateSymbolsForFont(symbols, regularFont);
  validateSymbolsForFont(symbols, boldFont);

  final twoChar = symbolsAreTwoChar(symbols);
  // İki karakterli kodlarda daha büyük hücre: sayfa başına daha az hücre.
  final per = twoChar ? math.min(options.cellsPerPage, 30) : options.cellsPerPage;
  final plan = planChart(grid.width, grid.height, per);
  final keyPages = math.max(1, (palette.length / _keyRowsPerPage).ceil());
  final total = 1 + keyPages + plan.blocks.length;

  final regular = pw.Font.ttf(ByteData.sublistView(regularFont));
  final bold = pw.Font.ttf(ByteData.sublistView(boldFont));
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
    title: title,
    creator: 'Kanavella',
    producer: 'Kanavella',
  );
  final counts = grid.countsPerColor(palette.length);
  final fabric = revision.settings.fabric();
  final unit = options.unit;
  String num2(double v, int digits) => v.toStringAsFixed(digits).replaceAll('.', strings.decimalSeparator);
  String len(double cm) => '${num2(FabricCalc.toUnit(cm, unit), 2)} ${strings.unitLabel}';
  var pageNo = 0;

  pw.Widget footer(int n) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(title, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      pw.Text(strings.pageOf(n, total), style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
    ],
  );

  // --- Kapak
  pageNo++;
  final coverNo = pageNo;
  final preview = _previewImage(grid, palette.map((p) => p.thread.rgb).toList());
  doc.addPage(
    pw.Page(
      pageFormat: options.format,
      margin: const pw.EdgeInsets.all(36),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 22, font: bold)),
          pw.SizedBox(height: 4),
          pw.Text(strings.createdWith, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.SizedBox(height: 12),
          pw.Center(
            child: pw.Container(
              constraints: const pw.BoxConstraints(maxHeight: 300, maxWidth: 520),
              child: pw.Image(preview, fit: pw.BoxFit.contain),
            ),
          ),
          pw.SizedBox(height: 14),
          _infoRow(strings.stitches, '${grid.width} × ${grid.height} (${grid.stitchCount} ${strings.stitchesUnit})'),
          _infoRow(strings.colors, '${palette.length}'),
          _infoRow(strings.fabricCount, '${num2(revision.settings.count, revision.settings.count % 1 == 0 ? 0 : 1)} ct'),
          _infoRow(strings.patternSize, '${len(fabric.patternWidthCm)} × ${len(fabric.patternHeightCm)}'),
          _infoRow(strings.fabricSize, '${len(fabric.fabricWidthCm)} × ${len(fabric.fabricHeightCm)}'),
          _infoRow(strings.shoppingSize, '${fabric.shoppingWidth(unit)} × ${fabric.shoppingHeight(unit)} ${strings.unitLabel}'),
          pw.SizedBox(height: 12),
          pw.Text(strings.pageMap, style: pw.TextStyle(fontSize: 11, font: bold)),
          pw.SizedBox(height: 4),
          _pageMap(plan, 1 + keyPages + 1),
          pw.Spacer(),
          if (demoCatalog)
            pw.Text(
              strings.demoWarning,
              style: pw.TextStyle(fontSize: 9, font: bold, color: PdfColors.red800),
            ),
          pw.Text(strings.screenWarning, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.SizedBox(height: 6),
          footer(coverNo),
        ],
      ),
    ),
  );

  // --- Anahtar
  for (var kp = 0; kp < keyPages; kp++) {
    pageNo++;
    final n = pageNo;
    final start = kp * _keyRowsPerPage;
    final end = math.min(palette.length, start + _keyRowsPerPage);
    doc.addPage(
      pw.Page(
        pageFormat: options.format,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(strings.key, style: pw.TextStyle(fontSize: 16, font: bold)),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              columnWidths: const {
                0: pw.FixedColumnWidth(44),
                1: pw.FixedColumnWidth(30),
                2: pw.FlexColumnWidth(2),
                3: pw.FlexColumnWidth(1),
                4: pw.FlexColumnWidth(2),
                5: pw.FixedColumnWidth(52),
                6: pw.FixedColumnWidth(56),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    for (final h in [strings.symbol, '', strings.brand, strings.code, strings.name, 'HEX', strings.stitches])
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(h, style: pw.TextStyle(fontSize: 9, font: bold)),
                      ),
                  ],
                ),
                for (var i = start; i < end; i++)
                  pw.TableRow(
                    children: [
                      pw.Center(
                        child: pw.Container(
                          width: 22,
                          height: 22,
                          alignment: pw.Alignment.center,
                          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 0.6)),
                          child: pw.Text(
                            palette[i].symbol,
                            style: pw.TextStyle(fontSize: twoChar ? 9 : 13, font: bold),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Container(height: 16, color: _pdfColor(palette[i].thread.rgb)),
                      ),
                      _cell(palette[i].thread.brand),
                      _cell(palette[i].thread.code),
                      _cell(threadName(palette[i].thread, strings.lang)),
                      // Renk değeri: siyah beyaz çıktıda ve demo renklerde en yakın gerçek ipliği seçmek için.
                      _cell(palette[i].thread.hex),
                      _cell('${counts[i]}', align: pw.TextAlign.right),
                    ],
                  ),
              ],
            ),
            pw.Spacer(),
            if (demoCatalog)
              pw.Text(
                strings.demoWarning,
                style: pw.TextStyle(fontSize: 9, font: bold, color: PdfColors.red800),
              ),
            pw.SizedBox(height: 6),
            footer(n),
          ],
        ),
      ),
    );
  }

  // --- Şema sayfaları
  final firstChartPage = pageNo + 1;
  int pageOfBlock(ChartBlock b) => firstChartPage + b.index;
  for (final block in plan.blocks) {
    pageNo++;
    final n = pageNo;
    final px = block.index % plan.pageCols, py = block.index ~/ plan.pageCols;
    final neighbors = <String, int?>{
      'up': plan.at(px, py - 1) == null ? null : pageOfBlock(plan.at(px, py - 1)!),
      'down': plan.at(px, py + 1) == null ? null : pageOfBlock(plan.at(px, py + 1)!),
      'left': plan.at(px - 1, py) == null ? null : pageOfBlock(plan.at(px - 1, py)!),
      'right': plan.at(px + 1, py) == null ? null : pageOfBlock(plan.at(px + 1, py)!),
    };
    doc.addPage(
      pw.Page(
        pageFormat: options.format,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(strings.chartPage(block.index + 1, plan.blocks.length), style: pw.TextStyle(fontSize: 11, font: bold)),
                pw.Text(strings.columnsRows(block.x0 + 1, block.x1, block.y0 + 1, block.y1), style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
            if (options.highlightColor != null && options.highlightColor! < palette.length)
              pw.Text(
                strings.highlightOf('${palette[options.highlightColor!].symbol} · ${palette[options.highlightColor!].thread.code}'),
                style: const pw.TextStyle(fontSize: 9),
              ),
            pw.SizedBox(height: 4),
            pw.Expanded(
              child: _ChartWidget(
                grid: grid,
                palette: palette,
                block: block,
                font: bold,
                twoChar: twoChar,
                colorCells: options.colorCells,
                highlight: options.highlightColor,
                neighbors: neighbors,
                pageShort: strings.pageShort,
              ),
            ),
            pw.SizedBox(height: 4),
            footer(n),
          ],
        ),
      ),
    );
  }

  final bytes = await doc.save();
  return PdfBuildResult(bytes: bytes, plan: plan, totalPages: total, keyPages: keyPages);
}

pw.Widget _cell(String s, {pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
  padding: const pw.EdgeInsets.all(4),
  child: pw.Text(s, style: const pw.TextStyle(fontSize: 9), textAlign: align),
);

pw.Widget _infoRow(String k, String v) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(vertical: 2),
  child: pw.Row(
    children: [
      pw.SizedBox(
        width: 150,
        child: pw.Text(k, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
      ),
      pw.Text(v, style: const pw.TextStyle(fontSize: 10)),
    ],
  ),
);

pw.Widget _pageMap(ChartPlan plan, int firstPage) {
  final (boxW, boxH) = pageMapBox(plan);
  final fontSize = math.min(8.0, math.min(boxH * 0.6, boxW * 0.45));
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (var r = 0; r < plan.pageRows; r++)
        pw.Row(
          children: [
            for (var c = 0; c < plan.pageCols; c++)
              pw.Container(
                width: boxW,
                height: boxH,
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey600, width: 0.5)),
                child: pw.Text('${firstPage + r * plan.pageCols + c}', style: pw.TextStyle(fontSize: fontSize)),
              ),
          ],
        ),
    ],
  );
}

pw.ImageProvider _previewImage(PatternGrid grid, List<int> colors) {
  final scale = math.max(1, math.min(8, 800 ~/ math.max(grid.width, grid.height)));
  final w = grid.width * scale, h = grid.height * scale;
  final px = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final c = grid.at(x ~/ scale, y ~/ scale);
      final i = (y * w + x) * 4;
      if (c == kEmptyCell) {
        px[i] = 255;
        px[i + 1] = 255;
        px[i + 2] = 255;
      } else {
        final rgb = colors[c];
        px[i] = (rgb >> 16) & 0xFF;
        px[i + 1] = (rgb >> 8) & 0xFF;
        px[i + 2] = rgb & 0xFF;
      }
      px[i + 3] = 255;
    }
  }
  return pw.RawImage(bytes: px, width: w, height: h);
}

/// Şema sayfasını doğrudan PDF tuvaline çizer (binlerce widget yerine).
class _ChartWidget extends pw.Widget {
  _ChartWidget({
    required this.grid,
    required this.palette,
    required this.block,
    required this.font,
    required this.twoChar,
    required this.colorCells,
    required this.highlight,
    required this.neighbors,
    required this.pageShort,
  });

  final PatternGrid grid;
  final List<PaletteEntry> palette;
  final ChartBlock block;
  final pw.Font font;
  final bool twoChar;
  final bool colorCells;
  final int? highlight;
  final Map<String, int?> neighbors;
  final String Function(int) pageShort;

  @override
  void layout(pw.Context context, pw.BoxConstraints constraints, {bool parentUsesSize = false}) {
    box = PdfRect(0, 0, constraints.maxWidth, constraints.maxHeight);
  }

  @override
  void paint(pw.Context context) {
    super.paint(context);
    final b = box!;
    final g = context.canvas;
    final pf = font.getFont(context);
    const axisL = 24.0, axisT = 16.0, axisR = 18.0, axisB = 16.0;
    final bandL = math.min(2, block.x0);
    final bandR = math.min(2, grid.width - block.x1);
    final bandT = math.min(2, block.y0);
    final bandB = math.min(2, grid.height - block.y1);
    final totalC = bandL + block.width + bandR;
    final totalR = bandT + block.height + bandB;
    final availW = b.width - axisL - axisR;
    final availH = b.height - axisT - axisB;
    final cell = math.min(20.0, math.min(availW / totalC, availH / totalR));
    final ox = axisL;
    final oy = axisT;
    // Üstten koordinatı PDF koordinatına çevir.
    double X(double x) => b.left + x;
    double Y(double y) => b.bottom + b.height - y;

    final gx0 = block.x0 - bandL, gy0 = block.y0 - bandT;
    final symSize = cell * (twoChar ? 0.42 : 0.62);

    for (var gy = gy0; gy < block.y1 + bandB; gy++) {
      for (var gx = gx0; gx < block.x1 + bandR; gx++) {
        final c = grid.at(gx, gy);
        if (c == kEmptyCell) continue;
        final inMain = gx >= block.x0 && gx < block.x1 && gy >= block.y0 && gy < block.y1;
        final cx = ox + (gx - gx0) * cell;
        final cy = oy + (gy - gy0) * cell;
        final rgb = palette[c].thread.rgb;
        final isHighlight = highlight == null || highlight == c;
        if (highlight != null) {
          if (isHighlight) {
            g.setFillColor(_tint(rgb, inMain ? 0.35 : 0.75));
            g.drawRect(X(cx), Y(cy + cell), cell, cell);
            g.fillPath();
          }
        } else if (colorCells) {
          g.setFillColor(_tint(rgb, inMain ? 0.55 : 0.85));
          g.drawRect(X(cx), Y(cy + cell), cell, cell);
          g.fillPath();
        }
        final sym = palette[c].symbol;
        final m = pf.stringMetrics(sym);
        final tw = m.advanceWidth * symSize;
        final asc = pf.ascent * symSize, desc = pf.descent * symSize;
        final baseline = cy + cell / 2 + (asc + desc) / 2;
        final shade = !inMain ? PdfColors.grey500 : (isHighlight ? PdfColors.black : PdfColors.grey400);
        g.setFillColor(shade);
        g.drawString(pf, symSize, sym, X(cx + (cell - tw) / 2), Y(baseline));
      }
    }

    // Izgara çizgileri.
    void vline(double x, double y0, double y1, double w, PdfColor col) {
      g.setStrokeColor(col);
      g.setLineWidth(w);
      g.drawLine(X(x), Y(y0), X(x), Y(y1));
      g.strokePath();
    }

    void hline(double y, double x0, double x1, double w, PdfColor col) {
      g.setStrokeColor(col);
      g.setLineWidth(w);
      g.drawLine(X(x0), Y(y), X(x1), Y(y));
      g.strokePath();
    }

    final top = oy, bottom = oy + totalR * cell, left = ox, right = ox + totalC * cell;
    for (var k = 0; k <= totalC; k++) {
      final gx = gx0 + k;
      final x = ox + k * cell;
      final inMainX = gx >= block.x0 && gx <= block.x1;
      final bold = gx % 10 == 0;
      vline(x, top, bottom, bold ? 0.9 : 0.25, inMainX ? PdfColors.black : PdfColors.grey500);
    }
    for (var k = 0; k <= totalR; k++) {
      final gy = gy0 + k;
      final y = oy + k * cell;
      final inMainY = gy >= block.y0 && gy <= block.y1;
      final bold = gy % 10 == 0;
      hline(y, left, right, bold ? 0.9 : 0.25, inMainY ? PdfColors.black : PdfColors.grey500);
    }
    // Ana bölge sınırı.
    g.setStrokeColor(PdfColors.black);
    g.setLineWidth(1.4);
    final mx0 = ox + bandL * cell, my0 = oy + bandT * cell;
    g.drawRect(X(mx0), Y(my0 + block.height * cell), block.width * cell, block.height * cell);
    g.strokePath();

    // Eksen numaraları (1'den), her 10'da ve sayfa başlangıcında.
    const numSize = 7.0;
    g.setFillColor(PdfColors.black);
    for (var gx = block.x0; gx < block.x1; gx++) {
      final n = gx + 1;
      if (n % 10 != 0 && gx != block.x0) continue;
      final s = '$n';
      final w = pf.stringMetrics(s).advanceWidth * numSize;
      final x = ox + (gx - gx0) * cell + cell / 2 - w / 2;
      g.drawString(pf, numSize, s, X(x), Y(oy - 4));
    }
    for (var gy = block.y0; gy < block.y1; gy++) {
      final n = gy + 1;
      if (n % 10 != 0 && gy != block.y0) continue;
      final s = '$n';
      final w = pf.stringMetrics(s).advanceWidth * numSize;
      final y = oy + (gy - gy0) * cell + cell / 2 + numSize * 0.35;
      g.drawString(pf, numSize, s, X(ox - 4 - w), Y(y));
    }

    // Merkez işaretleri.
    final centerX = grid.width / 2, centerY = grid.height / 2;
    g.setFillColor(PdfColors.red700);
    if (centerX >= block.x0 && centerX <= block.x1) {
      final x = ox + (centerX - gx0) * cell;
      _triangle(g, X(x), Y(top - 1), 4, down: true);
      _triangle(g, X(x), Y(bottom + 1), 4, down: false);
    }
    if (centerY >= block.y0 && centerY <= block.y1) {
      final y = oy + (centerY - gy0) * cell;
      _triangleSide(g, X(left - 1), Y(y), 4, right: true);
      _triangleSide(g, X(right + 1), Y(y), 4, right: false);
    }

    // Komşu sayfa yönleri.
    g.setFillColor(PdfColors.grey800);
    const ns = 7.0;
    void label(String s, double x, double y) => g.drawString(pf, ns, s, X(x), Y(y));
    final up = neighbors['up'], down = neighbors['down'], lf = neighbors['left'], rt = neighbors['right'];
    final midX = (left + right) / 2 + 14;
    if (up != null) {
      _triangle(g, X(midX - 6), Y(top - 12), 2.5, down: false);
      label(pageShort(up), midX, top - 9);
    }
    if (down != null) {
      _triangle(g, X(midX - 6), Y(bottom + 5), 2.5, down: true);
      label(pageShort(down), midX, bottom + 12);
    }
    if (lf != null) {
      _triangleSide(g, X(2), Y(bottom + 9), 2.5, right: false);
      label(pageShort(lf), 8, bottom + 12);
    }
    if (rt != null) {
      final s = pageShort(rt);
      final w = pf.stringMetrics(s).advanceWidth * ns;
      label(s, right - w - 8, bottom + 12);
      _triangleSide(g, X(right), Y(bottom + 9), 2.5, right: true);
    }
  }

  void _triangle(PdfGraphics g, double x, double y, double s, {required bool down}) {
    if (down) {
      g.moveTo(x - s, y + s * 1.6);
      g.lineTo(x + s, y + s * 1.6);
      g.lineTo(x, y);
    } else {
      g.moveTo(x - s, y - s * 1.6);
      g.lineTo(x + s, y - s * 1.6);
      g.lineTo(x, y);
    }
    g.closePath();
    g.fillPath();
  }

  void _triangleSide(PdfGraphics g, double x, double y, double s, {required bool right}) {
    if (right) {
      g.moveTo(x - s * 1.6, y + s);
      g.lineTo(x - s * 1.6, y - s);
      g.lineTo(x, y);
    } else {
      g.moveTo(x + s * 1.6, y + s);
      g.lineTo(x + s * 1.6, y - s);
      g.lineTo(x, y);
    }
    g.closePath();
    g.fillPath();
  }
}
