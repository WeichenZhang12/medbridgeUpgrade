import 'package:med_core/med_core.dart';

import 'package:med_tools/src/eval_set.dart';
import 'package:med_tools/src/truth.dart';

/// Parsers, rules and lexicon the eval runs: the shipped ones.
final class EvalContext {
  /// Creates a context.
  const EvalContext({
    required this.lexicon,
    required this.classes,
    required this.rules,
    required this.sigRules,
    required this.avsRules,
  });

  /// Shipped lexicon.
  final Lexicon lexicon;

  /// Lexicon classes.
  final ClassIndex classes;

  /// Shipped reconciliation rules.
  final RuleSet rules;

  /// Shipped sig vocabulary.
  final SigRules sigRules;

  /// Shipped AVS headers.
  final AvsRules avsRules;
}

/// One silent-wrong finding (A12 definition).
final class SilentWrong {
  /// Creates a finding.
  const SilentWrong(this.caseId, this.where, this.detail, {this.level = ''});

  /// Case id.
  final String caseId;

  /// `avs` or a bottle id.
  final String where;

  /// What was shown vs the truth.
  final String detail;

  /// Noise level of the case.
  final String level;

  @override
  String toString() => '$caseId $where [$level]: $detail';
}

/// Counters for one slice of the set (all, or one noise level).
final class Tally {
  /// AVS documents.
  int avsDocs = 0;

  /// AVS item true positives.
  int tp = 0;

  /// AVS item false positives.
  int fp = 0;

  /// AVS item false negatives.
  int fn = 0;

  /// Bottles.
  int bottles = 0;

  /// Bottle reads with conf ≥ confFloor.
  int confirmed = 0;

  /// Confirmed reads with the right drug and strength.
  int confirmedCorrect = 0;

  /// Silent bottle reads.
  int silent = 0;

  /// Bottles shown exactly the true status and severity.
  int resultExact = 0;

  /// Bottles that became Unknown (`LOW_CONFIDENCE`).
  int lowConfidence = 0;

  /// Bottles shown a different status at a higher severity than the truth.
  int overWarned = 0;

  /// Bottles shown a lower severity than the truth, but flagged.
  int underWarnedFlagged = 0;

  /// Silent-wrong findings (AVS and bottles).
  int silentWrong = 0;

  /// Allergy terms on the papers.
  int allergyTruth = 0;

  /// Allergy terms the AVS parser found.
  int allergyFound = 0;

  /// Item-level F1 (1.0 for an empty slice).
  double get f1 => tp + fp + fn == 0 ? 1 : 2 * tp / (2 * tp + fp + fn);

  /// Drug + strength accuracy on confirmed scans.
  double get accuracy => confirmed == 0 ? 1 : confirmedCorrect / confirmed;
}

/// The result of an eval run.
final class EvalReport {
  /// Totals.
  final Tally all = Tally();

  /// Per noise level.
  final Map<String, Tally> byLevel = {};

  /// Per bottle scenario kind: [bottles, silent-wrong, overWarned, lowConf].
  final Map<String, List<int>> byKind = {};

  /// Every silent-wrong finding.
  final List<SilentWrong> silentWrong = [];

  /// Over-warned bottles (for the report), as `id: shown vs truth`.
  final List<String> overWarned = [];

  /// Parse + reconcile time per bottle, ms.
  final List<double> bottleMs = [];

  /// AVS parse time per document, ms.
  final List<double> avsMs = [];

  /// The confidence thresholds used.
  late final RuleConfig config;

  /// Rule version used.
  late final String ruleVersion;
}

/// Runs the shipped parsers over [set] and scores them (A12 definitions).
EvalReport evaluate(EvalSet set, EvalContext ctx) {
  final report = EvalReport()
    ..config = ctx.rules.config
    ..ruleVersion = ctx.rules.version;
  for (final c in set.cases) {
    final level = report.byLevel.putIfAbsent(c.level, Tally.new);
    final plan = truthPlan(c, ctx.classes, ctx.sigRules);
    if (c.avs.isNotEmpty) _evalAvs(c, ctx, report, [report.all, level]);
    for (final b in c.bottles) {
      _evalBottle(c, b, plan, ctx, report, [report.all, level]);
    }
  }
  return report;
}

