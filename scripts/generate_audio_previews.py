#!/usr/bin/env python3
"""Generates non-silent preview WAV assets for the production audio batch.

These are synthetic proxy renders for integration/QA, not final sound design.
"""
from __future__ import annotations

import hashlib
import json
import math
import random
import struct
import wave
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
PROD_MANIFEST = REPO / "data" / "audio_production_manifest_v2.json"
RUNTIME_MANIFEST = REPO / "data" / "audio_manifest.json"
ASSET_ROOT = REPO / "godot" / "assets_audio"

SAMPLE_RATE = 44100

CAT_DIR = {
    "music": "music",
    "stings": "stings",
    "sfx_ui": "sfx/ui",
    "sfx_race": "sfx/race",
    "sfx_ambience": "sfx/ambience",
}


def _seed_for(name: str) -> int:
    h = hashlib.sha256(name.encode("utf-8")).hexdigest()[:16]
    return int(h, 16)


def _clamp(v: float, lo: float, hi: float) -> float:
    return lo if v < lo else hi if v > hi else v


def _duration_for(asset: dict) -> float:
    kind = str(asset.get("kind", "sfx"))
    target = str(asset.get("duration_target", "")).strip()
    if kind == "music":
        return 30.0
    if kind == "sting":
        return 2.1
    if "-" in target and target.endswith("s"):
        raw = target[:-1]
        a, b = raw.split("-", 1)
        try:
            lo = float(a)
            hi = float(b)
            return (lo + hi) * 0.5
        except ValueError:
            pass
    return 0.6


def _tri(x: float) -> float:
    return (2.0 / math.pi) * math.asin(math.sin(x))


def _envelope_oneshot(t: float, dur: float) -> float:
    attack = min(0.03, dur * 0.2)
    release = min(0.2, dur * 0.35)
    if t < attack and attack > 0:
        a = t / attack
    else:
        a = 1.0
    if t > dur - release and release > 0:
        r = max(0.0, (dur - t) / release)
    else:
        r = 1.0
    body = 0.85 + 0.15 * math.sin(2.0 * math.pi * (t / max(dur, 0.001)))
    return _clamp(a * r * body, 0.0, 1.0)


def _render_loop(seconds: float, base_hz: float, rng: random.Random) -> list[float]:
    n = int(seconds * SAMPLE_RATE)
    out: list[float] = []
    # Integer cycles over full duration for seamless looping.
    cycles1 = max(1, round(base_hz * seconds))
    cycles2 = max(1, round((base_hz * 1.5) * seconds))
    cycles3 = max(1, round((base_hz * 2.01) * seconds))
    f1 = cycles1 / seconds
    f2 = cycles2 / seconds
    f3 = cycles3 / seconds
    phase2 = rng.random() * math.pi * 2.0
    phase3 = rng.random() * math.pi * 2.0
    for i in range(n):
        t = i / SAMPLE_RATE
        v = (
            0.55 * math.sin(2.0 * math.pi * f1 * t)
            + 0.28 * _tri(2.0 * math.pi * f2 * t + phase2)
            + 0.17 * math.sin(2.0 * math.pi * f3 * t + phase3)
        )
        slow = 0.85 + 0.15 * math.sin(2.0 * math.pi * (1.0 / seconds) * t)
        out.append(v * slow * 0.38)
    return out


def _render_oneshot(seconds: float, base_hz: float, rng: random.Random) -> list[float]:
    n = int(seconds * SAMPLE_RATE)
    out: list[float] = []
    wobble = 0.02 + rng.random() * 0.03
    noise_amt = 0.015 + rng.random() * 0.025
    harmonic = 1.7 + rng.random() * 1.2
    for i in range(n):
        t = i / SAMPLE_RATE
        f = base_hz * (1.0 + wobble * math.sin(2.0 * math.pi * 6.0 * t))
        s = (
            0.68 * math.sin(2.0 * math.pi * f * t)
            + 0.26 * math.sin(2.0 * math.pi * (f * harmonic) * t + 0.4)
            + noise_amt * (rng.random() * 2.0 - 1.0)
        )
        out.append(s * _envelope_oneshot(t, seconds) * 0.75)
    return out


def _write_wav(path: Path, data: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in data:
            v = int(_clamp(s, -1.0, 1.0) * 32767.0)
            frames.extend(struct.pack("<h", v))
        w.writeframes(bytes(frames))


def _asset_map(runtime_manifest: dict) -> dict[str, dict]:
    mapping: dict[str, dict] = {}
    for asset in runtime_manifest.get("assets", []):
        aid = str(asset.get("id", "")).strip()
        if aid:
            mapping[aid] = asset
    return mapping


def main() -> None:
    prod = json.loads(PROD_MANIFEST.read_text(encoding="utf-8"))
    runtime = json.loads(RUNTIME_MANIFEST.read_text(encoding="utf-8"))
    runtime_by_id = _asset_map(runtime)

    generated = 0
    skipped = 0

    for row in prod.get("assets", []):
        aid = str(row.get("id", "")).strip()
        if not aid:
            continue
        runtime_asset = runtime_by_id.get(aid)
        if runtime_asset is None:
            skipped += 1
            continue
        category = str(runtime_asset.get("category", "")).strip()
        sub = CAT_DIR.get(category)
        if sub is None:
            skipped += 1
            continue

        is_loop = bool(runtime_asset.get("loop", False)) or str(runtime_asset.get("type", "")) == "loop"
        duration = _duration_for(row)
        rng = random.Random(_seed_for(aid))
        base_hz = 140.0 + (_seed_for(aid + ":f") % 260)

        files = [str(runtime_asset.get("filename", "")).strip()] + [
            str(v).strip() for v in (runtime_asset.get("variations") or [])
        ]
        for fn in files:
            if not fn:
                continue
            local_rng = random.Random(_seed_for(aid + ":" + fn))
            if is_loop:
                data = _render_loop(duration, base_hz, local_rng)
            else:
                data = _render_oneshot(duration, base_hz, local_rng)
            out = ASSET_ROOT / sub / fn
            _write_wav(out, data)
            generated += 1

    print(f"generate_audio_previews: generated={generated} skipped={skipped}")


if __name__ == "__main__":
    main()
