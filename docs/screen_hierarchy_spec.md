# Screen Hierarchy Spec

Leitregel: **Blickfang → Auswahl → Erklärung → Details** (Tooltips / „Mehr“).

## Pro Screen (Pflichtfelder)

| Screen | Primäraktion | Primärfokus | Sekundär (max. 2–3) |
|--------|--------------|-------------|---------------------|
| **Title** | Start ins Spiel | Logo/Titel | Sprache, Meta-Kurz |
| **Hauptmenü** | Neuer Run | Hero (Titel + Motiv) | Meta, Settings |
| **Pre-Race** | Wette bestätigen / Rennen starten | Gewählte Assel + Strecke kurz | Roster, Quoten knapp |
| **Shop** | Angebot nehmen | Drei Karten (eine selected) | Hint-Zeile |
| **Result** | Weiter | Gewinn/Verlust + Platz | 1–3 Gründe, keine Essay-Scroll-Pflicht |
| **Meta** | Freischaltungen | Fortschritt | Liste (Scroll hier **erlaubt**) |
| **Settings** | Speichern/Zurück | Optionen gruppiert | — |

## Hauptmenü

- **Kein** Statistik-Einstieg: Budget/Rennen **nicht** als erste Zeile; Meta **eine Zeile** oder Icon+Tooltip.
- **Hero**: 50–60 % vertikal für Identität (Sprite/Illustration + Titel).
- **Primär-Button**: größer/breiter als Sekundär.

## Pre-Race

- Strecke: **1 Panel oder Banner**, keine zweite Novelle.
- Roster: kompakt; **Selected** immer mit Rahmen/Marker.
- Mittelspalte: **kein** monolithischer BBCode-Block — Kurz + Rest Tooltip.

## Shop

- Jede Karte: Icon/Badge + 1-Liner; Selected **immer** sichtbar.
- CTA an Auswahl gekoppelt (siehe `selection_state_spec.md`).

## Result

- Emotionaler Abschluss (Stempel/Headline), dann **max. 2** RichText-Blöcke ohne Scroll-Pflicht bei 720p.
- Gründe als **Bullets** oder 1-Liner, nicht Absatz über Absatz.

## Meta (Ausnahme)

- Lange Listen: Scroll erlaubt; trotzdem **Sektionstitel** und Fokus auf nächstes Ziel.
