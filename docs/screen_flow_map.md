# Screen Flow Map

## Aktueller aktiver Flow (`ui/`)
`Title -> MainMenu -> PreRace -> Race -> Result -> Shop -> PreRace (loop) -> Meta -> MainMenu`

## Ziel-Flow für Near-Final Slice
`Boot(optional) -> Title -> MainMenu -> (New Run | Continue) -> PreRace -> Race -> Pause(optional) -> Result -> (RunSummary) -> Reward/Shop -> ... -> Victory/GameOver -> MainMenu`

## Pflichtübergänge
- `Title -> Settings -> Title`
- `MainMenu -> Settings -> MainMenu`
- `RunScreens -> Pause -> Resume`
- `RunScreens -> Pause -> Confirm(MainMenu/Abandon) -> MainMenu`
- `Result final -> Victory/GameOver -> MainMenu`

## Modal-/Overlay-Flüsse
- Confirm-Dialoge blockieren Input im Basisscreen.
- Tooltip/Toast blockieren nicht.
- Unlock-Popup darf Endscreen-Flow nicht unterbrechen, sondern eingebettet sein.

## UI-Sackgassen (aktuell)
- Kein pausenbasierter Rückweg aus laufendem Rennen.
- Kein direkter Exit aus manchen Footer-Sekundäraktionen (Anzeige vorhanden, Verhalten uneinheitlich).
- Kein expliziter Endscreen-Zweig im aktiven UI-Pfad.
