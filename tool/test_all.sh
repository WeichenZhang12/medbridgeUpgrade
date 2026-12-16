#!/usr/bin/env bash
# Runs every test suite and analyzer in the repo. Exits non-zero on the
# first failure. Usage: tool/test_all.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
M="$ROOT/medbridge"
export PATH="$PATH:$HOME/.pub-cache/bin:$HOME/flutter/bin"

step() { printf '\n▶ %s\n' "$1"; }

(cd "$M" && flutter pub get >/dev/null)
# Local dev/test secrets (git-ignored); created once if missing.
"$M/medbridge_server/tool/gen_passwords.sh" >/dev/null

step "med_core: format, analyze, 1,489 rule/parser tests"
(cd "$M/packages/med_core" && ./tool/check.sh | tail -1)

step "B9 tools: format, analyze, tests"
(cd "$M/tools" && ./tool/check.sh | tail -1)

step "med_ui: analyze + design-system tests"
(cd "$M/packages/med_ui" && flutter analyze --fatal-infos && flutter test | tail -1)

step "server: analyze + B10 end-to-end tests (embedded Postgres)"
(cd "$M/medbridge_server" && dart analyze --fatal-infos && dart test | tail -1)

step "browser demo server: analyze + parity tests"
(cd "$M/packages/med_demo_server" && dart analyze --fatal-infos && dart test | tail -1)

step "patient app: analyze + smoke tests"
(cd "$M/medbridge_flutter" && flutter analyze --fatal-infos && flutter test | tail -1)

step "dashboard: analyze + tests"
(cd "$M/medbridge_dashboard" && flutter analyze --fatal-infos && flutter test | tail -1)

printf '\n✅ All suites green.\n'
