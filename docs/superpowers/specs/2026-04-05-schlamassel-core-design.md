# SchlamAssel – Core Game Design Document (v0)

**Status:** Draft zur Review  
**Datum:** 2026-04-05  
**Zielplattform:** offen (dieses Dokument ist engine-agnostisch)

---

## 1. Vision und Nicht-Ziele

### Vision

SchlamAssel ist ein Roguelike über **Lesbarkeit, Risiko, Anpassung und Comebacks**: Der Spieler managt einen absurden Kellerassel-Rennstall in einer feuchten Miniaturwelt, **liest** Strecken und Quoten, platziert Wetten mit echtem Entscheidungsraum und nutzt begrenzte Ressourcen und Eingriffe, um aus schlechten Voraussetzungen **nachvollziehbare** Siege oder Soft-Fails zu erzeugen.

**Primäre Spannungsachse (Kern):** *Strecken- und Quotenlesen + Wetten* bestimmen den Lauf; Meta-Builds (Relics, Stall, Futter) **verstärken und variieren** diesen Kern, ersetzen ihn aber nicht.

**Pitch (nicht „Mario Kart mit Asseln“):** Eher *Balatro × Pferdewetten × Zug-/Aufbau-Roguelike* – mit **Terrarium-Biologie** als thematischem Kleber (Feuchtigkeit, Substrat, Stress, Gruppeneffekte).

### Nicht-Ziele (Version 0 / MVP-Kern)

| Nicht-Ziel | Begründung |
|------------|------------|
| Vollständiges Wettportfolio ab Tag eins | Balance und UI explodieren; schrittweise einführen (siehe Abschnitt 7, Phasen). |
| Tiefe Zucht-Simulation als Kern | Phase 2+; MVP kennt höchstens „einmalige Zucht- oder Mutations-Events“ als Reward. |
| PvP oder Live-Wettbörse | Fokus Einzelspieler-Roguelike. |
| Realistische Ökologie-Simulation | Realismus dient **Flavor und Regelableitung**, nicht 1:1-Simulation (siehe 1.3). |
| Permadeath ohne jede Milderung | Run-Verlust ja, aber **kein „Beheading“** durch einzelnes undurchschaubares Ereignis (siehe 10). |

### 1.3 Design-Rationale: Realismus vs. Spielbarkeit

Biologie (Feuchtigkeit, Aktivität, Einrollen, Gruppenverhalten) liefert **Namen, Bilder und Regelmotive**. Spielregeln sind bewusst **lesbar und telegraphiert**; wo Realismus Lesbarkeit schwächt, gewinnt Spielbarkeit.

---

## 2. Spielerfantasie und Ton

### Fantasy

Du bist Besitzer eines **lächerlichen, aber nachvollziehbaren** Rennstalls aus Kellerasseln. Die Welt ist klein, feucht, leicht kaputt (Keller, Terrarium, improvisierte Bahnen). **Gewinnen** fühlt sich an wie ein unfairer Coup gegen die Quoten; **Verlieren** soll sich anfühlen wie „hätte ich X gesehen“, nicht wie „das Spiel hat mich erwischt“.

### Ton

- **Do:** trockener Humor, sachliche Kommentatoren, liebevolle Details, klare UI-Wahrheit.  
- **Don’t:** grundlose Grausamkeit gegen Tiere als Pointe; **Zufall als Punchline** ohne Vorwarnung.

### Leitsatz

> Jeder Run erzählt die Geschichte eines lächerlichen, aber nachvollziehbaren Rennstalls.

---

## 3. Kernloop und Zeitbudget

### Dominante Aktivität pro Minute (Zielbild)

Im **Mittel** eines Runs: **Vorbereitung und Entscheid** (Strecke lesen, Assel wählen oder Scouten, Wette platzieren, 0–2 Loadout-Slots füllen) **> Dauer des Rennens als reine Beobachtung**. Das Rennen ist **Spannungsrelease und Prüfstein**, nicht ein Minuten langen Klick-Marathon.

