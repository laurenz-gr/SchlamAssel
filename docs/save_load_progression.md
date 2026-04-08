# Save / Load Progression (Godot 4)

## Ziele
- robust gegen fehlende/alte Felder
- klar getrennte Verantwortung je Datei
- einfache Wartbarkeit fuer Solo-Projekt

## Dateiaufteilung in `user://`
- `user://meta/unlocks.json`
  - freigeschaltete Inhalte, aktive Challenges, aktive Difficulty
- `user://meta/stats.json`
  - Lebenszeitstatistik und aggregierte Historie
- `user://meta/run_history.json`
  - letzte N Runs (z. B. 20), kompakt fuer UI
- `user://settings.cfg`
  - locale, Komfortoptionen, Audio/UI-Einstellungen

## JSON-Schema-Grundregeln
- jede Datei hat:
  - `schema_version` (int)
  - `created_at_utc` (string)
  - `updated_at_utc` (string)
- fehlende Felder werden aus `DEFAULT_*` in Code ergaenzt
- unbekannte Felder bleiben erhalten (forward-compatible read)

## Vorschlag Godot-Klassen
- `MetaSaveService.gd` (load/save orchestration, migrations, atomic write)
- `MetaUnlockState.gd` (Unlock-Daten + Validierung)
- `MetaStatsState.gd` (Statistik + Rolling Aggregates)
- `MetaRunHistoryState.gd` (Ringbuffer-Management)

## Schreibzeitpunkte
- **Nach Run-Ende:** rewards, stats, history, unlock-state speichern
- **Nach Unlock-Kauf:** unlock-state sofort speichern
- **Nach Settings-Aenderung:** `settings.cfg` separat speichern
- **Beim App-Exit:** final flush (idempotent)

## Atomic Save Pattern
1. In `user://meta/*.tmp` schreiben.
2. Datei validieren (JSON parse + Pflichtfelder).
3. Alte Datei nach `.bak` rotieren.
4. `.tmp` nach finalem Namen verschieben.

## Load-Reihenfolge beim Start
1. Settings laden (`settings.cfg`), Defaults mergen.
2. Unlocks laden.
3. Stats laden.
4. Run-History laden.
5. Konsistenzpruefung: ungueltige IDs aus Unlock-State entfernen, TW-Stand clampen.

## Defaults und Recovery
- fehlt eine Datei: defaults erzeugen, direkt persistieren
- Datei korrupt:
  - `.bak` versuchen
  - sonst defaults
  - im Log warnen (`push_warning`) mit Dateiname

## Migrationen / Versionierung
- pro Datei `schema_version`
- Beispiel:
  - v1 -> v2: `challenge_flags` von bool-map auf enum-map migrieren
  - v2 -> v3: `currency.tw` in `wallet.tw_balance` verschieben
- Migrationspfad im Code als reine Funktionen:
  - `migrate_unlocks_v1_to_v2(data: Dictionary) -> Dictionary`

## Trennung Unlocks / Einstellungen / Statistik
- Unlocks enthalten nie UI-Transient-Status.
- Settings enthalten keine progression-kritischen Werte.
- Statistik ist append-/aggregate-orientiert und beeinflusst keine Regeln direkt.

## Beispielstruktur `unlocks.json`
```json
{
  "schema_version": 1,
  "wallet": {
    "tw_balance": 37,
    "lifetime_earned": 214
  },
  "unlocked_ids": [
    "unlock.trait_mud_rocket",
    "unlock.bet_exacta_duo"
  ],
  "active_challenges": [],
  "active_difficulty": "difficulty.normal"
}
```

## Priorisierung
- **Must-have naechster Slice:** Dateitrennung, Defaults, Schema-Version, Atomic Write
- **Kurz danach:** `.bak` recovery + strukturierte Migrationstests
- **Spaeter:** optionale Cloud-Sync-Abstraktion
