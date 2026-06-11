# SchlamAssel als PWA — Portierungsplan

Ziel: Das Godot-Spiel als installierbare Progressive Web App (PWA) klonen, auf Basis
einer **neuen, modularen TypeScript-Architektur mit Vite**. Godot (`godot/`) ist die
maßgebliche Vorlage (Source of Truth) für Gameplay, Daten und Balancing. Die bestehende
`web/`-Demo und die ältere `src/`-TS dienen nur als Referenz/Ideengeber.

Status: Planungsdokument (noch kein Code). Iterativ, in Stufen lieferbar.

---

## 1. Leitprinzipien

- **Inkrementell statt Big Bang.** Früh etwas Installierbares auf dem iPhone, dann
  Feature für Feature Richtung Godot-Parität.
- **Godot = Source of Truth.** Stats, Quoten, Balancing, Texte werden aus `godot/`
  bzw. `data/` abgeleitet, nicht neu erfunden.
- **Daten getrennt von Code.** Asseln, Strecken, Traits, Upgrades, Texte als JSON;
  Logik liest nur diese Daten (wie in Godot über Ressourcen/Manifeste).
- **Deterministische Simulation.** Seeded RNG, damit Rennen reproduzierbar/testbar sind
  (wie `race_simulator.gd`).
- **Mobile-first.** Touch, sichere Bereiche (Notch), Hochformat, große Tap-Ziele.
- **Testbar.** Sim/Odds/State als reine Funktionen → Unit-Tests (Vitest), UI separat.

---

## 2. Ziel-Architektur (TypeScript + Vite)

```
web-pwa/                      # neues Projektverzeichnis (Arbeitstitel)
  index.html
  vite.config.ts
  tsconfig.json
  package.json
  public/
    manifest.webmanifest
    icons/                    # 192/512/maskable/apple-touch
    assets/                   # Sprites, Strecken-Tiles, Event-Icons (aus assets/)
  src/
    main.ts                   # Bootstrap, Router, Service-Worker-Registrierung
    data/                     # generierte JSON + Loader + typisierte Schemata
      assels.json
      tracks.json
      traits.json
      upgrades.json
      strings.de.json / strings.en.json
      schema.ts               # Zod o.ä. Validierung der JSON beim Laden
    domain/
      types.ts                # Stats, Assel, Track, Trait, Upgrade, RunState …
    engine/
      rng.ts                  # seeded RNG (LCG/xorshift), Port aus race_simulator
      odds.ts                 # OddsCalculator-Port (Quoten, Overround, Auszahlung)
      simulate.ts             # Tick-Simulation (Speed/Stamina/Events/Boss)
      events.ts               # Race-Events + RunEventSystem (Pre/Mid/Post)
      rewards.ts              # Shop-Pool (Upgrades + Relikte, gewichtet)
      offers.ts               # Rennangebote + Branch-Resolver (safe/balanced/risky)
    state/
      runState.ts             # laufender Run (Budget, Wetten, Modifier, Snapshots)
      gameState.ts            # Meta: Währung, Unlocks, Settings, Historie
      persistence.ts          # localStorage/IndexedDB Save/Load/Resume
    ui/
      router.ts               # Screen-Stack + Overlays
      screens/                # je ein Modul pro Screen (siehe §5)
      components/             # OddsPanel, TrackPreview, AsselCard, BetControls …
      motion/                 # Transition-/Animations-Tokens (CSS-basiert)
      i18n.ts                 # tr(key) gegen strings.*.json
    audio/                    # optional ab späterer Stufe (Web Audio API)
    sw.ts                     # Service Worker (Vite PWA Plugin generiert)
  scripts/
    extract-godot-data.mjs    # Godot .tres/.po + data/*.json -> src/data/*.json
  tests/
    odds.test.ts  simulate.test.ts  runState.test.ts  offers.test.ts
```

Tooling:
- **Vite** (Dev-Server, Build, Code-Splitting).
- **TypeScript** strict.
- **vite-plugin-pwa** (Manifest + Workbox-Service-Worker, Auto-Update).
- **Vitest** (Unit-Tests), optional **Playwright** (Smoke/E2E der Screens).
- Kein schweres Framework nötig; leichte komponentenbasierte Render-Schicht
  (Vanilla + kleine Helper) genügt. Optional Lit/Preact, falls gewünscht.

---

## 3. Datenmodell & Content-Pipeline

