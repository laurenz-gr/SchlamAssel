# Lokalisierungs-Testplan

## Ziel

Deutsch und Englisch bleiben vollstaendig, konsistent und UTF-8-stabil, inklusive Umlaute/ss und Platzhaltern.

## Automatisierte Pruefungen

1. **Key-Abdeckung**
   - Alle im Code/Content referenzierten Keys existieren in `de.po` und `en.po`.

2. **UTF-8 und Umlaut-Schutz**
   - Keine Replacement-Zeichen.
   - Umlaute/ss in relevanten DE-Strings vorhanden.
   - Keine ASCII-Ersatzformen in sichtbaren Texten wie `fuer`, `ausser`, `spaeter`.

3. **Placeholder-Konsistenz**
   - Pro Key identische Anzahl/Struktur von Platzhaltern in de/en.

4. **Layout-Smoke**
   - Kernscreens in de/en instanziieren, offensichtliche Overflow-Blocker melden.

## Manuelle Pruefungen

- Natuerlichkeit/Knappheit der deutschen UI-Texte.
- Lesbarkeit im laufenden Spiel unter Zeitdruck.
- Kontextqualitaet von Event- und Reward-Texten.

## Regression-Regeln

- Jeder lokalisierungsbedingte Produktionsfehler erzeugt neuen Regressionstest.
- Key-Umbenennungen nur mit gleichzeitigem Update in beiden Sprachen.
