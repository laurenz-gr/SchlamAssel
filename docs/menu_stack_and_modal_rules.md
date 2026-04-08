# Menu Stack And Modal Rules

## Ziel
Ein einziger zentraler Stack für Screens + Modals + Overlays im aktiven `ui/`-Flow.

## Regeln
- Exklusiv-Screens werden über `UiRouter.show_screen(...)` gewechselt.
- Modals werden über einen dedizierten `ModalManager` als Stack geführt (LIFO).
- Overlays (Tooltip, Toast) sind nicht-blockierend und niemals Teil des Modal-Stacks.

## Prioritätsreihenfolge
1. Modal (blockierend)
2. Pause-Menü (blockierend, Spezialfall)
3. Exklusiv-Screen
4. Overlay (nicht-blockierend)

## Input-/Focus-Regeln
- Beim Öffnen eines Modals: Fokus auf primäre Aktion.
- Escape/Back schließt nur oberstes Modal.
- Wenn kein Modal offen: Escape in Run-Screens öffnet Pause.
- Beim Schließen: Fokus an vorher fokussiertes Element zurückgeben.

## Technische Leitplanken
- Keine direkte `visible`-Manipulation von außen für Modals.
- Jede Modal-Aktion liefert explizites Ergebnis: `confirm`, `cancel`, `close`.
- Navigation zwischen Screens nur über Router-API, nicht über Szene-Referenzen.
