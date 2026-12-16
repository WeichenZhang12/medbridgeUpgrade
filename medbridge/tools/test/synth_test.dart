import 'dart:convert';
import 'dart:math';

import 'package:med_core/med_core.dart';
import 'package:med_tools/med_tools.dart';
import 'package:test/test.dart';

void main() {
  late Lexicon lx;
  late SynthContext ctx;

  setUpAll(() async {
    lx = await loadShippedLexicon();
    ctx = SynthContext(
      classes: ClassIndex(lx),
      rules: ShippedRules.ruleSet,
      sigRules: ShippedRules.sigRules,
      avsRules: ShippedRules.avsRules,
    );
  });

  group('catalog', () {
    test('every ingredient is an IN name in the shipped lexicon', () {
      final classes = ClassIndex(lx);
      for (final d in catalog) {
        expect(classes.knows(d.ing), isTrue, reason: d.ing);
      }
    });

    test(
      'every strength parses, with no trailing-zero / naked-decimal risk',
      () {
        for (final d in catalog) {
          for (var i = 0; i < d.strengths.length; i++) {
            final s = Strength.tryParse(d.strengthText(i));
            expect(s, isNotNull, reason: '${d.printed} ${d.strengthText(i)}');
            expect(s!.zeroRisk, isFalse, reason: d.strengthText(i));
          }
        }
      },
    );

    test('a clean label name resolves to its ingredient', () {
      for (final d in catalog) {
        final top = lx.findInLine(d.labelName.toUpperCase()).first;
        expect(top.entry.ings, contains(d.ing), reason: d.labelName);
      }
    });
  });

  group('synthesize', () {
    const small = SynthOptions(cases: 12, bottlesPerCase: 8);

    test('same seed → byte-identical set', () {
      final a = jsonEncode(synthesize(small, ctx).toJson());
      final b = jsonEncode(synthesize(small, ctx).toJson());
      expect(a, b);
    });

    test('a different seed → a different set', () {
      final a = jsonEncode(synthesize(small, ctx).toJson());
      final b = jsonEncode(
        synthesize(
          const SynthOptions(seed: 7, cases: 12, bottlesPerCase: 8),
          ctx,
        ).toJson(),
      );
      expect(a, isNot(b));
    });

    test('counts and JSON round trip', () {
      final set = synthesize(small, ctx);
      expect(set.cases, hasLength(12));
      for (final c in set.cases) {
        expect(c.bottles, hasLength(greaterThanOrEqualTo(8)));
        expect(c.items, hasLength(inInclusiveRange(4, 8)));
        expect(c.items.every((i) => i.line != null), isTrue);
      }
      final back = EvalSet.fromJson(
        (jsonDecode(jsonEncode(set.toJson())) as Map).cast<String, Object?>(),
      );
      expect(jsonEncode(back.toJson()), jsonEncode(set.toJson()));
    });

    test('truth results follow the scenario (spot checks)', () {
      final set = synthesize(const SynthOptions(cases: 40), ctx);
      final byKind = <String, Set<String>>{};
      for (final c in set.cases) {
        for (final b in c.bottles) {
          (byKind[b.kind] ??= {}).add(b.truth.reason.split(':').first);
        }
      }
      expect(byKind['on_plan_stop'], {'PLAN_STOP'});
      expect(byKind['on_plan_hold'], {'PLAN_HOLD'});
      expect(byKind['old_strength'], {'OLD_STRENGTH_BOTTLE'});
      expect(byKind['duplicate'], {'SAME_CLASS_AS'});
      // A taper sig on the plan item wins over the strength check (A6.5).
      expect(byKind['wrong_strength'], contains('STRENGTH_MISMATCH'));
      expect(
        byKind['wrong_strength'],
        everyElement(isIn({'STRENGTH_MISMATCH', 'SIG_UNSUPPORTED'})),
      );
    });

    test('noise is off at the clean level', () {
      final set = synthesize(const SynthOptions(cases: 40), ctx);
      final clean = set.cases.where((c) => c.level == 'clean');
      expect(clean, isNotEmpty);
      for (final c in clean) {
        for (final t in c.items) {
          expect(c.avs[t.line!].text, contains(t.drugLine));
        }
      }
    });
  });

  group('ocr noise', () {
    test('rate 0 is the identity', () {
      expect(noisy('LOSARTAN 50 MG', Random0(), 0), 'LOSARTAN 50 MG');
    });
  });
}

/// A [Random] that must not be used (rate 0 never draws).
final class Random0 implements Random {
  @override
  bool nextBool() => throw StateError('drawn');

  @override
  double nextDouble() => throw StateError('drawn');

  @override
  int nextInt(int max) => throw StateError('drawn');
}
