# Audio QA Workflow

Dieses Projekt kann WAV-Audio ohne externe Tools objektiv prüfen.

## Preview-Renders erzeugen (nicht final)

```bash
python3 scripts/generate_audio_previews.py
```

Das erzeugt nicht-stille, prozedurale Proxy-Audios für den Produktions-Batch.

## Script

`scripts/audio_quality_report.py`

## Standard-Run (nur Produktions-Batch)

```bash
python3 scripts/audio_quality_report.py --scope production
```

Outputs:

- `data/audio_quality_report.json`
- `data/audio_quality_report.md`

## Voller Run (alle Audio-Manifest-Assets)

```bash
python3 scripts/audio_quality_report.py --scope all
```

## Mix-Pass aus QA ableiten

```bash
python3 scripts/tune_audio_mix_from_report.py
```

Das schreibt pro Asset `mix_gain_db` ins Manifest und setzt bei Stings standardmäßig
`duck_music_db` / `duck_ms` für bessere Lesbarkeit wichtiger Momente.

## Geprüfte Metriken

- Datei vorhanden / lesbar
- Dauer, Sample-Rate, Channels, Bit-Tiefe
- Peak dBFS (Headroom / Clipping-Risiko)
- RMS dBFS
- LUFS-Proxy (`lufs_estimate`, RMS-basiert, ungated)
- Zero-Crossing-Rate
- Crest-Faktor (Peak-RMS in dB)
- Loop-Seam bei Loop-Assets:
  - `seam_mae` (Start/Ende-Differenz)
  - `seam_corr` (Start/Ende-Korrelation)

## Hinweise

- `lufs_estimate` ist eine Näherung und ersetzt kein EBU-R128-Metering.
- Bei stummen Platzhaltern schlägt das Script mit `silence` fehl (erwartet).