### Sechs Schritte (pro Rundenzyklus)

1. **Infos sammeln** – Strecke, Wetter/Feuchtigkeit, sichtbare Gegner-Traits, Quoten, ggf. Scouting.  
2. **Wetten und/oder Aufstellen** – Eigene Assel einsetzen oder nur fremde Asseln bewerten; Einsatz und Wettart wählen.  
3. **Rennen** – verläuft in Segmenten/Events; begrenzte Spieler-Eingriffe möglich.  
4. **Belohnungen und Konsequenzen** – Auszahlung, Verletzung/Stress, Traits, Story-Events.  
5. **Stall umbauen** – Shop, Upgrades, Futter, Trainer, ggf. Relics.  
6. **Eskalation** – nächte Liga, härtere Buchmacher, neue Track-Tags, Druck (Miete, Reputation).

### Zeitrichtwerte (Designziel, nicht technisch fix)

| Phase | Zielrichtung |
|-------|----------------|
| Vorbereitung pro Rennen | 1–3 Minuten (wenn der Spieler tiefer optimiert, länger) |
| Rennen (Beobachtung) | ca. 20–60 Sekunden effektive Länge |
| Stall/Shop zwischen Runden | skalierbar; nicht länger als nötig für 1–3 klare Käufe/Upgrades |

---

## 4. Assel-Modell

### 4.1 Archetypen (unterscheidbar, nicht nur Zahlen)

Jede Assel hat einen **Archetyp** (starker Default für Event-Gewichte) plus 0–2 **Traits**. Archetypen sind **merkbar** im Rennen (andere Animationstexte, andere häufige Events).

| Archetyp | Rolle | Typische Stärke | Typische Schwäche |
|----------|--------|-----------------|-------------------|
| Sprinter | Kurze Distanz | Hohe frühe Pace | Ausdauer, lange Schlussgeraden |
| Kletterer | Vertikal/Struktur | Hindernisse, „Rinde“ | Glatte/enge Flächen ohne Grip |
| Tunnel-Assel | Abkürzungen | „Mulm“, Tunnel-Events | Offene, helle Segment-Typen |
| Schubser | Positionierung | Rempler, Spalten | Selbst Stress bei Chaos |
| Feuchtigkeitsliebhaber | Wetterkopplung | Regen, hohe RH | Trockenheit, „Lampen“-Events |
| Trocken-Resistent | Stabilität | Trockene Tracks | Nasse Events nutzen weniger |
| Rudel-Assel | Synergie | Bonus mit Stall-Kameraden im Feld | Alleingang schwächer |
| Panzer-Assel | Defensive | Einrollen, kurze Resistenzen | Top-Speed-Deckel |

### 4.2 Stat-Block (MVP)

Kernstats bleiben **wenige**, damit Builds aus **Kombinationen** entstehen, nicht aus Stat-Pixeln.

| Stat | Funktion (kurz) |
|------|------------------|
| **Sprint** | Pace in kurzen Segmenten |
| **Ausdauer** | Abbau von Pace über Distanz / lange Rennen |
| **Grip** | Erfolg in Kurven, Rinde, Schlamm |
| **Nervosität** | Varianz / Fehlerwahrscheinlichkeit |
| **Masse** | Rempler, Stabilität, manche Hindernisse |
| **Instinkt** | Erfolg bei „Reaktions“-Events (nach Telegraph) |

### 4.3 Verletzung, Stress, Traits

- **Verletzung:** reduziert temporär Stats oder sperrt Aktionen; selten **permanent** im MVP (eher „bis Run-Ende“ oder „bis Stall-Heilung“).  
- **Stress:** steigt durch Niederlagen, Überextension, bestimmte Events; hoher Stress erhöht Nervosität oder löst Fehlentscheidungen aus **mit Vorankündigung**.  
- **Neue Traits:** vor allem als **Belohnung oder Konsequenz** nach Rennen (Soft-Fail kann trotzdem Trait geben).

