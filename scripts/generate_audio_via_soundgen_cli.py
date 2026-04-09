#!/usr/bin/env python3
"""Batch-generates production audio assets via local `soundgen` CLI binary."""
from __future__ import annotations

import hashlib
import json
import subprocess
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
PROD_MANIFEST = REPO / "data" / "audio_production_manifest_v2.json"
RUNTIME_MANIFEST = REPO / "data" / "audio_manifest.json"
SOUNDGEN = Path("/Users/laurenzgruneberg/Downloads/Test_VibeCoding/ScriptToSound/.build/debug/soundgen")
REPORT_PATH = REPO / "data" / "soundgen_cli_generation_report.json"

CAT_DIR = {
    "music": "music",
    "stings": "stings",
    "sfx_ui": "sfx/ui",
    "sfx_race": "sfx/race",
    "sfx_ambience": "sfx/ambience",
}


@dataclass
class GenPlan:
    preset_category: str
    duration_ms: int
    waveform: str
    overrides: dict[str, float] = field(default_factory=dict)


def _seed_for(text: str) -> int:
    return int(hashlib.sha256(text.encode("utf-8")).hexdigest()[:16], 16) % (2**31 - 1)


def _plan_for(asset_id: str, kind: str) -> GenPlan:
    if kind == "music" or asset_id.startswith("music_"):
        return GenPlan(
            "powerup",
            30000,
            "sine",
            {
                "base-frequency": 180.0,
                "frequency-sweep": 0.08,
                "attack": 0.01,
                "decay": 0.16,
                "sustain": 0.38,
                "release": 0.22,
                "noise-amount": 0.03,
                "vibrato": 0.06,
                "tremolo": 0.04,
                "bitcrush": 0.01,
                "low-pass": 7200.0,
                "high-pass": 45.0,
                "volume": 0.58,
            },
        )
    if asset_id.startswith("sting_") or kind == "sting":
        return GenPlan(
            "powerup",
            2200,
            "triangle",
            {
                "base-frequency": 320.0,
                "frequency-sweep": 0.42,
                "attack": 0.003,
                "decay": 0.12,
                "sustain": 0.12,
                "release": 0.2,
                "noise-amount": 0.08,
                "vibrato": 0.04,
                "tremolo": 0.03,
                "bitcrush": 0.02,
                "low-pass": 9000.0,
                "high-pass": 120.0,
                "volume": 0.66,
            },
        )
    if asset_id.startswith("sfx_trait_"):
        return GenPlan(
            "powerup",
            760,
            "triangle",
            {
                "base-frequency": 270.0,
                "frequency-sweep": 0.22,
                "attack": 0.002,
                "decay": 0.08,
                "sustain": 0.08,
                "release": 0.12,
                "noise-amount": 0.16,
                "vibrato": 0.03,
                "tremolo": 0.01,
                "bitcrush": 0.03,
                "low-pass": 5600.0,
                "high-pass": 90.0,
                "volume": 0.62,
            },
        )
    if asset_id.startswith("sfx_relic_"):
        return GenPlan(
            "pickup",
            980,
            "triangle",
            {
                "base-frequency": 420.0,
                "frequency-sweep": 0.12,
                "attack": 0.002,
                "decay": 0.09,
                "sustain": 0.12,
                "release": 0.18,
                "noise-amount": 0.06,
                "vibrato": 0.02,
                "tremolo": 0.01,
                "bitcrush": 0.01,
                "low-pass": 10000.0,
                "high-pass": 170.0,
                "volume": 0.64,
            },
        )
    if asset_id.startswith("sfx_event_"):
        return GenPlan(
            "hit",
            980,
            "noise",
            {
                "base-frequency": 250.0,
                "frequency-sweep": -0.28,
                "attack": 0.001,
                "decay": 0.11,
                "sustain": 0.05,
                "release": 0.14,
                "noise-amount": 0.82,
                "vibrato": 0.0,
                "tremolo": 0.0,
                "bitcrush": 0.08,
                "low-pass": 4200.0,
                "high-pass": 70.0,
                "volume": 0.68,
            },
        )
    if asset_id.startswith("sfx_trackmod_"):
        return GenPlan(
            "jump",
            1100,
            "saw",
            {
                "base-frequency": 210.0,
                "frequency-sweep": 0.05,
                "attack": 0.002,
                "decay": 0.1,
                "sustain": 0.16,
                "release": 0.18,
                "noise-amount": 0.22,
                "vibrato": 0.02,
                "tremolo": 0.02,
                "bitcrush": 0.02,
                "low-pass": 4800.0,
                "high-pass": 55.0,
                "volume": 0.6,
            },
        )
    if asset_id.startswith("sfx_bet_"):
        return GenPlan(
            "coin",
            620,
            "square",
            {
                "base-frequency": 760.0,
                "frequency-sweep": 0.33,
                "attack": 0.001,
                "decay": 0.05,
                "sustain": 0.05,
                "release": 0.09,
                "noise-amount": 0.04,
                "vibrato": 0.0,
                "tremolo": 0.0,
                "bitcrush": 0.03,
                "low-pass": 11000.0,
                "high-pass": 240.0,
                "volume": 0.63,
            },
        )
    if asset_id.startswith("sfx_special_"):
        return GenPlan(
            "explosion",
            1400,
            "noise",
            {
                "base-frequency": 190.0,
                "frequency-sweep": -0.44,
                "attack": 0.001,
                "decay": 0.14,
                "sustain": 0.09,
                "release": 0.22,
                "noise-amount": 0.9,
                "vibrato": 0.0,
                "tremolo": 0.0,
                "bitcrush": 0.1,
                "low-pass": 3600.0,
                "high-pass": 45.0,
                "volume": 0.74,
            },
        )
    if asset_id.startswith("sfx_meta_"):
        return GenPlan(
            "powerup",
            1250,
            "triangle",
            {
                "base-frequency": 300.0,
                "frequency-sweep": 0.28,
                "attack": 0.003,
                "decay": 0.13,
                "sustain": 0.14,
                "release": 0.2,
                "noise-amount": 0.07,
                "vibrato": 0.03,
                "tremolo": 0.03,
                "bitcrush": 0.02,
                "low-pass": 8600.0,
                "high-pass": 120.0,
                "volume": 0.65,
            },
        )
    return GenPlan(
        "ui_click",
        500,
        "square",
        {
            "base-frequency": 700.0,
            "frequency-sweep": -0.06,
            "attack": 0.001,
            "decay": 0.04,
            "sustain": 0.03,
            "release": 0.06,
            "noise-amount": 0.05,
            "vibrato": 0.0,
            "tremolo": 0.0,
            "bitcrush": 0.02,
            "low-pass": 9000.0,
            "high-pass": 300.0,
            "volume": 0.55,
        },
    )


