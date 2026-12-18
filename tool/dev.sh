#!/usr/bin/env bash
# Starts MedBridge locally or in a GitHub Codespace:
#   server (embedded Postgres, no Docker) + seed data + patient web app
#   + clinician dashboard.
# Usage: tool/dev.sh   → patient app http://localhost:8100
#                        dashboard   http://localhost:8200
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$PATH:$HOME/.pub-cache/bin:$HOME/flutter/bin"
SERVER="$ROOT/medbridge/medbridge_server"
APP="$ROOT/medbridge/medbridge_flutter"
DASH="$ROOT/medbridge/medbridge_dashboard"
PORTS="8080 8081 8082 8100 8200"

# Is this pid one of ours: the server (runs in $SERVER), the dashboard file
# server (serves $DASH/build/web) or the patient app (flutter run in $APP)?
is_ours() {
  local cwd cmd
  cwd="$(lsof -a -p "$1" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p')"
  cmd="$(ps -o command= -p "$1" 2>/dev/null || true)"
  [ "$cwd" = "$SERVER" ] || [ "$cwd" = "$APP" ] ||
    [[ "$cmd" == *"http.server 8200"* ]]
}

# Stops what an earlier run left listening on our ports (an orphaned server
# keeps 8080/8081 busy). Other programs on those ports are never touched.
# --quiet: used on exit, no messages.
stop_ours() {
  local port pid pids=""
  for port in $PORTS; do
    for pid in $(lsof -ti "tcp:$port" -sTCP:LISTEN 2>/dev/null || true); do
      if is_ours "$pid"; then
        [ "${1:-}" = "--quiet" ] || echo "Stopping a leftover MedBridge process on :$port (pid $pid)…"
        pids="$pids $pid"
      elif [ "${1:-}" != "--quiet" ]; then
        echo "⚠ Port $port is used by another program: $(ps -o command= -p "$pid" | cut -c1-80) (pid $pid)."
        echo "  Close it, or run: kill $pid"
        exit 1
      fi
    done
  done
  [ -z "$pids" ] && return 0
  kill $pids 2>/dev/null || true
  for _ in $(seq 1 20); do
    kill -0 $pids 2>/dev/null || return 0
    sleep 0.5
  done
  kill -9 $pids 2>/dev/null || true
}

stop_ours
# On any exit (Ctrl+C, q in flutter run, an error, closing the terminal),
# stop everything this run started, including the server's child process.
trap 'stop_ours --quiet' EXIT
trap 'exit 130' INT TERM HUP

"$SERVER/tool/gen_passwords.sh"
(cd "$ROOT/medbridge" && flutter pub get >/dev/null)

echo "Seeding synthetic data (idempotent)…"
(cd "$SERVER" && dart run bin/seed.dart --with-scans)

echo "Starting server on :8080…"
(cd "$SERVER" && exec dart run bin/main.dart --apply-migrations > "$ROOT/.server.log" 2>&1) &
for _ in $(seq 1 90); do curl -s -o /dev/null http://localhost:8080/ && break; sleep 2; done

API_URL="http://localhost:8080/"
if [ -n "${CODESPACE_NAME:-}" ]; then
  API_URL="https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/"
  # The browser app calls the API cross-origin, so the API port must be public.
  gh codespace ports visibility 8080:public -c "$CODESPACE_NAME" || \
    echo "⚠ Make port 8080 public in the Ports tab."
fi
echo "API: $API_URL   (server log: .server.log)"

echo "Building the clinician dashboard…"
(cd "$DASH" && flutter build web --dart-define=SERVER_URL="$API_URL" >/dev/null)
python3 -m http.server 8200 --bind 0.0.0.0 --directory "$DASH/build/web" >/dev/null 2>&1 &
echo "Dashboard: http://localhost:8200   (pharmacist@medbridge.test, code 123456)"
echo "Login: rdoe@medbridge.test  code 123456   — see README for all roles"

cd "$APP"
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8100 \
  --dart-define=SERVER_URL="$API_URL"
