# Result-Screen-Rework

## Ziel

Abschluss wie nach einem **beobachteten** Renn: Sieger klar, eigenes Ticket klar, Platz und Auszahlung in **Worten**, nicht als reiner Tabellendump.

## Umsetzung

- `UiFinishSummaryCard` (`res://ui/components/finish_summary_card.tscn`) oberhalb der Outcome-Zeile.
- Daten kommen aus `GuiManager._finish_summary_payload()`:
  - `winner_name`, `your_pick_name`, `your_rank_text`, `payout_summary`.
- Footer: `action_footer.tscn` (Node `ActionFooter`), gleiche Komponente wie Shop — `UiFooterActionBar` mit `FooterBar`-Theme-Variation.
- `SummaryText` / `WhyText`: `RichTextLabel` mit `fit_content = true`, `scroll_active = false` — kein Mini-Scroll in den Absätzen; Höhe folgt dem Inhalt (sehr kleine Viewports: ggf. Gesamt-Layout prüfen).

## „Warum?“-Spalte

- `GuiManager._format_result_why_bb` nutzt `OddsCalculator.result_why_paragraph` (eine kompakte erste Zeile) plus bis zu **zwei** Zeilen aus `PostMortem.build_lines` (weiterhin narrative, nicht numerisch).

## Offen

- Assel-Porträt im Finish-Card (Texture aus `GameAssetPaths`).
- „1 Tipp fürs nächste Mal“ einmalig wenn `place_hit` und nicht `win_hit`.
