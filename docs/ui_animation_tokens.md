# UI-Animation-Tokens (verbindlich)

Alle neuen UI-Tweens sollen diese Tokens nutzen (`UiMotion` in `godot/ui/motion/ui_motion.gd`). Abweichungen nur mit Kommentar + Design-Grund.

## Dauer (ms)

| Token | ms | Typische Verwendung |
|-------|-----|---------------------|
| **ULTRA_FAST** | 90 | Press, Hover-Bump, Micro-Feedback |
| **FAST** | 140 | Tooltips, Toast, kleine Modulate-Flashes |
| **NORMAL** | 200 | Karten-Reveal, Deselect, Info-Panel |
| **SLOW** | 280 | Selten; nur wenn Hierarchie/Kognition es braucht |
| **SCREEN_OUT** | 160 | Ausblend-Phase Screen-Wechsel |
| **SCREEN_IN** | 200 | Einblend-Phase Screen-Wechsel |
| **SCREEN_CROSS** | 320 | Gesamt-Obergrenze für einfache Fade-Kette (Out+In ohne Pause) — **nicht** als „langer Film“ missbrauchen |

**Konvertierung:** `UiMotion.ms(MS_FAST)` → Sekunden für `Tween`.

**Reduced Motion:** Dauern werden mit ~0,35 multipliziert (Minimum 1 ms), Stagger kann 0 werden.

## Easing (Tween)

| Rolle | TRANS | EASE |
|-------|-------|------|
| Primär | `CUBIC` | `OUT` |
| Sekundär | `QUAD` | `OUT` |
| Screen / sanfter Übergang | `SINE` | `OUT` |
| Snap / Press / zurück | `QUAD` | `IN_OUT` |

**Verboten** als Standard: `BACK`, `ELASTIC`, `BOUNCE` (nur für explizite Reward-Momente).

## Distanz (px)

| Token | px | Verwendung |
|-------|-----|------------|
| SLIDE_SHORT | 12 | Kleine Listen, Tooltip-Lift |
| SLIDE_MEDIUM | 24 | Toasts, Cards |
| SLIDE_SCREEN | 36 | Screen-Root (Slide+Fade-Variante) |

Werte auf **Pixelraster** ausrichten (keine 12,7 px).

## Alpha

| Token | Wert |
|-------|------|
| DIM_BACKDROP | 0,55 |
| DISABLED | 0,55 |
| GHOST | 0,72 |

## Scale

| Token | Wert |
|-------|------|
| HOVER | 1,02 |
| PRESS | 0,97 |
| POP_IN_START | 0,94 |
| BADGE_POP | 1,06 |

Maximal **~6 %** Abweichung von `1.0` für Standard-UI; mehr nur bei Reward-Pop.

## Stagger

| Token | ms | Verwendung |
|-------|-----|------------|
| STAGGER_TIGHT | 28 | Dichte Listen |
| STAGGER_LIST | 40 | Shop, Meta-Zeilen |
| STAGGER_HERO | 56 | Hauptmenü-Hero-Block |

---

## Preset-Referenz (Kurz)

| Preset | Dauer (Basis) | Easing | Bewegung |
|--------|-----------------|--------|----------|
| ButtonHover | ULTRA_FAST | Primär | Scale → HOVER |
| ButtonPress | ULTRA_FAST + FAST | Snap | Scale → PRESS → 1 |
| CardReveal | NORMAL | Primär | Alpha 0→1, Y + SLIDE_SHORT |
| CardSelect | FAST + NORMAL | Primär/Snap | Scale 1→1,01→1 |
| CardDeselect | FAST | Primär | leichte Scale |
| TooltipAppear | FAST | Primär | Alpha, optional 4–8 px lift |
| ModalOpen | SCREEN_IN | Screen+Primär | Alpha+Scale POP_IN_START→1 |
| ModalClose | FAST | Primär | Alpha 1→0 |
| ScreenFadeSlideIn | SCREEN_IN | Screen | Position + Alpha |
| ScreenFadeSlideOut | SCREEN_OUT | Primär | Alpha 1→0 |
| RewardPop | NORMAL | Primär | Scale BADGE_POP→1 |
| ToastIn | FAST | Screen | Slide MEDIUM + Fade |
| ToastOut | FAST | Primär | Fade |

**Interrupt:** Neuer Input → vorherigen `Tween` am Host-Node `kill()` (oder dedizierte Motion-Gruppe), dann neu starten.

**SFX/VFX:** siehe `ui_motion_audio_hooks.md` / `ui_motion_vfx_hooks.md` (Spalte ja/nein pro Preset dort).
