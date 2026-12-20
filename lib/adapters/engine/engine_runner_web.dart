import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../pattern_engine/engine.dart';
import '../../pattern_engine/image_input.dart';
import 'engine_job.dart';

/// Web: aynı motor, aşamalar arasında olay döngüsüne kontrol bırakılarak (bölünmüş görev).
/// İptal işbirlikçidir: bir sonraki kontrol noktasında durur.
class EngineRunner extends EngineRunnerBase {
  @override
  EngineJob<OptionsResult> generate(PatternRequest req) {
    final gen = nextGeneration();
    final progress = ValueNotifier<(EngineStage, double)>((EngineStage.sampling, 0));
    var cancelled = false;
    final future = Future<OptionsResult>(() async {
      // Arayüzün ilerleme durumunu çizebilmesi için bir kare bekle.
      await Future<void>.delayed(const Duration(milliseconds: 16));
      return generatePatternsStaged(
        req,
        yieldFn: () => Future<void>.delayed(Duration.zero),
        onProgress: (s, f) => progress.value = (s, f),
        isCancelled: () => cancelled || gen != latestGeneration,
      );
    });
    return EngineJob(generation: gen, result: future, progress: progress, cancel: () => cancelled = true);
  }

  @override
  Future<WorkingImage> decodeWorking(Uint8List bytes) async {
    await Future<void>.delayed(const Duration(milliseconds: 16));
    return decodeWorkingImage(bytes);
  }

  @override
  Future<NormalizedCrop> normalize(RgbaImage working, CropSpec crop) async {
    await Future<void>.delayed(const Duration(milliseconds: 16));
    return normalizeSync(working, crop);
  }

  @override
  Future<RgbaImage> decodeStored(Uint8List bytes) async {
    await Future<void>.delayed(Duration.zero);
    return decodeNormalized(bytes);
  }
}
