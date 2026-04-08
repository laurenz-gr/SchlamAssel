# Integration Risks

## P0 (hoch, sofort adressieren)

### R-001: Doppelter Flow-Stack (`ui/` vs `scenes/main`)
- Risiko: Feature-Drift, doppelte Pflege, widersprüchliche Spielerfahrung.
- Impact: sehr hoch.
- Wahrscheinlichkeit: hoch.
- Mitigation: einen kanonischen Produktpfad festlegen (`ui/`), Legacy als Referenz isolieren.

### R-002: Fehlender Pause-State
- Risiko: keine sichere Mid-Run-Kontrolle, frustrierende Abbrüche.
- Impact: sehr hoch.
- Wahrscheinlichkeit: hoch.
- Mitigation: zentraler Pause-State mit `get_tree().paused = true`, UI auf `PROCESS_MODE_WHEN_PAUSED`.

### R-003: Kein Victory/Game-Over im aktiven Flow
- Risiko: Run-Ende wirkt unklar/unfertig, Progression unverständlich.
- Impact: sehr hoch.
- Wahrscheinlichkeit: hoch.
- Mitigation: Endscreens in `ui/` integrieren, Endgrund + CTA-Klarheit.

## P1 (hoch, kurzfristig)

### R-004: Settings nur teilweise wirksam
- Risiko: Audio/UI-Slider sind “Placebo”, Vertrauensverlust.
- Mitigation: Audio-Bus-Parameter und UI-Scale live anwenden + persistieren.

### R-005: Inkonsistente Modal-/Confirm-Strategie
- Risiko: riskante Aktionen ohne Schutz, unbeabsichtigte Zustandswechsel.
- Mitigation: zentraler Confirm-Dialog und verbindliche Einsatzregeln.

### R-006: Nicht verdrahtete Sekundäraktionen
- Risiko: versteckte Sackgassen, schlechter UX-Eindruck.
- Mitigation: Footer-Secondary-Buttons pro Screen eindeutig definieren und testen.

## P2 (mittel)

### R-007: UI-Feedback-Lücken (SFX/VFX)
- Risiko: Interaktionen fühlen sich schwach an, Statuswechsel schwer erkennbar.
- Mitigation: Pflicht-Feedbackmatrix für Hover/Select/Confirm/Error/Transition.

### R-008: Uneinheitliche Text-Quellen
- Risiko: Lokalisierungslücken und Inkonsistenzen.
- Mitigation: harte Regel “slice-kritische UI nur Translation Keys”.

### R-009: Produktfluss-Tests fehlen
- Risiko: Regressionsschäden in Navigation/State-Wechseln.
- Mitigation: 1 E2E-Flow-Test + Smoke-Suite für Kernscreens.

## Gate-Kriterien vor nächstem Playtest
- R-001 bis R-003 geschlossen.
- Kein bekannter P0-Blocker offen.
- P1-Risiken mindestens mit konkretem Fallback abgesichert.
