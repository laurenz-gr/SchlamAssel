# Settings Menu Spec

## Muss-Inhalte
- Sprache (`de`, `en`)
- Master-Audio
- Musik-Lautstärke
- SFX-Lautstärke
- UI-Scale
- Zurück / Übernehmen / Standardwerte

## Verhaltensregeln
- Änderungen wirken live.
- Änderungen werden sofort oder bei `Übernehmen` persistiert.
- Bei ungültigen Werten: auf sichere Defaults clampen.

## Persistenz
- `locale` in `settings.cfg` (bereits vorhanden).
- Audio und UI-Scale in `settings.cfg` ergänzen.
- Beim Laden: Defaults + Validierung.

## Integration
- Aufrufbar aus Title, Main Menu und Pause.
- Rückkehr immer zum aufrufenden Screen.
- Bei Sprachwechsel: sichtbaren Screen re-rendern.
