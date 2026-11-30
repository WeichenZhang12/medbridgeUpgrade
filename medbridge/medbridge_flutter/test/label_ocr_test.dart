import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_core/med_core.dart';
import 'package:medbridge/core/label_ocr/label_ocr.dart';

/// A realistic (synthetic) pharmacy label as Tesseract returns it: store
/// header, Rx number, noise characters, the drug line and the directions.
const _noisyLabel = '''
SAMPLE PHARMACY #0421
1200 MAIN ST  SPRINGFIELD IL (217) 555-0100

Rx# 6012345-0421    DATE 11/12/26
DOE, R
| Take 1 tablet by mouth at bedtime
ATORVASTATIN 40 MG TABLET
QTY: 30   REFILLS: 2
DR. A. PATEL
—— ——————
0 0 0 0 0
''';

void main() {
  test('labelLines drops blanks and lines without words', () {
    final lines = labelLines(_noisyLabel);
    expect(lines, isNot(contains('0 0 0 0 0')));
    expect(lines, contains('ATORVASTATIN 40 MG TABLET'));
    expect(lines.every((l) => l == l.trim()), isTrue);
  });

  test('a noisy OCR read still parses to the right med, strength, sig', () {
    final lx = Lexicon.fromTsv(
      File('../packages/med_core/assets/lexicon.tsv').readAsStringSync(),
    );
    final lines = labelLines(_noisyLabel);
    final d = parseLabel(
      [OcrFrame([for (final l in lines) OcrLine(l)])],
      lx,
      null,
      ShippedRules.ruleSet,
      ShippedRules.sigRules,
    );
    expect(d.ings, contains('atorvastatin'));
    expect(d.strength?.display, '40 mg');
    expect(d.sigRaw.toLowerCase(), contains('take 1 tablet by mouth at bedtime'));
  });
}
