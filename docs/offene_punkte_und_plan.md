# Offene Punkte — Ergänzungsplan

**Stand:** Planpunkte technisch umgesetzt (Audio-Platzhalter inkl. Manifest, Layout-Check für `ui/screens`, Shop-Hooks, Ninepatch TerrariumPanel, Lesefont, Fokus Shop/Pre-Race, QA-Checkliste, CI mit Snapshot-Job und Godot-Cache). Verbleibend: **echte** Klang-/Pixel-Produktion statt Stille/WAV, manuelle QA nach `docs/qa_ui_checklist.md`.

## CI (aktuell)

| Job | Inhalt |
|-----|--------|
| **repo-checks** | `scripts/check_ui_text_manifest.py`, `npm ci` + `npm test` |
| **godot** | Download Godot **4.6.1** Linux-Editor → `godot/scripts/dev/run_tests_local.sh all` (GUT, Resource-/L10n-Validierung, Smoke, Layout-Check 1280×720 auf Legacy-`scenes/ui/*`, Test-Harness) |

**Hinweis:** Die Godot-Version in `.github/workflows/ci.yml` sollte mit `godot/project.godot` / README (Ziel 4.6+) synchron gehalten werden.

---

## Lokale Verifikation (ohne CI)

```bash
# Alles (GUT + Validate + Smoke + Harness)
GODOT_BIN=godot4 bash godot/scripts/dev/run_tests_local.sh all

# Nur schneller Rauchtest
GODOT_BIN=godot4 bash godot/scripts/dev/run_tests_local.sh smoke

# UI-Snapshots 1280×720 (DE/EN) — GPU nötig, sinnvoll **ohne** `--headless`
cd godot && godot4 --path . res://scripts/dev/localization_visual_snapshots_runner.tscn
```

Ausgabe: `godot/localization_snapshots/*.png` (in `.gitignore`). Mit `--headless` können leere PNGs entstehen (Dummy-Renderer).

---

## Offene Punkte nach Kategorie

### 1. Audio / Musik

| Was | Maßnahme |
|-----|----------|
| Fehlende `music_ambient_terrarium_loop_*`, `sfx_ambience_heat_lamp_buzz_*` (Warnungen im Smoke) | Dateien laut `AudioManager` / Manifest unter `godot/` ablegen oder Mapping auf Platzhalter bis zur Produktion |
| Konsistente Bus-Mixes | Kurz auditieren: UI-SFX vs. Ambience vs. Musik |

**Plan:** Asset-Liste aus `docs/AUDIO_STYLE_GUIDE.md` / `godot/scripts/managers/audio_manager.gd` ziehen → fehlende Einträge als Issues → WAV/OGG importieren → einmal vollständigen Run ohne Audio-Warnungen.

---

### 2. Pixel-Art / Ninepatch / Lesetypografie

| Was | Maßnahme |
|-----|----------|
| UI noch überwiegend `StyleBoxFlat` | Ninepatch-Frames pro Spezifikation (`docs/panel_system_spec.md`, `docs/pixel_ui_art_direction.md`) |
| `TerrariumPanel` ist Flat-Approximation | Durch echte Texturen / 9-Slice ersetzen |
| Lange Texte mit Press Start 2P | Optional `font_reading` in `font_roles.tres` (kleinere UI-Schrift behalten) |
| Title-Größen vs. Pixel-Font | Pro Screen `theme_override_font_sizes` feinjustieren |

**Plan:** Art-Pass in 2 Schritten: (a) Stylebox-Tokens + Theme-Variationen finalisieren, (b) Texturen importieren und Variationen umstellen.

---

### 3. Neuer GUI-Stack vs. Legacy-Szenen

| Was | Maßnahme |
|-----|----------|
| `localization_layout_check.gd` prüft `res://scenes/ui/*`, nicht `res://ui/screens/*` | Entweder zusätzlichen Checker für neue Screens oder schrittweise Migration der alten Pfade |
| Doppelte UI-Pfade im Projekt | Architektur-Ziel dokumentieren (eine Quelle der Wahrheit) |

**Plan:** Kurzes ADR oder Abschnitt in `docs/ui_architecture.md`: welcher Stack canonical ist; dann Layout-Check oder GUT-Szenen auf neue Screens erweitern.

---

### 4. Interaktion & Barrierefreiheit

| Was | Maßnahme |
|-----|----------|
| Fokus-Ketten Shop → Footer, Pre-Race → Start | `focus_neighbor_*` / `ui_accept` testen mit Controller |
| Reduced Motion | Bereits Keys/Testbasis vorhanden — UI-Animationen (`UiMotion`) pro Screen verifizieren |

**Plan:** Eine kurze manuelle Testmatrix (Tastatur + optional Gamepad) + optional ein GUT-Harness, der Fokus auf einem instanziierten Screen setzt.

---

### 5. Content / Shop-Hooks

| Was | Maßnahme |
|-----|----------|
| `UI_SHOP_HOOK_*` in Übersetzungen | Logik in `RewardGenerator` / `UpgradeData` oder Präsentation, die Hooks nach `effect_kind` / Tags wählt |
| Einheitliche „1-Liner“-Qualität | Redaktion DE/EN gegen `docs/pixel_ui_text_rewrite.md` |

**Plan:** Mapping-Tabelle `EffectKind` → Hook-Key; Fallback auf generische Synergie-Zeile.

---

### 6. Qualitätssicherung (menschlich)

| Was | Maßnahme |
|-----|----------|
| DoD „2 Personen Review“ für Kernscreens | Checkliste aus `docs/current_screen_problems.md` / `docs/ui_cleanup_summary_and_done.md` abhaken |
| Screenshot-Regression | Optional: PNG-Diffs in CI (aufwändig) oder manuell pro Release aus `localization_snapshots` |

**Plan:** Pro Milestone ein 30-Min-Review; bei Bedarf feste „golden“-Screens committen (bewusst ohne `.gitignore` für einen `golden/` Ordner — policy klären).

---

### 7. CI-Erweiterungen (optional)

| Was | Maßnahme |
|-----|----------|
| Snapshots in CI | `xvfb-run` + Godot **ohne** `--headless` oder Rendering-Server-Modus prüfen; Laufzeit + Flake-Risiko |
| Cache Godot-Binary | `actions/cache` auf die ZIP-URL/Hash |

**Plan:** Nur angehen, wenn sich visuelle Regressionen häufen; bis dahin lokaler Snapshot-Lauf vor Release.

---

## Empfohlene Reihenfolge (Priorität)

1. **Audio-Lücken schließen** (schnell, reduziert Lärm in Logs und erhöht Produktionsnähe).  
2. **Layout-Check / Doku für neuen UI-Pfad** (verhindert Drift zwischen `scenes/` und `ui/screens/`).  
3. **Shop-Hook-Mapping** (sichtbarer Content-Gewinn).  
4. **Ninepatch / Art-Pass** (größerer Aufwand, starker visueller Impact).  
5. **font_reading + Feintypo** (Lesbarkeit).  
6. **Fokus + manuelles Review + optionale Snapshot-CI** (Polish und Release-Sicherheit).

---

*Technische CI-Datei: `.github/workflows/ci.yml`. Snapshot-Runner: `godot/scripts/dev/localization_visual_snapshots_runner.tscn`.*
