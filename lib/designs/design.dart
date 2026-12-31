import '../domain/grid.dart';
import 'art.dart';

/// Hazır tasarım: Kanavella için çizilmiş özgün desen.
class Design {
  Design(this.id, this.colors, this._draw, {this.open = false});

  /// Yetkide veya projede saklanmaz; yalnız ad ve ekranlar için anahtardır.
  final String id;

  /// 0xRRGGBB; projede en yakın ipliklere çevrilir.
  final List<int> colors;

  /// Ortası boş çelenk: yazı sığarsa içine yerleşir.
  final bool open;
  final Art Function() _draw;

  late final PatternGrid grid = _draw().trimmed();
}
