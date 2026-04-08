# UI Accessibility + Readability

## Ziel
Die UI bleibt in hektischen Momenten lesbar, farbunabhaengig verstaendlich und auf mittleren bis kleinen Displays bedienbar.

## Lesbarkeitsregeln
- Min. Schriftgroesse fuer Fliesstext: 15.
- Zeilenlaenge fuer Fliesstext: 45-80 Zeichen.
- Hoher Kontrast zwischen Text und Panelhintergrund.
- Keine langen, unstrukturierten Textwaende auf Kernscreens.

## Kontrast
- Text zu Hintergrund mindestens visuell deutlich (an WCAG orientiert, auch wenn nicht strikt browserbasiert).
- Warning-Farben immer mit Icon + Label kombinieren.
- Disabled bleibt lesbar, nicht "weggegraut bis unsichtbar".

## Farb-/Form-Redundanz
Status niemals nur ueber Farbe:
- Risiko: Farbe + Warnsymbol + Textlabel
- Auswahl: Rand + Marker + Text
- Seltenheit: Farbe + Badge/Label

## Fokus und Navigation
- Sauberer Focus-Ring fuer Controller/Keyboard.
- Tab-/DPad-Reihenfolge entlang visueller Leselogik.
- Fokus springt bei Statewechsel auf erste Primaeraktion oder Hauptkontext.

## Motion und VFX
- Kurze UI-Animationen (100-220ms), kein visuelles Flackern.
- Reduce-Motion-Option in `settings_panel` vorsehen.
- Ergebnis-/Belohnungs-VFX dezent, nicht bildschirmdominant.

## Tooltip-Zugaenglichkeit
- Tooltip nicht nur per Mouse erreichbar.
- Controller-Shortcut fuer "Details anzeigen".
- Touch long-press als spaetere Erweiterung einplanen.

## Rennen: Informationsreduktion
Im Race-Overlay nur:
- Position + Delta
- wichtigste Trigger
- 1-2 kritische Statuswerte

Alles andere in Detail-Overlay/Tooltip.

## Fehlertoleranz und Feedback
- Nach jeder relevanten Aktion klares Feedback:
  - visuell (Statewechsel/Badge/Aenderung)
  - akustisch (kurzer SFX)
  - optional VFX (dezent)
- Fehler mit klarer Ursache und naechstem Schritt.

## QA-Checkliste (A11y/Readability)
- Ist jede Primaeraktion ohne Mouse erreichbar?
- Sind Risiko-Infos auch ohne Farbsehen erkennbar?
- Bleibt Result/Betting in DE/EN ohne Horizontal-Scroll lesbar?
- Sind Tooltip-Inhalte in <= 2 Interaktionen erreichbar?
- Sind Focuszustand und Selectedzustand klar unterscheidbar?
