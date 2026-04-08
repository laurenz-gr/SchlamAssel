#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-all}"
GODOT_BIN="${GODOT_BIN:-godot4}"
PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

## Ohne *.wav.import lädt ResourceLoader im Headless keine AudioStreams (frische Klone).
ensure_audio_import_metadata() {
  local marker="$PROJECT_ROOT/assets_audio/music/music_title_loop_a.wav.import"
  if [ -f "$marker" ]; then
    return 0
  fi
  echo "[tests] Audio-.import fehlt — Editor-Importlauf (~3s)…"
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" --editor --quit-after 120
}

run_gut() {
  if [ ! -f "$PROJECT_ROOT/addons/gut/gut_cmdln.gd" ]; then
    echo "[gut] addons/gut fehlt. Bitte ueber Godot AssetLib oder Submodule installieren."
    return 0
  fi
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" \
    -s res://addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json
}

run_smoke() {
  ensure_audio_import_metadata
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://scripts/dev/load_main_ui_check.gd
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://scripts/dev/ui_scene_smoke_check.gd
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://scripts/dev/localization_utf8_guard.gd
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://scripts/dev/localization_layout_check.gd
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://scripts/dev/test_harness.gd
}

run_validate() {
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://tests/data_validation/validate_resources.gd
  "$GODOT_BIN" --headless --path "$PROJECT_ROOT" -s res://tests/data_validation/validate_localization.gd
}

case "$MODE" in
  gut)
    run_gut
    ;;
  smoke)
    run_smoke
    ;;
  validate)
    run_validate
    ;;
  all)
    run_gut
    run_validate
    run_smoke
    ;;
  *)
    echo "Usage: $0 [gut|validate|smoke|all]"
    exit 2
    ;;
esac

echo "Tests completed: $MODE"
