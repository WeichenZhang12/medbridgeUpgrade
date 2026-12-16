import 'dart:math';

import 'package:med_core/med_core.dart';

import 'package:med_tools/src/catalog.dart';
import 'package:med_tools/src/eval_set.dart';
import 'package:med_tools/src/ocr_noise.dart';
import 'package:med_tools/src/truth.dart';

/// Default seed: the same seed always gives the same set.
const int defaultSeed = 20261216;

/// What to generate.
final class SynthOptions {
  /// Creates options. Defaults match implementation.md B9.
  const SynthOptions({
    this.seed = defaultSeed,
    this.cases = 200,
    this.bottlesPerCase = 10,
  });

  /// Seed.
  final int seed;

  /// AVS documents (one patient each).
  final int cases;

  /// Bottles scanned per patient.
  final int bottlesPerCase;
}

/// The rule inputs the generator needs.
final class SynthContext {
  /// Creates a context.
  const SynthContext({
    required this.classes,
    required this.rules,
    required this.sigRules,
    required this.avsRules,
  });

  /// Lexicon classes.
  final ClassIndex classes;

  /// Shipped reconciliation rules (truth results are computed with them).
  final RuleSet rules;

  /// Shipped sig vocabulary.
  final SigRules sigRules;

  /// Shipped AVS headers and allergy synonyms.
  final AvsRules avsRules;
}

/// Generates a seeded synthetic eval set. Deterministic for a given
/// [SynthOptions.seed] and catalog.
EvalSet synthesize(SynthOptions o, SynthContext ctx) => EvalSet(
  source:
      'synth_avs seed=${o.seed} cases=${o.cases} '
      'bottles/case=${o.bottlesPerCase} rules=${ctx.rules.version}',
  cases: [
    for (var i = 0; i < o.cases; i++)
      _CaseBuilder(Random(o.seed * 7919 + i), ctx, i + 1, o).build(),
  ],
);

/// Section order on the page, Epic-style.
const List<PlanAction> _sectionOrder = [
  PlanAction.start,
  PlanAction.change,
  PlanAction.keep,
  PlanAction.hold,
  PlanAction.stop,
];

const Map<PlanAction, List<String>> _headers = {
  PlanAction.start: [
    'START taking these medications',
    'New medications',
    'BEGIN TAKING',
  ],
  PlanAction.change: [
    'CHANGE how you take these medications',
    'Changed medications',
    'Take differently',
  ],
  PlanAction.keep: [
    'CONTINUE taking these medications',
    'Continue these medications',
    'Keep taking',
  ],
  PlanAction.stop: [
    'STOP taking these medications',
    'Discontinue',
    'Stopped medications',
  ],
  PlanAction.hold: [
    'HOLD these medications',
    'Pause taking these medications',
    'Do not take until told',
  ],
};

const _allergyTexts = [
  ('No Known Allergies', <String>[]),
  ('NKDA', <String>[]),
  ('Penicillin', ['penicillin']),
  ('PCN', ['pcn']),
  ('Sulfa', ['sulfa']),
  ('Penicillin, Sulfa', ['penicillin', 'sulfa']),
  ('Codeine', ['codeine']),
];

const _holdNotes = [
  'until follow-up',
  'until your follow-up visit',
  'until told by your doctor',
];
const _pharmacies = [
  'MAIN STREET',
  'RIVERSIDE',
  'PRAIRIE',
  'LAKEVIEW',
  'OAK PARK',
];
const _doctors = ['SMITH', 'PATEL', 'GARCIA', 'NGUYEN', 'JOHNSON', 'LEE'];

final class _CaseBuilder {
  _CaseBuilder(this.rnd, this.ctx, this.n, this.o);

  final Random rnd;
  final SynthContext ctx;
  final int n;
  final SynthOptions o;

  late final NoiseLevel level = _pickLevel();
  final List<_Item> items = [];

  String get id => 'c${n.toString().padLeft(4, '0')}';

  EvalCase build() {
    _pickPlan();
    final (allergyText, allergyTerms) =
        _allergyTexts[rnd.nextInt(_allergyTexts.length)];
    final allergies = <String>{
      for (final t in allergyTerms) ...[t, ?ctx.avsRules.allergySynonyms[t]],
    };
    final avs = _renderAvs(allergyText);
    final truth = [for (final it in items) it.truth];
    final draftCase = EvalCase(
      id: id,
      level: level.name,
      avs: avs,
      items: truth,
      allergies: allergies.toList()..sort(),
      bottles: const [],
    );
    final plan = truthPlan(draftCase, ctx.classes, ctx.sigRules);
    final bottles = _pickBottles(plan);
    return EvalCase(
      id: id,
      level: level.name,
      avs: avs,
      items: truth,
      allergies: draftCase.allergies,
      bottles: [
        for (var b = 0; b < bottles.length; b++)
          _bottle(
            '$id-b${(b + 1).toString().padLeft(2, '0')}',
            bottles[b],
            plan,
          ),
      ],
    );
  }

