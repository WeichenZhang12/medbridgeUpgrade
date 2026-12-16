import 'dart:math';

/// How hard a synthetic case is to read.
enum NoiseLevel {
  /// Perfect OCR: every parser error here is a logic bug.
  clean(avsChar: 0, labelChar: 0, glare: 0, truncate: 0, singleFrame: 0),

  /// Good light, flat-ish bottle.
  light(
    avsChar: 0.01,
    labelChar: 0.03,
    glare: 0.05,
    truncate: 0.05,
    singleFrame: 0.05,
  ),

  /// Typical phone read: curvature, some glare.
  medium(
    avsChar: 0.03,
    labelChar: 0.07,
    glare: 0.12,
    truncate: 0.1,
    singleFrame: 0.1,
  ),

  /// Poor light, strong glare, shaky hands.
  heavy(
    avsChar: 0.06,
    labelChar: 0.12,
    glare: 0.25,
    truncate: 0.2,
    singleFrame: 0.15,
  );

  const NoiseLevel({
    required this.avsChar,
    required this.labelChar,
    required this.glare,
    required this.truncate,
    required this.singleFrame,
  });

  /// Per-character confusion rate on a printed AVS page.
  final double avsChar;

  /// Per-character confusion rate on one label frame.
  final double labelChar;

  /// Chance a visible label line is lost to glare in one frame.
  final double glare;

  /// Chance a label line is cut at the curved edge in one frame.
  final double truncate;

  /// Chance the whole bottle read has a single frame.
  final double singleFrame;
}

/// Look-alike confusions typical of ML Kit / Tesseract on labels.
const Map<String, String> ocrConfusions = {
  'l': '1',
  '1': 'l',
  'I': 'l',
  'i': 'l',
  'O': '0',
  'o': '0',
  '0': 'O',
  'S': '5',
  '5': 'S',
  'B': '8',
  '8': 'B',
  'G': '6',
  'Z': '2',
};

/// Digit-for-digit misreads. Rare, and the most dangerous kind: the result
/// still looks like a valid number.
const Map<String, String> digitSwaps = {
  '3': '8',
  '8': '3',
  '5': '6',
  '6': '5',
  '1': '7',
  '7': '1',
};

/// Applies character-level OCR noise to [text] at rate [p]. Seeded by [rnd].
///
/// Look-alike swaps at rate p, `rn` → `m` at rate p, dropped letters at p/3,
/// digit-for-digit swaps at p/4.
String noisy(String text, Random rnd, double p) {
  if (p <= 0) return text;
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final ch = text[i];
    final r = rnd.nextDouble();
    if (r < p && i + 1 < text.length && text.substring(i, i + 2) == 'rn') {
      out.write('m');
      i += 2;
      continue;
    }
    final swap = digitSwaps[ch];
    if (swap != null && r < p / 4) {
      out.write(swap);
    } else if (r < p && ocrConfusions.containsKey(ch)) {
      out.write(ocrConfusions[ch]);
    } else if (r < p / 3 && _isLetter(ch)) {
      // dropped character
    } else {
      out.write(ch);
    }
    i++;
  }
  return out.toString();
}

/// Cuts 1–3 characters off one end of [text], as a curved edge does.
String truncated(String text, Random rnd) {
  if (text.length < 8) return text;
  final n = 1 + rnd.nextInt(3);
  return rnd.nextBool()
      ? text.substring(n)
      : text.substring(0, text.length - n);
}

bool _isLetter(String ch) => RegExp('[A-Za-z]').hasMatch(ch);
