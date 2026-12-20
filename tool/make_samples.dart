// Örnek proje dosyalarını üretir: samples/ altında PDF, .kanavella yedeği ve önizleme PNG.
// Çalıştırma: dart run tool/make_samples.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:kanavella/adapters/pdf_export.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/symbols.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/storage/backup.dart';

Future<void> main() async {
  final out = Directory('samples')..createSync();
  final image = buildDemoParrot();
  const settings = GenerationSettings(cols: 84, rows: 56, count: 14, marginCm: 5, maxColors: 18);
  final res = generatePatterns(
    PatternRequest(image: image, cols: 84, rows: 56, maxColors: 18, catalog: demoCatalog.threads, seed: settings.seed, cleanup: settings.cleanup),
  )[PaletteMode.detailed]!;
  final symbols = assignSymbols(res.palette.length);
  final now = DateTime.utc(2026, 12, 17, 12);
  final rev = PatternRevision(
    id: '00000000-0000-4000-8000-000000000002',
    projectId: '00000000-0000-4000-8000-000000000001',
    createdAt: now,
    settings: settings,
    grid: res.grid,
    baseGrid: res.grid.copy(),
    palette: [for (var i = 0; i < res.palette.length; i++) PaletteEntry(thread: res.palette[i], symbol: symbols[i])],
    sourceRgb8: res.sourceRgb8,
  );
  // İlk üç satır işlenmiş gibi işaretlenir: yeniden açınca ilerleme görünür.
  for (var i = 0; i < 84 * 3; i++) {
    if (rev.grid.cells[i] != kEmptyCell) rev.progress[i] = true;
  }
  final project = Project(
    id: rev.projectId,
    name: 'Papağan örneği',
    kind: ProjectKind.sample,
    createdAt: now,
    updatedAt: now,
    activeRevisionId: rev.id,
    revisionIds: [rev.id],
    isSample: true,
    totalStitches: rev.grid.stitchCount,
    doneStitches: rev.progress.countSet,
    colorCount: rev.palette.length,
  );

  final pdf = await buildPatternPdf(
    title: project.name,
    revision: rev,
    regularFont: File('assets/fonts/NotoSans-Regular.ttf').readAsBytesSync(),
    boldFont: File('assets/fonts/NotoSans-Bold.ttf').readAsBytesSync(),
    strings: PdfStrings.english(),
  );
  File('${out.path}/parrot-84x56.pdf').writeAsBytesSync(pdf.bytes);

  final (backup, summary) = exportBackup(project: project, revisions: [rev], view: const ViewState());
  File('${out.path}/parrot-84x56.kanavella').writeAsBytesSync(backup);

  final preview = img.Image(width: 84 * 6, height: 56 * 6);
  img.fill(preview, color: img.ColorRgb8(255, 248, 240));
  for (var y = 0; y < 56; y++) {
    for (var x = 0; x < 84; x++) {
      final c = rev.grid.at(x, y);
      if (c == kEmptyCell) continue;
      final rgb = rev.palette[c].thread.rgb;
      img.fillRect(preview, x1: x * 6, y1: y * 6, x2: x * 6 + 5, y2: y * 6 + 5, color: img.ColorRgb8(rgb >> 16, (rgb >> 8) & 255, rgb & 255));
    }
  }
  File('${out.path}/parrot-84x56.png').writeAsBytesSync(Uint8List.fromList(img.encodePng(preview)));
  stdout.writeln('PDF ${pdf.totalPages} sayfa (${pdf.chartPages} şema), yedek ${summary.bytes} bayt, ${rev.palette.length} renk');
}