  NoiseLevel _pickLevel() {
    final r = rnd.nextDouble();
    return r < 0.15
        ? NoiseLevel.clean
        : r < 0.50
        ? NoiseLevel.light
        : r < 0.85
        ? NoiseLevel.medium
        : NoiseLevel.heavy;
  }

  T _pick<T>(List<T> xs) => xs[rnd.nextInt(xs.length)];

  // ---- plan ---------------------------------------------------------------

  void _pickPlan() {
    final count = 4 + rnd.nextInt(5);
    final pool = [...catalog]..shuffle(rnd);
    final ings = <String>{};
    for (final d in pool) {
      if (items.length == count) break;
      if (!ings.add(d.ing)) continue;
      items.add(_planItem(d));
    }
  }

  _Item _planItem(CatalogDrug d) {
    final r = rnd.nextDouble();
    var action = r < 0.35
        ? PlanAction.keep
        : r < 0.55
        ? PlanAction.start
        : r < 0.70
        ? PlanAction.change
        : r < 0.90
        ? PlanAction.stop
        : PlanAction.hold;
    if (action == PlanAction.change && d.strengths.length < 2) {
      action = PlanAction.keep;
    }
    final s = rnd.nextInt(d.strengths.length);
    final glued = rnd.nextDouble() < 0.2;
    final strength = glued ? '${d.strengths[s]}${d.unit}' : d.strengthText(s);
    final formWord = d.form == 'capsule'
        ? _pick(['capsule', 'cap'])
        : _pick(['tablet', 'tab']);
    // Epic style puts the brand in parentheses: "losartan (COZAAR) 50 mg".
    final name = d.brand != null && rnd.nextDouble() < 0.3
        ? '${d.printed} (${d.brand!.toUpperCase()})'
        : d.printed;
    final drugLine = '$name $strength $formWord';
    final sig = action == PlanAction.stop && rnd.nextDouble() < 0.7
        ? ''
        : _pick(d.sigs);
    return _Item(
      drug: d,
      strengthIndex: s,
      action: action,
      drugLine: drugLine,
      sig: sig,
      holdNote: action == PlanAction.hold ? _pick(_holdNotes) : null,
    );
  }

  // ---- AVS page -----------------------------------------------------------

  List<AvsLine> _renderAvs(String allergyText) {
    final clean = <String>[
      '${_pick(['Synthetic General Hospital', 'Test Valley Medical Center'])} - After Visit Summary',
      'Patient: Test Patient $n   Age: ${65 + rnd.nextInt(28)}',
      'Discharge date: 12/${(1 + rnd.nextInt(28)).toString().padLeft(2, '0')}/2026',
      'Allergies: $allergyText',
    ];
    final bullet = _pick(['', '• ', '- ', '#']);
    var number = 0;
    for (final action in _sectionOrder) {
      final inSection = items.where((i) => i.action == action).toList();
      if (inSection.isEmpty) continue;
      var header = _pick(_headers[action]!);
      if (rnd.nextBool()) header = header.toUpperCase();
      if (rnd.nextBool()) header = '$header:';
      clean.add(header);
      for (final it in inSection) {
        number++;
        final b = bullet == '#' ? '$number. ' : bullet;
        it.line = clean.length;
        final style = rnd.nextDouble();
        if (it.sig.isNotEmpty && style < 0.25) {
          clean.add('$b${it.drugLine}, ${it.sig.toLowerCase()}');
        } else {
          clean.add('$b${it.drugLine}');
          if (it.drug.brand != null && style > 0.75) {
            clean.add('Commonly known as: ${it.drug.brand}');
          }
          if (it.sig.isNotEmpty) clean.add(it.sig);
        }
        if (it.holdNote != null) clean.add(it.holdNote!);
      }
    }
    clean.addAll([
      'Follow-up appointments',
      'See Dr. ${_title(_pick(_doctors))} in 1 week',
      'When to call your doctor',
      'Call if you feel dizzy or faint',
    ]);
    return [
      for (var i = 0; i < clean.length; i++)
        AvsLine(noisy(clean[i], rnd, level.avsChar), top: 40.0 + i * 24),
    ];
  }

  // ---- bottles ------------------------------------------------------------

