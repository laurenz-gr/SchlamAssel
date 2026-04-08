## Learned User Preferences

- Antworten sollen auf Deutsch sein.
- Bevorzugt direkte, autonome Umsetzung, wenn der Auftrag klar spezifiziert ist.
- Legt Wert auf stabile Umlaut-/UTF-8-Verarbeitung bei deutschen Texten.
- Bevorzugt in UI-Texten knappe, zweckorientierte Beschriftungen statt vieler erklärender Footer/Subtitles; pro Screen möglichst eine Leseschrift (keine unbegründeten Schrift-Mixe).
- Produkt-/UI-Richtung: kein klassisches Slay-the-Spire-/FTL-Node-Map-Roguelike als Leitmotiv; nächstes Rennen als konkrete Rennangebots-/Meeting-Wahl statt abstrakter „Run-Knoten“-Pfadlogik.
- UI-Zielbild: weniger App-/Dashboard-/Wizard-Footer; Primäraktionen kontextuell am jeweiligen Screen; Rennbühne vor dauerhaftem Text-HUD; Events möglichst nonverbal lesbar (Lane/Icon/Kurz-Callout statt nur Log).

## Learned Workspace Facts

- Godot-Zielversion: 4.6+ (`godot/project.godot`, README); das Gesamtprojekt ist nicht auf 4.3 als Zielversion ausgelegt (Addons können eigene Mindestversionen haben).
- Das Projekt `SchlamAssel` fokussiert ein Assel-Renn-/Wettspiel mit Roguelike-Elementen.
- Workspace: Godot unter `godot/` sowie TypeScript-Tools und Tests im Projekt-Root; die frühere TypeScript-Umsetzung gilt als Referenz, um sinnvolle Teile in die Godot-Version zu übernehmen.
- Design-Spezifikationen liegen unter `docs/superpowers/specs/` (u. a. Pixel-UI: `ui-pixel-art-and-production.md`; Assel-Sprite-Sheets / Godot: `assel-sprite-sheets-godot.md`); UI-Motion/Tokens/Transitions: `docs/ui_motion_system.md`, `docs/ui_transition_rules.md`, `docs/ui_animation_tokens.md` usw., Code unter `godot/ui/motion/`.
- Sichtbares Rennen (Zuschauer-Tempo): Der normierte Verlauf 0→1 im `RaceSimulator` (`godot/scripts/managers/race_simulator.gd`) zielt auf etwa 10–20 s Echtzeit (`_target_race_seconds`), abhängig von Streckenlänge und mittlerer Feldgeschwindigkeit.
- Globales Godot-UI-Theme: `godot/theme/game_ui_theme.tres` (Lesbarkeit, Button-Zustände, Panel-Abstände).
- Gemeinsamer Menü-Hintergrund im neuen GUI-Stack: `godot/ui/gui_manager.tscn` (`MenuBackdrop` unter `UiScaleRoot`, `res://assets/backgrounds/crowd_bg.png`).
- Gettext-`.po`-Dateien: Zeilenumbrüche in `msgstr` als `\n` (ein Backslash); doppeltes Escaping (`\\n`) erzeugt sichtbare Backslashes und kaputte Zeilenumbrüche.
- UI-Präsentationstexte (Pre-Race, Track-Preview, Ergebnis-„Warum“) liegen in `OddsCalculator` (ehemals `RacePresentationCopy`; keine separate Datei mehr).
- Dynamisch instanziierte UI-Karten: erst `add_child`, dann `present()`, damit `@onready`-Nodes im Kind existieren; bei `UiFooterActionBar` in instanziierten Szenen direkt `primary_pressed.connect(...)`, da `has_signal("primary_pressed")` unzuverlässig ist.
- Vor dem Pre-Race im GUI-Stack: `RaceOfferSelectScreen` / Screen-ID `race_offer_select` in `gui_manager.gd`; Auswahl aus `RunState.race_offers` setzt `player_chosen_race_offer` — gleiche Auflösung wie `main.gd` über `RunBranchResolver`/`RunState` (Legacy-Hauptszene: `RaceOfferSelectPanel`).
- CI/Repo-Checks: `python3 scripts/check_ui_text_manifest.py` gleicht `data/ui_text_manifest.json` mit den UI-Textschlüsseln in den Gettext-Dateien ab (u. a. `godot/localization/en.po`).
