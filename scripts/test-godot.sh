#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"${REPO_ROOT}/godot/scripts/dev/run_harness.sh"
"${REPO_ROOT}/godot/scripts/dev/run_ui_e2e.sh"
