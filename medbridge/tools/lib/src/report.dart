import 'package:med_tools/src/evaluate.dart';

/// One A12 gate and whether it passed. `pass == null` means not measurable
/// here (printed as n/a with the reason).
typedef Gate = ({String name, String value, String target, bool? pass});

/// Core-only time budget: the A12 barcode budget (2 s) covers camera + OCR
/// + parse + reconcile; on a computer only the last two are measured.
const double coreBudgetMs = 2000;

/// The A12 technical gates for [r].
List<Gate> gates(EvalReport r) {
  final a = r.all;
  final p95 = percentile(r.bottleMs, 0.95);
  return [
    (
      name: 'Drug + strength accuracy on confirmed scans',
      value: '${_pct(a.accuracy)} (${a.confirmedCorrect}/${a.confirmed})',
      target: '≥ 95%',
      pass: a.accuracy >= 0.95,
    ),
    (
      name: 'Silent-wrong',
      value: '${a.silentWrong}',
      target: '= 0',
      pass: a.silentWrong == 0,
    ),
    (
      name: 'AVS item-level F1',
      value: '${a.f1.toStringAsFixed(3)} (tp ${a.tp}, fp ${a.fp}, fn ${a.fn})',
      target: '≥ 0.90',
      pass: a.f1 >= 0.90,
    ),
    (
      name: 'Scan-to-result, parse + reconcile (p95)',
      value: '${p95.toStringAsFixed(1)} ms',
      target: '< 2 s (barcode) / < 8 s (OCR), core part',
      pass: p95 < coreBudgetMs,
    ),
    (
      name: 'Scan-to-result, camera + OCR',
      value: 'n/a',
      target: 'needs a phone (B7 device build)',
      pass: null,
    ),
    (
      name: 'SUS',
      value: 'n/a',
      target: '≥ 70 with ≥5 adults 65+ (usability session, B12)',
      pass: null,
    ),
  ];
}

/// Whether every measurable gate passed.
bool allGatesPass(EvalReport r) => gates(r).every((g) => g.pass ?? true);

/// The printed report.
String formatReport(EvalReport r, {required String source, int maxList = 40}) {
  final a = r.all;
  final b = StringBuffer()
    ..writeln('MedBridge eval (A12 technical metrics)')
    ..writeln('  set:   $source')
    ..writeln(
      '  rules: ${r.ruleVersion}   confFloor ${r.config.confFloor}   '
      'confHigh ${r.config.confHigh}',
    )
    ..writeln(
      '  ${a.avsDocs} AVS documents, ${a.tp + a.fn} true items; '
      '${a.bottles} bottles',
    )
    ..writeln()
    ..writeln('Gates');
  for (final g in gates(r)) {
    final mark = switch (g.pass) {
      true => 'PASS',
      false => 'FAIL',
      null => 'n/a ',
    };
    b.writeln('  [$mark] ${g.name}: ${g.value}   (target ${g.target})');
  }
  b
    ..writeln()
    ..writeln('Bottles')
    ..writeln(
      '  confirmed (reach confirm screen): ${_pct(a.confirmed / _n(a.bottles))}'
      '   silent (pre-filled, no prompt): ${_pct(a.silent / _n(a.bottles))}',
    )
    ..writeln(
      '  exact result: ${_pct(a.resultExact / _n(a.bottles))}'
      '   Unknown/LOW_CONFIDENCE: ${a.lowConfidence}'
      '   over-warned: ${a.overWarned}'
      '   under-warned but flagged: ${a.underWarnedFlagged}',
    )
    ..writeln(
      '  AVS allergy terms found: ${a.allergyFound}/${a.allergyTruth}'
      '   AVS parse p95: ${percentile(r.avsMs, 0.95).toStringAsFixed(1)} ms',
    )
    ..writeln()
    ..writeln('By noise level')
    ..writeln(
      '  level    bottles  confirmed  accuracy  lowConf  overWarn  '
      'silentWrong  avsF1',
    );
  for (final name in ['clean', 'light', 'medium', 'heavy', 'real']) {
    final t = r.byLevel[name];
    if (t == null) continue;
    b.writeln(
      '  ${name.padRight(8)} ${'${t.bottles}'.padLeft(7)}  '
      '${_pct(t.confirmed / _n(t.bottles)).padLeft(9)}  '
      '${_pct(t.accuracy).padLeft(8)}  ${'${t.lowConfidence}'.padLeft(7)}  '
      '${'${t.overWarned}'.padLeft(8)}  ${'${t.silentWrong}'.padLeft(11)}  '
      '${t.f1.toStringAsFixed(3)}',
    );
  }
  b
    ..writeln()
    ..writeln(
      'By bottle scenario: bottles / silent-wrong / over-warned / lowConf',
    );
  for (final e
      in (r.byKind.entries.toList()..sort((x, y) => x.key.compareTo(y.key)))) {
    b.writeln('  ${e.key.padRight(18)} ${e.value.join(' / ')}');
  }
  if (r.silentWrong.isNotEmpty) {
    b
      ..writeln()
      ..writeln('Silent-wrong cases (${r.silentWrong.length})');
    for (final s in r.silentWrong.take(maxList)) {
      b.writeln('  $s');
    }
    if (r.silentWrong.length > maxList) {
      b.writeln('  … ${r.silentWrong.length - maxList} more (use --list-all)');
    }
  }
  if (r.overWarned.isNotEmpty) {
    b
      ..writeln()
      ..writeln(
        'Over-warned samples (safe direction, ${r.overWarned.length} total)',
      );
    for (final s in r.overWarned.take(10)) {
      b.writeln('  $s');
    }
  }
  return b.toString();
}

/// The [q] quantile of [xs] (nearest rank), 0 for an empty list.
double percentile(List<double> xs, double q) {
  if (xs.isEmpty) return 0;
  final s = [...xs]..sort();
  final i = (q * s.length).ceil() - 1;
  return s[i.clamp(0, s.length - 1)];
}

String _pct(double x) => '${(x * 100).toStringAsFixed(1)}%';

int _n(int x) => x == 0 ? 1 : x;
