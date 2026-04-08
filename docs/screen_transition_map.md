# Screen-Transition-Map

Screen-IDs entsprechen `UiGuiManager`/`UiRouter` (`title`, `main_menu`, `pre_race`, `race`, `result`, `shop`, `meta`, `settings`, `end_run`).

Legende: **In** = Einblendung zum Screen, **Out** = Weg zum Screen, **Input** = blockiert für Primäraktion bis fertig, **Dim** = Backdrop, **Fokus** = nach Abschluss.

## Hauptmenü → Pre-Race

| | |
|--|--|
| **Out** | Menü: Fade oder leichter Slide nach oben (`ScreenFadeSlideOut` auf Screen-Root) |
| **In** | Pre-Race: Stagger + Fade (`CardReveal`-ähnlich auf Container) |
| **Dauer** | Out `SCREEN_OUT` + In `SCREEN_IN` (Gesamt ≤ ~500 ms) |
| **Reihenfolge** | Out → Router → `present_from_state` → In |
| **Input** | Block bis `transition_finished` (kurz) |
| **Fokus** | Erste Assel-Karte oder Track-Info (je nach UX-Priorität) |
| **Hintergrund** | Dim nein (kein Modal); Backdrop bleibt Menü-Backdrop |

## Pre-Race → Rennen

| | |
|--|--|
| **Out** | Pre-Race Fade |
| **In** | Race UI Fade-In; Race-Canvas kann parallel starten |
| **Dauer** | Out `SCREEN_OUT`, In `SCREEN_IN` |
| **Reihenfolge** | State setzen → `present_from_state` → optional kurzer Fade bevor Simulation auffällt |
| **Input** | Block bis Race-UI bereit (kein doppelter Start) |
| **Fokus** | Race-Overlay: Event-Feed oder „neutral“ |
| **Hintergrund** | Kein zusätzliches Dim |

## Rennen → Result

| | |
|--|--|
| **Out** | Race Fade leicht |
| **In** | Result: gestaffelter Aufbau (Platzierung → Text → Zahlen) |
| **Dauer** | Screen-Fade kurz; **Result-Inhalt** gestaffelt mit `STAGGER_*` |
| **Input** | Block bis Result-Haupt-CTA fokussierbar |
| **Fokus** | „Weiter“ / primäre Aktion |
| **Hintergrund** | Optional leichtes Dim nur wenn Result als „Overlay-Karte“ gestaltet |

## Result → Shop / Upgrade

| | |
|--|--|
| **Out** | Result Fade |
| **In** | Shop: Stagger auf Karten |
| **Dauer** | Standard Screen-Fade |
| **Input** | Block kurz |
| **Fokus** | Erste Shop-Karte oder Filter |
| **Hintergrund** | Wie Shop-Design |

## Shop → Nächstes Rennen (Pre-Race)

| | |
|--|--|
| **Out** | Shop Fade |
| **In** | Pre-Race wie oben |
| **Besonderheit** | Wenn direkt aus Kauf-Flow: kurzer Toast vorher (optional) |

## Pause öffnen / schließen

| | |
|--|--|
| **Öffnen** | Backdrop Dim + `MODAL_OPEN` auf Pause-Panel |
| **Schließen** | `MODAL_CLOSE` + Dim weg |
| **Input** | Spiel pausiert (`get_tree().paused`); UI bleibt bedienbar |
| **Fokus** | Resume-Button |
| **Dauer** | In/Out je `SCREEN_IN` / `FAST` |

## Settings öffnen / schließen

| | |
|--|--|
| **Öffnen** | Von Menü oder Pause: Screen-Wechsel zu `settings` mit Fade oder Modal-Variante (einheitlich wählen) |
| **Schließen** | Fade zurück zu `_return_screen_after_settings` |
| **Dauer** | Wie Screen-Map |
| **Fokus** | Erstes Setting oder Zurück |

## Meta-Screen öffnen / schließen

| | |
|--|--|
| **Öffnen** | Fade von Menü |
| **Schließen** | Fade zu Menü |
| **In** | Unlock-Zeilen optional stagger |
| **Fokus** | Zurück / Footer-Primary |

## Popups / Confirm / Tooltips

| Typ | Motion | Input Block |
|-----|--------|-------------|
| **Confirm** | `MODAL_OPEN` + Dim | Ja, bis Confirm/Cancel |
| **Tooltip** | `TooltipAppear`, kein Router | Nein |
| **Toast** | `ToastIn`/`ToastOut` | Nein |
| **Unlock-Popup** | `RewardPop` + Fade | Kurz bis Acknowledge |

## Implementierungs-Hinweis

Bis `UiTransitionManager` in `gui_manager.tscn` eingebunden ist, gelten diese Zeilen als **Zielspezifikation**; Router bleibt funktional `visible`-basiert.
