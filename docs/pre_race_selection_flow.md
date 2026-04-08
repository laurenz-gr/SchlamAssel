# Pre-Race-Auswahl & Flow

## Ziel

Spieler sieht **alle** Starter, versteht **Strecken-Kontext** in Spielsprache und trifft eine **bewusste Wahl** (Sieg-/Platz-Wette auf dieselbe Index-Logik wie `RunState.win_bet_target` / `place_bet_target`).

## Aktueller Ablauf (GuiManager)

1. `PreRaceScreen.present_from_state()` lädt Asseln, wählt Track (Run-Index), berechnet Quoten.
2. `UiPreRaceRosterPanel` zeigt `AsselSelectCard`-Karten; Klick setzt `RunState.player_assel_index` und aktualisiert Details/Quoten.
3. „Wette bestätigen“ (`BetButton`) setzt Stakes + Targets und feuert `start_race_requested`.
4. `GuiManager._on_pre_race_start` baut Intro-Log, wechselt zu `RaceScreen`, startet `RaceScene.prepare` + `start_race` mit **Zufalls-Seed** aus `RunState.rng`.

## UI-Bausteine

| Pfad | Rolle |
|------|--------|
| `res://ui/screens/pre_race_screen.tscn` | Screen |
| `res://ui/components/pre_race_roster_panel.tscn` | Scrollbares Grid mit Karten |
| `res://ui/components/assel_select_card.tscn` | Porträt, Name, Stil, Hinweis (Chance + Fit-Tier) |
| `res://ui/components/track_preview_panel.tscn` | Name, Beschreibung, qualitative Tags + eine Zahlenzeile (Feuchte/Hitze/Kurven) |

## Lesbarkeit

- Mittlere Spalte: `UI_PRE_RACE_DETAILS_QUAL` — Traits mit Icons, **keine** SPD/ACC-Zeile im Haupttext.
- Rechte Spalte: `UI_ODDS_PREVIEW_FULL` mit qualitativem Block aus `OddsCalculator.explain_odds` → `RacePresentationCopy.odds_explain_qualitative`.

## Offene Erweiterungen

- Getrennte Sieg- vs. Platz-Auswahl (zwei Klicks), wenn Economy das hergibt.
- Favoriten-Filter / Sortierung nach `win_chance_bucket`.
