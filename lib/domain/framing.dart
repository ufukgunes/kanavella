import 'dart:math' as math;

import 'frame_size.dart';

/// Çerçevelenmiş işin ölçüleri, cm (şartname §13 E22). İçten dışa: desen, çevresinde görünen kumaş, isteğe bağlı
/// karton (paspartu) ve çerçevenin kendisi.
class Framing {
  const Framing._(this.patternW, this.patternH, this.windowW, this.windowH, this.openingW, this.openingH, this.moulding);

  /// [frame] verilirse çerçevenin görünen iç ölçüsü odur, yoksa desene göre seçilir. Desen sığmıyorsa null döner.
  static Framing? of({required double patternW, required double patternH, FrameSize? frame, bool mat = false}) {
    final short = math.min(patternW, patternH);
    // Desenin çevresinde görünen kumaş: kartonla dar, kartonsuz daha geniş durur.
    final edge = mat ? _between(short * 0.05, 0.5, 1.5) : _between(short * 0.1, 1, 3);
    var windowW = patternW + 2 * edge, windowH = patternH + 2 * edge;
    final double openingW, openingH;
    if (frame == null) {
      final card = mat ? _between(math.max(patternW, patternH) * 0.18, 2, 7) : 0.0;
      openingW = windowW + 2 * card;
      openingH = windowH + 2 * card;
    } else {
      openingW = frame.widthCm;
      openingH = frame.heightCm;
      if (patternW > openingW + 1e-6 || patternH > openingH + 1e-6) return null;
      if (!mat || !matFits(patternW: patternW, patternH: patternH, frame: frame)) {
        windowW = openingW;
        windowH = openingH;
      }
    }
    return Framing._(patternW, patternH, windowW, windowH, openingW, openingH, _between(math.max(openingW, openingH) * 0.06, 1.2, 3));
  }

  /// Karton her yanda en az bu kadar görünmeli; daha incesi kesim hatası gibi durur.
  static const double minMatCm = 1.5;

  /// Seçilen çerçevede desenle çerçeve arasına karton sığar mı? Ölçü desene göre seçilecekse hep sığar.
  static bool matFits({required double patternW, required double patternH, FrameSize? frame}) {
    if (frame == null) return true;
    final need = 2 * (_between(math.min(patternW, patternH) * 0.05, 0.5, 1.5) + minMatCm);
    return patternW + need <= frame.widthCm + 1e-6 && patternH + need <= frame.heightCm + 1e-6;
  }

  final double patternW, patternH;

  /// Kumaşın göründüğü pencere: kartonun açıklığı, karton yoksa çerçevenin içi.
  final double windowW, windowH;

  /// Çerçevenin görünen iç ölçüsü.
  final double openingW, openingH;

  /// Çerçeve çıtasının önden görünen eni.
  final double moulding;

  bool get hasMat => windowW < openingW - 1e-6 || windowH < openingH - 1e-6;
  double get outerW => openingW + 2 * moulding;
  double get outerH => openingH + 2 * moulding;

  @override
  bool operator ==(Object other) =>
      other is Framing &&
      other.patternW == patternW &&
      other.patternH == patternH &&
      other.windowW == windowW &&
      other.windowH == windowH &&
      other.openingW == openingW &&
      other.openingH == openingH;

  @override
  int get hashCode => Object.hash(patternW, patternH, windowW, windowH, openingW, openingH);

  static double _between(double v, double lo, double hi) => math.min(hi, math.max(lo, v));
}
