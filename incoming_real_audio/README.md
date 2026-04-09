# incoming_real_audio

Lege hier echte WAV-Dateien für den Batch-Import ab.

## Unterstützte Mapping-Regeln

1. Dateiname entspricht exakt einem Manifest-Filename  
Beispiel: `sfx_trait_moisture_feeder_01.wav`

2. Dateiname entspricht einer Asset-ID (`<asset_id>.wav`)  
Wird auf die Primary-Datei dieser ID gemappt.

3. Unterordner nach Asset-ID: `incoming_real_audio/<asset_id>/...`  
Wenn Dateiname eine bekannte Variation ist, wird diese genutzt, sonst Primary.

## Import ausführen

```bash
python3 scripts/import_real_audio_batch.py --scope production
```

Outputs:

- `data/audio_import_report.json`
- `data/audio_quality_report_before.json`
- `data/audio_quality_report_after.json`
- `data/audio_quality_diff_report.json`
- `data/audio_quality_diff_report.md`
