# Interaktives Feedback — Motion

Ziel: **sofort** spürbar, **nicht** nervös. Keine Dauer-Loops auf Standard-Widgets.

## Buttons

| Zustand | Motion | Dauer | Hinweis |
|---------|--------|-------|---------|
| **Hover** | Theme + optional Scale `HOVER` oder nur Modulate | ULTRA_FAST | Fokus per Theme; Motion verstärkt |
| **Press** | `BUTTON_PRESS` Compression | ULTRA_FAST + FAST | Immer kurz |
| **Disabled** | Kein Hover-Motion; `modulate`/`ALPHA_DISABLED` statisch | — | Kein Tween |
| **Confirm** | Ein kurzer zweiter Press oder `RewardPop` light | FAST | Max. 1 Wiederholung |
| **Cancel** | Neutraler Press | wie Press | Kein „Straf“-Shake |

## Karten / Auswahlfelder (`UiCardSelectable`, Shop)

| Zustand | Motion |
|---------|--------|
| **Hover** | Theme `CardSelectableHover` + optional 1 px „lift“ oder Scale 1→1,01 **einmalig** beim Eintritt |
| **Selected** | `CARD_SELECT` + Theme `Selected` |
| **Deselected** | `CARD_DESELECT` |
| **Recommended** | Optional subtiler Border-Glow **ohne** Dauer-Animation; einmaliger `modulate`-Blip erlaubt |
| **Rare / Special** | Einmaliger `RewardPop` light beim ersten Sichtbarwerden, nicht bei jedem Frame |

## Assel-Auswahl

| Aktion | Motion |
|--------|--------|
| **Fokus** (Gamepad) | `focus_nudge`: 2–4 px oder Outline-Theme |
| **Gewählt** | `CARD_SELECT` + klare Theme-Variation |
| **Kandidat wechseln** | Crossfade oder 80 ms Slide zwischen Karten-Highlights |
| **Bestätigung** | Primär-Button `BUTTON_PRESS` + optional einmaliger CTA-`modulate` |

## Shop-Karten

| Aktion | Motion |
|--------|--------|
| **Hover** | wie Karten |
| **Selection-Lock** | Kurzes „settle“ (Scale 1→0,99→1) wenn Auswahl fixiert |
| **CTA aktiv** | CTA-Button leicht emphasis (Modulate oder Scale 1→1,02 **einmal** bei Aktivierung) |
| **Confirm** | `RewardPop` oder Preset-konformes Feedback nach Kauf |

## Screen-spezifische Ziele (Kurz)

- **Hauptmenü:** Hero + gestaffelte Buttons (`STAGGER_HERO`).
- **Pre-Race:** Stagger + sanfte Panel-Updates (alte Werte kurz ausfaden, neue einfaden).
- **Rennen:** Event-Zeilen kurz einpoppen; Chips bei Statuswechsel 1× blink/settle.
- **Result:** Platzierung → narrative Blöcke → CTA klar.
- **Shop:** Stagger + Selection wie oben.
- **Pause/Settings:** Modal-Dim + emerge.

## Was weglassen

- Shake auf Fehler außerhalb expliziter „Fail“-Momente.
- Dauerhaftes Pulsieren von CTA (höchstens sehr subtil und settings-abhängig).