### 3.1 Godot ist maßgeblich — Stat-Modelle unterscheiden sich

Die `src/`-TS nutzt ein abweichendes Stat-Modell (`sprint/endurance/grip/nerves/
mass/instinct`) und ist **nicht** kompatibel mit Godot. Maßgeblich ist das
Godot-Modell aus den `.tres`-Ressourcen:

**Assel** (`AsselData`, z. B. `moosblitz.tres`):
`assel_name (i18n-Key)`, `sprite_id`, `species_style`, `base_speed`, `acceleration`,
`stamina`, `cornering`, `moisture_affinity`, `surface_affinity_moss/bark/gravel`,
`weight`, `rarity`, `traits[]`, `portrait_color`, `description (i18n-Key)`.

**Track** (`TrackData`):
`track_name`, `length`, `surface_type` (MOSS/BARK/GRAVEL/CARDBOARD/LAMP_ARENA),
`humidity`, `temperature`, `turn_count`, `hazards`, `event_chance`, `visual_theme`,
`is_boss_track`, `description`.

**Trait** (`TraitData`): `trait_key`, `display_name`, `description`, `rarity`,
`placeholder_color`, + Effekt-Boni (z. B. `moisture_score_bonus`, `moss_affinity_bonus`).

**Upgrade/Relikt** (`UpgradeData`): `upgrade_name`, `description`, `is_relic`,
`shop_cost`, `effect_kind` (Enum, s. u.), `effect_value`, `placeholder_color`.

`UpgradeData.EffectKind`: `MOISTURE_FIT_PCT`, `NEXT_RACE_BUDGET_PLUS`,
`MID_RACE_SPRINT`, `OUTSIDER_ODDS_BONUS`, `EXTRA_TRAIT_SLOT`, `RELIC_FOG_SPRAYER`,
`RELIC_LUCKY_MOSS`, `RELIC_BOOKMAKER_MISTAKE`, `RELIC_CORK_TRAINING`.

### 3.2 Extraktor-Skript

`scripts/extract-godot-data.mjs` parst:
- `godot/data/**/*.tres` → `assels.json`, `tracks.json`, `traits.json`, `upgrades.json`
  (Traits als referenzierte Sub-Ressourcen auflösen).
- `godot/localization/de.po` + `en.po` → `strings.de.json` / `strings.en.json`
  (Gettext-Keys wie `UI_*`, `ASSEL_*`, `TRACK_*`, `TRAIT_*`, `RELIC_*`).
- Relevante Balance-Manifeste aus `data/` (z. B. `odds_balance_manifest.json`,
  `race_balance_manifest.json`, `reward_balance_manifest.json`,
  `meta_progression_manifest.json`, `unlock_manifest.json`) → direkt mit kopieren.

Vorteil: Ein erneuter Lauf hält die PWA mit Godot-Balancing synchron. JSON beim
Laden gegen ein Schema (Zod o. ä.) validieren, damit kaputte Daten früh auffallen.

### 3.3 Assets

Sprites/Tiles/Event-Icons liegen unter `assets/` (Repo-Root). Für die PWA nach
`public/assets/` kopieren oder per Build-Alias einbinden, damit Pfade relativ und
deploybar sind (die alte `web/`-Demo lädt fälschlich von `/assets/...` am Server-Root).

---

## 4. Feature-Matrix: Godot ↔ web/ (aktuell) ↔ src/ (TS) ↔ PWA-Ziel

Legende: ✅ vorhanden · 🟡 vereinfacht/teilweise · ❌ fehlt · — n/a

