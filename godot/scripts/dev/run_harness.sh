#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

if command -v godot4 >/dev/null 2>&1; then
  GODOT_BIN="godot4"
elif command -v godot >/dev/null 2>&1; then
  GODOT_BIN="godot"
else
  echo "Fehler: Weder 'godot4' noch 'godot' im PATH gefunden." >&2
  exit 127
fi

echo "Starte SchlamAssel Test-Harness mit ${GODOT_BIN} ..."
LOG_FILE="$(mktemp -t schlamassel-harness-log.XXXXXX.log)"
"${GODOT_BIN}" --headless --path "${PROJECT_ROOT}" --log-file "${LOG_FILE}" -s res://scripts/dev/test_harness.gd
