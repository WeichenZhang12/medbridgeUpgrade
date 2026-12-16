import 'package:med_core/med_core.dart';
import 'package:med_tools/med_tools.dart';
import 'package:test/test.dart';

/// The eval must catch what it is there to catch: hand-built cases with a
/// known silent-wrong, flagged-wrong or correct read.
void main() {
  late EvalContext ctx;

  setUpAll(() async {
    final lx = await loadShippedLexicon();
    ctx = EvalContext(
      lexicon: lx,
      classes: ClassIndex(lx),
      rules: ShippedRules.ruleSet,
      sigRules: ShippedRules.sigRules,
      avsRules: ShippedRules.avsRules,
    );
  });

  const losartan25 = TruthItem(
    action: PlanAction.keep,
    ings: {'losartan'},
    drugLine: 'losartan 25 mg tablet',
    sig: 'Take 1 tab PO daily',
    line: 1,
  );

  EvalCase avsCase(
    List<String> lines, {
    List<TruthItem> items = const [losartan25],
  }) => EvalCase(
    id: 't',
    level: 'clean',
    avs: [
      for (var i = 0; i < lines.length; i++) AvsLine(lines[i], top: i * 24.0),
    ],
    items: items,
    allergies: const [],
    bottles: const [],
  );

  EvalReport run(List<EvalCase> cases) =>
      evaluate(EvalSet(source: 'test', cases: cases), ctx);

  group('AVS', () {
    test('a correct read scores tp, no silent-wrong', () {
      final r = run([
        avsCase([
          'CONTINUE taking',
          'losartan 25 mg tablet',
          'Take 1 tab PO daily',
        ]),
      ]);
      expect(r.all.tp, 1);
      expect(r.all.silentWrong, 0);
      expect(r.all.f1, 1.0);
    });

    test('a confident wrong strength is silent-wrong', () {
      final r = run([
        avsCase([
          'CONTINUE taking',
          'losartan 50 mg tablet',
          'Take 1 tab PO daily',
        ]),
      ]);
      expect(r.all.fp, 1);
      expect(r.all.fn, 1);
      expect(r.all.silentWrong, 1);
      expect(allGatesPass(r), isFalse);
    });

    test('a flagged wrong read is not silent', () {
      // No strength on the line → missing-strength penalty → "Check this".
      final r = run([
        avsCase(['CONTINUE taking', 'losartan tablet', 'Take 1 tab PO daily']),
      ]);
      expect(r.all.fp, 1);
      expect(r.all.silentWrong, 0);
    });

    test(
      'a medicine dropped from the draft and from "couldn\'t read" is silent-wrong',
      () {
        final r = run([
          avsCase(
            ['Follow-up appointments', 'See Dr. Lee in 1 week'],
            items: const [
              TruthItem(
                action: PlanAction.keep,
                ings: {'losartan'},
                drugLine: 'losartan 25 mg tablet',
                sig: '',
              ),
            ],
          ),
        ]);
        expect(r.all.fn, 1);
        expect(r.all.silentWrong, 1);
      },
    );
  });

  group('bottles', () {
    EvalCase bottleCase(List<List<String>> frames, String truthStrength) {
      final plan = avsCase(const []);
      final truthScan = Scan(
        name: 'losartan $truthStrength',
        ings: const {'losartan'},
        strength: Strength.tryParse(truthStrength),
        form: DoseForm.parse('tablet'),
        conf: 1,
        confirmed: true,
        classIds: ctx.classes.classesOf({'losartan'}),
      );
      final expected = reconcileWithSafety(
        truthPlan(plan, ctx.classes, ctx.sigRules),
        truthScan,
        ctx.rules,
      );
      return EvalCase(
        id: 'b',
        level: 'clean',
        avs: const [],
        items: plan.items,
        allergies: const [],
        bottles: [
          BottleCase(
            id: 'b-1',
            kind: 'test',
            frames: frames,
            truth: BottleTruth(
              ings: const {'losartan'},
              strength: truthStrength,
              status: expected.status,
              reason: expected.reason,
              sev: expected.sev,
            ),
          ),
        ],
      );
    }

    const good = [
      'LOSARTAN POTASSIUM 25 MG TABLET',
      'TAKE 1 TABLET BY MOUTH DAILY',
      'DR. A. LEE',
    ];
    const wrong = [
      'LOSARTAN POTASSIUM 50 MG TABLET',
      'TAKE 1 TABLET BY MOUTH DAILY',
      'DR. A. LEE',
    ];

    test('a correct multi-frame read: exact result, counted correct', () {
      final r = run([bottleCase(List.filled(4, good), '25 mg')]);
      expect(r.all.confirmedCorrect, 1);
      expect(r.all.resultExact, 1);
      expect(r.all.silentWrong, 0);
    });

    test('a confident read of the wrong strength is silent-wrong', () {
      final r = run([bottleCase(List.filled(4, wrong), '25 mg')]);
      expect(r.all.silent, 1);
      expect(r.all.silentWrong, 1);
      expect(r.all.confirmedCorrect, 0);
    });

    test('the same wrong read from a single frame is flagged, not silent', () {
      final r = run([
        bottleCase([wrong], '25 mg'),
      ]);
      expect(r.all.silent, 0);
      expect(r.all.silentWrong, 0);
      expect(r.all.confirmed, 1);
    });

    test('an unreadable bottle becomes Unknown and is not confirmed', () {
      final r = run([
        bottleCase(List.filled(4, ['%%%', '###']), '25 mg'),
      ]);
      expect(r.all.confirmed, 0);
      expect(r.all.lowConfidence, 1);
      expect(r.all.silentWrong, 0);
    });
  });

  test('percentile is nearest-rank', () {
    expect(percentile([1, 2, 3, 4], 0.5), 2);
    expect(percentile([1, 2, 3, 4], 0.95), 4);
    expect(percentile([], 0.95), 0);
  });
}
