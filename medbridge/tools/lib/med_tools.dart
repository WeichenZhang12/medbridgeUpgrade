/// B9 tools: seeded synthetic AVS / bottle OCR sets and the A12 eval.
///
/// Synthetic data only. Uses the shipped `med_core` parsers, rules and
/// lexicon, so the numbers describe what the app actually ships.
library;

export 'src/catalog.dart';
export 'src/eval_set.dart';
export 'src/evaluate.dart';
export 'src/ocr_noise.dart';
export 'src/report.dart';
export 'src/synth.dart';
export 'src/truth.dart';
