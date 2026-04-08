# UI-Motion — Accessibility & Reduced Motion

## Quelle der Wahrheit

- `GameState.ui_reduced_motion` (persistiert in `user://settings.cfg`)
- `GameState.set_ui_reduced_motion_and_save(bool)`
- Signal: `GameState.ui_reduced_motion_changed`
- Code: `UiMotion.reduced_motion()` liest das Flag

**Hinweis:** Einstellungs-UI-Checkbox kann in einem späteren Schritt angebunden werden; bis dahin Default `false`.

## Verhalten bei Reduced Motion

| Kategorie | Voll | Reduced |
|-----------|------|---------|
| Dauer | Token | × ~0,35, min. 1 ms |
| Stagger | aktiv | **0** (alle gleichzeitig oder nur Fade) |
| Slide-Distanz | bis `SLIDE_SCREEN` | **0** (nur Fade) oder max. `SLIDE_SHORT` |
| Hover-Scale | optional | **aus** oder auf 1,0 |
| Idle-Hintergrund | optional | **aus** |
| Reward-Pop | erlaubt | nur **Alpha-Blitz** oder statisches Icon, kein großer Scale |

## Was immer erhalten bleibt (nicht nur Motion)

- **Kontrast** und **Theme-Variation** für Selected/Hover/Disabled.
- **Fokus-Rechteck** (Gamepad/Tastatur).
- **Text** und **Icons** — niemals nur durch Bewegung unterscheidbar.

## Was entfällt

- Lange Screen-Übergänge (> 200 ms effektiv wahrgenommen).
- Gestaffelte Menü-Einblendungen (ersetzt durch sofortige Sichtbarkeit oder einen kurzen Gesamt-Fade).
- Parallax / starker Slide.
- „Bouncy“ Reward-Animationen.

## Minimaler Feedback-Ersatz

- **Press:** 1 Frame Helligkeits- oder Modulate-Step (optional) oder nur Theme.
- **Auswahl:** Nur Border/Theme, keine Scale.
- **Screen-Wechsel:** Instant `show_screen` + optional 1-Frame-Fade (sehr kurz).

## Testing

- Toggle `ui_reduced_motion` in Laufzeit und alle Kernflows durchklicken (Menü, Pre-Race, Race, Result, Shop, Pause).
- Sicherstellen, dass kein UI-Zustand von Tween-Ende abhängt (kein „hängender“ alpha 0).
