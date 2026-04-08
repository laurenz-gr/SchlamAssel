# Meta-Progression Balance Risks

## Hauptrisiken
1. **Pflicht-Unlocks (Dominanzproblem)**
   - Symptom: 1-2 Unlocks sind immer optimal.
   - Gegenmassnahme: klare Nischen, Softcaps, gegensaetzliche Opportunity-Costs.

2. **Pool-Verwaesserung**
   - Symptom: neue Unlocks machen durchschnittliche Runs unklarer/schlechter.
   - Gegenmassnahme: kuratierte Buckets, nicht ungefilterte Einzelinhalte.

3. **Hidden Difficulty Spikes**
   - Symptom: fruehe Unlocks ziehen komplexe Events zu frueh ins Spiel.
   - Gegenmassnahme: Content-Tiers + Mindest-Run + Milestone-Gates.

4. **Grinding statt Lernen**
   - Symptom: Fortschritt nur ueber Menge, nicht ueber Skill.
   - Gegenmassnahme: Meilensteinboni fuer Beherrschung, Cap auf reine Mengenboni.

5. **Power Creep**
   - Symptom: Meta macht Runs trivial.
   - Gegenmassnahme: Fokus auf neue Optionen/Info statt Rohwerte.

6. **Challenge-Belohnung kippt ins Pflichtsystem**
   - Symptom: Spieler muessen Challenge spielen fuer Kernstaerke.
   - Gegenmassnahme: Challenge-Rewards nur Kosmetik/Codex/Sidegrade.

## Test-Metriken fuer Balancing
- Pickrate je Unlock
- Winrate je Archetyp und je Difficulty
- TW pro Stunde (median)
- Zeitpunkt "volles Grundspiel gesehen"
- Abbruchrate nach Niederlage
- Anteil Runs mit neuem Verhalten nach Unlock

## Warnschwellen (erste Richtwerte)
- Einzelunlock Pickrate > 65% ueber 200 Runs -> Dominanzverdacht
- Winrate-Sprung > 12 Prozentpunkte nach einem Unlock -> zu stark
- Median-Zeit bis erster spuerbarer Unlock > 25 Min -> zu langsam
- "Ich unlocke lieber nicht"-Feedback > 15% in Tests -> Poolproblem

## Gezielte Gegenmassnahmen
- Kosten anheben/senken in 2-4 TW Schritten
- Unlock in spaeteres Tier schieben
- Effekt von "flat power" auf "situational utility" umbauen
- Event-Bucket in zwei leichtere Buckets splitten

## Gefaehrliche Designfehler (zu vermeiden)
1. Unlocks, die fruehe Runs absichtlich verlieren lassen.
2. Endlose Prestige-Ebenen mit linearem Statwachstum.
3. Komplexitaetsspruenge ohne UI-Erklaerung.
4. Challenge-Modi als Pflicht fuer Kerncontent.
5. Belohnungsfenster ohne klare Begruendung, warum etwas freigeschaltet wurde.

## Priorisierung aus Risiko-Sicht
- **Must-have:** Dominanzmonitoring, Pool-Kuration, fruehe Komplexitaetsgrenzen
- **Kurz danach:** automatisierte Telemetrieberichte je Buildklasse
- **Spaeter:** adaptive Angebotsgewichtung fuer unterreprasentierte Unlocks
