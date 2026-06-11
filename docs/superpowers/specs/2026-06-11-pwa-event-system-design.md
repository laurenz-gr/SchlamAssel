# PWA-Event-System (Pre/Mid/Post) — Design

Status: freigegeben (Scope „faithful_core“, Darstellung „Event-Karte als Zwischenschritt“).
Godot bleibt Source of Truth; die PWA portiert die Logik nach TypeScript (keine Godot-Runtime).

## Ziel & Scope

Vollständiges Renn-Event-System in drei Zonen entlang des Run-Loops:

- **Pre-Race** (vor der Wette, **vor** Quotenberechnung)
- **Mid-Race** (im Tick, nonverbal über Icon + Lane-Hinweis)
- **Post-Race** (nach dem Ergebnis, kennt Platzierung)

Enthalten (faithful_core):
- Druck (`pressureValue`, Stufen 0–3 bei 30/55/80) → fließt in Renn-Varianz + Events.
- Klima-Streak (`wet`/`dry`/`mixed`, Restlänge) → gewichtet Pre-Events.
- Race-Temp-Modifikatoren (Odds-Mult, Reward-Bonus, Speed/Cornering-Bonus, Event-Chance-Delta), `nextRaceBudgetBonus`.
- Mid-Race-Aftereffects: Event-Arten erzeugen `event_*`-Mods fürs nächste Rennen.

Ausgeklammert (separat/später): unlock-gated Events (Meta = Stufe 4) und die volle `active_track_mods`-Maschinerie.

## Flow / Andockpunkte

```
stable → raceOffer → (select) → raceEvent (Pre-Karte) → preRace (Wette) → race → [post resolve] → result (Post-Karte) → shop → raceOffer …
```

- **Pre** wird in `raceEvent` genau einmal pro `raceIndex` aufgelöst (Marker `preEventResolvedFor`):
  `resetRaceTemporaryModifiers` → `nextRaceBudgetBonus` ins Budget buchen → Event picken+anwenden → Effekt-Chips aus Vorher/Nachher-Diff.
- **Mid** läuft in `RaceSim`; betroffene Lanes werden im Frame mitgegeben (Boost/Bremse) für nonverbale Cues.
- **Post** wird in `race.finish()` nach `settle` aufgelöst (Marker `postEventResolvedFor`), Payload landet im RunState; `result` zeigt die Karte.

## Determinismus

Eigener abgeleiteter Seed pro Renn-Index (wie Offers/Shop), nicht der laufende Stream — reproduzierbar und reihenfolge-unabhängig.

## UX-Revision (nach Gameflow-Analyse aus Spielersicht)

- **Pre-Event als Banner** auf dem Wett-Screen statt eigenem Vollbild-Gate (weniger „Weiter"-Klicks, Effekt direkt neben den Quoten). Auflösung passiert in `preRaceScreen` → „Fortsetzen" aus dem Menü ist damit konsistent.
- **Klima auf den Rennangebot-Screen** gezogen (informiert die Streckenwahl, statt erst danach zu erscheinen).
- **Druck selbsterklärend + steuerbar:** Klartext-Stufe + Hinweis „mehr Schwankung, Außenseiter schlagen öfter zu"; sicheres Meeting senkt Druck (−8), riskantes/Finale erhöht ihn (+6). Chips „Druck −/+" auf den Angebotskarten.
- **Notgroschen** (`BROKE_STIPEND = 3`): bei Budget 0 einmal pro Lauf gerettet (nur wenn es noch ein Rennen gibt) — verhindert Bankrott durch unbeeinflussbare Pech-Events.
- **Letztes Rennen:** Post-Events, die nur aufs nächste Rennen wirken (`nextRaceOnly`, z. B. Schwarzmarkt-Mod), werden im Finale ausgeschlossen.
- **Passive Events** bleiben bewusst passiv (Godot-treu); Entscheidungs-Events sind als späterer Ausbau vorgemerkt.

## Darstellung (selbsterklärend, keine Rohwerte)

- Event-Karte: Icon, Titel, kurze Beschreibung (aus Godot-`.po`) + **Effekt-Chips in Klartext**, generisch aus dem State-Diff erzeugt (z. B. „+2 T“, „Quoten +8 %“, „Druck +5“, „Klima: feucht (2)“). So immer wahrheitsgemäß.
- Mid-Race: Icon-Callout + kurzes Aufleuchten betroffener Lanes (Boost/Bremse), kein Fachjargon.
- Druck/Klima als Label-Stufe, nicht als nackte Zahl.

## Tests (Vitest, TDD)

- `pickPreRaceEvent`/`pickPostRaceEvent` deterministisch + Klima-/Rang-Gewichtung.
- `applyPreRaceEvent`: Druck/Odds-Mult/Reward/Budget korrekt verändert.
- `applyPostRaceEvent`: Rang-abhängige Budget-/Druck-Effekte.
- `raceVarianceScale`/`pressureLevel` Schwellen.
- `applyRaceAftereffects`: Event-Arten → geklemmte `event_*`-Mods.
- Resolve-Funktionen idempotent pro Renn-Index.
