#!/usr/bin/env python3
"""Objektive WAV-Audio-QA für SchlamAssel.

- liest data/audio_manifest.json
- prüft Existenz, Dauer, Peak/RMS (dBFS), LUFS-Schätzung (ungated Proxy)
- bewertet Loop-Seam für loop-Assets über Start/Ende-Fenster
- schreibt JSON + Markdown Report

Hinweis: Ohne ffmpeg/sox/numpy ist LUFS nur eine Näherung (RMS-basiert).
"""
from __future__ import annotations

import argparse
import json
import math
import struct
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable

REPO = Path(__file__).resolve().parent.parent
DEFAULT_MANIFEST = REPO / "data" / "audio_manifest.json"
DEFAULT_PROD_MANIFEST = REPO / "data" / "audio_production_manifest_v2.json"
DEFAULT_JSON_OUT = REPO / "data" / "audio_quality_report.json"
DEFAULT_MD_OUT = REPO / "data" / "audio_quality_report.md"
ASSET_ROOT = REPO / "godot" / "assets_audio"

CAT_DIR = {
    "music": "music",
    "stings": "stings",
    "sfx_ui": "sfx/ui",
    "sfx_race": "sfx/race",
    "sfx_ambience": "sfx/ambience",
}

EPS = 1e-12


@dataclass
class WavMetrics:
    sample_rate: int
    channels: int
    bits_per_sample: int
    duration_s: float
    peak_dbfs: float
    rms_dbfs: float
    lufs_estimate: float
    zero_cross_rate: float
    crest_db: float
    seam_cut_jump: float | None
    seam_slope_jump: float | None


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _is_loop_asset(asset: dict) -> bool:
    if bool(asset.get("loop", False)):
        return True
    if str(asset.get("type", "")).strip().lower() == "loop":
        return True
    fn = str(asset.get("filename", "")).lower()
    return "loop" in fn


def _is_target_asset(asset: dict, target_ids: set[str] | None) -> bool:
    if target_ids is None:
        return True
    return str(asset.get("id", "")) in target_ids


def _dbfs_from_linear(v: float) -> float:
    if v <= EPS:
        return float("-inf")
    return 20.0 * math.log10(v)


def _decode_pcm_to_mono(raw: bytes, channels: int, sampwidth: int) -> list[float]:
    if channels <= 0:
        return []

    if sampwidth == 1:
        ints = [b - 128 for b in raw]
        scale = 128.0
    elif sampwidth == 2:
        count = len(raw) // 2
        ints = struct.unpack("<" + "h" * count, raw)
        scale = 32768.0
    elif sampwidth == 3:
        ints = []
        for i in range(0, len(raw), 3):
            b0 = raw[i]
            b1 = raw[i + 1]
            b2 = raw[i + 2]
            value = b0 | (b1 << 8) | (b2 << 16)
            if value & 0x800000:
                value -= 1 << 24
            ints.append(value)
        scale = float(1 << 23)
    elif sampwidth == 4:
        count = len(raw) // 4
        ints = struct.unpack("<" + "i" * count, raw)
        scale = float(1 << 31)
    else:
        raise ValueError(f"Unsupported sample width: {sampwidth} bytes")

    if channels == 1:
        return [max(-1.0, min(1.0, i / scale)) for i in ints]

    mono: list[float] = []
    for i in range(0, len(ints), channels):
        frame = ints[i : i + channels]
        if not frame:
            continue
        avg = sum(frame) / (len(frame) * scale)
        mono.append(max(-1.0, min(1.0, avg)))
    return mono


def _mean(values: Iterable[float]) -> float:
    values = list(values)
    if not values:
        return 0.0
    return sum(values) / len(values)


def _corr(a: list[float], b: list[float]) -> float:
    if not a or not b or len(a) != len(b):
        return 0.0
    ma = _mean(a)
    mb = _mean(b)
    num = 0.0
    da = 0.0
    db = 0.0
    for x, y in zip(a, b):
        xa = x - ma
        yb = y - mb
        num += xa * yb
        da += xa * xa
        db += yb * yb
    den = math.sqrt(da * db)
    if den <= EPS:
        return 0.0
    return num / den


