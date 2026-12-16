import 'package:med_core/med_core.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';
import 'support/rules.dart';

/// Regression tests for the silent-wrong cases the B9 eval found: each read
/// below used to be shown pre-filled (conf ≥ confHigh) with the wrong drug,
/// strength, form or action.
void main() {
  final confHigh = testRules.config.confHigh;

  PlanDraft avs(List<String> lines) => parseAvs(
    [for (final l in lines) OcrLine(l)],
    testLexicon,
    testAvsRules,
    testSigRules,
    testRules.config,
  );

  ScanDraft label(List<List<String>> frames, {Plan? ctx}) => parseLabel(
    [
      for (final f in frames) OcrFrame([for (final l in f) OcrLine(l)]),
    ],
    testLexicon,
    ctx,
    testRules,
    testSigRules,
  );

  group('readStrength', () {
    test('a clean strength is not in doubt', () {
      final r = readStrength('losartan 50 mg tablet');
      expect(r.strength?.display, '50 mg');
      expect(r.doubtful, isFalse);
    });

    for (final (text, want) in [
      ('amoxicillin 5O0 mg cap', '500 mg'),
      ('hydralazine S0 mg tablet', '50 mg'),
      ('benazepril l0 mg table', '10 mg'),
      ('VALSARTAN B0 MG TABLET', '80 mg'),
    ]) {
      test('"$text": look-alike letters repaired, but doubtful', () {
        final r = readStrength(text);
        expect(r.strength?.display, want);
        expect(r.doubtful, isTrue);
      });
    }

    test('a letter right before the number is not a strength ("5O0" ≠ 0)', () {
      expect(Strength.tryParse('amoxicillin 5O0 mg'), isNull);
    });

    test('a gram unit is doubtful (dropped "m" in "mg")', () {
      final r = readStrength('simvastatin 10 g tablet');
      expect(r.strength?.display, '10 g');
      expect(r.doubtful, isTrue);
    });

    test('a zero strength is no strength', () {
      final r = readStrength('allopurinol 0 mg');
      expect(r.strength, isNull);
      expect(r.doubtful, isTrue);
    });
  });

  group('lexicon ranking', () {
    test('on a tie the longer name wins ("potassium chloride")', () {
      final top = testLexicon.findInLine('potassium chloride ER 10 mEq tab');
      expect(top.first.entry.name, 'potassium chloride');
    });

    test('a salt word never beats a slightly misread drug', () {
      final top = testLexicon.findInLine('METORPOLOL SUCCINATE ER 50 MG TAB');
      expect(top.first.entry.ings, {'metoprolol'});
    });
  });

  group('AVS', () {
    test('a repaired strength must be checked by the patient', () {
      final d = avs([
        'CONTINUE taking',
        'valsartan B0 mg tablet',
        'Take 1 tab PO daily',
      ]);
      expect(d.items.single.strength?.display, '80 mg');
      expect(d.items.single.conf, lessThan(confHigh));
    });

    test(
      'an unreadable header does not silently keep the previous section',
      () {
        final d = avs([
          'CONTINUE taking these medications',
          'atorvastatin 40 mg tablet',
          'Take 1 tab PO QHS',
          'HOD THESE MEDICATIONS',
          'metformin 500 mg tablet',
          'Take 1 tab PO BID',
        ]);
        expect(d.items, hasLength(2));
        expect(d.items.first.conf, greaterThanOrEqualTo(confHigh));
        expect(d.items.last.conf, lessThan(confHigh));
      },
    );

    test('a misread header is best-guessed, with every item flagged', () {
      final d = avs([
        'KEP TAKIG:',
        'benazepril 40 mg tab',
        'Take 1 tab PO daily',
      ]);
      expect(d.items.single.action, PlanAction.keep);
      expect(d.items.single.conf, lessThan(confHigh));
    });

    test('digits misread as letters in a header still match ("H0LD")', () {
      final d = avs([
        'H0LD these medications',
        'metformin 500 mg tablet',
        'Take 1 tab PO BID',
      ]);
      expect(d.items.single.action, PlanAction.hold);
    });

    test('hold notes and brand lines are not mistaken for headers', () {
      final d = avs([
        'HOLD these medications',
        'metformin 500 mg tablet',
        'COMMONLY KNOWN AS: GLUCOPHAGE',
        'Take 1 tab PO BID',
        'until follow-up',
      ]);
      expect(d.items.single.action, PlanAction.hold);
      expect(d.items.single.holdNote, 'until follow-up');
      expect(d.items.single.conf, greaterThanOrEqualTo(confHigh));
    });
  });

  group('labels', () {
    const atorva = [
      'MAIN STREET PHARMACY  555-0100',
      'ATORVASTATIN 40 MG TABLET',
      'TAKE 1 TABLET BY MOUTH AT BEDTIME',
      'DR. A. SMITH',
    ];

    test('"DR." on the prescriber line is not "delayed release"', () {
      final d = label(List.filled(4, atorva), ctx: rDoePlan);
      expect(d.form.release, Release.immediate);
      final r = reconcileWithSafety(
        rDoePlan,
        d.toScan(confirmed: true),
        testRules,
      );
      expect(r.reason, 'MATCH');
    });

    test('ER on the drug line is still read', () {
      final d = label(
        List.filled(4, [
          'METOPROLOL SUCCINATE ER 25 MG TABLET',
          'DR. A. SMITH',
        ]),
        ctx: rDoePlan,
      );
      expect(d.form.release, Release.extended);
    });

    test('a single frame is never pre-filled (no second read to vote)', () {
      final d = label([atorva], ctx: rDoePlan);
      expect(d.conf, lessThan(confHigh));
      expect(d.conf, greaterThanOrEqualTo(testRules.config.confFloor));
    });

    test('a repaired label strength is never pre-filled', () {
      final d = label(
        List.filled(4, ['ATORVASTATIN 4O MG TABLET', 'DR. A. SMITH']),
        ctx: rDoePlan,
      );
      expect(d.strength?.display, '40 mg');
      expect(d.conf, lessThan(confHigh));
    });
  });
}
