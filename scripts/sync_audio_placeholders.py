#!/usr/bin/env python3
"""Erzeugt stille WAV-Platzhalter für alle Einträge in data/audio_manifest.json.

Music/Stings nutzen WAV statt OGG (kein ffmpeg nötig). Schreibt nach godot/assets_audio/…
Abhängig von der Ordnerlogik in godot/scripts/managers/audio_manager.gd.
"""
from __future__ import annotations

import json
import struct
import wave
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
MANIFEST = REPO / "data" / "audio_manifest.json"
OUT_ROOT = REPO / "godot" / "assets_audio"

# category -> Unterordner unter assets_audio
CAT_DIR = {
    "music": "music",
    "stings": "stings",
    "sfx_ui": "sfx/ui",
    "sfx_race": "sfx/race",
    "sfx_ambience": "sfx/ambience",
}


def _write_silent_wav(path: Path, duration_sec: float = 0.25, sample_rate: int = 44100) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    nframes = int(sample_rate * duration_sec)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sample_rate)
        w.writeframes(b"\x00\x00" * nframes)


def _normalize_music_stings_to_wav(manifest: dict) -> None:
    for asset in manifest.get("assets", []):
        cat = str(asset.get("category", ""))
        if cat not in ("music", "stings"):
            continue
        for key in ("filename",):
            fn = str(asset.get(key, ""))
            if fn.endswith(".ogg"):
                asset[key] = fn[:-4] + ".wav"
        vars_ = asset.get("variations")
        if isinstance(vars_, list):
            asset["variations"] = [
                (v[:-4] + ".wav") if str(v).endswith(".ogg") else v for v in vars_
            ]


def main() -> None:
    raw = MANIFEST.read_text(encoding="utf-8")
    manifest = json.loads(raw)
    _normalize_music_stings_to_wav(manifest)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    names_written: set[tuple[str, str]] = set()
    for asset in manifest.get("assets", []):
        cat = str(asset.get("category", ""))
        sub = CAT_DIR.get(cat)
        if not sub:
            raise RuntimeError(f"Unbekannte Kategorie: {cat}")
        for fn in [asset.get("filename")] + list(asset.get("variations") or []):
            if not fn:
                continue
            name = str(fn).strip()
            if not name.endswith(".wav"):
                raise RuntimeError(f"Nur .wav erwartet, erhalten: {name!r} ({asset.get('id')})")
            rel = OUT_ROOT / sub / name
            key = (sub, name)
            if key in names_written:
                continue
            names_written.add(key)
            _write_silent_wav(rel)

    print(f"sync_audio_placeholders: {len(names_written)} WAV-Dateien unter {OUT_ROOT}")


if __name__ == "__main__":
    main()
