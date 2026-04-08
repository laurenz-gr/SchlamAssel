# Testprioritaeten und konkrete Testfaelle

## Prioritaetsmodell

- **P0 (kritisch):** oekonomische Korrektheit, Persistenz, harte Flow-Blocker, Datenkorruption.
- **P1 (hoch):** Kernspiel-Loop korrekt und deterministisch.
- **P2 (mittel):** Komfort, spezielle Edge-Cases, GUI-Details ohne Blocker.

## Konkrete Testfaelle (Startkatalog)

| ID | Kategorie | Zweck | Typ | Pri | Zielsystem | Setup/Eingaben | Erwartung | Seed | Fixture |
|---|---|---|---|---|---|---|---|---|---|
| DV-001 | Datenvalidierung | doppelte Trait-IDs finden | unit | P0 | Content Validator | alle `godot/data/traits/*.tres` laden | keine doppelten `trait_key` | nein | ja |
| DV-002 | Datenvalidierung | Pflichtfelder Traits | unit | P0 | TraitData | jede Trait-Ressource | `trait_key`, `display_name`, `description` nicht leer | nein | ja |
| DV-003 | Datenvalidierung | Pflichtfelder Tracks | unit | P0 | TrackData | alle Tracks | `track_name`, `description`, `length>0`, `event_chance in [0,1]` | nein | ja |
| DV-004 | Datenvalidierung | Upgrade-Konsistenz | unit | P0 | UpgradeData | alle Upgrades | `effect_kind` gueltig, `upgrade_name` nicht leer | nein | ja |
| DV-005 | Datenvalidierung | kaputte Referenzen Assel->Trait | integration | P0 | AsselData | alle Assels laden | keine `null`-Traits in finalem Content | nein | ja |
| DV-006 | Datenvalidierung | fehlende Lokalisierungskeys | integration | P0 | de/en.po + Resources | alle text keys aus data | jeder Key in de/en vorhanden | nein | ja |
| DV-007 | Datenvalidierung | ungueltige Werte abfangen | unit | P1 | Validator | manipulierte Testresource | klarer Fehlerbericht pro Feld | nein | ja |
| OD-001 | Quoten | Win-Wahrscheinlichkeiten summieren zu 1 | unit | P0 | OddsCalculator | feste Assels/Track/RunState | Summe ~= 1.0 | ja | ja |
| OD-002 | Quoten | Favorit hat bessere Quote als Aussenseiter | unit | P0 | OddsCalculator | stark vs schwach | Favorit-Decimal-Odds niedriger | ja | ja |
| OD-003 | Quoten | impossible values verhindert | unit | P0 | decimal_odds_from_prob | p=0, p=1, negatives | geclampte odds >= 1.1 | nein | nein |
| OD-004 | Quoten | Place-Probabilities normalisiert | unit | P1 | place_probabilities_from_win | feste win_p | Summe ~= 1.0 | nein | nein |
| OD-005 | Wettlogik | Auszahlung korrekt Win+Place | integration | P0 | Result/Settlement | definierte stakes/odds/order | Budgetdelta exakt erwartbar | nein | ja |
| OD-006 | Wettlogik | keine negativen Budgets | integration | P0 | RunState + Settlement | hohe stakes/fehlende Treffer | Budget bleibt >= 0 | nein | ja |
| RS-001 | Rennsimulation | deterministisches Ranking bei gleichem Seed | integration | P0 | RaceSimulator | seed 98765 zweimal | gleiche Platzierung | ja | ja |
| RS-002 | Rennsimulation | unterschiedliche Seeds variieren Ergebnis | integration | P1 | RaceSimulator | seed A vs B | Ergebnis darf differieren | ja | ja |
| RS-003 | Rennsimulation | Event-Interaktion wirkt auf Tempo | integration | P1 | RaceSimulator | Event erzwungen | temp_boost/effekt sichtbar | ja | ja |
| RS-004 | Rennsimulation | Trait+Track-Synergie greift | unit | P0 | Odds/Race Kern | mooslaeufer + feuchter Track | messbarer Bonus | ja | ja |
| RS-005 | Rennsimulation | keine unmoeglichen Zustaende | integration | P0 | RaceSimulator | komplette Race-Loop | keine NaN/Inf, keine invalid order | ja | ja |
| RF-001 | Run-Flow | Rennen zaehlt hoch | integration | P0 | RunState | 3x `advance_after_shop` | Index +1 je Schritt | nein | nein |
| RF-002 | Run-Flow | Run endet nach 3 Rennen | integration | P0 | RunState | Start + 3 Advances | `run_ended(won=true)` | nein | nein |
| RF-003 | Run-Flow | Start setzt Defaults | unit | P1 | RunState | modifizierter Zustand -> `start_new_run` | Budget/Modifier/Bets reset | nein | nein |
| RF-004 | Run-Flow | Reward wird uebernommen | integration | P1 | RewardGenerator + RunState | Shop offer anwenden | Modifier veraendert | ja | ja |
| MP-001 | Meta | erster Run schaltet Basisinhalte frei | integration | P0 | GameState | `register_run_result` | neue Unlocks laut Regelwerk | nein | nein |
| MP-002 | Meta | doppelte Unlocks bleiben einzigartig | unit | P0 | GameState | mehrfach gleiches Kriterium | keine Duplikate in arrays | nein | nein |
| MP-003 | Meta | History-Limit eingehalten | unit | P1 | GameState | > PROFILE_HISTORY_LIMIT Eintraege | auf Limit gekappt | nein | nein |
| SL-001 | Save/Load | fehlende Profil-Datei nutzt Defaults | integration | P0 | GameState | leerer user dir | Defaults + Datei wird erzeugt | nein | ja |
| SL-002 | Save/Load | korrupte Profildaten fallen auf Defaults zurueck | integration | P0 | GameState | ungueltiges Dictionary | keine Crashs, sane defaults | nein | ja |
| SL-003 | Save/Load | alte/fehlende Felder robust | integration | P0 | GameState | partielle profile data | fehlende Felder mit Defaults | nein | ja |
| SL-004 | Save/Load | Spracheinstellung persistiert | integration | P1 | GameState Prefs | locale setzen+speichern+neu laden | locale unveraendert | nein | ja |
| SL-005 | Save/Load | fehlgeschlagener Load korruptiert RAM nicht | regression | P0 | GameState | kaputte Datei nach validem Lauf | zuletzt guter Zustand bleibt konsistent | nein | ja |
| L10N-001 | Lokalisierung | alle verwendeten Keys vorhanden | integration | P0 | Translation-Dateien | key scan + de/en lookup | 0 fehlende Keys | nein | ja |
| L10N-002 | Lokalisierung | Umlaute/ss-Qualitaet in DE | integration | P0 | de.po + csv | suche `fuer`,`ausser`,`spaeter` in sichtbaren Strings | unerwuenschte ASCII-Ersatzformen fehlen | nein | ja |
| L10N-003 | Lokalisierung | Platzhalteranzahl stimmt | unit | P1 | Text Validator | `%` Platzhalter pro Key de/en | counts identisch | nein | ja |
| UIF-001 | UI-Flow | Hauptbuttons feuern Signals | integration | P1 | UI Screens | Szenen instanziieren, click emit | richtige Signalnamen + payload | nein | ja |
| UIF-002 | UI-Flow | kein Dead-End zwischen Screens | smoke | P0 | UI Router | Start -> PreRace -> Race -> Result -> Shop | jeder erwartete Wechsel moeglich | nein | ja |
| UIF-003 | UI-Flow | Tooltip-Logik robust | integration | P2 | TooltipPanel/Manager | hover enter/exit + missing text | kein Crash, fallback-Text | nein | ja |
| UIF-004 | UI-Flow | modale Dialoge blockieren korrekt | integration | P2 | Popup/Unlock Dialog | modal open + close | Fokus kehrt korrekt zurueck | nein | ja |
| SMK-001 | Smoke | Main Scene ladbar | smoke | P0 | `main.tscn` | headless load | exit code 0 | nein | nein |
| SMK-002 | Smoke | zentrale UI-Szenen ladbar | smoke | P0 | UI scenes | scene smoke script | alle Szenen instanziierbar | nein | nein |
| SMK-003 | Smoke | UTF-8-Guard sauber | smoke | P0 | localization guard | script run | keine encoding issues | nein | nein |

## Mindestumfang pro PR

- Wenn Kernlogik geaendert: mindestens ein neuer/angepasster Unit- oder Integrationstest.
- Wenn Bugfix: reproduzierender Regressionstest.
- Wenn Content geaendert: Datenvalidierung + Localization-Checks.
- Wenn UI-Flow geaendert: mindestens ein Smoke-/Flow-Check.
