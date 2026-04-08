# Stat Visibility Rules

## Prinzip

**Qualitativ vor quantitativ.** Zahlen nur, wenn sie eine **Wahl** verändern (Budget, Quoten für Wette).

## Ebenen

| Ebene | Inhalt | Beispiele |
|-------|--------|-----------|
| **Primär** | Entscheidungsrelevant | Budget, aktuelle Dezimalquote Sieg/Platz, gewählte Assel-Name |
| **Sekundär** | Kurz einordnen | „Favorit“, „Außenseiter“, „Passt zur Strecke“ |
| **Tooltip** | Feinheiten | Trait-Beschreibungen, exakte Probabilites wenn nötig |
| **Advanced / Debug** | Rohdaten | alle Traits, interne Modifikatoren — nie im Standard-HUD |

## Reduktion konkret

- **Keine** übermäßigen Dezimalstellen in der Fläche (Quoten auf 1–2 Stellen runden für Anzeige).
- **Win-Probability** nicht zusätzlich zur Quote im gleichen Satz, wenn Quote schon da ist — außer klar als „geschätzte Chance“.
- **HeaderBar**: Auf Main Menu / Title **kein** Budget/Rennen; im Run **eine** Zeile kompakt.

## Qualitative Keys bevorzugen

Statt Zahlenfriedhof:

- „Stark auf nassen Strecken“
- „Außenseiter mit Chaospotenzial“
- „Solider Starttyp“
- „Schwach in engen Kurven“

Diese kommen teils schon aus `presentation_track_fit_tier_key` / `presentation_trait_impact_key` — **nicht** alles nochmal in `pre_race_details_bb` wiederholen.

## Wo Stats bleiben dürfen

- **Wett-CTA**: Quote + Einsatz (RunState).
- **Ergebnis**: Auszahlung, Platz — aber kompakt; „Warum“ als Fließtext qualitativ (`result_why_paragraph`).
