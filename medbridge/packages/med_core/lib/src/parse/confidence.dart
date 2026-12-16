import 'package:med_core/src/domain/rule_set.dart';

/// What the confirm screen does with a read (A7.3).
enum ConfBand {
  /// ≥ confHigh: confirm screen pre-filled.
  prefill,

  /// confFloor..confHigh: confirm with the doubtful field highlighted.
  highlight,

  /// < confFloor: Unknown (`LOW_CONFIDENCE`).
  unknown,
}

/// Read confidence: `min(nameScore, strengthScore)` minus penalties, clamped
/// to 0..1 and rounded to 2 decimals so device and server agree exactly.
///
/// [doubtful] marks a read that must be checked by the patient (a repaired
/// number, a `g` unit, an unclear section header, a single camera frame):
/// its confidence is capped just below `confHigh`, so it is never pre-filled
/// silently. It never raises a confidence.
double readConfidence({
  required double nameScore,
  required RuleConfig config,
  double strengthScore = 1,
  bool zeroRisk = false,
  bool missingStrength = false,
  bool singleFrame = false,
  bool doubtful = false,
}) {
  var c = nameScore < strengthScore ? nameScore : strengthScore;
  if (zeroRisk) c -= config.penaltyZeroRisk;
  if (missingStrength) c -= config.penaltyMissingStrength;
  if (singleFrame) c -= config.penaltySingleFrame;
  final rounded = (c.clamp(0.0, 1.0) * 100).round() / 100;
  final cap = ((config.confHigh - 0.01) * 100).round() / 100;
  return doubtful && rounded > cap ? cap : rounded;
}

/// The [ConfBand] for confidence [c].
ConfBand confBand(double c, RuleConfig config) => c >= config.confHigh
    ? ConfBand.prefill
    : c >= config.confFloor
    ? ConfBand.highlight
    : ConfBand.unknown;