| Feature | Godot | web/ | src/ TS | PWA-Ziel-Stufe |
|---|---|---|---|---|
| Seeded RNG | ✅ | 🟡 (LCG) | ✅ | Stufe 1 |
| Renn-Simulation (Tick, 10–20 s) | ✅ | 🟡 | ✅ | Stufe 1 |
| Quoten/Overround/Auszahlung | ✅ | 🟡 | ✅ | Stufe 1→2 |
| Win/Place-Wetten | ✅ | ✅ | ✅ | Stufe 1 |
| Exacta/Split-Wetten | ✅ | ❌ | 🟡 | Stufe 2 |
| Anzahl Asseln | 6 | 4 | 6 | Stufe 2 (alle 6) |
| Strecken | 5 (+Boss) | 4 | – | Stufe 2 (+Boss) |
| Traits/Affinitäten | ✅ | 🟡 | 🟡 | Stufe 2 |
| Shop: Upgrades+Relikte | 15 | 4 | – | Stufe 2 |
| Rennangebots-Wahl (Offers) | ✅ | ❌ | – | Stufe 2 |
| Branch-Resolver (safe/risky/boss/elite) | ✅ | ❌ | – | Stufe 2 |
| Mid-Race-Events | ✅ | 🟡 (5) | ✅ | Stufe 2 |
| Pre/Post-Race-Events (RunEventSystem) | ✅ | ❌ | 🟡 | Stufe 3 |
| Druck/Klima/Stall-Modifier | ✅ | ❌ | – | Stufe 3 |
| Resume/Save-Snapshots | ✅ | 🟡 (Onboarding) | – | Stufe 2→3 |
| Meta-Progression (Währung, Unlocks) | ✅ | ❌ | 🟡 | Stufe 4 |
| i18n DE/EN | ✅ | 🟡 (DE hart) | – | Stufe 3 |
| Audio (Soundtrack/SFX/Ducking) | ✅ | ❌ | – | Stufe 4 |
| VFX/Animationen | ✅ | 🟡 | – | Stufe 3→4 |
| UI-Motion-System/Transitions | ✅ | 🟡 | – | Stufe 3 |
| Accessibility (Reduced Motion etc.) | ✅ | ❌ | – | Stufe 3 |
| **PWA: Manifest/SW/Offline/Install** | — | ❌ | — | **Stufe 1** |

---

## 5. Screen-Flow & UI

Zielfluss (an Godot-Pipeline angelehnt):

```
Title
 → Hauptmenü (Neuer Run · Fortsetzen · Meta · Settings · Info)
   → Rennangebot wählen (3 Angebote: Risiko/Meeting)
     → Pre-Race (Assel + Wetten + Strecken-Preview + Pre-Events)
       → Rennen (Sim + Mid-Events, Lane-Darstellung)
         → Ergebnis (Auszahlung, knappe Status-Kommunikation)
           → Shop (Upgrade/Relikt oder Skip)
             → (Rennen 2/3) zurück zu Rennangebot
               → Run-Ende (Sieg/Bankrott) → Meta → Hauptmenü
```

UI-Leitlinien aus den User-Preferences/AGENTS.md:
- Wenige Footer/Subtitles, Primäraktion kontextuell am Screen.
- Rennbühne vor Dauer-Text-HUD; Events möglichst nonverbal (Lane/Icon/Kurz-Callout).
- Run-/Ergebnis-Screens: knappe, spielige Zustandskommunikation statt Analyse-Prosa.
- Pro Screen möglichst eine Leseschrift; selbsterklärend statt kryptisch.

Resume-fähige Screens (Snapshots wie Godot): `race_offer_select`, `pre_race`,
`race`, `result`, `shop`.

---

## 6. PWA-Infrastruktur (Stufe 1)

- `manifest.webmanifest`: `name`, `short_name`, `start_url`, `display: standalone`,
  `background_color`, `theme_color`, `orientation: portrait`, Icons (192/512/maskable),
  `apple-touch-icon`.
- Service Worker via `vite-plugin-pwa` (Workbox): App-Shell + statische Assets
  Cache-First, Auto-Update-Flow mit „Neue Version verfügbar"-Hinweis.
- `index.html`: `viewport-fit=cover`, `theme-color`, iOS-Meta für Standalone,
  Safe-Area-Insets in CSS (`env(safe-area-inset-*)`).
- Offline: Spiel ist rein clientseitig → nach erstem Laden voll offline spielbar.
- Persistenz: Settings/Run/Meta in `localStorage` (klein) bzw. IndexedDB (größer).

---

## 7. Roadmap (Stufen & Meilensteine)

### Stufe 1 — Spielbarer PWA-MVP (Kernloop, installierbar)
Aufwand: klein–mittel.
- Vite/TS-Projekt + `vite-plugin-pwa`, Manifest, Icons, Service Worker.
- Extraktor-Skript (mind. Asseln/Tracks/Strings).
- Engine: `rng`, `simulate`, `odds` (Godot-Port, Win/Place).
- State: `runState` (Budget, 3 Rennen, Wetten), simple Persistenz.
- Screens: Hauptmenü → Pre-Race → Rennen → Ergebnis → Shop (4 Items) → Run-Ende.
- Mobile-Layout, auf iPhone installier- und spielbar.
- Tests: `odds`, `simulate`, `runState` (Grundfälle).
- **Akzeptanz:** Auf dem iPhone installierbar, ein 3-Rennen-Run offline durchspielbar.

