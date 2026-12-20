import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../pattern_engine/engine.dart';
import '../../pattern_engine/image_input.dart';

/// Arka planda çalışan bir iş. İptal edilebilir; ilerleme dinlenebilir.
class EngineJob<T> {
  EngineJob({required this.generation, required this.result, required this.cancel, required this.progress});

  /// İş sırası. Arayüz yalnız en son nesil sonucunu kabul eder.
  final int generation;
  final Future<T> result;
  final void Function() cancel;
  final ValueListenable<(EngineStage, double)> progress;
}

typedef OptionsResult = Map<PaletteMode, PatternResult>;

/// Normalize kadraj: kodlanmış baytlar ve onlardan geri çözülmüş görüntü.
/// Desen her zaman çözülmüş baytlardan üretilir; böylece kayıtlı kaynakla aynı sonuç çıkar.
class NormalizedCrop {
  NormalizedCrop(this.encoded, this.image);
  final Uint8List encoded;
  final RgbaImage image;
}

abstract class EngineRunnerBase {
  int _generation = 0;
  int nextGeneration() => ++_generation;
  int get latestGeneration => _generation;

  EngineJob<OptionsResult> generate(PatternRequest req);
  Future<WorkingImage> decodeWorking(Uint8List bytes);
  Future<NormalizedCrop> normalize(RgbaImage working, CropSpec crop);
  Future<RgbaImage> decodeStored(Uint8List bytes);
}

NormalizedCrop normalizeSync(RgbaImage working, CropSpec crop) {
  final cropped = applyCrop(working, crop);
  final encoded = encodeNormalized(cropped);
  return NormalizedCrop(encoded, decodeNormalized(encoded));
}
