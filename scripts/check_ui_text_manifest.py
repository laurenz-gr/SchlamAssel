#!/usr/bin/env python3
"""
Prüft Konsistenz von data/ui_text_manifest.json mit godot/localization/en.po (UI_*-Keys).

- Jede UI_*-msgid in en.po muss in text_keys stehen.
- text_keys_pending_po muss exakt den Keys entsprechen, die in text_keys sind, aber nicht in en.po.
- Beendet mit Exitcode 1 bei Abweichungen.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

MSGID_UI = re.compile(r'^msgid "(UI_[A-Z0-9_]+)"\s*$')


def extract_ui_msgids(po_path: Path) -> set[str]:
    keys: set[str] = set()
    text = po_path.read_text(encoding="utf-8")
    for line in text.splitlines():
        m = MSGID_UI.match(line)
        if m:
            keys.add(m.group(1))
    return keys


def load_manifest(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--repo-root",
        type=Path,
        default=None,
        help="Repository-Root (Standard: Elternverzeichnis von scripts/)",
    )
    args = parser.parse_args()
    repo = args.repo_root.resolve() if args.repo_root else Path(__file__).resolve().parent.parent

    manifest_path = repo / "data" / "ui_text_manifest.json"
    if not manifest_path.is_file():
        print(f"FEHLT: {manifest_path}", file=sys.stderr)
        return 1

    data = load_manifest(manifest_path)
    po_rel = data.get("source_po")
    if not po_rel or not isinstance(po_rel, str):
        po_path = repo / "godot" / "localization" / "en.po"
    else:
        po_path = (repo / po_rel).resolve()
        if not po_path.is_file():
            print(f"FEHLT: {po_path} (source_po)", file=sys.stderr)
            return 1

    keys_po = extract_ui_msgids(po_path)
    keys_manifest = set(data.get("text_keys") or [])
    pending = set(data.get("text_keys_pending_po") or [])

    errors: list[str] = []

    missing_in_manifest = sorted(keys_po - keys_manifest)
    if missing_in_manifest:
        errors.append(
            "Keys in en.po, aber nicht in manifest.text_keys:\n  "
            + "\n  ".join(missing_in_manifest)
        )

    extra_in_manifest = sorted(keys_manifest - keys_po - pending)
    if extra_in_manifest:
        errors.append(
            "Keys in text_keys, weder in en.po noch in text_keys_pending_po:\n  "
            + "\n  ".join(extra_in_manifest)
        )

    expected_pending = keys_manifest - keys_po
    stale_pending = sorted(pending - expected_pending)
    if stale_pending:
        errors.append(
            "text_keys_pending_po enthält Keys, die nicht (manifest − en.po) sind:\n  "
            + "\n  ".join(stale_pending)
        )

    missing_pending = sorted(expected_pending - pending)
    if missing_pending:
        errors.append(
            "text_keys_pending_po fehlt für folgende Keys (in text_keys, nicht in en.po):\n  "
            + "\n  ".join(missing_pending)
        )

    if errors:
        print("ui_text_manifest: Abweichungen zu en.po\n", file=sys.stderr)
        for block in errors:
            print(block, file=sys.stderr)
            print(file=sys.stderr)
        return 1

    print(
        f"ui_text_manifest: OK — {len(keys_po)} UI-Keys in en.po, "
        f"{len(keys_manifest)} in text_keys, {len(pending)} pending."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
