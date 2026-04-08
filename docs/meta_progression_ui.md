# Meta-Progression UI / UX

## UX-Prinzipien
- Niederlage endet mit positivem Fortschrittsmoment.
- Jede Freischaltung zeigt klar: **was**, **warum**, **wie nutzbar**.
- Keine Informationslawine: erst Reward, dann Unlocks, dann tiefe Details.

## Screen 1: Run-End Reward Screen (Pflicht)
### Ziel
Emotionaler "ich habe etwas erreicht"-Moment direkt nach jedem Run.

### Inhalt
1. Ergebnisheader (Sieg/Niederlage, kurzer Flavor-Text)
2. TW-Gesamtgewinn prominent
3. Aufschluesselung:
   - Basis
   - Rennen abgeschlossen
   - erfolgreiche Wetten
   - Event-Interaktionen
   - Siegbonus / Catch-up Bonus
4. "Neu freigeschaltet"-Leiste
5. CTA:
   - `Weiter zum Unlock-Hub`
   - `Sofort naechster Run` (falls kein neuer Unlock verfuegbar)

### Feedback
- UI: Zahlen zaehlen in 0.6-0.8s hoch.
- SFX: kurzer Reward-Chime + separater Unlock-Ping.
- VFX: kleine Partikelwolke am TW-Icon, keine Fullscreen-Explosion.

## Screen 2: Unlock-/Codex-Screen (Pflicht)
### Tabs
- `Freischalten`
- `Codex`
- `Statistik`
- `Challenges`

### Freischalten-Tab
- 3 Kartenangebot pro Session
- Karte zeigt:
  - Name + Kategorie
  - Kosten
  - Effekt in 1-2 Zeilen
  - "Fuegt zum Pool hinzu: ..."
  - Risiko-Hinweis (z. B. "hoeherer RNG-Anteil")
- Aktionen:
  - `Freischalten`
  - `Angebot neu mischen (1x frei)`

### Codex-Tab
- Filter nach Kategorie (Trait, Relikt, Event, Wette, Strecke)
- Status: `unbekannt`, `freigeschaltet`, `bereits in Run gesehen`
- jedes Element mit Synergie-Hinweisen

### Statistik-Tab
Mindestens 5 Werte, hier 8:
- Runs gestartet
- Runs gewonnen
- Siegesquote
- Gesamt-TW verdient
- beste Bankroll
- erfolgreichste Wettart
- Events geloest gesamt
- haeufigster Archetyp

### Challenges-Tab
- Modus-Karten mit Voraussetzungen und Belohnungstyp
- klares Label: "optional" und "kein Pflichtfortschritt"

## UX-Flows
1. Run Ende -> Reward Screen -> Unlock-Hub (falls TW reicht)
2. Unlock ausgewaehlt -> Mini-Preview -> in Codex markiert
3. Spieler kann direkt aus Unlock-Hub einen neuen Run starten

## Fehlermodi und Edge Cases
- Nicht genug TW: Button disabled + Tooltip "noch X TW noetig"
- Volles Inventar/Poollimit: Hinweis "wird als waehlbarer Slot behandelt"
- Offline/Savefehler: non-blocking Toast + Retry beim Verlassen des Screens

## Priorisierung
- **Must-have naechster Slice:** Reward Screen, Freischalten-Tab, Kernstatistik
- **Kurz danach:** Codex mit Filtern, Challenges-Tab
- **Spaeter:** tiefe Heatmaps, erweiterte Verlaufsgrafiken
