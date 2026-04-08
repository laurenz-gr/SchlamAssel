# Race UI — Text-Rewrite (Spielsprache)

## Erledigt (Code + `en.po` / `de.po`)

- `ODDS_EXPLAIN_QUAL_LINE` ersetzt numerisches `ODDS_EXPLAIN_LINE` im Hauptfluss.
- `UI_PRE_RACE_DETAILS_QUAL` ersetzt `UI_PRE_RACE_DETAILS` für Statistik-Klartext.
- `RESULT_WHY_QUAL_*` für narrative Kurz-Zusammenfassung.
- `UI_FINISH_*` für Finish-Karte.

## Stilregeln

- **Kurz**, **Aktiv**, **zweite Person** wo sinnvoll („Dein Ticket“).
- Zahlen nur, wo sie **unmittelbar** verstanden werden (Einsatz, Auszahlung, Platz 3 von 6).
- Keine Engine-Begriffe („Variance“, „Trait bonus“) in der Primärsicht.

## Noch zu prüfen

- `EVENT_ANNOUNCE_*` Strings auf Doppelungen mit Feed prüfen.
- Shop-Build-Texte (`UI_SHOP_BUILD_*`) bleiben eher meta — optional ausblenden im „Casual“-Modus (später).
