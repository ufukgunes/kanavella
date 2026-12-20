import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../../pattern_engine/engine.dart';
import '../../pattern_engine/image_input.dart';
import 'engine_job.dart';

/// Android, iOS ve masaüstü: ağır iş ayrı isolate'te. İptal isolate'i sonlandırır.
class EngineRunner extends EngineRunnerBase {
  EngineRunner({@visibleForTesting this.entry = _entry});

  final void Function((SendPort, PatternRequest)) entry;

  @override
  EngineJob<OptionsResult> generate(PatternRequest req) {
    final gen = nextGeneration();
    final progress = ValueNotifier<(EngineStage, double)>((EngineStage.sampling, 0));
    final completer = Completer<OptionsResult>();
    final port = ReceivePort();
    Isolate? isolate;
    var cancelled = false;

    void finish() {
      port.close();
    }

    // [onExit]/[onError]: isolate sonuç vermeden ölürse (ör. bellek yetmezliği) iş hata ile
    // biter; arayüz sonsuza dek beklemez. Normal bitişte 'ok' iletisi çıkıştan önce gelir.
    port.listen((msg) {
      if (msg == null) {
        if (!completer.isCompleted) completer.completeError(StateError('engine stopped'));
        finish();
        return;
      }
      if (msg is List && msg.isNotEmpty) {
        switch (msg[0]) {
          case 'p':
            progress.value = (EngineStage.values[msg[1] as int], msg[2] as double);
          case 'ok':
            if (!completer.isCompleted) completer.complete(msg[1] as OptionsResult);
            finish();
          case 'err':
            if (!completer.isCompleted) completer.completeError(StateError(msg[1] as String));
            finish();
        }
      }
    });

    Isolate.spawn<(SendPort, PatternRequest)>(entry, (port.sendPort, req), errorsAreFatal: true, onExit: port.sendPort).then(
      (iso) {
        isolate = iso;
        if (cancelled) iso.kill(priority: Isolate.immediate);
      },
      onError: (Object e) {
        if (!completer.isCompleted) completer.completeError(e);
        finish();
      },
    );

    return EngineJob(
      generation: gen,
      result: completer.future,
      progress: progress,
      cancel: () {
        cancelled = true;
        isolate?.kill(priority: Isolate.immediate);
        if (!completer.isCompleted) completer.completeError(const CancelledException());
        finish();
      },
    );
  }

  static void _entry((SendPort, PatternRequest) args) {
    final (send, req) = args;
    try {
      final res = generatePatterns(req, onProgress: (s, f) => send.send(['p', s.index, f]));
      Isolate.exit(send, ['ok', res]);
    } catch (e) {
      send.send(['err', '$e']);
    }
  }

  @override
  Future<WorkingImage> decodeWorking(Uint8List bytes) => Isolate.run(() => decodeWorkingImage(bytes));

  @override
  Future<NormalizedCrop> normalize(RgbaImage working, CropSpec crop) => Isolate.run(() => normalizeSync(working, crop));

  @override
  Future<RgbaImage> decodeStored(Uint8List bytes) => Isolate.run(() => decodeNormalized(bytes));
}
