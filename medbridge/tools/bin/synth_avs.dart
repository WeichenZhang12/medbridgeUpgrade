/// Generates the seeded synthetic eval set (B9, layer 1: text level).
///
///     dart run tools/bin/synth_avs.dart [--seed N] [--cases N] [--bottles N] [--out PATH]
///
/// Writes `tools/out/eval_set.json` by default. Synthetic data only.
library;

import 'dart:convert';
import 'dart:io';

import 'package:med_core/med_core.dart';
import 'package:med_tools/med_tools.dart';
import 'package:med_tools/src/cli.dart';

Future<void> main(List<String> argv) async {
  final CliArgs args;
  try {
    args = CliArgs(argv, options: {'seed', 'cases', 'bottles', 'out'});
  } on FormatException catch (e) {
    stderr.writeln(
      '${e.message}\nUsage: synth_avs [--seed N] [--cases N] [--bottles N] [--out PATH]',
    );
    exitCode = 64;
    return;
  }
  final options = SynthOptions(
    seed: args.intOr('seed', defaultSeed),
    cases: args.intOr('cases', 200),
    bottlesPerCase: args.intOr('bottles', 10),
  );
  final lx = await loadShippedLexicon();
  final set = synthesize(
    options,
    SynthContext(
      classes: ClassIndex(lx),
      rules: ShippedRules.ruleSet,
      sigRules: ShippedRules.sigRules,
      avsRules: ShippedRules.avsRules,
    ),
  );
  final out = File(args['out'] ?? await defaultSetPath());
  await out.parent.create(recursive: true);
  await out.writeAsString(
    const JsonEncoder.withIndent(' ').convert(set.toJson()),
  );
  final bottles = set.cases.fold<int>(0, (n, c) => n + c.bottles.length);
  stdout.writeln(
    'Wrote ${set.cases.length} AVS documents and $bottles bottles '
    '(seed ${options.seed}) to ${out.path}',
  );
}
