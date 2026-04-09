#!/usr/bin/env python3
"""Importiert echte WAV-Audios aus incoming_real_audio/ auf Manifest-Targets.

Workflow:
1) QA vorher (production scope)
2) Import mit Mapping-Regeln
3) QA nachher
4) Diff-Report (JSON + Markdown)
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
INCOMING_DEFAULT = REPO / "incoming_real_audio"
RUNTIME_MANIFEST = REPO / "data" / "audio_manifest.json"
PROD_MANIFEST = REPO / "data" / "audio_production_manifest_v2.json"

QA_SCRIPT = REPO / "scripts" / "audio_quality_report.py"
QA_BEFORE_JSON = REPO / "data" / "audio_quality_report_before.json"
QA_BEFORE_MD = REPO / "data" / "audio_quality_report_before.md"
QA_AFTER_JSON = REPO / "data" / "audio_quality_report_after.json"
QA_AFTER_MD = REPO / "data" / "audio_quality_report_after.md"
DIFF_JSON = REPO / "data" / "audio_quality_diff_report.json"
DIFF_MD = REPO / "data" / "audio_quality_diff_report.md"
IMPORT_LOG = REPO / "data" / "audio_import_report.json"

CAT_DIR = {
    "music": "music",
    "stings": "stings",
    "sfx_ui": "sfx/ui",
    "sfx_race": "sfx/race",
    "sfx_ambience": "sfx/ambience",
}


@dataclass
class Target:
    id: str
    filename: str
    path: Path


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _run_qa(json_out: Path, md_out: Path, scope: str = "production") -> None:
    subprocess.run(
        [
            "python3",
            str(QA_SCRIPT),
            "--scope",
            scope,
            "--json-out",
            str(json_out),
            "--md-out",
            str(md_out),
        ],
        cwd=REPO,
        check=True,
    )


def _build_targets(runtime_manifest: dict, target_ids: set[str]) -> tuple[dict[str, Target], dict[str, Target]]:
    by_filename: dict[str, Target] = {}
    by_asset_id_primary: dict[str, Target] = {}

    for asset in runtime_manifest.get("assets", []):
        aid = str(asset.get("id", "")).strip()
        if not aid or aid not in target_ids:
            continue
        cat = str(asset.get("category", "")).strip()
        sub = CAT_DIR.get(cat)
        if sub is None:
            continue

        filenames = [str(asset.get("filename", "")).strip()] + [str(v).strip() for v in (asset.get("variations") or [])]
        primary_done = False
        for fn in filenames:
            if not fn or not fn.lower().endswith(".wav"):
                continue
            target = Target(id=aid, filename=fn, path=REPO / "godot" / "assets_audio" / sub / fn)
            by_filename[fn] = target
            if not primary_done:
                by_asset_id_primary[aid] = target
                primary_done = True
    return by_filename, by_asset_id_primary


def _target_ids_from_production_manifest(path: Path) -> set[str]:
    if not path.exists():
        return set()
    data = _load_json(path)
    ids: set[str] = set()
    for row in data.get("assets", []):
        if not isinstance(row, dict):
            continue
        rid = str(row.get("id", "")).strip()
        if rid:
            ids.add(rid)
    return ids


def _collect_incoming_wavs(incoming: Path) -> list[Path]:
    if not incoming.exists():
        return []
    return sorted(p for p in incoming.rglob("*") if p.is_file() and p.suffix.lower() == ".wav")


def _resolve_target(
    src: Path,
    by_filename: dict[str, Target],
    by_asset_id_primary: dict[str, Target],
    incoming_root: Path,
) -> tuple[Target | None, str]:
    # Regel 1: exakter Dateiname aus Manifest
    target = by_filename.get(src.name)
    if target is not None:
        return target, "filename_exact"

    # Regel 2: Datei heißt exakt wie Asset-ID + .wav -> auf primary filename
    stem = src.stem
    target = by_asset_id_primary.get(stem)
    if target is not None:
        return target, "asset_id_primary"

    # Regel 3: incoming/<asset_id>/<irgendeine.wav> -> wenn Ordnername Asset-ID
    try:
        rel = src.relative_to(incoming_root)
        parts = rel.parts
        if len(parts) >= 2:
            aid = parts[0]
            target = by_asset_id_primary.get(aid)
            if target is not None:
                # Wenn Dateiname zu einer Variation passt, die nehmen wir.
                by_name = by_filename.get(src.name)
                if by_name is not None and by_name.id == aid:
                    return by_name, "asset_folder_filename"
                return target, "asset_folder_primary"
    except ValueError:
        pass

    return None, "unmapped"


def _load_results_by_key(path: Path) -> dict[str, dict]:
    data = _load_json(path)
    by_key: dict[str, dict] = {}
    for row in data.get("results", []):
        key = f"{row.get('id','')}::{row.get('filename','')}"
        by_key[key] = row
    return by_key


def _metric_delta(before: dict | None, after: dict | None, key: str) -> float | None:
    if before is None or after is None:
        return None
    b = before.get("metrics") or {}
    a = after.get("metrics") or {}
    bv = b.get(key)
    av = a.get(key)
    if not isinstance(bv, (int, float)) or not isinstance(av, (int, float)):
        return None
    return av - bv


def _flags_count(row: dict | None, sev: str) -> int:
    if row is None:
        return 0
    return sum(1 for f in row.get("flags", []) if f.get("severity") == sev)


def _write_diff_report(before_path: Path, after_path: Path, imported_keys: set[str]) -> None:
    before = _load_results_by_key(before_path)
    after = _load_results_by_key(after_path)

    rows: list[dict] = []
    for key in sorted(imported_keys):
        b = before.get(key)
        a = after.get(key)
        if a is None:
            continue
        row = {
            "key": key,
            "id": a.get("id"),
            "filename": a.get("filename"),
            "errors_before": _flags_count(b, "error"),
            "errors_after": _flags_count(a, "error"),
            "warnings_before": _flags_count(b, "warn"),
            "warnings_after": _flags_count(a, "warn"),
            "peak_dbfs_delta": _metric_delta(b, a, "peak_dbfs"),
            "rms_dbfs_delta": _metric_delta(b, a, "rms_dbfs"),
            "lufs_estimate_delta": _metric_delta(b, a, "lufs_estimate"),
        }
        rows.append(row)

    summary = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "imported_entries": len(rows),
        "total_error_delta": sum(r["errors_after"] - r["errors_before"] for r in rows),
        "total_warning_delta": sum(r["warnings_after"] - r["warnings_before"] for r in rows),
    }

    payload = {"summary": summary, "rows": rows}
    DIFF_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    md: list[str] = []
    md.append("# Audio Quality Diff Report")
    md.append("")
    md.append(f"- Imported entries: `{summary['imported_entries']}`")
    md.append(f"- Error delta: `{summary['total_error_delta']}`")
    md.append(f"- Warning delta: `{summary['total_warning_delta']}`")
    md.append("")
    md.append("## Rows")
    if not rows:
        md.append("- Keine importierten/vergleichbaren Einträge.")
    else:
        for r in rows:
            md.append(
                "- `{id}` / `{fn}`: err `{eb}->{ea}`, warn `{wb}->{wa}`, peakΔ `{pd}`, rmsΔ `{rd}`, lufsΔ `{ld}`".format(
                    id=r["id"],
                    fn=r["filename"],
                    eb=r["errors_before"],
                    ea=r["errors_after"],
                    wb=r["warnings_before"],
                    wa=r["warnings_after"],
                    pd=(f"{r['peak_dbfs_delta']:+.3f}" if isinstance(r["peak_dbfs_delta"], (int, float)) else "n/a"),
                    rd=(f"{r['rms_dbfs_delta']:+.3f}" if isinstance(r["rms_dbfs_delta"], (int, float)) else "n/a"),
                    ld=(f"{r['lufs_estimate_delta']:+.3f}" if isinstance(r["lufs_estimate_delta"], (int, float)) else "n/a"),
                )
            )
    DIFF_MD.write_text("\n".join(md) + "\n", encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description="Import real audio from incoming folder and generate QA diff report.")
    parser.add_argument("--incoming", type=Path, default=INCOMING_DEFAULT)
    parser.add_argument("--scope", choices=["production", "all"], default="production")
    args = parser.parse_args()

    runtime_manifest = _load_json(RUNTIME_MANIFEST)
    if args.scope == "production":
        target_ids = _target_ids_from_production_manifest(PROD_MANIFEST)
    else:
        target_ids = {str(a.get("id", "")).strip() for a in runtime_manifest.get("assets", []) if isinstance(a, dict)}

    by_filename, by_asset_id_primary = _build_targets(runtime_manifest, target_ids)
    incoming_files = _collect_incoming_wavs(args.incoming)

    _run_qa(QA_BEFORE_JSON, QA_BEFORE_MD, scope=args.scope)

    imported: list[dict] = []
    skipped: list[dict] = []
    imported_keys: set[str] = set()

    for src in incoming_files:
        target, reason = _resolve_target(src, by_filename, by_asset_id_primary, args.incoming)
        if target is None:
            skipped.append({"source": str(src.relative_to(REPO)), "reason": reason})
            continue
        target.path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, target.path)
        imported.append(
            {
                "source": str(src.relative_to(REPO)),
                "target": str(target.path.relative_to(REPO)),
                "id": target.id,
                "filename": target.filename,
                "mapping": reason,
            }
        )
        imported_keys.add(f"{target.id}::{target.filename}")

    _run_qa(QA_AFTER_JSON, QA_AFTER_MD, scope=args.scope)
    _write_diff_report(QA_BEFORE_JSON, QA_AFTER_JSON, imported_keys)

    import_summary = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "scope": args.scope,
        "incoming_root": str(args.incoming.relative_to(REPO)) if args.incoming.exists() else str(args.incoming),
        "incoming_wavs": len(incoming_files),
        "imported": len(imported),
        "skipped": len(skipped),
        "reports": {
            "qa_before_json": str(QA_BEFORE_JSON.relative_to(REPO)),
            "qa_after_json": str(QA_AFTER_JSON.relative_to(REPO)),
            "diff_json": str(DIFF_JSON.relative_to(REPO)),
            "diff_md": str(DIFF_MD.relative_to(REPO)),
        },
        "imported_files": imported,
        "skipped_files": skipped,
    }
    IMPORT_LOG.write_text(json.dumps(import_summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(
        "import_real_audio_batch: incoming={inc} imported={imp} skipped={skp} diff={diff}".format(
            inc=len(incoming_files),
            imp=len(imported),
            skp=len(skipped),
            diff=DIFF_MD,
        )
    )


if __name__ == "__main__":
    main()
