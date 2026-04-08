# Error And Fallback States

## Global
- Fehlende Screen-ID: auf Main Menu zurück + Warning-Toast.
- Fehlender Localization-Key: Schlüsselname anzeigen + Dev-Warnung.
- Fehlendes Audio/VFX-Event: stiller Fallback + einmalige Warnung.

## Screen-spezifisch
- `PreRace`: bei fehlenden Assels/Track Startbutton deaktivieren + klare Meldung.
- `Race`: bei Simulationsfehler Ergebnis als technischer Abbruch mit Retry.
- `Shop`: bei 0 Angeboten Fallback-Option “Weiter ohne Upgrade”.
- `Meta`: bei leerem Shop “Keine Freischaltungen verfügbar” statt leerer Karten.
- `Settings`: ungültige Werte clampen und visuell zurücksetzen.

## Confirm-/Risk-Fehler
- Abgebrochene Confirm-Dialoge ändern keinen Zustand.
- Doppelte Klicks in Confirm-Flow werden gedrosselt.
