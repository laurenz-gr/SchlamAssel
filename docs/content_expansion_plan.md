# Content Expansion Plan (Run Depth)

## Zielbild
Die naechste Expansion soll Runs dichter statt laenger machen: mehr echte Entscheidungen pro 2-3 Minuten, staerkere Build-Abzweigungen und klar erkennbare Risiko-/Belohnungsboegen.

## Design-Prinzipien
- Mehr Agency: aktive Wahl zwischen sicheren und riskanten Knoten.
- Mehr Replayability: mehrere Build-Achsen (Feuchte, Hitze, Chaos, Koeder, Underdog, Checkpoint).
- Spannendere Fruehphase: bereits Rennen 1-3 mit nicht-trivialen Wettarten und Trackmods.
- Keine Dominant Strategy: starke Linien bekommen klare Gegenbedingungen.
- Produktionsrealismus: High-Impact/Low-Cost zuerst.

## Neue Kernsysteme
### 1) Run-Map mit Knoten
- Knotenarten: `race`, `elite`, `event`, `shop`, `boss`.
- Pro Abschnitt 2-3 Pfadoptionen mit Risiko-Labels.
- Elite-Rennen sind optional, geben aber bessere Relikt-/Budget-Rewards.

### 2) Risiko-Eskalation
- Neues Meta-System `Aufseherdruck`.
- Steigt durch illegale Mods, aggressive Wetten und bestimmte Events.
- Hoher Druck erzeugt Kontrollen/Strafereignisse statt sofortiger Niederlage.

### 3) Mikroklima-Serien
- Neues Meta-System `Feuchte/Trocken-Serie` ueber 3 Rennen.
- Erhoeht Vorhersagbarkeit bei weiter vorhandener Varianz.

### 4) Erweiterte Wetten
- Neue Wettarten: Top-2, Aussenseiter, Zwischenziel, Event-Ausloeser.
- Wetten greifen staerker in Buildentscheidungen ein (Traits/Relikte beeinflussen Odds).

## Priorisierung
### Must-have (naechster Slice)
- Run-Map (minimale Branching-Variante)
- 8 Traits, 6 Relikte, 6 Events
- 4 Trackmods (inkl. Koeder-Zwischenziele)
- 3 Wettarten (`top2`, `underdog_win`, `split_checkpoint`)
- 3 Sonderrennen inkl. 1 Boss
- Meta-Systeme: `Aufseherdruck`, `Feuchte/Trocken-Serie`

### Sehr sinnvoll danach (Slice 2)
- Event-Ausloesewette
- Erweiterte Boss-Phasen (mehr Rule-Swaps)
- Zusaetzliche Track-Art `toy_tunnels`
- Aktivierbares Relikt (`split_brain_coach`)

### Spaeter / Nice-to-have
- Team-/Stallwette
- Zweite Bossvariante
- Zusaetzliche Audio-Stings pro Sonderrennen

## Beste Implementierungsreihenfolge
1. Run-Map + Knotenlogik + Prioritaets-UI
2. Meta-Systeme (`Aufseherdruck`, `Feuchte/Trocken-Serie`)
3. Wettarten und Wettschein-UI-Erweiterung
4. Trackmods + Sonderregeln + Sonderrennen-Slots
5. Traits/Relikte (mind. Must-have Set) + Synergie-Tuning
6. Event-Pool-Erweiterung + Event-Gating nach Druck/Klima
7. Audio/VFX/Polish + Balancing-Iteration

## Kleinste Expansion mit grosser Wirkung
- Branching mit nur 3 Knotentypen (`race`, `event`, `shop`)
- Neue Wettarten: Top-2 + Zwischenziel
- 4 neue Traits + 3 neue Relikte + 3 neue Events
- 2 Trackmods (`wet_pockets`, `bait_checkpoints`)
- Einfacher Aufseherdruck (0-3 Stufen)

Warum das stark ist: sofort mehr Entscheidungen pro Run, fruehe Runs weniger trivial, geringe Asset-Last.

## Groessere Expansion (mittelfristig)
- Volle Knotenvielfalt inkl. Elite/Boss-Rennen
- 12 Traits, 9 Relikte, 8 Events, 5 Trackmods, 4 Wettarten
- Bossrennen mit Phasenwechseln und exklusiven Reliktdrops
- Vollstaendige Audio-/VFX-Bundles fuer Risiko-, Koeder- und Klimasysteme

## High-Impact / Low-Cost Empfehlungen
- `bet.top2` (nur UI/Logik, hoher Entscheidungswert)
- `meta.escalation_pressure` als numerische Leiste + Event-Gates
- `meta.moisture_cycle` als Run-Modifier-Banner
- Buchmacher-Events mit 2-Choice-Dialogen (ohne neue Race-Physik)
