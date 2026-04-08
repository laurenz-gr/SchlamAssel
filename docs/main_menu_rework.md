# Main Menu Rework

## Umsetzung (Stand Code)

- `HeaderBar` mit `show_run_stats: false` — kein Budget/Rennen auf der Startseite (`BannerHeader`-Variante).
- `MetaStrip`: **eine Zeile** `GameState.localized_main_menu_teaser()`; Tooltip `UI_TITLE_META_STRIP_TOOLTIP` + vollständige `localized_meta_summary()` + `localized_recent_history` / Unlock-Kontext (wie in `main_menu_screen.gd`).
- Spacer vor der Button-Leiste für vertikalen Rhythmus.

## Ist (kurz, historisch)

`main_menu_screen.tscn`: `SafeArea` → `VBox` → `HeaderBar` → `MetaStrip` → drei Buttons (`NewRun`, `Meta`, `Settings`).

Siehe `main_menu_screen.gd`: `present_from_state` füllt Header und Meta.

## Probleme

1. **Leer / technisch**: Kein Hero, keine Assel-/Welt-Inszenierung zwischen Header und Buttons.
2. **Meta sichtbar zu früh**: Zwei Zeilen Statistik/Verlauf — wirkt wie Dashboard.
3. **Primäraktion**: Button da, aber nicht als **Held** (Größe, Position, visuelle Story).
4. **Header-Doppelung**: Budget/Rennen auch hier — auf „Startseite“ oft unnötig schwer.

## Soll-Komposition

```
[ Optional: Logo / Subtitle-Zeile — frei, ohne Panel ]

[ HERO: Illustration oder großes Sprite + Spielname ]
         (Terrarium, Stalltür, 1 Assel — leicht animiert)

[ Primär: Neuer Run — groß, zentriert, klar lesbar ]

[ Sekundärzeile: Meta | Einstellungen  (kleiner, gleich breit oder Icon) ]

[ Optional: Beenden — nur Desktop, sekundär ]

[ Meta: eine Zeile oder Fußzeile — „Profil …“ mit Tooltip, nicht 2 Zeilen Stats ]
```

## Meta-Infos reduzieren

- **Nicht** `localized_meta_summary()` + `localized_recent_history(1)` standardmäßig voll sichtbar.
- Stattdessen: **ein** kurzer Teaser („Letzter Run: Platz 2“) oder Icon mit Tooltip „vollständige Historie“.

## Assets (optional)

- Loop: leichte Assel-Idle oder flackerndes Lampenlicht im Hintergrund (bereits `crowd_bg` — Vignette/Foreground-Prop).
- Kleines **Stall-Schild** oder **Terrarium-Rahmen** als PNG-Ninepatch um den Hero.

## Technik (Godot)

- Neues `TextureRect` / `AnimatedSprite2D` im `UiScaleRoot`-Stack (nicht im Screen, wenn mehrere Screens profitieren sollen — alternativ nur Main Menu).
- `HeaderBar`: für Main Menu Variante `present_mode: "minimal"` (nur Titel) — Budget/Rennen ausblenden bis Run gestartet.

## Text-Keys (neu / anpassen)

- Kurzform Meta-Zeile: z. B. `UI_MAIN_MENU_META_TEASER` mit Platzhaltern — siehe `docs/ui_cleanup_localization_needs.md`.
