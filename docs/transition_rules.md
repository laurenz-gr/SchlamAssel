# Transition Rules

## Grundsätze
- Screenwechsel sind kurz, konsistent, nicht verspielt.
- Kritische Aktionen (Run aufgeben, Endscreen) erhalten eindeutigen Übergang.

## Regeln pro Wechseltyp
- `Menu <-> Settings`: 120–160 ms Fade.
- `PreRace -> Race`: kurzer Sting + 180–220 ms Wipe/Fade.
- `Race -> Result`: 180 ms Fade, Ergebnisbanner erst nach Fade-In.
- `Result/Shop -> PreRace`: 120 ms Fade.
- `Endscreen -> MainMenu`: 220 ms Fade mit Input-Lock bis Ende.

## Input-Lock
- Während Transition keine neuen Navigationseingaben.
- Beim Abbruch (Error) sofort auf stabilem Screen landen und Toast zeigen.

## Audio-Kopplung
- Jede kritische Transition hat optionalen Stinger.
- Keine doppelten Stings bei wiederholten Inputs.
