# Race Audio — Bedarf & Einbindung

## Bereits vorgesehen (Code-Referenzen)

- `AudioManager.play_event(...)` für Crowd/Cheer/Sting (siehe `scenes/main/main.gd` im Legacy-Flow).

## Fehlende / zu verdichtende Events (Race-Presentation)

| Event-ID (Vorschlag) | Moment | Hinweis |
|---------------------|--------|---------|
| `race.start.count` | 3-2-1 (wenn eingebaut) | kurz, nicht nervig |
| `race.go.click` | Startimpuls | trocken/holzig |
| `race.footstep.loop` | leises Loop während `set_racing` | unter Crowd |
| `race.overtake.swish` | Positionswechsel Top-2 | 80–150 ms |
| `race.event.drop` | Wassertropfen | bereits ähnlich in Events |
| `race.finish.line` | Finish cross | „snap“ + crowd swell |
| `race.sting.win` / `lose` | Ergebnis-Screen | getrennt von Meta |

## Mixing

- Bus: `SFX`, `Music`, `UI` — Race-SFX nicht zu laut vs. Feedbacks.

Siehe Manifest: `data/race_audio_manifest.json`.
