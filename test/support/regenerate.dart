import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread.dart';
import 'package:kanavella/pattern_engine/engine.dart';

/// Kayıtlı ayarlardan üretim isteği; kurulum ekranının yaptığı gibi bütün alanları taşır.
PatternRequest requestFor(GenerationSettings s, RgbaImage image, List<ThreadColor> catalog) => PatternRequest(
  image: image,
  cols: s.cols,
  rows: s.rows,
  maxColors: s.maxColors,
  catalog: catalog,
  modes: [s.mode],
  seed: s.seed,
  cleanup: s.cleanup,
  economicNewLimit: s.economicNewLimit,
  transparentMode: s.transparentMode,
  backgroundRgb: s.backgroundRgb,
  focus: s.focus,
  adjust: s.adjust,
  portrait: s.portrait,
);
