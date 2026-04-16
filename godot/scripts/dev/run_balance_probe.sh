#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
LOG_DIR="${TMPDIR:-/tmp}"
SANDBOX_HOME="${TMPDIR:-/tmp}/schlamassel-godot-home"

mkdir -p "$SANDBOX_HOME"

if command -v godot4 >/dev/null 2>&1; then
  GODOT_BIN="godot4"
elif command -v godot >/dev/null 2>&1; then
  GODOT_BIN="godot"
else
  echo "Fehler: Weder 'godot4' noch 'godot' im PATH gefunden." >&2
  exit 127
fi

if [ -d "$LOG_DIR" ]; then
  LOG_FILE="$(TMPDIR="$LOG_DIR" mktemp -t schlamassel-balance-probe.XXXXXX.log)"
else
  LOG_FILE="$(mktemp -t schlamassel-balance-probe.XXXXXX.log)"
fi
HOME="$SANDBOX_HOME" "${GODOT_BIN}" --headless --path "${PROJECT_ROOT}" --log-file "${LOG_FILE}" -s res://scripts/dev/balance_probe.gd -- "$@"
