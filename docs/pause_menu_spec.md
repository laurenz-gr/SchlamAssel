# Pause Menu Spec

## Ziel
Pause als klarer Spielzustand, in dem Gameplay stoppt und Menülogik aktiv bleibt.

## Muss-Funktionen
- `Fortsetzen`
- `Einstellungen` (im Spiel)
- `Sprache` (optional direkt, sonst über Settings)
- Audio-Regler
- `Zurück zum Hauptmenü` (mit Confirm)
- `Run aufgeben` (mit Confirm)

## State-Regeln
- Beim Öffnen: `get_tree().paused = true`.
- Pause-Menü, Confirm-Dialoge und Settings laufen mit `PROCESS_MODE_WHEN_PAUSED`.
- Beim `Fortsetzen`: `get_tree().paused = false`.
- Bei Szenenwechsel: Pause immer auflösen.

## Confirm-Regeln
- `Zurück zum Hauptmenü`: Warnung über Progress-Verlust.
- `Run aufgeben`: eigener Confirm mit klarer Konsequenz.

## Eingabe
- Escape/Start öffnet Pause, wenn kein Modal offen ist.
- Escape schließt oberstes Modal, danach Pause, dann zurück ins Spiel.
