#!/usr/bin/env python3
"""Derives per-asset mix gains from audio QA report and writes them to audio_manifest."""
from __future__ import annotations

import json
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
MANIFEST_PATH = REPO / "data" / "audio_manifest.json"
QA_REPORT_PATH = REPO / "data" / "audio_quality_report.json"

TARGET_RMS_DBFS = {
    "music": -21.5,
    "stings": -14.5,
    "sfx_ui": -19.0,
    "sfx_race": -18.5,
    "sfx_ambience": -23.0,
}

CATEGORY_GAIN_LIMITS_DB = {
    "music": (-6.0, 6.0),
    "stings": (-8.0, 4.5),
    "sfx_ui": (-10.0, 3.0),
    "sfx_race": (-9.0, 4.0),
    "sfx_ambience": (-11.0, 2.0),
}


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _clamp(v: float, lo: float, hi: float) -> float:
    return lo if v < lo else hi if v > hi else v


def _id_mix_offset_db(asset_id: str) -> float:
    # Batch-1 defaults (without manual playtest notes):
    # - slight emphasis for specials/events/results
    # - keep ambience subtler
    if asset_id.startswith("music_special_"):
        return 1.5
    if asset_id.startswith("sting_special_") or asset_id.startswith("sting_event_"):
        return 1.0
    if asset_id.startswith("sfx_special_"):
        return 0.8
    if asset_id.startswith("sfx_event_"):
        return 0.5
    if asset_id.startswith("sfx_trackmod_"):
        return -0.8
    if asset_id.startswith("sfx_trait_"):
        return -0.3
    if asset_id.startswith("sfx_relic_"):
        return 0.7
    if asset_id.startswith("sfx_bet_"):
        return 1.0
    return 0.0


def main() -> None:
    manifest = _load_json(MANIFEST_PATH)
    report = _load_json(QA_REPORT_PATH)

    metrics_by_key: dict[str, dict] = {}
    for row in report.get("results", []):
        if not isinstance(row, dict):
            continue
        key = f"{row.get('id','')}::{row.get('filename','')}"
        metrics_by_key[key] = row

    changed = 0
    touched = 0
    for asset in manifest.get("assets", []):
        if not isinstance(asset, dict):
            continue
        aid = str(asset.get("id", "")).strip()
        fn = str(asset.get("filename", "")).strip()
        if not aid or not fn:
            continue
        category = str(asset.get("category", "")).strip()
        target_rms = TARGET_RMS_DBFS.get(category)
        if target_rms is None:
            continue
        key = f"{aid}::{fn}"
        cat_lo, cat_hi = CATEGORY_GAIN_LIMITS_DB.get(category, (-18.0, 12.0))
        row = metrics_by_key.get(key)
        mix_gain: float
        if row:
            metrics = row.get("metrics") or {}
            rms = metrics.get("rms_dbfs")
            if isinstance(rms, (int, float)):
                raw_gain = float(target_rms) - float(rms) + _id_mix_offset_db(aid)
                mix_gain = round(_clamp(raw_gain, cat_lo, cat_hi), 2)
            else:
                old_fallback = float(asset.get("mix_gain_db", 0.0))
                mix_gain = round(_clamp(old_fallback, cat_lo, cat_hi), 2)
        else:
            old_fallback = float(asset.get("mix_gain_db", 0.0))
            mix_gain = round(_clamp(old_fallback, cat_lo, cat_hi), 2)
        old = float(asset.get("mix_gain_db", 0.0))
        if abs(old - mix_gain) > 0.01:
            asset["mix_gain_db"] = mix_gain
            changed += 1
        touched += 1

        # Stings should briefly duck music unless overridden.
        is_loop = bool(asset.get("loop", False)) or str(asset.get("type", "")) == "loop"
        if category == "stings" and not is_loop:
            # Make result/event readability more reliable by default.
            if int(asset.get("duck_ms", 0)) != 800:
                asset["duck_ms"] = 800
                changed += 1
            if abs(float(asset.get("duck_music_db", 0.0)) - (-5.5)) > 0.01:
                asset["duck_music_db"] = -5.5
                changed += 1

    MANIFEST_PATH.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"tune_audio_mix_from_report: touched={touched} changed={changed}")


if __name__ == "__main__":
    main()