def _analyze_wav(path: Path, loop_expected: bool) -> WavMetrics:
    import wave

    with wave.open(str(path), "rb") as w:
        channels = int(w.getnchannels())
        sample_rate = int(w.getframerate())
        sampwidth = int(w.getsampwidth())
        nframes = int(w.getnframes())
        raw = w.readframes(nframes)

    mono = _decode_pcm_to_mono(raw, channels=channels, sampwidth=sampwidth)
    if not mono:
        return WavMetrics(
            sample_rate=sample_rate,
            channels=channels,
            bits_per_sample=sampwidth * 8,
            duration_s=0.0,
            peak_dbfs=float("-inf"),
            rms_dbfs=float("-inf"),
            lufs_estimate=float("-inf"),
            zero_cross_rate=0.0,
            crest_db=float("inf"),
            seam_cut_jump=None,
            seam_slope_jump=None,
        )

    peak = max(abs(s) for s in mono)
    rms = math.sqrt(sum(s * s for s in mono) / len(mono))
    peak_db = _dbfs_from_linear(peak)
    rms_db = _dbfs_from_linear(rms)
    lufs_est = rms_db - 0.7  # vereinfachter Proxy

    zc = 0
    last = mono[0]
    for s in mono[1:]:
        if (last >= 0 > s) or (last < 0 <= s):
            zc += 1
        last = s
    duration_s = nframes / float(sample_rate) if sample_rate > 0 else 0.0
    zcr = zc / max(duration_s, EPS)

    crest_db = peak_db - rms_db if math.isfinite(peak_db) and math.isfinite(rms_db) else float("inf")

    seam_cut_jump = None
    seam_slope_jump = None
    if loop_expected and len(mono) >= 4:
        a_prev = mono[-2]
        a_last = mono[-1]
        b_first = mono[0]
        b_next = mono[1]
        seam_cut_jump = abs(a_last - b_first)
        seam_slope_jump = abs((a_last - a_prev) - (b_next - b_first))

    return WavMetrics(
        sample_rate=sample_rate,
        channels=channels,
        bits_per_sample=sampwidth * 8,
        duration_s=duration_s,
        peak_dbfs=peak_db,
        rms_dbfs=rms_db,
        lufs_estimate=lufs_est,
        zero_cross_rate=zcr,
        crest_db=crest_db,
        seam_cut_jump=seam_cut_jump,
        seam_slope_jump=seam_slope_jump,
    )


def _quality_flags(metrics: WavMetrics, loop_expected: bool, category: str) -> list[dict]:
    flags: list[dict] = []

    if not math.isfinite(metrics.peak_dbfs):
        flags.append({"severity": "error", "code": "silence", "message": "Signal ist komplett still."})
        return flags

    if metrics.peak_dbfs > -0.3:
        flags.append({"severity": "error", "code": "clipping_risk", "message": f"Peak zu hoch ({metrics.peak_dbfs:.2f} dBFS)."})
    elif metrics.peak_dbfs > -1.0:
        flags.append({"severity": "warn", "code": "low_headroom", "message": f"Wenig Headroom ({metrics.peak_dbfs:.2f} dBFS)."})

    if math.isfinite(metrics.rms_dbfs):
        if metrics.rms_dbfs < -45.0:
            flags.append({"severity": "warn", "code": "very_quiet", "message": f"Sehr leise ({metrics.rms_dbfs:.1f} dBFS RMS)."})
        if metrics.rms_dbfs > -8.0:
            flags.append({"severity": "warn", "code": "very_loud", "message": f"Sehr laut ({metrics.rms_dbfs:.1f} dBFS RMS)."})

    # Kategorien-spezifische Näherungs-Ziele für LUFS-Proxy
    if math.isfinite(metrics.lufs_estimate):
        if category == "music":
            lo, hi = -26.0, -14.0
        elif category == "stings":
            lo, hi = -24.0, -10.0
        else:
            lo, hi = -30.0, -12.0
        if metrics.lufs_estimate < lo:
            flags.append({"severity": "info", "code": "lufs_low", "message": f"LUFS-Proxy unter Ziel ({metrics.lufs_estimate:.1f} < {lo:.1f})."})
        elif metrics.lufs_estimate > hi:
            flags.append({"severity": "info", "code": "lufs_high", "message": f"LUFS-Proxy über Ziel ({metrics.lufs_estimate:.1f} > {hi:.1f})."})

    if loop_expected and metrics.seam_cut_jump is not None and metrics.seam_slope_jump is not None:
        if metrics.seam_cut_jump > 0.12:
            flags.append({"severity": "error", "code": "loop_cut_jump_bad", "message": f"Loop-Cut-Sprung zu hoch ({metrics.seam_cut_jump:.4f})."})
        elif metrics.seam_cut_jump > 0.05:
            flags.append({"severity": "warn", "code": "loop_cut_jump_medium", "message": f"Loop-Cut-Sprung mittel ({metrics.seam_cut_jump:.4f})."})

        if metrics.seam_slope_jump > 0.12:
            flags.append({"severity": "error", "code": "loop_slope_jump_bad", "message": f"Loop-Slope-Sprung zu hoch ({metrics.seam_slope_jump:.4f})."})
        elif metrics.seam_slope_jump > 0.05:
            flags.append({"severity": "warn", "code": "loop_slope_jump_medium", "message": f"Loop-Slope-Sprung mittel ({metrics.seam_slope_jump:.4f})."})

    return flags