### 4.4 Modifikatoren pro Run (Kappung)

Damit Kombinationen lesbar bleiben:

| Ebene | Empfohlene Kappe (Designziel) |
|-------|-------------------------------|
| Aktive Items/Futter pro Rennen | 1–2 Slots |
| Passive Stall-/Relic-Effekte gleichzeitig | 3–5 „signifikante“ Passives; kleine Flavor-Boni bündeln |
| Sichtbare Trait-Zeilen pro Assel im UI | max. 4–5 inkl. Archetyp |

---

## 5. Strecke und Umwelt

### 5.1 Streckenparameter

| Parameter | Auswirkung |
|-----------|-------------|
| **Länge** (kurz/mittel/lang) | Anzahl Segmente, Ausdauer-Relevanz |
| **Feuchtigkeit** (niedrig–hoch) | Aktivität, Grip, manche Event-Pools |
| **Substrat** (Kork, Erde, Moos, Sand, …) | Grip, Tunnel, Staub |
| **Enge** | Rempler, Überholen, Gruppenverhalten |
| **Licht/Stressoren** (z. B. Lampe, Schatten) | Nervosität, Telegraphing für Raubtier-Events |
| **Hindernisdichte** | Kletterer vs. Sprinter |

### 5.2 Prozedurale Variation (Run)

Pro Run variieren: **Bahn-Architektur-Tags**, **Wetter**, **Publikums-/Sponsor-Modifikatoren** (leicht), **Gegnerstall-Archetypen**, **aktive Event-Regeln** (z. B. „keine Tunnel in Runde 3“). Variation bleibt in **nachvollziehbaren Grenzen**: der Spieler sieht **Streckenprofil und Tag-Liste** vor dem Start.

### 5.3 Boss-Strecken (Endgame-Auszug)

Bossrennen = **Sonderregel-Sets**, nicht nur höhere Zahlen.

Beispiele (Flavor): Wüstenstrecke (Trockenstress), Laborbahn (Licht + Glas), Kinderzimmer mit Bauklötzen (hohe Hindernisdichte), Frosch-Terrarium (extreme Feuchtigkeit + Raubtier-Telegraph).

---

## 6. Renn-Auflösung

### 6.1 Struktur

Ein Rennen = **Kette von Segmenten** (6–15 je nach Länge). Jedes Segment:

1. **Telegraph** (optional, bei gefährlichen Events Pflicht)  
2. **Auflösung** – Event zieht aus Pool mit Gewichten (Assel-Stats, Track-Tags, Segment-Typ)  
3. **State-Update** – Position/Tempo/Moral/Debuffs  
4. **Exit** – nächstes Segment oder Ziel

### 6.2 Event-Engine (konzeptionell)

- **Pools** pro Segment-Typ (Gerade, Kurve, Hindernis, Gruppe, Umwelt, „Chaos“).  
- **Gewichtung:** Basisgewicht × Modifikatoren aus Assel-Archetyp, Traits, Track-Parametern, aktuellem Stress.  
- **Anti-Spam:** Kategorie-Cooldowns (z. B. nach „Vogelschatten“ kein zweites Raubtier-Event im nächsten Segment).  
- **Kontrollierte Zufälligkeit:** keine reinen „alles ändert sich“-Events ohne Telegraph, außer in niedrigen Stakes-Trainingsläufen (optional).

### 6.3 Telegraphing-Regeln

| Schwere | Regel |
|---------|--------|
| Niedrig | Kann ohne Vorwarnung auftreten (kleine Positionsänderung) |
| Mittel | 1 Segment Vorwarnung (Icon + Kurztext) |
| Hoch | 1–2 Segmente Vorwarnung; bei In-Race-Aktionen muss Reaktion **möglich** sein, wenn Spieler Ressource hat |

### 6.4 Beispiel-Events (12)