def _description_style_overrides(asset_id: str, description: str, kind: str) -> dict[str, float | str]:
    """Map textual style cues to synthesis parameter nudges.

    This is a best-effort style translation layer for ScriptToSound CLI presets.
    """
    text = f"{asset_id} {description}".lower()
    style: dict[str, float | str] = {}

    def has(*needles: str) -> bool:
        return any(n in text for n in needles)

    # Organic wet/soft terrarium textures
    if has("feucht", "slurp", "saugen", "moist", "blub", "tropf", "wasser", "gluck", "moos", "sniff", "schnüff"):
        style["noise-amount"] = 0.30
        style["low-pass"] = 4200.0
        style["high-pass"] = 55.0
        style["waveform"] = "triangle"
        style["attack"] = 0.004
        style["release"] = 0.16

    # Dry/sandy/cardboard
    if has("trocken", "dry", "sand", "staub", "karton", "dust", "kratz", "schab"):
        style["noise-amount"] = 0.46
        style["high-pass"] = 180.0
        style["low-pass"] = 6500.0
        style["waveform"] = "saw"
        style["bitcrush"] = 0.06

    # Metal bells/clicks/chimes
    if has("klick", "klack", "metall", "glock", "chime", "pling", "ping", "coin", "münz", "klirr"):
        style["base-frequency"] = 900.0
        style["high-pass"] = 350.0
        style["low-pass"] = 12000.0
        style["noise-amount"] = 0.04
        style["waveform"] = "square"
        style["attack"] = 0.001
        style["decay"] = 0.045

    # Chaotic/aggressive/sabotage
    if has("chaos", "riot", "sabotage", "verrat", "illegal", "bedroh", "drop", "unheim", "blackout"):
        style["noise-amount"] = 0.88
        style["bitcrush"] = 0.16
        style["frequency-sweep"] = -0.36
        style["waveform"] = "noise"
        style["volume"] = 0.72

    # Epic/heroic/specials
    if has("epic", "hero", "elite", "gauntlet", "majest", "fanfare", "endgame", "prestige"):
        style["base-frequency"] = 300.0
        style["frequency-sweep"] = 0.30
        style["attack"] = 0.006
        style["sustain"] = 0.20
        style["release"] = 0.24
        style["vibrato"] = 0.08
        style["tremolo"] = 0.06
        style["waveform"] = "triangle"

    # Very short snappy impacts
    if has("snap", "schnapp", "burst", "stoß", "kurz", "whoosh", "ausweichen", "gate", "krachen"):
        style["attack"] = 0.001
        style["decay"] = 0.04
        style["sustain"] = 0.02
        style["release"] = 0.06
        style["duration_ms"] = 420.0 if kind == "sfx" else 550.0

    # Music loops should remain smoother and less noisy.
    if kind == "music" or asset_id.startswith("music_"):
        style["noise-amount"] = 0.02
        style["bitcrush"] = 0.0
        style["attack"] = 0.02
        style["release"] = 0.3
        style["waveform"] = "sine"

    return style


