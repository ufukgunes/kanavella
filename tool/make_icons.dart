// Uygulama simgelerini özgün çarpı ilmekli K logosundan üretir.
// Çalıştırma: dart run tool/make_icons.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _k = ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'];
final _bg = img.ColorRgba8(0xEA, 0xA5, 0xB5, 255);
final _fg = img.ColorRgba8(0xA6, 0x4D, 0x69, 255);
final _cream = img.ColorRgba8(0xFF, 0xF8, 0xF0, 255);

/// [inset]: maskelenebilir simgede güvenli alan için logo küçültme oranı.
/// [glyphOnly]: zeminsiz yalnız K (Android uyarlanabilir simge katmanı, iOS açılış görseli).
img.Image drawIcon(int size, {bool rounded = true, double inset = 0.78, bool full = false, bool glyphOnly = false}) {
  const ss = 4; // kenar yumuşatma için süper örnekleme
  final n = size * ss;
  final im = img.Image(width: n, height: n, numChannels: 4);
  img.fill(im, color: img.ColorRgba8(0, 0, 0, 0));
  final radius = rounded && !full ? (n * 0.22).round() : 0;
  if (!glyphOnly) img.fillRect(im, x1: 0, y1: 0, x2: n - 1, y2: n - 1, color: _bg, radius: radius);
  // ince kumaş dokusu
  final weave = n ~/ 48;
  for (var y = 0; y < n; y += weave * 2) {
    for (var x = (y ~/ (weave * 2)).isEven ? 0 : weave; x < n; x += weave * 2) {
      final p = im.getPixel(x, y);
      if (p.a == 0) continue;
      img.fillRect(im, x1: x, y1: y, x2: x + weave ~/ 2, y2: y + weave ~/ 2, color: img.ColorRgba8(0xF0, 0xB6, 0xC3, 255));
    }
  }
  const cols = 5, rows = 7;
  final cell = n * inset / rows;
  final ox = (n - cols * cell) / 2, oy = (n - rows * cell) / 2;
  final thick = math.max(1, (cell * 0.4).round());
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      if (_k[y][x] != '#') continue;
      final l = ox + x * cell + cell * 0.16, t = oy + y * cell + cell * 0.16;
      final r = ox + (x + 1) * cell - cell * 0.16, b = oy + (y + 1) * cell - cell * 0.16;
      img.drawLine(im, x1: l.round(), y1: t.round(), x2: r.round(), y2: b.round(), color: _fg, thickness: thick, antialias: true);
      img.drawLine(im, x1: l.round(), y1: b.round(), x2: r.round(), y2: t.round(), color: _fg, thickness: thick, antialias: true);
    }
  }
  return img.copyResize(im, width: size, height: size, interpolation: img.Interpolation.average);
}

void _write(String path, img.Image im) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(im));
  stdout.writeln('wrote $path');
}

void main() {
  const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
  android.forEach((d, s) => _write('android/app/src/main/res/mipmap-$d/ic_launcher.png', drawIcon(s)));
  // Uyarlanabilir simge: 108 dp tuval, K 66 dp güvenli dairenin içinde kalır.
  const layer = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432};
  layer.forEach((d, s) => _write('android/app/src/main/res/mipmap-$d/ic_launcher_foreground.png', drawIcon(s, glyphOnly: true, inset: 0.47)));
  const splash = {'mdpi': 96, 'hdpi': 144, 'xhdpi': 192, 'xxhdpi': 288, 'xxxhdpi': 384};
  splash.forEach((d, s) => _write('android/app/src/main/res/drawable-$d/splash_logo.png', drawIcon(s)));
  _write('store/play/icon-512.png', drawIcon(512, full: true));
  for (final (suffix, s) in const [('', 120), ('@2x', 240), ('@3x', 360)]) {
    _write('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage$suffix.png', drawIcon(s));
  }
  _write('web/icons/Icon-192.png', drawIcon(192));
  _write('web/icons/Icon-512.png', drawIcon(512));
  _write('web/icons/Icon-maskable-192.png', drawIcon(192, full: true, inset: 0.6));
  _write('web/icons/Icon-maskable-512.png', drawIcon(512, full: true, inset: 0.6));
  _write('web/favicon.png', drawIcon(32, inset: 0.86));
  const ios = {
    'Icon-App-20x20@1x': 20,
    'Icon-App-20x20@2x': 40,
    'Icon-App-20x20@3x': 60,
    'Icon-App-29x29@1x': 29,
    'Icon-App-29x29@2x': 58,
    'Icon-App-29x29@3x': 87,
    'Icon-App-40x40@1x': 40,
    'Icon-App-40x40@2x': 80,
    'Icon-App-40x40@3x': 120,
    'Icon-App-60x60@2x': 120,
    'Icon-App-60x60@3x': 180,
    'Icon-App-76x76@1x': 76,
    'Icon-App-76x76@2x': 152,
    'Icon-App-83.5x83.5@2x': 167,
    'Icon-App-1024x1024@1x': 1024,
  };
  // iOS simgeleri saydamlık içermemeli ve köşeleri sistem yuvarlar.
  ios.forEach((name, s) {
    final im = drawIcon(s, full: true);
    final flat = img.Image(width: s, height: s);
    img.fill(flat, color: _cream);
    img.compositeImage(flat, im);
    _write('ios/Runner/Assets.xcassets/AppIcon.appiconset/$name.png', flat);
  });
}