| # | Event | Segment-Typ | Telegraph | Effekt (typisch) |
|---|--------|-------------|-----------|------------------|
| 1 | Feuchte Furche | Gerade | nein | Grip-Check, Feuchtigkeitsliebhaber profitieren |
| 2 | Moos-Abschnitt | Kurve | nein | Grip hoch; Trocken-Asseln leiden leicht |
| 3 | Kieselrutsch | Hindernis | mittel | Masse/Grip testen; Failure = Position -1 |
| 4 | Trockenlampe | Umwelt | mittel | RH sinkt temporär; Feuchtigkeitsliebhaber leiden |
| 5 | Vogelschatten | Umwelt | hoch | Instinkt; Failure = starker Rückstand oder kurz „Eingefroren“ |
| 6 | Rempler-Konvoi | Gruppe | nein | Masse/Schubser-Vorteil |
| 7 | Tunnel-Spalt | Spezial | mittel | Tunnel-Assel: Shortcut; andere: Umweg |
| 8 | Futterrest im Mulm | Spezial | nein | „Aasfinder“-Trait: kleiner Pace-Boost |
| 9 | Geruchsspur Fressfeind | Gerade | hoch | Nervosität steigt; Panzer kann sich einrollen |
|10 | Enge Röhre | Kurve | nein | Enge hoch; Überholen schwer |
|11 | Sandwirbel | Hindernis | mittel | Sicht/Instinkt-Check |
|12 | Ziellinie-Sprint | Schluss | oft telegraphiert | Sprint vs. Ausdauer Finale |

*(Namen und Werte sind balancing-offen; Struktur ist verbindlich für Lesbarkeit.)*

---

## 7. Wettsystem

### 7.1 MVP: zwei bis drei Wettarten

| Wettart | Beschreibung | Lernziel für Spieler |
|---------|--------------|----------------------|
| **Siegwette** | Auf Platz 1 einer gewählten Assel | Basis, klare Quoten |
| **Platzierungswette** | Top-3 / „platziert“ (definierter Cut) | Risiko streuen, schwächere Favoriten nutzen |
| **Prop (eine)** | Eine klare Ja/Nein-Prop z. B. „überlebt Segment Hindernis 3 ohne Sturz“ oder „rollt sich mindestens 2× ein“ | Lesbarkeit von Traits trainieren |

**Designregel:** Props müssen **vor dem Start** exakt definiert und im UI referenzierbar sein (kein Nachinterpretieren).

### 7.2 Erweiterungsliste (Phase 2+)

- Sprint-Segment-Wetten, Team-/Stall-Wetten, Akkumulatoren über mehrere Rennen, Spezialziele („kein Vogelschatten-Treffer“), Side-Markets zu Gegnerstall.

### 7.3 Odds-Modell (konzeptionell)

**Intern:** Modell schätzt Sieg-/Platzierungs-/Prop-Wahrscheinlichkeit aus Assel-Stats, Archetyp, Track-Tags, bekannten Traits, ggf. verstecktem Bias.  
**Extern (angezeigt):** Quote = Funktion aus interner Wahrscheinlichkeit + **Spread** (Hausvorteil) + **Run-Bias** (z. B. Buchmacher passt nach vielen Gewinnen an).

**Edge für den Spieler:** entsteht durch **bessere Information** (Scouting), **Streckenverständnis** und **Synergien** (eigene Assel + Track), nicht durch reines Ausnutzen von Bugs.

**Anti-Trivialität:** steigender Spread oder dynamischer Bias in späteren Ligen; seltene „True Odds“-Reveal als **Wissens-Reward**, nicht als Standard.

---

## 8. In-Race-Agency

### 8.1 Prinzip

Eingriffe sind **begrenzt**, **kosten Ressourcen** (Feuchtigkeit, Item-Charges, Stress) und sind nur dort stark, wo **vorher telegraphiert** wurde, wenn die Schwere hoch ist.

### 8.2 Beispiel-Aktionen (MVP-Pool)