def _jitter(seed: int, amount: float) -> float:
    # Deterministic symmetric jitter in [-amount, +amount].
    x = ((seed % 10001) / 10000.0) * 2.0 - 1.0
    return x * amount


def _vary_overrides(overrides: dict[str, float], variant_seed: int) -> dict[str, float]:
    out = dict(overrides)
    out["base-frequency"] = max(40.0, out.get("base-frequency", 400.0) * (1.0 + _jitter(variant_seed + 11, 0.16)))
    out["frequency-sweep"] = max(-1.0, min(1.0, out.get("frequency-sweep", 0.0) + _jitter(variant_seed + 13, 0.12)))
    out["noise-amount"] = max(0.0, min(1.0, out.get("noise-amount", 0.0) + _jitter(variant_seed + 17, 0.08)))
    out["vibrato"] = max(0.0, min(1.0, out.get("vibrato", 0.0) + _jitter(variant_seed + 19, 0.06)))
    out["tremolo"] = max(0.0, min(1.0, out.get("tremolo", 0.0) + _jitter(variant_seed + 23, 0.06)))
    out["bitcrush"] = max(0.0, min(1.0, out.get("bitcrush", 0.0) + _jitter(variant_seed + 29, 0.05)))
    out["low-pass"] = max(200.0, out.get("low-pass", 9000.0) * (1.0 + _jitter(variant_seed + 31, 0.12)))
    out["high-pass"] = max(20.0, out.get("high-pass", 100.0) * (1.0 + _jitter(variant_seed + 37, 0.18)))
    out["volume"] = max(0.05, min(1.0, out.get("volume", 0.6) + _jitter(variant_seed + 41, 0.07)))
    return out


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _runtime_targets(runtime: dict, target_ids: set[str]) -> list[dict]:
    rows: list[dict] = []
    for a in runtime.get("assets", []):
        if not isinstance(a, dict):
            continue
        aid = str(a.get("id", "")).strip()
        if not aid or aid not in target_ids:
            continue
        cat = str(a.get("category", "")).strip()
        sub = CAT_DIR.get(cat)
        if sub is None:
            continue
        files = [str(a.get("filename", "")).strip()] + [str(v).strip() for v in (a.get("variations") or [])]
        rows.append({"id": aid, "category": cat, "subdir": sub, "files": [f for f in files if f]})
    return rows


