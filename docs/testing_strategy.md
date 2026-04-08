# Teststrategie fuer SchlamAssel (Godot 4)

## Kurzfassung

Dieses Projekt nutzt ein pragmatisches TDD-System mit klarer Risiko-Priorisierung statt Coverage-Fetisch:

- **Red -> Green -> Refactor** fuer Logik mit hoher Fehlerkosten (Quoten, Simulation, Run-State, Save/Load, Meta-Progression).
- **Deterministische Tests** durch Seed-Injektion, kontrollierte Fixtures und isolierte Dateipfade.
- **Testpyramide**: viele Unit-Tests, gezielte Integrations-Tests, wenige schnelle Smoke-Tests, strukturierte manuelle Playtests.
- **Regression zuerst dort**, wo Bugs teuer sind: Geld-/Wettlogik, Persistenz, Zustandsuebergaenge, Content-Integritaet, Lokalisierung.

## Framework-Empfehlung

Empfohlenes Hauptframework fuer Godot 4 ist **GUT (Godot Unit Test)**, kombiniert mit den bereits vorhandenen headless Dev-Skripten.

Warum GUT hier passt:

- Es ist in Godot-/GDScript-Projekten verbreitet und fuer Unit- sowie Integrationsnahe Tests praktikabel.
- Es laesst sich im Editor und headless in CI ausfuehren.
- Es unterstuetzt strukturierte Test-Suites, Setup/Teardown und aussagekraeftige Testreports.
- Es ist fuer Solo-Indie-Workflows leichtgewichtig genug.

Ergaenzend bleiben projektspezifische Smoke-/Validator-Skripte sinnvoll (z. B. UTF-8-Guard, UI-Scene-Smoke), weil sie sehr schnell sind und reale Asset-/Scene-Pfade pruefen.

## Ziele des Systems

- Langfristige Stabilitaet trotz haeufiger Content- und Balancing-Iterationen.
- Fruehe Erkennung von Regressionen in Kernsystemen.
- Sichere Refactors durch Verhaltens-Tests gegen oeffentliche Schnittstellen.
- Wartbarkeit fuer ein Solo-Projekt mit begrenzter Zeit.

## Testarten und Grenzen

- **Unit**: reine Logik/Regeln, deterministic by default.
- **Integration**: Zusammenspiel mehrerer Systeme (z. B. RunState + RewardGenerator + GameState).
- **Smoke**: sehr schnelle Start-/Lade-/Flow-Pruefungen, keine tiefen Assertions.
- **Regression**: reproduzierter Bugfall wird als dauerhafter Testfall konserviert.
- **Manuell**: Spielspass, Balancing-Gefuehl, Lesbarkeit unter Stress, Audio-/VFX-Wirkung.

## Strenge TDD-Pflicht

Streng test-first (Red zuerst) fuer:

- Quotenberechnung und Auszahlung
- Rennsimulation-Kernlogik
- Run-State-Uebergaenge
- Save/Load und Migration
- Meta-Progression/Unlock-Logik
- Datenvalidierungsregeln

## Prototyping zuerst, dann Tests

Prototyping vor TDD ist erlaubt fuer:

- neue VFX-/Audio-Ideen
- UI-Layout-Exploration
- neue Event-Ideen mit noch unklarem Design

Regel: Sobald Verhalten feststeht, wird der Prototyp durch reproduzierbare Regression-/Integrations-Tests abgesichert.

## Determinismusstrategie

- RNG nicht direkt verstreut nutzen, sondern ueber Seed-Injektion (`RandomNumberGenerator` mit fixem Seed).
- Standard-Seed-Sets fuer Regressionen definieren (z. B. 1337, 98765, 20260405).
- Fixtures klein halten und feste Reihenfolgen erzwingen.
- Keine unkontrollierten Dateisystemeffekte: Testdaten in separaten Testpfaden.
- Zeit-/Delay-Logik in Tests nicht "abwarten", sondern Tick/State explizit treiben.

## CI-/Automatisierung (Indie-light)

- Lokal bei Aenderungen:
  - geaenderte Unit/Integration-Tests
  - `validate_resources.gd`, `validate_localization.gd`
- Vor Merge oder Meilenstein:
  - komplette Smoke-Checks
  - Regression-Suite laut `data/regression_suite_manifest.json`
- Schnell halten:
  - Smoke-Suite strikt klein, Ziel <5 Minuten.
  - Teure explorative Tests nur manuell oder vor Release.

## Was nicht automatisiert wird

- "Macht der Run Spass?" (qualitativ, subjektiv, kontextabhaengig)
- Balancing-Gefuehl und Spannungskurve
- visuelle Politur/Animationseindruck
- Audio-/VFX-Wirkung im Gesamtspiel
- Lesbarkeit im echten Spielstress

Diese Punkte bleiben manuell, weil automatische Assertions hier meist fragil sind und False Confidence erzeugen.

## Anti-Patterns (vermeiden)

- Tests gegen private Details statt oeffentlichem Verhalten.
- Unkontrollierter RNG in Tests.
- Pixelgenaue, fragile UI-Tests.
- "Playability" als Unit-Test erzwingen.
- Fehlende oder ueberladene Fixtures.
- Tests ohne klaren Fehlernutzen.
- Bugs fixen ohne reproduzierenden Regressionstest.

## Empfohlene Einfuehrungsreihenfolge

1. Testinfrastruktur / Framework
2. Datenvalidierung
3. Quoten- und Simulationskern
4. Run-State
5. Save/Load
6. Lokalisierung
7. UI-Flow-Smoke-Tests
8. Manuelle Playtest-Checklisten
