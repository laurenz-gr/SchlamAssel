# Meta-Progression Design (Godot 4)

## Zielbild
Dieses System gibt nach jedem Run einen klaren Fortschrittsmoment, ohne Runs ueber permanente Zahlenvorteile zu trivialisieren. Fortschritt bedeutet vor allem:
- mehr Optionen
- mehr Lesbarkeit/Planbarkeit
- mehr spielbare Stilrichtungen
- mehr freiwillige Herausforderung

## Hauptressource
**Terrarium-Wissen (TW)** ist die zentrale Meta-Waehrung.

Warum TW:
- passt thematisch zu Asselzucht, Streckenkunde und Wettbeobachtung
- kann in Sieg **und** Niederlage glaubhaft verdient werden
- unterstuetzt das Leitmotiv "ich werde schlauer, nicht nur staerker"
- vermeidet Pay2Win-/Power-Creep-Gefuehl

## Kern-Loop nach jedem Run
1. Run endet (Sieg oder Niederlage).
2. Reward-Screen zeigt TW-Ertrag transparent nach Quellen.
3. Meilensteine/Challenges werden geprueft.
4. Freigeschaltete Inhalte werden als "Neu im Codex" und optional "Jetzt aktiv" angezeigt.
5. Spieler waehlt (bei waehlbaren Unlocks) 1 Upgrade aus Angebot.
6. Persistenz speichert atomar Unlocks, Statistiken, Reward-Log.

## Progression-Saeulen
1. **Automatische Freischaltungen (Onboarding):**
   - Entsperren Grundsysteme in sinnvoller Reihenfolge.
   - Keine Kaufentscheidung fuer elementare Lesbarkeit.
2. **Waehlbare Unlocks (Agency):**
   - Spieler waehlt bewusst neue Spielweisen.
   - Fokus auf neue Traits/Relikte/Wettformen/Events.
3. **Meilensteine (Skill + Erfahrung):**
   - Belohnen Beherrschung, nicht stumpfes Wiederholen.
4. **Challenges / Schwierigkeit:**
   - Optional, mit Belohnungen in Richtung Vielfalt/Kosmetik/Codex.

## Fruehspiel und Lernpfad
### Startzustand (Run 1)
Aktiv von Beginn an:
- 2 Basis-Wettarten
- kleines, sauberes Trait-/Relikt-/Event-Poolset
- 1 Basis-Streckenset
- Reward-Screen mit TW-Aufschluesselung

### Geplante Komplexitaetskurve
- **Runs 1-3:** Fundament + klare Rueckmeldung
  - erstes Event-Set, erstes bewusstes Unlock
  - keine ueberschneidenden "Noob-Fallen"
- **Runs 4-7:** volles Grundspiel sichtbar
  - groesstenteils alle Basis-Wetttypen, mehrere Track-Mods, erster Archetyp
- **Runs 8-12:** vertiefte Builds
  - Risk/Reward-Events, zweite Archetypenwahl, Challenge-Freischaltungen

Ziel: Nach ca. **6-8 Runs** sieht der Spieler das volle Grundspiel; danach erweitert sich die Tiefe ueber Spezialisierung und Herausforderungen.

## Unlock-Prinzipien
- Unlocks erweitern Pools nur, wenn sie klaren Mehrwert oder Synergie liefern.
- Neue Inhalte werden in **kuratierte Buckets** eingefuehrt (kein unkontrolliertes Pool-Aufblaehen).
- Unlocks haben "Soft-Preview": vor Kauf ist sichtbar, was sie dem Pool hinzufuegen.
- Problematische Unlocks koennen als "Opt-in Slot" statt globaler Pool-Erweiterung laufen.

## Unlock-Kategorien (Scope)
- Traits
- Relikte
- Strecken / Rennmodifikatoren
- Event-Pools
- Wettarten
- Komfortfunktionen
- Kosmetik
- Archetypen / Asselvarianten
- Challenge-/Difficulty-Modi

## Automatisch vs. waehlbar
**Automatisch:**
- Basis-Onboarding-Systeme (z. B. Reward-Breakdown, Codex, Event-Historie)
- erste sichere Inhaltsblocs, die keine Fehlentscheidung erzeugen
- Freischalt-Informationen mit "Warum freigeschaltet?"

**Waehlbar:**
- Build-praegende Inhalte (Traits, Relikte, Wettarten, Archetypen)
- optionale Schwierigkeit und Challenge-Modi
- Komfortfeatures jenseits des absoluten Baselinesets

Begruendung:
- Basissysteme sollen nicht von falschen Fruehentscheidungen abhaengen.
- Spielstil-Entscheidungen sollen bewusst und motivierend sein.

## Permanente Vorteile (klein und interessant)
Erlaubt:
- zusaetzliche Startwahl zwischen 2 Start-Relikten
- 1 zusaetzlicher Preview-Slot fuer naechstes Event (Infovorteil, kein Rohbuff)
- zusaetzlicher "Reroll fuer Wettangebot" 1x pro Run

Nicht erlaubt:
- grosse lineare Schadens-/Tempo-/Einkommensbooster
- Pflichtupgrades, die jede Meta-Route dominieren

## Erste langfristige Ziele
- "Stallmeister I": 12 unterschiedliche Unlocks aktiviert
- "Wettanalyst": 3 Wettarten in einem Run erfolgreich genutzt
- "Terrarium-Professor": alle Basis-Codex-Eintraege entdeckt
- "Nerven aus Chitin": erster Challenge-Sieg

## Kleinste funktionierende Version (MVP)
- TW als Ressource
- Reward-Screen mit Quellen
- 6 automatische + 6 waehlbare Unlocks
- 3 Meilensteine
- 1 Challenge-Mode
- persistente Run-Historie + 8 Kernstatistiken

## Ausbauversion (mittelfristige Tiefe)
- 18-24 Unlocks verteilt auf alle Kategorien
- 4 Challenge-Modi + 2 Difficulty-Stufen
- kuratierte Event-Pool-Buckets mit Aktivierungsschaltern
- Codex mit "Synergie-Hinweisen" und Statistik-Telemetrie
- saisonale/rotierende kosmetische Meta-Belohnungen (ohne FOMO-Design)
