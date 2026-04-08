# Playtest Checklist - Vertical Slice

## Setup
- [ ] Build startet auf Title Screen ohne Fehler
- [ ] Audio ist hörbar, aber nicht übersteuert
- [ ] Session dauert zwischen 3 und 5 Minuten

## Kernloop
- [ ] Run starten funktioniert direkt
- [ ] Pre-Race ist verständlich (Assel + Track + Stats)
- [ ] Wette kann sauber platziert werden
- [ ] Rennen ist lesbar (wer führt, wer verliert)
- [ ] Ergebnis ist nachvollziehbar
- [ ] Upgrade-Auswahl fühlt sich relevant an
- [ ] Übergang ins nächste Rennen funktioniert
- [ ] Nach Rennen 3 endet der Run korrekt
- [ ] Neustart zum Titel funktioniert

## Playtest-Ziele
1. **Wetten + Zuschauen + Builden spannend genug?**
   - [ ] Spieler möchte direkt einen zweiten Run starten
   - [ ] Spieler nennt mindestens einen "spannenden Moment"
2. **Asselunterschiede schnell verständlich?**
   - [ ] Spieler kann nach Rennen 1 Unterschiede benennen
3. **Quoten fair und interessant?**
   - [ ] Spieler empfindet Außenseiter-Entscheidungen als riskant aber lohnend
4. **Run kurz genug für Wiederholungen?**
   - [ ] Kein Abschnitt fühlt sich unnötig lang an
5. **UI klar genug?**
   - [ ] Kein kritischer Schritt benötigt externe Erklärung

## QA-Smoke
- [ ] Kein Softlock zwischen Phasen
- [ ] Keine Null-Referenzfehler in der Konsole
- [ ] Budget kann nicht unter 0 fallen
- [ ] Win/Lose-Ende konsistent mit Run-Verlauf

## Slice-02 Zusatzchecks
- [ ] Pre-Race-Event wird vor jeder Wette klar angezeigt
- [ ] Mid-Race-Events treten sichtbar auf und wirken spürbar
- [ ] Post-Race-Event ist im Ergebnisblock verständlich erklärt
- [ ] Why-you-won/Why-you-lost Block ist ohne externe Erklärung lesbar
- [ ] Titelbildschirm zeigt Meta-Status und letzte Runs
- [ ] Endscreen zeigt neue Unlocks korrekt an
- [ ] Nach Neustart bleiben Unlocks und History erhalten
