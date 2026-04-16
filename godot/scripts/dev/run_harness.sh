#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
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

ensure_audio_import_metadata() {
  local marker="$PROJECT_ROOT/assets_audio/sfx/race/sfx_trait_moisture_feeder_01.wav.import"
  if [ -f "$marker" ]; then
    return 0
  fi
  echo "[harness] Audio-.import fehlt — Importlauf (~3s)…"
  local import_log
  import_log="$(mktemp -t schlamassel-harness-import.XXXXXX.log)"
  HOME="$SANDBOX_HOME" "$GODOT_BIN" --headless --path "$PROJECT_ROOT" --log-file "$import_log" --editor --quit-after 120
}

echo "Starte SchlamAssel Test-Harness mit ${GODOT_BIN} ..."
LOG_FILE="$(mktemp -t schlamassel-harness-log.XXXXXX.log)"
ensure_audio_import_metadata
HOME="$SANDBOX_HOME" "${GODOT_BIN}" --headless --path "${PROJECT_ROOT}" --log-file "${LOG_FILE}" -s res://scripts/dev/test_harness.gd
