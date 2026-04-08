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

echo "Gui-Stack PNG-Snapshots (de/en) mit ${GODOT_BIN} …"
"${GODOT_BIN}" --path "${PROJECT_ROOT}" res://scripts/dev/gui_stack_visual_snapshots_runner.tscn
OUT="${PROJECT_ROOT}/gui_stack_snapshots"
echo "Ausgabe: ${OUT}/"
