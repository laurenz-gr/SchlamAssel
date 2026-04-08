# Main Menu Spec

## Muss-Funktionen
- `Neues Spiel` / `Run starten`
- `Fortsetzen` (nur sichtbar/aktiv, wenn ein resume-fähiger Zustand existiert)
- `Einstellungen`
- `Sprache` (entweder direkt oder via Settings)
- `Credits / Info / Version`
- `Beenden`

## UI-Struktur
- Header: Titel + Versionsnummer.
- Primär-CTA: `Neuer Run`.
- Sekundär-CTAs: `Fortsetzen`, `Meta`, `Einstellungen`, `Credits`.
- Footer: `Beenden`.

## Zustandsregeln
- `Fortsetzen` deaktiviert bei fehlendem Resume-State.
- `Neuer Run` fragt bei bestehendem Resume-State nach Bestätigung.
- Nach Endscreen-Rückkehr standardmäßig Fokus auf `Neuer Run`.

## Technische Anbindung
- Signale:
  - `new_run_requested`
  - `continue_requested`
  - `settings_requested`
  - `credits_requested`
  - `quit_requested`
- UI-Audio:
  - Hover: `ui.button.hover`
  - Click: `ui.button.click`
  - Confirm: `ui.confirm`
