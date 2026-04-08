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

echo "PNG-Snapshots (de/en) mit ${GODOT_BIN} …"
echo "Hinweis: Ohne echtes Rendering (ohne --headless) sind SubViewport-Textures leer; Fenster schließt sich nach Export."
"${GODOT_BIN}" --path "${PROJECT_ROOT}" res://scripts/dev/localization_visual_snapshots_runner.tscn
OUT="${PROJECT_ROOT}/localization_snapshots"
echo "Ausgabe: ${OUT}/"
