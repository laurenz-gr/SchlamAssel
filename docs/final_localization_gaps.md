# Final Localization Gaps

## Befunde
- Sprache DE/EN und Persistenz sind vorhanden.
- Slice-kritische Lücke: einige `tscn`-Literals (v. a. `meta_screen.tscn`) statt konsequenter Key-Nutzung.
- Fehlende Produkt-Keys für neue Pflichtscreens (Pause, Confirm, Victory/GameOver im aktiven Flow).

## Konkrete Lücken
- Main Menu: Keys für `Continue`, `Credits`, `Quit`, `Version`.
- Pause Menu: alle Kernaktionen + Warntexte.
- Confirm Dialog: generische Titel/Body/CTA-Keys.
- Endscreens: aktive `ui/`-Version mit vollständigen Keys.
- Run Summary: kompakte Erklär-Keys.

## UTF-8/Umlaute
- Deutsche Texte mit Umlauten ausliefern (`für`, `außer`, `später`).
- Keine ASCII-Ersatzformen in finalen UI-Strings.

## Priorität
- Muss vor nächstem Playtest: alle neuen slice-kritischen Screens key-basiert.