| Aktion | Effekt (Richtung) | Kosten / Limit |
|--------|-------------------|----------------|
| Feuchtigkeits-Spray | RH lokal kurz erhöhen; hilft Feucht-Traits | Feuchtigkeit + 1 Charge |
| Tempo-Schub | Sprint-Segment-Boost | Stress +1 oder Item |
| Sandwurf (regelkonform?) | Stört Verfolger in enger Passage | Item, Risiko Reputation |
| Tunnel-Shortcut aktivieren | Nur wenn Event „Tunnel“ offen | Trait/Item-Voraussetzung |
| Einrollen (Defensive) | Kurze Resistenz vs. Rempler/Schatten | Cooldown, reduziert Pace danach kurz |

### 8.3 Fairness

- Max. **1–2** Spieler-Eingriffe pro Rennen im MVP, außer Relics explizit erweitern (Phase 2).  
- Keine Aktion darf **alle** Unsicherheit eliminieren; sie verschiebt oder mildert **lesbare** Risiken.

---

## 9. Ökonomie und Run-Druck

### 9.1 Ressourcen (Hybrid-Empfehlung aus Brainstorming)

| Ressource | Rolle |
|-----------|--------|
| **Geld** | Wetten, Shop, Heilung, manche Scout-Käufe |
| **Feuchtigkeit** (oder „Terrarium-Energie“) | Spray, Stall-Upgrades, manche Trainings – **thematisch** verankert |
| **Stress oder Reputation** (Krise) | Überextension bestraft; Sponsoren/Shop-Preise/Quoten-Spreads |

Nur **zwei** Hauptressourcen aktiv führen; die dritte ist **Krisenleiste**, nicht überall parallel spendbar.

### 9.2 Einnahmen und Ausgaben

- **Einnahmen:** gewonnene Wetten, Sponsor-Trigger (Soft), Verkauf überschüssiger Items.  
- **Ausgaben:** Stallmiete (Run-Druck), Heilung, Scouting, Shop, Strafen bei Regelbruch (Sandwurf-Skandal etc.).  
- **Schulden/Kredit** (optional, Phase 1.5): immer mit **sichtbarem** Timer und Konsequenzkette, nie als Einzel-RNG-Instant-Death.

### 9.3 Anti-Grind

Eskalation über **Liga, Buchmacher-Härte, Track-Komplexität**, nicht über endloses Repetieren ohne Druck.

---

## 10. Comebacks und Anti-Willkür

### 10.1 Roguelike-Prinzipien (Übertrag)

- **Prozedurale Variation** ja; **„aus dem Nichts“ tot** nein.  
- **Permadeath mit Milde:** Run kann enden, aber einzelne Niederlagen liefern **Pivot-Pfade** (Trait, Sponsor, Billig-Heal, Billig-Wette).  
- **Agency vor Pech:** Notfallfutter, Umbau, Tausch, improvisierte Assel (Flavor) als **sichtbare Optionen**, nicht als versteckter Retter.

### 10.2 No-Beheading-Regeln (hart formuliert)

1. Kein einzelnes Event ohne Telegraph darf **Run beenden** (Bankrott ist Ketten- oder Entscheidungssache).  
2. **Bankrott** nur durch nachvollziehbare Kette: z. B. Wetten + Schulden + keine Ausweichoption (Spieler hat vorher **mindestens eine** Ausweichspur gesehen, auch wenn nicht genutzt).  
3. Jede **Niederlage** liefert **Post-Mortem-Zeile(n)**: welche 2–3 Faktoren dominierten (Track, fehlendes Trait, Quote-Overconfidence).

### 10.3 Soft-Fail-States (gewollt interessant)

- Zweiter Platz mit **Sponsor trotzdem**, wenn Bedingung erfüllt.  
- Verlorene Wette, aber **Mutation/Trait** als Trostpreis.  
- Verletzter Sieg: Sieg zählt, aber Stallzeit kostet.

---

## 11. Metaprogression

### 11.1 Wissen vor Zahlen