  List<_Bottle> _pickBottles(Plan plan) {
    final out = <_Bottle>[
      for (final it in items)
        _Bottle('on_plan_${it.action.name}', it.drug, it.strengthIndex),
    ];
    final planIngs = {for (final it in items) it.drug.ing};
    final planClasses = {
      for (final i in plan.items.where((i) => i.isActive)) ...i.classIds,
    };
    final planGroups = ctx.rules.groupsFor(planClasses);
    bool related(CatalogDrug d) {
      final cls = ctx.classes.classesOf({d.ing});
      return cls.any(planClasses.contains) ||
          ctx.rules.groupsFor(cls).any(planGroups.contains);
    }

    final outside = catalog.where((d) => !planIngs.contains(d.ing)).toList();
    final dupes = outside.where(related).toList();
    final unrelated = outside.where((d) => !related(d)).toList();
    final lasa = [
      for (final p in ctx.rules.lasa)
        for (final d in outside)
          if ((planIngs.contains(p.a) && d.ing == p.b) ||
              (planIngs.contains(p.b) && d.ing == p.a))
            d,
    ];
    final extras = <_Bottle Function()>[
      for (final it in items)
        if (it.action == PlanAction.change)
          () => _Bottle('old_strength', it.drug, _otherStrength(it)),
      for (final it in items)
        if (it.action == PlanAction.keep && it.drug.strengths.length > 1)
          () => _Bottle('wrong_strength', it.drug, _otherStrength(it)),
      for (final it in items)
        if (it.drug.ing == 'metoprolol' && it.action != PlanAction.stop)
          () {
            final other = catalog.firstWhere(
              (d) => d.ing == 'metoprolol' && d.printed != it.drug.printed,
            );
            return _Bottle('wrong_release', other, 0);
          },
      if (dupes.isNotEmpty) () => _Bottle('duplicate', _pick(dupes), 0),
      if (dupes.isNotEmpty) () => _Bottle('duplicate', _pick(dupes), 0),
      for (final d in lasa) () => _Bottle('lasa_partner', d, 0),
      if (plan.allergies.contains('penicillins') &&
          !planIngs.contains('amoxicillin'))
        () => _Bottle(
          'allergy',
          catalog.firstWhere((d) => d.ing == 'amoxicillin'),
          0,
        ),
    ]..shuffle(rnd);
    for (final make in extras) {
      if (out.length >= o.bottlesPerCase) break;
      out.add(make());
    }
    while (out.length < o.bottlesPerCase) {
      final d = _pick(unrelated.isEmpty ? outside : unrelated);
      out.add(_Bottle('not_on_plan', d, rnd.nextInt(d.strengths.length)));
    }
    return out..shuffle(rnd);
  }

  int _otherStrength(_Item it) {
    final n = it.drug.strengths.length;
    return (it.strengthIndex + 1 + rnd.nextInt(n - 1)) % n;
  }

  BottleCase _bottle(String bid, _Bottle b, Plan plan) {
    final d = b.drug;
    final strength = '${d.strengths[b.strengthIndex]} ${d.unit.toUpperCase()}';
    final formWord = d.form == 'capsule' ? 'CAPSULE' : _pick(['TABLET', 'TAB']);
    final drugLine = '${d.labelName.toUpperCase()} $strength $formWord';
    final lines = [
      '${_pick(_pharmacies)} PHARMACY  555-0${100 + rnd.nextInt(900)}',
      'RX ${1000000 + rnd.nextInt(9000000)}',
      drugLine,
      'TAKE 1 ${d.form == 'capsule' ? 'CAPSULE' : 'TABLET'} BY MOUTH ${_pick(['DAILY', 'TWICE DAILY', 'AT BEDTIME'])}',
      'QTY: ${_pick([30, 60, 90])}   REFILLS: ${rnd.nextInt(6)}',
      'FILLED: 12/${(1 + rnd.nextInt(28)).toString().padLeft(2, '0')}/2026',
      'DR. ${String.fromCharCode(65 + rnd.nextInt(26))}. ${_pick(_doctors)}',
    ];
    final truth = reconcileWithSafety(
      plan,
      truthScan(drugLine, {d.ing}, ctx.classes),
      ctx.rules,
    );
    return BottleCase(
      id: bid,
      kind: b.kind,
      frames: _frames(lines),
      truth: BottleTruth(
        ings: {d.ing},
        strength: '${d.strengths[b.strengthIndex]} ${d.unit}',
        status: truth.status,
        reason: truth.reason,
        sev: truth.sev,
      ),
    );
  }

  /// Multi-frame read of a rotating bottle: each frame sees most lines, some
  /// lost to glare or cut at the curved edge, each misread independently.
  List<List<String>> _frames(List<String> lines) {
    if (level == NoiseLevel.clean) return List.filled(5, lines);
    final k = rnd.nextDouble() < level.singleFrame ? 1 : 3 + rnd.nextInt(7);
    final frames = <List<String>>[];
    for (var f = 0; f < k; f++) {
      final start = rnd.nextInt(2);
      final end = lines.length - rnd.nextInt(2);
      frames.add([
        for (var i = start; i < end; i++)
          if (rnd.nextDouble() >= level.glare) _frameLine(lines[i]),
      ]);
    }
    return frames;
  }

  String _frameLine(String line) {
    final t = noisy(line, rnd, level.labelChar);
    return rnd.nextDouble() < level.truncate ? truncated(t, rnd) : t;
  }
}

String _title(String s) => s[0] + s.substring(1).toLowerCase();

final class _Item {
  _Item({
    required this.drug,
    required this.strengthIndex,
    required this.action,
    required this.drugLine,
    required this.sig,
    this.holdNote,
  });

  final CatalogDrug drug;
  final int strengthIndex;
  final PlanAction action;
  final String drugLine;
  final String sig;
  final String? holdNote;
  int? line;

  TruthItem get truth => TruthItem(
    action: action,
    ings: {drug.ing},
    drugLine: drugLine,
    sig: sig,
    holdNote: holdNote,
    line: line,
  );
}

final class _Bottle {
  const _Bottle(this.kind, this.drug, this.strengthIndex);

  final String kind;
  final CatalogDrug drug;
  final int strengthIndex;
}