def _target_ids_from_production_manifest(path: Path) -> set[str]:
    if not path.exists():
        return set()
    data = _load_json(path)
    assets = data.get("assets", []) if isinstance(data, dict) else []
    ids: set[str] = set()
    for row in assets:
        if isinstance(row, dict):
            rid = str(row.get("id", "")).strip()
            if rid:
                ids.add(rid)
    return ids


def main() -> None:
    parser = argparse.ArgumentParser(description="WAV-Audio-QA Report für Manifest-Assets")
    parser.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    parser.add_argument("--production-manifest", type=Path, default=DEFAULT_PROD_MANIFEST)
    parser.add_argument("--scope", choices=["all", "production"], default="production")
    parser.add_argument("--json-out", type=Path, default=DEFAULT_JSON_OUT)
    parser.add_argument("--md-out", type=Path, default=DEFAULT_MD_OUT)
    args = parser.parse_args()

    manifest = _load_json(args.manifest)
    assets = manifest.get("assets", []) if isinstance(manifest, dict) else []

    target_ids: set[str] | None = None
    if args.scope == "production":
        target_ids = _target_ids_from_production_manifest(args.production_manifest)

    rows: list[dict] = []
    severities = {"error": 0, "warn": 0, "info": 0}

    for asset in assets:
        if not isinstance(asset, dict):
            continue
        if not _is_target_asset(asset, target_ids):
            continue

        category = str(asset.get("category", "")).strip()
        sub = CAT_DIR.get(category)
        if not sub:
            continue
        loop_expected = _is_loop_asset(asset)

        filenames = [str(asset.get("filename", "")).strip()] + [str(v).strip() for v in (asset.get("variations") or [])]
        for fn in filenames:
            if not fn:
                continue
            path = ASSET_ROOT / sub / fn
            entry = {
                "id": str(asset.get("id", "")),
                "category": category,
                "filename": fn,
                "path": str(path.relative_to(REPO)) if path.exists() else str(path),
                "loop_expected": loop_expected,
                "exists": path.exists(),
                "metrics": None,
                "flags": [],
            }
            if path.exists():
                try:
                    m = _analyze_wav(path, loop_expected=loop_expected)
                    entry["metrics"] = {
                        "sample_rate": m.sample_rate,
                        "channels": m.channels,
                        "bits_per_sample": m.bits_per_sample,
                        "duration_s": round(m.duration_s, 4),
                        "peak_dbfs": round(m.peak_dbfs, 3) if math.isfinite(m.peak_dbfs) else "-inf",
                        "rms_dbfs": round(m.rms_dbfs, 3) if math.isfinite(m.rms_dbfs) else "-inf",
                        "lufs_estimate": round(m.lufs_estimate, 3) if math.isfinite(m.lufs_estimate) else "-inf",
                        "zero_cross_rate": round(m.zero_cross_rate, 3),
                        "crest_db": round(m.crest_db, 3) if math.isfinite(m.crest_db) else "inf",
                        "seam_cut_jump": round(m.seam_cut_jump, 6) if m.seam_cut_jump is not None else None,
                        "seam_slope_jump": round(m.seam_slope_jump, 6) if m.seam_slope_jump is not None else None,
                    }
                    flags = _quality_flags(m, loop_expected=loop_expected, category=category)
                    entry["flags"] = flags
                    for f in flags:
                        sev = f.get("severity", "info")
                        if sev in severities:
                            severities[sev] += 1
                except Exception as exc:  # noqa: BLE001
                    entry["flags"] = [{"severity": "error", "code": "analyze_failed", "message": str(exc)}]
                    severities["error"] += 1
            else:
                entry["flags"] = [{"severity": "error", "code": "missing_file", "message": "Datei fehlt."}]
                severities["error"] += 1

            rows.append(entry)

    analyzed = sum(1 for r in rows if r["exists"])
    summary = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "scope": args.scope,
        "entries": len(rows),
        "analyzed_files": analyzed,
        "errors": severities["error"],
        "warnings": severities["warn"],
        "infos": severities["info"],
        "lufs_note": "LUFS ist hier eine RMS-basierte Näherung (ungated), kein EBU-R128-Meter.",
    }

    report = {"summary": summary, "results": rows}
    args.json_out.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # Markdown
    top_issues = [
        r
        for r in rows
        if any(f.get("severity") in {"error", "warn"} for f in r.get("flags", []))
    ]
    top_issues = sorted(
        top_issues,
        key=lambda r: (
            0 if any(f.get("severity") == "error" for f in r.get("flags", [])) else 1,
            r.get("id", ""),
            r.get("filename", ""),
        ),
    )

    lines: list[str] = []
    lines.append("# Audio Quality Report")
    lines.append("")
    lines.append(f"- Scope: `{summary['scope']}`")
    lines.append(f"- Entries: `{summary['entries']}`")
    lines.append(f"- Analyzed: `{summary['analyzed_files']}`")
    lines.append(f"- Errors: `{summary['errors']}`")
    lines.append(f"- Warnings: `{summary['warnings']}`")
    lines.append(f"- Infos: `{summary['infos']}`")
    lines.append(f"- Hinweis: {summary['lufs_note']}")
    lines.append("")
    lines.append("## Top Issues")
    if not top_issues:
        lines.append("- Keine Error/Warn-Befunde.")
    else:
        for row in top_issues[:60]:
            sev = "error" if any(f.get("severity") == "error" for f in row["flags"]) else "warn"
            msgs = "; ".join(f"{f.get('code')}: {f.get('message')}" for f in row["flags"] if f.get("severity") in {"error", "warn"})
            lines.append(f"- `{sev}` `{row['id']}` / `{row['filename']}`: {msgs}")

    lines.append("")
    lines.append("## Sample Metrics")
    shown = 0
    for row in rows:
        m = row.get("metrics")
        if not m:
            continue
        lines.append(
            "- `{id}` / `{file}`: peak `{peak}` dBFS, rms `{rms}` dBFS, lufs~ `{lufs}`, seam_cut `{seam}` slope `{slope}`".format(
                id=row["id"],
                file=row["filename"],
                peak=m["peak_dbfs"],
                rms=m["rms_dbfs"],
                lufs=m["lufs_estimate"],
                seam=m["seam_cut_jump"],
                slope=m["seam_slope_jump"],
            )
        )
        shown += 1
        if shown >= 20:
            break

    args.md_out.write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(
        "audio_quality_report: entries={entries} analyzed={analyzed} errors={errors} warnings={warnings} -> {json_out}".format(
            entries=summary["entries"],
            analyzed=summary["analyzed_files"],
            errors=summary["errors"],
            warnings=summary["warnings"],
            json_out=args.json_out,
        )
    )


if __name__ == "__main__":
    main()
