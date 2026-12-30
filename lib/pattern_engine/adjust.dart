import 'dart:math' as math;
import 'dart:typed_data';

/// Fotoğraf ayarı: parlaklık, karşıtlık ve doygunluk (−50…50, 0 = olduğu gibi).
///
/// Hücre örneklerine uygulanır, fotoğrafın kendisi değişmez; aynı ayar aynı deseni verir.
class PhotoAdjust {
  const PhotoAdjust({this.brightness = 0, this.contrast = 0, this.saturation = 0});

  static const none = PhotoAdjust();
  static const int limit = 50;

  final int brightness;
  final int contrast;
  final int saturation;

  bool get isNeutral => brightness == 0 && contrast == 0 && saturation == 0;

  PhotoAdjust copyWith({int? brightness, int? contrast, int? saturation}) =>
      PhotoAdjust(brightness: brightness ?? this.brightness, contrast: contrast ?? this.contrast, saturation: saturation ?? this.saturation);

  /// sRGB 8-bit üçlüleri yerinde değiştirir. Nötr ayarda hiçbir bayt değişmez.
  void applyTo(Uint8List rgb8) {
    if (isNeutral) return;
    // Parlaklık gama ile verilir: siyah ve beyaz yerinde kalır, ara tonlar açılır veya koyulaşır.
    final gamma = math.pow(2, -brightness / limit).toDouble();
    final gain = math.pow(2, contrast / limit).toDouble();
    final tone = Float64List(256);
    for (var v = 0; v < 256; v++) {
      tone[v] = 0.5 + (math.pow(v / 255, gamma) - 0.5) * gain;
    }
    final sat = 1 + saturation / limit;
    int byte(double v) => (v.clamp(0.0, 1.0) * 255 + 0.5).floor();
    for (var i = 0; i + 2 < rgb8.length; i += 3) {
      final r = tone[rgb8[i]].clamp(0.0, 1.0), g = tone[rgb8[i + 1]].clamp(0.0, 1.0), b = tone[rgb8[i + 2]].clamp(0.0, 1.0);
      final lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      rgb8[i] = byte(lum + (r - lum) * sat);
      rgb8[i + 1] = byte(lum + (g - lum) * sat);
      rgb8[i + 2] = byte(lum + (b - lum) * sat);
    }
  }

  Map<String, Object?> toJson() => {'brightness': brightness, 'contrast': contrast, 'saturation': saturation};

  static PhotoAdjust fromJson(Object? j) {
    if (j is! Map) return none;
    int v(String k) {
      final x = j[k];
      return x is num && x.isFinite ? x.round().clamp(-limit, limit) : 0;
    }

    return PhotoAdjust(brightness: v('brightness'), contrast: v('contrast'), saturation: v('saturation'));
  }

  @override
  bool operator ==(Object other) => other is PhotoAdjust && other.brightness == brightness && other.contrast == contrast && other.saturation == saturation;

  @override
  int get hashCode => Object.hash(brightness, contrast, saturation);
}