def _prod_kind_map(prod: dict) -> dict[str, str]:
    out: dict[str, str] = {}
    for row in prod.get("assets", []):
        if not isinstance(row, dict):
            continue
        aid = str(row.get("id", "")).strip()
        if not aid:
            continue
        out[aid] = str(row.get("kind", "sfx")).strip() or "sfx"
    return out


def _prod_desc_map(prod: dict) -> dict[str, str]:
    out: dict[str, str] = {}
    for row in prod.get("assets", []):
        if not isinstance(row, dict):
            continue
        aid = str(row.get("id", "")).strip()
        if not aid:
            continue
        out[aid] = str(row.get("description", "")).strip()
    return out


def main() -> None:
    if not SOUNDGEN.exists():
        raise SystemExit(f"soundgen binary not found: {SOUNDGEN}")

    prod = _load_json(PROD_MANIFEST)
    runtime = _load_json(RUNTIME_MANIFEST)
    target_ids = {str(a.get("id", "")).strip() for a in prod.get("assets", []) if isinstance(a, dict)}
    kind_map = _prod_kind_map(prod)
    desc_map = _prod_desc_map(prod)
    targets = _runtime_targets(runtime, target_ids)

    generated = []
    failed = []

    for entry in targets:
        aid = entry["id"]
        kind = kind_map.get(aid, "sfx")
        plan = _plan_for(aid, kind)
        style = _description_style_overrides(aid, desc_map.get(aid, ""), kind)
        if "duration_ms" in style:
            plan.duration_ms = int(float(style["duration_ms"]))  # type: ignore[index]
        if "waveform" in style:
            plan.waveform = str(style["waveform"])  # type: ignore[index]
        for k, v in style.items():
            if k in ("duration_ms", "waveform"):
                continue
            plan.overrides[k] = float(v)  # type: ignore[arg-type]
        for fn in entry["files"]:
            output = REPO / "godot" / "assets_audio" / entry["subdir"] / fn
            output.parent.mkdir(parents=True, exist_ok=True)
            seed = _seed_for(f"{aid}:{fn}:{plan.preset_category}:{plan.duration_ms}:{plan.waveform}")
            cmd = [
                str(SOUNDGEN),
                "generate_sound",
                "--preset-category",
                plan.preset_category,
                "--duration-ms",
                str(plan.duration_ms),
                "--waveform",
                plan.waveform,
                "--seed",
                str(seed),
                "--output",
                str(output),
            ]
            tuned_overrides = _vary_overrides(plan.overrides, seed)
            for key in [
                "base-frequency",
                "frequency-sweep",
                "attack",
                "decay",
                "sustain",
                "release",
                "noise-amount",
                "vibrato",
                "tremolo",
                "bitcrush",
                "low-pass",
                "high-pass",
                "volume",
            ]:
                if key in tuned_overrides:
                    cmd.extend([f"--{key}", f"{tuned_overrides[key]:.6f}"])
            proc = subprocess.run(cmd, cwd=REPO, capture_output=True, text=True)
            if proc.returncode == 0 and output.exists():
                generated.append(
                    {
                        "id": aid,
                        "filename": fn,
                        "output": str(output.relative_to(REPO)),
                        "preset_category": plan.preset_category,
                        "duration_ms": plan.duration_ms,
                        "waveform": plan.waveform,
                        "seed": seed,
                        "description": desc_map.get(aid, ""),
                        "style_overrides": style,
                        "overrides": tuned_overrides,
                    }
                )
            else:
                failed.append(
                    {
                        "id": aid,
                        "filename": fn,
                        "output": str(output.relative_to(REPO)),
                        "cmd": cmd,
                        "returncode": proc.returncode,
                        "stdout": proc.stdout[-2000:],
                        "stderr": proc.stderr[-2000:],
                    }
                )

    report = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "soundgen_binary": str(SOUNDGEN),
        "target_ids": len(target_ids),
        "target_files": sum(len(t["files"]) for t in targets),
        "generated": len(generated),
        "failed": len(failed),
        "generated_files": generated,
        "failed_files": failed,
    }
    REPORT_PATH.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"generate_audio_via_soundgen_cli: generated={len(generated)} failed={len(failed)} report={REPORT_PATH}")
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
