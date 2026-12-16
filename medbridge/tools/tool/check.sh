#!/usr/bin/env bash
# CI gate for med_tools (B9): format → analyze → tests. Fails fast.
# The full A12 eval is a separate gate (slow, ~1 min):
#   dart run tools/bin/synth_avs.dart && dart run tools/bin/eval.dart
set -euo pipefail
cd "$(dirname "$0")/.."

dart format --set-exit-if-changed .
dart analyze --fatal-infos --fatal-warnings
dart test
