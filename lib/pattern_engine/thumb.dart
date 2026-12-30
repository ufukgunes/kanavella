import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../domain/grid.dart';
import 'image_input.dart';
import 'sampler.dart';

/// Küçük resmin uzun kenarı en çok bu kadar piksel.
const int kThumbAxis = 64;

/// Desenin küçük resmi (base64 PNG). [rgbOf] palet sırasına göre renklerdir; boş hücreler
/// kumaş rengindedir, büyük desen alan ortalamasıyla indirgenir.
String patternThumb(PatternGrid grid, List<int> rgbOf, {int fabricRgb = 0xF3EFE6}) {
  final src = Uint8List(grid.length * 3);
  for (var i = 0; i < grid.length; i++) {
    final c = grid.cells[i];
    final rgb = c == kEmptyCell || c >= rgbOf.length ? fabricRgb : rgbOf[c];
    src[i * 3] = (rgb >> 16) & 0xFF;
    src[i * 3 + 1] = (rgb >> 8) & 0xFF;
    src[i * 3 + 2] = rgb & 0xFF;
  }
  final k = math.min(1.0, kThumbAxis / math.max(grid.width, grid.height));
  final w = math.max(1, (grid.width * k).round()), h = math.max(1, (grid.height * k).round());
  return base64Encode(encodePngRgba(downscaleArea(src, grid.width, grid.height, 3, w, h)));
}
