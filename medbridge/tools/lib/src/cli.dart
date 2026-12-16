import 'dart:io';
import 'dart:isolate';

/// Default eval set path: `tools/out/eval_set.json`, found through the
/// package config so the CLIs work from any directory.
Future<String> defaultSetPath() async {
  final lib = await Isolate.resolvePackageUri(
    Uri.parse('package:med_tools/med_tools.dart'),
  );
  if (lib == null) throw StateError('package:med_tools not resolvable');
  return File.fromUri(lib.resolve('../out/eval_set.json')).path;
}

/// Minimal `--name value` / `--flag` parsing (no extra dependency).
final class CliArgs {
  /// Parses [args]; throws [FormatException] on anything unknown.
  CliArgs(
    List<String> args, {
    required Set<String> options,
    Set<String> flags = const {},
  }) {
    for (var i = 0; i < args.length; i++) {
      final a = args[i];
      if (!a.startsWith('--')) throw FormatException('Unexpected argument: $a');
      final name = a.substring(2);
      if (flags.contains(name)) {
        _flags.add(name);
      } else if (options.contains(name) && i + 1 < args.length) {
        _values[name] = args[++i];
      } else {
        throw FormatException('Unknown or incomplete option: $a');
      }
    }
  }

  final Map<String, String> _values = {};
  final Set<String> _flags = {};

  /// The value of `--name`, if given.
  String? operator [](String name) => _values[name];

  /// `--name` as an int, or [fallback].
  int intOr(String name, int fallback) {
    final v = _values[name];
    if (v == null) return fallback;
    return int.tryParse(v) ??
        (throw FormatException('--$name needs a number: $v'));
  }

  /// Whether `--name` was given.
  bool flag(String name) => _flags.contains(name);
}
