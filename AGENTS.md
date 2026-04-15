## Learned User Preferences

- Antworten sollen auf Deutsch sein.
- Bevorzugt direkte, autonome Umsetzung, wenn der Auftrag klar spezifiziert ist.
- Legt Wert auf stabile Umlaut-/UTF-8-Verarbeitung bei deutschen Texten.
- Bevorzugt in UI-Texten knappe, zweckorientierte Beschriftungen statt vieler erklärender Footer/Subtitles; pro Screen möglichst eine Leseschrift (keine unbegründeten Schrift-Mixe).
- Produkt-/UI-Richtung: kein klassisches Slay-the-Spire-/FTL-Node-Map-Roguelike als Leitmotiv; nächstes Rennen als konkrete Rennangebots-/Meeting-Wahl statt abstrakter „Run-Knoten“-Pfadlogik.
- UI-Zielbild: weniger App-/Dashboard-/Wizard-Footer; Primäraktionen kontextuell am jeweiligen Screen; Rennbühne vor dauerhaftem Text-HUD; Events möglichst nonverbal lesbar (Lane/Icon/Kurz-Callout statt nur Log).
- Run-/Rennschluss und Ergebnis-Screens: knappe, spielige Zustandskommunikation (Labels, Zahlen, kurze Statuszeilen) statt ausführlicher Analyse-Prosa zum „Warum“.
- Godot-GUI: Hintergrundmusik als durchgehender Soundtrack wünschenswert; **Shop** und **Info/Credits** nutzen einen eigenen Loop (`music.shop.loop` / `music.credits.loop`, z. B. `pebbles_on_the_shelf.mp3`), der globale UI-Soundtrack ist dort aus.

## Learned Workspace Facts

- Godot-Zielversion: 4.6+ (`godot/project.godot`, README); das Gesamtprojekt ist nicht auf 4.3 als Zielversion ausgelegt (Addons können eigene Mindestversionen haben).
- Das Projekt `SchlamAssel` fokussiert ein Assel-Renn-/Wettspiel mit Roguelike-Elementen.
- Workspace: Godot unter `godot/` sowie TypeScript-Tools und Tests im Projekt-Root; die frühere TypeScript-Umsetzung gilt als Referenz, um sinnvolle Teile in die Godot-Version zu übernehmen.
- Design-Spezifikationen liegen unter `docs/superpowers/specs/` (u. a. Pixel-UI: `ui-pixel-art-and-production.md`; Assel-Sprite-Sheets / Godot: `assel-sprite-sheets-godot.md`); UI-Motion/Tokens/Transitions: `docs/ui_motion_system.md`, `docs/ui_transition_rules.md`, `docs/ui_animation_tokens.md` usw., Code unter `godot/ui/motion/`.
- Sichtbares Rennen (Zuschauer-Tempo): Der normierte Verlauf 0→1 im `RaceSimulator` (`godot/scripts/managers/race_simulator.gd`) zielt auf etwa 10–20 s Echtzeit (`_target_race_seconds`), abhängig von Streckenlänge und mittlerer Feldgeschwindigkeit.
- Globales Godot-UI-Theme (`godot/theme/game_ui_theme.tres`) und gemeinsamer Menü-Hintergrund im GUI-Stack (`godot/ui/gui_manager.tscn`, `MenuBackdrop` unter `UiScaleRoot`, `res://assets/backgrounds/crowd_bg.png`).
- Gettext-`.po`-Dateien: Zeilenumbrüche in `msgstr` als `\n` (ein Backslash); doppeltes Escaping (`\\n`) erzeugt sichtbare Backslashes und kaputte Zeilenumbrüche.
- UI-Präsentationstexte (Pre-Race, Track-Preview, Ergebnis-„Warum“) liegen in `OddsCalculator` (ehemals `RacePresentationCopy`; keine separate Datei mehr).
- Ergänzend zur Godot-Hauptversion existiert eine vereinfachte Browser-Umsetzung unter `web/` (Vanilla JS/CSS); es gibt keinen gemeinsamen Gameplay-Core mit Godot — Parität oder Portierungen sind bewusst und separat umzusetzen.
- Godot-Audio: `data/audio_manifest.json` wird vom `AudioManager` u.a. über `res://../data/audio_manifest.json` (Repo-Root) geladen; Kandidaten per `FileAccess.open` prüfen, nicht nur `file_exists`. Globaler UI-Soundtrack: eine Loop-Instanz `music.soundtrack.loop` (MP3 z.B. `terrarium_derby.mp3`), bei Screenwechsel nur Lautstärke anpassen, nicht neu starten; **Shop** spielt `music.shop.loop`, **Info** spielt `music.credits.loop` (gleiche Datei möglich); Race-Crowd/Scuttle bleiben separat synchronisiert. MP3-Loops: `AudioStreamMP3.loop` in `audio_manager.gd` (`_prepare_stream_for_playback`).
- GUI-Instanziierung: dynamische UI-Karten erst nach `add_child` mit `present()` (damit `@onready` greift); bei `UiFooterActionBar` in instanziierten Szenen direkt `primary_pressed.connect(...)` (`has_signal` hier unzuverlässig). Race-Offer-Flow: `RaceOfferSelectScreen` / `race_offer_select` in `gui_manager.gd`, Auswahl aus `RunState.race_offers` → `player_chosen_race_offer`, wie `main.gd` via `RunBranchResolver`/`RunState` (Legacy: `RaceOfferSelectPanel`).
- CI/Repo-Checks: `python3 scripts/check_ui_text_manifest.py` gleicht `data/ui_text_manifest.json` mit den UI-Textschlüsseln in den Gettext-Dateien ab (u. a. `godot/localization/en.po`).