final _bullet = RegExp(r'^\s*([•\-\*·]|\d+[.)])\s*');

bool _sameIngs(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

bool _sameStrength(Strength? truth, Strength? read) =>
    truth == null ? read == null : read != null && truth.sameAs(read);

void _evalAvs(EvalCase c, EvalContext ctx, EvalReport r, List<Tally> ts) {
  final sw = Stopwatch()..start();
  final draft = parseAvs(
    [for (final l in c.avs) l.toOcr()],
    ctx.lexicon,
    ctx.avsRules,
    ctx.sigRules,
    ctx.rules.config,
  );
  r.avsMs.add(sw.elapsedMicroseconds / 1000);
  final confHigh = ctx.rules.config.confHigh;
  final matched = List.filled(c.items.length, false);
  var tp = 0;
  var fp = 0;
  for (final d in draft.items) {
    final i = _indexWhere(
      c.items,
      (j, t) =>
          !matched[j] &&
          t.action == d.action &&
          _sameIngs(t.ings, d.ings) &&
          _sameStrength(t.strength, d.strength),
    );
    if (i >= 0) {
      matched[i] = true;
      tp++;
      continue;
    }
    fp++;
    if (d.conf >= confHigh) {
      final near = c.items.where((t) => _sameIngs(t.ings, d.ings));
      _silent(
        r,
        ts,
        SilentWrong(
          c.id,
          'avs',
          'shown "${d.name}" ${d.action.name} ${d.strength ?? '-'} '
              '(conf ${d.conf}) but papers say '
              '${near.isEmpty ? 'no such medicine' : near.map((t) => '"${t.drugLine}" ${t.action.name}').join(' / ')}',
          level: c.level,
        ),
      );
    }
  }
  var fn = 0;
  for (var j = 0; j < c.items.length; j++) {
    if (matched[j]) continue;
    fn++;
    final t = c.items[j];
    if (!_shown(t, c, draft)) {
      _silent(
        r,
        ts,
        SilentWrong(
          c.id,
          'avs',
          '"${t.drugLine}" (${t.action.name}) is on the papers but '
              'neither in the draft nor under "Lines we couldn\'t read"',
          level: c.level,
        ),
      );
    }
  }
  final allergyFound = c.allergies.where(draft.allergies.contains).length;
  for (final t in ts) {
    t
      ..avsDocs += 1
      ..tp += tp
      ..fp += fp
      ..fn += fn
      ..allergyTruth += c.allergies.length
      ..allergyFound += allergyFound;
  }
}

/// Whether a missed item is still in front of the patient: a draft item for
/// the same medicine, or its line in the draft or under "couldn't read".
bool _shown(TruthItem t, EvalCase c, PlanDraft draft) {
  if (draft.items.any((d) => _sameIngs(d.ings, t.ings))) return true;
  final at = t.line;
  if (at == null || at >= c.avs.length) return false;
  final line = c.avs[at];
  final body = line.text.replaceFirst(_bullet, '').trim();
  return draft.items.any((d) => d.src.split('\n').contains(body)) ||
      draft.unrecognized.any(
        (u) => u.box.top == line.top && u.page == line.page,
      );
}

void _evalBottle(
  EvalCase c,
  BottleCase b,
  Plan plan,
  EvalContext ctx,
  EvalReport r,
  List<Tally> ts,
) {
  final cfg = ctx.rules.config;
  final truth = b.truth;
  final sw = Stopwatch()..start();
  final draft = parseLabel(
    b.toOcr(),
    ctx.lexicon,
    plan,
    ctx.rules,
    ctx.sigRules,
  );
  // Simulated patient: always taps "Yes" (worst case); on a forced choice
  // picks the true medicine if offered, else "Neither".
  LexMatch? chosen;
  var confirmed = true;
  if (draft.needsChoice) {
    chosen = _firstWhereOrNull(
      draft.candidates,
      (m) => _sameIngs(m.entry.ings, truth.ings),
    );
    confirmed = chosen != null;
  }
  final shown = reconcileWithSafety(
    plan,
    scanFromDraft(draft, chosen: chosen, confirmed: confirmed),
    ctx.rules,
  );
  r.bottleMs.add(sw.elapsedMicroseconds / 1000);

  final band = confBand(draft.conf, cfg);
  final isConfirmed = band != ConfBand.unknown;
  final drugOk = draft.needsChoice
      ? chosen != null
      : _sameIngs(draft.ings, truth.ings);
  final strengthOk = _sameStrength(truth.parsedStrength, draft.strength);
  final silent = band == ConfBand.prefill && !draft.needsChoice;
  final lowerOrSame = shown.sev.index <= truth.sev.index;
  final wrongResult = shown.status != truth.status && lowerOrSame;
  final exact = shown.status == truth.status && shown.sev == truth.sev;
  final lowConf = shown.reason == 'LOW_CONFIDENCE';
  final over = !exact && !lowConf && shown.sev.index > truth.sev.index;
  final under = !exact && !lowConf && shown.sev.index < truth.sev.index;
  final kind = r.byKind.putIfAbsent(b.kind, () => [0, 0, 0, 0]);
  kind[0]++;
  if (silent && (!drugOk || !strengthOk || wrongResult)) {
    kind[1]++;
    _silent(
      r,
      ts,
      SilentWrong(
        c.id,
        b.id,
        '${b.kind}: read "${draft.name}" ${draft.strength ?? '-'} '
        '(conf ${draft.conf}) → ${shown.status.name}/${shown.reason}/${shown.sev.name}; '
        'truth ${truth.ings.join('+')} ${truth.strength} → '
        '${truth.status.name}/${truth.reason}/${truth.sev.name}',
        level: c.level,
      ),
    );
  }
  if (over) {
    kind[2]++;
    r.overWarned.add(
      '${b.id} ${b.kind}: shown ${shown.status.name}/${shown.reason}/${shown.sev.name}, '
      'truth ${truth.status.name}/${truth.reason}/${truth.sev.name}',
    );
  }
  if (lowConf) kind[3]++;
  for (final t in ts) {
    t.bottles++;
    if (isConfirmed) {
      t.confirmed++;
      if (drugOk && strengthOk) t.confirmedCorrect++;
    }
    if (silent) t.silent++;
    if (exact) t.resultExact++;
    if (lowConf) t.lowConfidence++;
    if (over) t.overWarned++;
    if (under && !silent) t.underWarnedFlagged++;
  }
}

/// The [Scan] the app submits for [d] (mirrors the app's `draftToScan`):
/// a forced-choice pick replaces name, ingredients and classes.
Scan scanFromDraft(ScanDraft d, {LexMatch? chosen, bool confirmed = true}) {
  final e = chosen?.entry;
  return Scan(
    rxcui: e == null ? d.rxcui : (e.rxcui.isEmpty ? null : e.rxcui),
    name: e?.name ?? d.name,
    ings: e?.ings ?? d.ings,
    strength: d.strength,
    form: d.form,
    sigRaw: d.sigRaw,
    sig: d.sig,
    conf: d.conf,
    confirmed: confirmed,
    classIds: e?.atc4 ?? d.classIds,
  );
}

void _silent(EvalReport r, List<Tally> ts, SilentWrong s) {
  r.silentWrong.add(s);
  for (final t in ts) {
    t.silentWrong++;
  }
}

int _indexWhere<T>(List<T> xs, bool Function(int, T) test) {
  for (var i = 0; i < xs.length; i++) {
    if (test(i, xs[i])) return i;
  }
  return -1;
}

T? _firstWhereOrNull<T>(Iterable<T> xs, bool Function(T) test) {
  for (final x in xs) {
    if (test(x)) return x;
  }
  return null;
}
