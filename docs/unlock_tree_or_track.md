# Unlock Tree / Track

## Struktur
Das System nutzt einen **Hybrid aus Track + Wahlknoten**:
- Track-Abschnitte durch Run-Anzahl/Meilensteine (automatisch)
- Wahlknoten mit TW-Kosten (spielerbestimmt)

So bleibt Onboarding stabil, waehrend Builds trotzdem eigene Handschrift bekommen.

## Progressionsphasen
1. **Phase A (Runs 1-3):** Basis lesen lernen, erste Wahlentscheidungen
2. **Phase B (Runs 4-8):** volles Grundspiel + Builddiversitaet
3. **Phase C (Runs 9+):** Challenges, Difficulty, Spezialisierung, Kosmetik

## Automatische Freischaltungen
- `auto.meta_codex_unlock` (nach Run 1): Codex-Menue aktiv
- `auto.reward_breakdown` (nach Run 1): TW-Quellenaufschluesselung
- `auto.challenge_tab_hint` (nach Milestone "erster Sieg"): Challenge-Reiter sichtbar
- `auto.pool_preview` (nach Run 2): Vorschau "neu im Pool" im Unlock-Screen

## Meilensteine (mind. 3)
1. `milestone.first_finish`
   - Bedingung: ersten Run abschliessen
   - Reward: +8 TW, Codex-Kapitel "Grundlagen"
2. `milestone.first_win`
   - Bedingung: ersten Run gewinnen
   - Reward: +10 TW, Challenge-Reiter freischalten
3. `milestone.system_mixer`
   - Bedingung: in einem Run 3 verschiedene Wettarten nutzen
   - Reward: +12 TW, zusaetzliche Unlock-Auswahl im naechsten Shop
4. `milestone.event_veteran`
   - Bedingung: 20 Events abgeschlossen
   - Reward: +12 TW, Event-Pool-Variante freischaltbar

## Unlock-Katalog (v1)
Mindestens 12 konkrete Unlocks, hier 16:

