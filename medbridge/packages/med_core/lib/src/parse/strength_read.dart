import 'package:med_core/src/domain/strength.dart';

/// A strength read from OCR text, and whether the read is in doubt.
///
/// A doubtful read is never trusted silently: callers cap its confidence
/// below `confHigh`, so the patient is asked to check it (A7.3).
typedef StrengthRead = ({Strength? strength, bool doubtful});

/// A number written with OCR look-alike letters, right before a unit:
/// `5O0 mg`, `S0 mg`, `l0 mg`, `B0 MG`.
final _lookalikeNumber = RegExp(
  r'(?<![a-z0-9])([0-9oilsb][0-9oilsb.]*)(\s?)(mg|mcg|µg|ug|g|ml|units?|iu|u|meq|%)(?![a-z])',
  caseSensitive: false,
);
final _digit = RegExp(r'\d');
final _letter = RegExp('[a-z]', caseSensitive: false);
const _letterToDigit = {
  'o': '0',
  'O': '0',
  'i': '1',
  'I': '1',
  'l': '1',
  's': '5',
  'S': '5',
  'b': '8',
  'B': '8',
};

/// Reads the first strength in [text], repairing look-alike letters inside
/// the number. Total: never throws.
///
/// Doubtful when the number needed repair, when the unit is `g` (a dropped
/// "m" turns `10 mg` into `10 g`), or when the value is zero (then no
/// strength is returned at all).
StrengthRead readStrength(String text) {
  var repaired = false;
  final fixed = text.replaceAllMapped(_lookalikeNumber, (m) {
    final number = m.group(1)!;
    if (!_digit.hasMatch(number) || !_letter.hasMatch(number)) {
      return m.group(0)!;
    }
    repaired = true;
    final digits = number.split('').map((c) => _letterToDigit[c] ?? c).join();
    return '$digits${m.group(2)}${m.group(3)}';
  });
  final s = Strength.tryParse(fixed);
  if (s == null) return (strength: null, doubtful: repaired);
  if (s.values.any((v) => v <= 0)) return (strength: null, doubtful: true);
  return (strength: s, doubtful: repaired || s.unit == 'g');
}
