import 'dart:io';
import 'dart:isolate';

import 'package:med_core/med_core.dart';

import 'package:med_tools/src/eval_set.dart';

/// The shipped lexicon (`med_core/assets/lexicon.tsv`), found through the
/// package config so the tools run from any directory.
Future<Lexicon> loadShippedLexicon() async {
  final lib = await Isolate.resolvePackageUri(
    Uri.parse('package:med_core/med_core.dart'),
  );
  if (lib == null) throw StateError('package:med_core not resolvable');
  final tsv = File.fromUri(lib.resolve('../assets/lexicon.tsv'));
  return Lexicon.fromTsv(await tsv.readAsString());
}

/// ATC level-4 classes per ingredient, from the lexicon's `IN` rows: the
/// same classes the parsers attach to a read.
final class ClassIndex {
  /// Indexes [lx].
  ClassIndex(Lexicon lx)
    : _byIng = {
        for (final e in lx.entries)
          if (e.tty == 'IN') e.name: e.atc4,
      };

  final Map<String, Set<String>> _byIng;

  /// Whether [ing] is an `IN` name in the lexicon.
  bool knows(String ing) => _byIng.containsKey(ing);

  /// Union of the classes of [ings].
  Set<String> classesOf(Set<String> ings) => {
    for (final i in ings) ...?_byIng[i],
  };
}

/// The true plan for [c], as the patient would have it after a correct
/// review: the reconcile context for its bottles.
Plan truthPlan(EvalCase c, ClassIndex classes, SigRules sigRules) => Plan(
  id: c.id,
  allergies: c.allergies.toSet(),
  items: [
    for (var i = 0; i < c.items.length; i++)
      truthItem(c.items[i], 'item-${i + 1}', classes, sigRules),
  ],
);

/// One true plan item as a core [PlanItem].
PlanItem truthItem(
  TruthItem t,
  String id,
  ClassIndex classes,
  SigRules sigRules,
) => PlanItem(
  id: id,
  action: t.action,
  name: t.drugLine,
  ings: t.ings,
  strength: t.strength,
  form: DoseForm.parse(t.drugLine),
  sigRaw: t.sig,
  sig: t.sig.isEmpty ? null : parseSig(t.sig, sigRules),
  holdNote: t.holdNote,
  src: [t.drugLine, t.sig].where((s) => s.isNotEmpty).join('\n'),
  conf: 1,
  classIds: classes.classesOf(t.ings),
);

/// A perfect, confirmed read of a bottle printed as [drugLine].
Scan truthScan(String drugLine, Set<String> ings, ClassIndex classes) => Scan(
  name: drugLine,
  ings: ings,
  strength: Strength.tryParse(drugLine),
  form: DoseForm.parse(drugLine),
  conf: 1,
  confirmed: true,
  classIds: classes.classesOf(ings),
);
