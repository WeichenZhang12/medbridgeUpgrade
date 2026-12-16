/// Runs the shipped parsers over an eval set and prints the A12 technical
/// metrics (B9). Exit code 1 if silent-wrong > 0 or any measurable gate
/// fails, so CI (B10) can use it as a gate.
///
///     dart run tools/bin/eval.dart [--in PATH] [--list-all]
///
/// Reads `tools/out/eval_set.json` by default (from `synth_avs`), or any
/// `medbridge-eval/1` file, e.g. a real-photo OCR export.
library;

import 'dart:convert';
import 'dart:io';

import 'package:med_core/med_core.dart';
import 'package:med_tools/med_tools.dart';
import 'package:med_tools/src/cli.dart';

Future<void> main(List<String> argv) async {
  final CliArgs args;
  try {
    args = CliArgs(argv, options: {'in'}, flags: {'list-all'});
  } on FormatException catch (e) {
    stderr.writeln('${e.message}\nUsage: eval [--in PATH] [--list-all]');
    exitCode = 64;
    return;
  }
  final path = args['in'] ?? await defaultSetPath();
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln(
      'No eval set at $path. Generate one first:\n'
      '  dart run tools/bin/synth_avs.dart',
    );
    exitCode = 66;
    return;
  }
  final set = EvalSet.fromJson(
    (jsonDecode(await file.readAsString()) as Map).cast<String, Object?>(),
  );
  final lx = await loadShippedLexicon();
  final report = evaluate(
    set,
    EvalContext(
      lexicon: lx,
      classes: ClassIndex(lx),
      rules: ShippedRules.ruleSet,
      sigRules: ShippedRules.sigRules,
      avsRules: ShippedRules.avsRules,
    ),
  );
  stdout.write(
    formatReport(
      report,
      source: set.source,
      maxList: args.flag('list-all') ? 1 << 30 : 40,
    ),
  );
  final ok = allGatesPass(report);
  stdout.writeln(
    ok ? '\nAll measurable A12 gates pass.' : '\nA12 gate(s) FAILED.',
  );
  exitCode = ok ? 0 : 1;
}
