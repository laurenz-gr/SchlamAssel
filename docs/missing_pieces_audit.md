# Missing Pieces Audit (Near-Final Slice)

## Scope und Methode
- Audit-Basis: aktive Startszene `godot/ui/gui_manager.tscn`, UI-/Manager-Skripte, bestehende Tests und Manifeste.
- Produktmaßstab: kompletter Spielerfluss von Start bis Run-Ende und zurück ins Menü.
- Bewertung: `vorhanden`, `teilweise`, `fehlt (slice-kritisch)`, `fehlt (wichtig)`, `nice-to-have`.

## Kernsysteme: Ist-Stand

| Bereich | Status | Befund |
|---|---|---|
| Boot/Start | teilweise | Start über `ui/gui_manager.tscn` vorhanden; Splash/Boot-Flow fehlt. |
| Hauptmenü | teilweise | `Neuer Run`, `Meta`, `Settings` vorhanden; `Fortsetzen`, `Credits/Info`, `Version`, `Beenden` fehlen. |
| In-Run Kernloop | teilweise | `Pre-Race -> Race -> Result -> Shop` vorhanden; taktischer Betting-Flow stark reduziert. |
| Pause-State | fehlt (slice-kritisch) | Kein Pause-Screen, kein pausierter Spielzustand mit Menülogik. |
| Result/Erklärung | teilweise | Result-Screen vorhanden, aber in aktivem UI-Stack deutlich knapper als Legacy-Flow. |
| Victory/Game Over | fehlt (slice-kritisch) | In aktivem UI-Stack nicht vorhanden; Legacy-Endscreen existiert nur im alten `scenes/main`-Flow. |
| Meta-Progression | vorhanden | Meta-Screen mit TW-Ökonomie, Unlock-Shop und Historie vorhanden. |
| Settings | teilweise | Sprache funktioniert/persistiert; Audio- und UI-Scale-Regler UI-only (ohne Wirkung). |
| Lokalisierung | teilweise | DE/EN-Setup und Persistenz vorhanden; einige UI-Literals/uneinheitliche Key-Nutzung. |
| Audio/VFX | teilweise | Manager + Manifeste vorhanden; UI-Interaktionsfeedback inkonsistent in aktivem Stack. |
| QA/TDD | teilweise | Gute Daten-/State-Tests; Produktfluss-Tests für aktiven UI-Stack fehlen. |

## Essenzielle Spieler-Screens und Flows: Lücken

### Slice-kritisch fehlend
- Pause-Menü (inkl. Resume, Settings, Return-to-Menu, Run aufgeben mit Confirm).
- Echte Endknoten im aktiven Flow: Victory-Screen und Game-Over-Screen.
- Rückkehrfluss nach Run-Ende in klarer Produktform (Summary -> Endscreen -> Menü).

### Wichtig, aber sekundär
- Hauptmenü-Ergänzungen: `Fortsetzen` (nur wenn sauber unterstützt), `Credits/Info`, `Version`, `Beenden`.
- Confirm-Dialog-Standard für riskante Aktionen (Run aufgeben, Menü-Wechsel im Run).
- Run-Summary zwischen Rennen (kompakt, verständlich, replay-fähig).

## Fehlende technische Glue-Systeme
- Einheitlicher Menu-Stack/Modal-Manager im aktiven `ui/`-Stack.
- Transition-Regeln mit konsistentem Fade/Focus/Input-Lock.
- Standardisierte Confirm/Cancel-API statt Screen-eigener Ad-hoc-Flows.
- Fehler-/Fallback-States pro Screen (z. B. leere Offers, ungültige Bets, fehlende Assets).

## Integrationslücken (architektonisch)
- **Parallelwelten-Risiko:** Aktiver `godot/ui/*`-Flow und älterer `godot/scenes/main/*`-Flow existieren parallel, mit unterschiedlichen Feature-Tiefen.
- UI-Komponenten mit sekundären Aktionen sind teils nicht verdrahtet (`secondary_pressed` wird kaum genutzt).
- Overlay-Fähigkeiten existieren an mehreren Stellen (`UiRouter`, `GuiManager`, `TooltipManager`, `UnlockPopup`), aber ohne einheitliche Zuständigkeitsgrenzen.

## Produktkritische Entscheidung
- Für den nächsten starken Playtest muss der Slice **einen** kanonischen Flow besitzen.
- Empfehlung: `ui/`-Stack als Primärpfad behalten und fehlende End-to-End-Produktteile dort ergänzen; Legacy-Flow nur als Referenz nutzen.
