# Kamera & Staging

## Aktuelle Darstellung

- **Side-on** (`RaceScene`): horizontale Bahn, `progress ∈ [0,1]` mappt auf `race_width` (ca. 860 px) + Finish-Linie rechts.
- **Keine** scrollende Kamera — bewusst **low complexity**, Lesbarkeit für 4–6 Asseln.

## Empfehlung

| Option | Vorteil | Nachteil |
|--------|---------|----------|
| Side-on (Status quo) | Sofort lesbare Plätze, klare Überhol-Sicht | Wenig „Tiefen“-Drama |
| Leichtes Follow | Fokus auf Spieler-Assel | Mehr Implementierung + Clamping |

## Fokus auf „deine“ Assel

- **Jetzt**: `RacerAsselView.set_highlight` — Stern-Prefix + leichte Modulation; Name bleibt lesbar.
- **Später**: `Camera2D` mit sanftem `position.x` Lerp auf `player_progress * race_width` (nur wenn `highlight`).

## Start / Ziel

- Start implizit links (Offset 32 px), Ziel durch `FinishLine` ColorRect markiert.

## Minimal viable staging

1. Kurze **Ready-Stance** (Idle-Frames) bevor `start_race()` (noch nicht implementiert — braucht Phasen-Flag im Simulator oder Timer im `RaceScene`).
2. **Go**-SFX + Feed-Zeile „Los!“ (Text-Key).