Priorität: Unlocks, die **neue Informationen, Track-Tags, Prop-Typen, Scouting-Tiefe, Kommentar-Levels** freischalten – nicht permanente „+10 % Speed“.

**Beispiele für Wissens-Unlocks:**

- „Feuchtigkeitsgradient“ auf Streckenanzeige  
- Erweiterte Historie: letzte 3 Events pro Assel  
- Mentor-Zeile: erklärt eine Quote-Komponente pro Run einmalig  
- Neue Wett-Props **als Kategorie**, nicht als reiner Schaden-Boost

### 11.2 Optionale kosmetische / Komfort-Meta

Später: Skins, Stall-Deko, schnellere UI – klar getrennt von **Fairness**.

---

## 12. Phasen-Roadmap

| Phase | Inhalt | Testbarkeit |
|-------|--------|-------------|
| **MVP-Kern** | 3–5 Assel-Archetypen, 1 Liga, 6–10 Segment-Typen, 10–15 Events, 2–3 Wettarten, 2 Ressourcen + Krisenleiste, Stall-Shop minimal, Post-Mortem | Ein Rennzyklus Ende-zu-Ende spielbar denkbar |
| **Phase 1.5** | Mehr Tracks, Buchmacher-Bias, Sponsoren, Schulden mit Timer, erweiterte Props | Ökonomie-Stresstests |
| **Phase 2** | Zucht/Mutationstiefe, mehr Wettarten, Relic-Breite, Teamwetten | Meta-Build-Diversität |
| **Phase 3** | Boss-Ligen, narrative Endings, Challenge-Modi | Replay-„Endgame“ |

Roster-Philosophie: **kleiner Pool pro Run** (3–5 eigene Assel), nicht 50 Stück gleichzeitig pflegen.

---

## 13. Offene Designfragen (für Playtests)

1. Gewichtung: Wie viel **reine Wett-Only-Runden** (ohne eigene Assel) vs. **Pflicht-Stall-Assel**?  
2. Ist **Sandwurf** thematisch/Marketing-riskant – lieber ersetzen durch „regelkonformen“ Mechanismus?  
3. Wie transparent sollen **interne Odds** in Tutorial-Modus sein (Schieberegler „Anzeige: Lehrreich / Standard / Hardcore“)?  
4. **Länge eines Runs** in Minuten für Zielgruppe (15 / 45 / 90)?  
5. Soll **Einrollen** Immunität oder nur Damage-Reduktion sein (Balance gegen No-Beheading)?

---

## 14. Nächste Schritte nach diesem Dokument

- **Nutzer-Review** dieser Datei (siehe Abschnitt 15).  
- Danach optional: **Playtest-Plan** (Szenarien, Metriken: „fühlt sich Niederlage lehrreich an?“) statt Implementation-Plan, solange kein Code-Scope festliegt.  
- Wenn Code-Start gewünscht: separates technisches Architektur-Dokument (Simulationstakt, Speicherformat, UI-Screens). **Aktueller Implementierungsplan (MVP Vertical Slice):** [docs/superpowers/plans/2026-04-05-schlamassel-mvp-implementation.md](../plans/2026-04-05-schlamassel-mvp-implementation.md).

---

## 15. Review-Checkliste für den Autor / Stakeholder

- [ ] Primäre Spannungsachse (Wetten + Lesen) ist akzeptiert; Meta bleibt sekundär.  
- [ ] MVP-Umfang (Abschnitt 12) ist realistisch für erstes spielbares Experiment.  
- [ ] No-Beheading-Regeln (10.2) sind ethisch und spielerisch ok.  
- [ ] Ressourcen-Trio (9.1) oder Alternative gewählt.  
- [ ] Ton (Abschnitt 2) passt zur Zielgruppe.  
- [ ] Offene Fragen (13) priorisiert oder beantwortet.

---

## Änderungshistorie

| Datum | Version | Notiz |
|-------|---------|--------|
| 2026-04-05 | 0.1 | Erstfassung nach Brainstorming-Plan |