| id | name | kategorie | freischaltbedingung | kosten/bedingung | gameplay-effekt | warum spannend | balance-risiko | Asset/UI/SFX/Loc Bedarf |
|---|---|---|---|---|---|---|---|---|
| `unlock.trait_mud_rocket` | Schlammstarter | trait | Run >= 2 | 12 TW | Neuer Trait mit starkem Start in nassen Segmenten | Fruehe Identitaet fuer Nass-Builds | zu starker opener | Trait-Icon, Codex-Eintrag, Unlock-Popup, 2x Loc-Keys |
| `unlock.trait_risk_reader` | Quotenleser | trait | Milestone `first_finish` | 14 TW | Trait verbessert Risiko-Wetten leicht bei volatiler Quote | macht Wettspiel planbarer | kann Pflichttrait werden | Icon, Tooltip-Zeile, kurzer SFX Cue, Loc |
| `unlock.relic_ledger_clip` | Klemmbrett des Buchmachers | relic | Run >= 2 | 14 TW | Relikt: 1x pro Run Wettangebot neu mischen | mehr Agency ohne Stats | kann high-rolls erhoehen | Relikt-Icon, Button-State "Reroll", Click-SFX, Loc |
| `unlock.relic_moss_compass` | Mooskompass | relic | Milestone `first_win` | 18 TW | Relikt: zeigt bei 2 Knoten den wahrscheinlichen Eventtyp | Informationsvorteil statt Power | verringert Unsicherheit evtl. zu stark | Icon, Vorschau-Overlay, UI-Tag, Loc |
| `unlock.track_sawdust_loop` | Saegemehl-Loop | track_mod | Run >= 3 | 16 TW | Neue Strecke mit trockenen Burst-Lanes | neue Buildachse trocken/schnell | trockene Traits zu dominant | Track-thumb, Minimap-Farbvariante, Start-SFX, Loc |
| `unlock.track_glass_bridge` | Glassteg | track_mod | Milestone `system_mixer` | 22 TW | Strecke mit riskanten Engstellen und Event-trigger spots | verknuepft Event + Positioning | kann RNG-frustig wirken | Track-art chunk, Warn-VFX, UI-Hinweis, Loc |
| `unlock.event_pool_bookmaker_nights` | Buchmacher-Nachtschicht | event_pool | Milestone `event_veteran` | 20 TW | Fuegt kuratiertes Event-Bucket "Quote/Manipulation" hinzu | mehr emergentes Storytelling | zu viel Varianz | 3 Event-Illustrationen, Event-SFX Set, 20+ Loc Keys |
| `unlock.event_pool_terrarium_hazards` | Terrarium-Stoerfaelle | event_pool | Run >= 5 | 24 TW | Neues Hazard-Bucket mit klaren Gegenoptionen | sorgt fuer neue Entscheidungen | zu harte Counter noetig | VFX Hazards, Event-Badges, Warn-SFX, Loc |
| `unlock.bet_exacta_duo` | Exakta-Duo-Wette | bet_type | Run >= 3 | 16 TW | Neue Wette auf Top-2 Reihenfolge | hoher Skill-Ausdruck | snowball bei Experten | Bet-Icon, Ticket-UI-Row, Bet-SFX, Loc |
| `unlock.bet_split_swing` | Split-Swing-Wette | bet_type | Milestone `first_win` | 18 TW | Wette auf Fuehrungswechsel nach Halbzeit | synergiert mit Midrace-Events | schwer lesbar fuer Neue | Bet-Icon anim, Split-marker UI, Loc |
| `unlock.comfort_event_log_plus` | Stallprotokoll+ | comfort | Run >= 2 | 10 TW | Persistentes Event-Log im Run und im Meta-Hub | reduziert kognitive Last | zu viele Infos auf einmal | neues Panel, Scroll-UI, dezenter open-SFX, Loc |
| `unlock.cosmetic_banner_pack_a` | Stallbanner Set A | cosmetic | Run >= 4 | 12 TW | rein kosmetische Banner fuer Stall/HUD | sichtbarer Fortschritt ohne Power | kein Gameplay-Risiko | 6 Banner-Sprites, Equip-UI, cosmetic-jingle, Loc |
| `unlock.archetype_digger` | Archetyp: Wuehler | archetype | Milestone `first_win` | 20 TW | Startoption: defensive, event-resiliente Assel-Variante | neue Spielweise statt Buff | zu sicher fuer Challenges | Portrait, Startcard-Layout, Auswahl-SFX, Loc |
| `unlock.archetype_sprinter` | Archetyp: Flitzer | archetype | Run >= 6 | 22 TW | Startoption: high-tempo, risikoaffin | klare alternative Identitaet | high-roll Potential | Portrait, Startcard, Trail-VFX, Loc |
| `unlock.challenge_rain_clock` | Challenge: Regenuhr | challenge_mode | Milestone `first_win` | 30 TW | Alle 45s Klimawechsel, Rewards nur kosmetisch/Codex | Skilltest fuer Anpassung | kann stressig sein | Mode-Icon, Timer-UI, Tick-SFX, Wetter-VFX, Loc |
| `unlock.challenge_debt_spiral` | Challenge: Schuldenstrudel | challenge_mode | Milestone `system_mixer` | 34 TW | Start mit Wett-Schulden, dafuer Bonus bei sauberem Comeback | anderes Risiko-Profil | zu frustig frueh | Modifikator-Icon, Debt-meter UI, bedrohlicher SFX, Loc |
| `unlock.challenge_noisy_crowd` | Challenge: Bruellende Menge | challenge_mode | Run >= 8 | 32 TW | Crowd-Events haeufiger, Wettfenster kuerzer | Tempo + Fokuspruefung | UI-Lesbarkeit leidet | Crowd-VFX, Fenster-Pulse, Crowd-SFX Layer, Loc |
| `unlock.difficulty_house_rules_plus` | Schwierigkeit: Hausregeln+ | difficulty | Challenge-Sieg >= 1 | 40 TW | Globale Difficulty-Stufe mit strengeren Quoten und weniger Safety-Events | Langzeitmotiv fuer Experten | kann Meta-Pflicht wirken | Difficulty-Badge, Run-Select state, confirm-SFX, Loc |

## Warum manche Unlocks automatisch sind
- Basiskomfort (Codex, Reward-Breakdown, Pool-Preview) wird automatisch aktiv, damit keine "falschen" Fruehentscheidungen Basis-Lesbarkeit blockieren.

## Warum manche Unlocks bewusst gewaehlt werden
- Build-definierende Inhalte (Traits, Relikte, Wettarten, Archetypen) sind bewusste Entscheidungen, damit Runs sich individuell anfuehlen.

## Pool-Qualitaet absichern
- Event-Pools nur als kuratierte Bundles (kein zufaelliges Einzelelement-Chaos).
- Bei jedem Unlock: "Fuegt X hinzu, entfernt/ersetzt ggf. Y mit gleicher Rolle."
- Optionaler Toggle fuer einzelne Challenge-Modi, damit der Basislauf sauber bleibt.

## Priorisierung
- **Must-have naechster Slice:** 12 Unlocks bis inkl. `unlock.archetype_digger` + 1 Challenge (`unlock.challenge_rain_clock`)
- **Kurz danach:** restliche 3 Challenge/Difficulty-Unlocks, zweiter Archetyp
- **Spaeter:** zusaetzliche kosmetische Packs, erweiterte Event-Buckets
