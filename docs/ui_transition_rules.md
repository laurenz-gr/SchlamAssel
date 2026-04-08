# UI-Transition-Regeln

## Allgemeine Regeln

1. **Ein Übergangstyp pro Fluss** — Innerhalb eines Flows (z. B. Run: Pre-Race → Race → Result) dieselbe Basis: **Fade** oder **Fade+kleiner Slide**, nicht mischen mit „nur Slide“ ohne Grund.
2. **Input während Transition** — Standard: **kein** Submit auf neue Primäraktion während `UiTransitionManager.is_busy()`; bestehende Buttons können **Cancel** erlauben (z. B. Modal). Keine 2-Sekunden-Blocks.
3. **Fokus / Gamepad** — Nach `transition_finished`: Fokus auf erstes fokussierbares Element des Ziel-Screens (primärer CTA oder logische Liste). Dokumentiert pro Screen in `screen_transition_map.md`.
4. **Hintergrund** — Kein Vollbild-Blur-Pflicht; stattdessen optional **Dim** (ColorRect `modulate.a` = `DIM_BACKDROP`). Kein Verschieben des gesamten `UiScaleRoot` ohne Design-Grund (Pixel-Sprünge).
5. **Spam-Click** — Router-Wechsel nur einmal; `UiTransitionManager` setzt `_busy` bis Sequenz endet. Bei Reduced Motion: sofortiger Wechsel + `modulate` reset.
6. ** Datenkonsistenz** — Immer `present_*` / State-Refresh **vor** oder **in** `tween_callback` vor dem Einblenden, nie sichtbar mit veralteten Daten.

## Ein- vs. Ausblendung

| Phase | Typ | Dauer |
|-------|-----|-------|
| **Out** | Fade (alpha 1→0) | `MS_SCREEN_OUT` |
| **Swap** | `show_screen` (instant) | 0 |
| **In** | Fade (alpha 0→1) | `MS_SCREEN_IN` |

Slide-Variante: Out **oder** In mit max. `SLIDE_SCREEN` px, **nicht** beide stark bewegen (sonst „wackelig“).

## Overlay-Regeln (Pause, Confirm, Settings)

- **Backdrop** einblenden **parallel** oder **kurz vor** dem Panel (≤ 1 Frame Logik).
- **Panel** `MODAL_OPEN` (Alpha+Scale).
- Schließen: Panel zuerst oder parallel mit Backdrop — **Fade ≤ FAST** für Panel, Backdrop max. `SCREEN_OUT`.

## Tooltip / Toast

- Kein globaler Screen-Block.
- Tooltip: **nicht** den Router anfassen; nur lokales CanvasItem.
- Toast: Stacking-Policy im `NotificationManager` dokumentieren (keine Überlappung mit gleicher Motion).

## Fehlerfälle

- Transition abgebrochen (Szene wechselt): `cancel_current()` und `modulate` auf Ziel-Screens zurücksetzen.