### Stufe 2 — Erweiterter Slice (Roguelike-Tiefe sichtbar)
Aufwand: mittel (Wochen).
- Alle 6 Asseln, 5 Strecken inkl. Boss; Traits/Affinitäten im Odds/Sim.
- Voller `OddsCalculator`-Port inkl. Erklärtexte.
- Rennangebots-Wahl + Branch-Resolver.
- Shop: 15 Upgrades/Relikte (gewichteter Pool, `reward_balance_manifest`).
- Exacta/Split-Wetten.
- Mid-Race-Events vollständig.
- Resume/Save-Snapshots pro Screen.
- **Akzeptanz:** Feature-deckungsgleicher Kern-Run inkl. Angeboten, Boss, Relikten.

### Stufe 3 — Vertical-Slice-Parität
Aufwand: hoch (Monate).
- `RunEventSystem` (Pre/Post-Events, Unlock-Gates), Druck/Klima/Stall-Modifier.
- i18n DE/EN aus extrahierten Strings.
- UI-Motion/Transitions, Accessibility (Reduced Motion), Fehler-/Fallback-States.
- Leichte VFX (CSS/Canvas).
- **Akzeptanz:** Spielgefühl entspricht dem Godot-Vertical-Slice.

### Stufe 4 — Vollparität
Aufwand: sehr hoch (Monate+).
- Meta-Progression (`gameState`: Währung, Unlock-Shop, Historie).
- Audio (Web Audio API + Manifest, Soundtrack/Ducking, Shop/Info-Loops).
- Vollständige VFX/Animation, Telemetrie, Balancing-Tools.
- Komplettes i18n (~2.000 Strings), Test-Suite analog Godot-GUT.

---

## 8. Test-Strategie

- **Engine pur testbar:** `odds`, `simulate`, `events`, `rewards`, `offers` als reine
  Funktionen → Vitest-Snapshots gegen feste Seeds (Determinismus).
- **Cross-Check gegen Godot:** Für ausgewählte Seeds Godot-Sim-Ergebnisse als
  Referenz exportieren und in der PWA verifizieren (Quoten/Platzierung).
- **State-Maschine:** Run-Übergänge, Budget/Bankrott, Resume.
- **UI-Smoke (optional Playwright):** kompletter Run klickbar, keine Konsolenfehler.
- **PWA-Checks:** Lighthouse Installability, Offline-Reload.

---

## 9. Risiken & offene Entscheidungen

- **Datenabweichung src/ vs. Godot:** `src/`-Stat-Modell nicht übernehmen; Godot-Ports
  neu schreiben. `src/` nur als Algorithmus-Referenz (RNG/Settlement).
- **Extraktor-Robustheit:** `.tres`/`.po`-Parsing braucht saubere Behandlung von
  UTF-8/Umlauten und `\n`-Escaping (bekannte Stolperstelle laut AGENTS.md).
- **Balancing-Drift:** Balance lebt in `data/`-Manifesten — diese mit-extrahieren,
  statt Werte zu duplizieren.
- **Scope-Falle:** Stufe 3/4 sind echte Mehrmonatsprojekte. Empfehlung: Stufe 1+2 als
  realistisches erstes Ziel definieren, danach neu bewerten.
- **Asset-Lizenz/Pfad:** Sicherstellen, dass alle benötigten Sprites unter `assets/`
  existieren und in `public/` korrekt eingebunden werden.

### Getroffene Entscheidungen (vor Stufe 1)
1. **Zielverzeichnis:** Neues `web-pwa/` anlegen; bestehendes `web/` bleibt als Referenz.
2. **Render-Schicht:** Vanilla-TS-Komponenten (leichtgewichtig, kein Framework).
3. **Deployment:** GitHub Pages → Vite `base` auf Repo-Pfad setzen (z. B. `/SchlamAssel/`),
   relative Asset-Pfade, Service-Worker-Scope entsprechend. GitHub-Actions-Workflow für
   Build & Deploy nach `gh-pages`/Pages-Artifact.
4. **Sprache:** Direkt DE/EN-Gerüst (`i18n.ts` + `strings.de.json`/`strings.en.json`),
   Start-Locale Deutsch, EN parallel mitgeführt.
