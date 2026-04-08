# TDD-Workflow fuer den Alltag

## Ziel

TDD soll hier taeglich nutzbar sein, nicht dogmatisch bremsen. Deshalb gilt:

- strikt bei Kernlogik mit hohem Risiko,
- leichtgewichtig bei glue code,
- prototypisch bei unscharfen Designfragen, danach Regressionstest.

## Standardablauf (Red -> Green -> Refactor)

1. **Red**: kleiner, konkreter Test gegen oeffentliche Schnittstelle schreiben.
2. Test ausfuehren und echtes Fail verifizieren.
3. **Green**: minimalen Code schreiben, der nur diesen Test gruener macht.
4. Tests erneut ausfuehren.
5. **Refactor**: nur mit gruener Suite aufraeumen.

## Wann streng test-first Pflicht ist

- Quoten-, Wett- und Settlement-Logik
- Race-Sim-Rechenkern
- Run-State-Uebergaenge und Economy
- Save/Load, Profil, Migration
- Unlock- und Reward-Logik
- Datenvalidierung (Content + Localization)

## Wann Prototyping erlaubt ist

Zulaessig fuer:

- visuelle/spielerische Exploration (UI, Audio, VFX, Feel)
- neue Event-Ideen mit noch unstabilen Regeln

Verpflichtend danach:

- reproduzierbaren Bug/Use-Case in Testform gieessen
- Regressionstest anlegen
- erst dann refactoren/optimieren

## Bugfix-Workflow

1. Bugreport in reproduzierbaren Input uebersetzen (Seed, Daten, Steps).
2. Regressionstest schreiben (muss rot sein).
3. Fix implementieren.
4. Regressionstest + relevante Suite gruene machen.
5. Testfall-ID in `data/regression_suite_manifest.json` eintragen.

## Refactor-Workflow

1. Vor dem Refactor relevante Unit+Integration+Smoke-Subset gruene laufen lassen.
2. Falls Verhalten bisher ungetestet ist: zuerst Charakterisierungstest ergaenzen.
3. Refactor in kleinen Schritten.
4. Nach jedem Schritt schnell testen.
5. Finale Full-Suite vor Merge.

## Wenn Tests zu teuer/unpassend sind

Nicht alles automatisieren:

- Spielspass und Balancing-Fuehlbarkeit
- visuelle Politur und Timing-Wirkung
- subjektive UX-Verstaendlichkeit im Live-Spiel

Hier statt Unit-Test:

- kurze manuelle Checkliste
- reproduzierbare Seeds/Szenarien
- Beobachtungsprotokoll (was war besser/schlechter)

## Testdesign-Regeln

- Gegen Verhalten, nicht gegen private Felder.
- Ein Testfall = ein klarer Fehlernutzen.
- Seed/RNG explizit.
- Dateisystemzugriff nur ueber kontrollierte Testpfade.
- Keine langlaufenden Animation-Waits in Unit-Tests.

## Definition of Done pro Feature

- Kritische Logik durch Unit/Integration abgesichert.
- Mindestens ein negativer/Edge-Fall getestet.
- Relevante Regressionen dokumentiert.
- Smoke-Checks laufen lokal in vertretbarer Zeit.
