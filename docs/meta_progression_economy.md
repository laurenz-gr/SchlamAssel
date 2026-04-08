# Meta-Progression Economy

## Ziele der Oekonomie
- Jede Niederlage bringt messbaren Fortschritt.
- Siege sind schneller, aber nicht zwingend fuer Fortschritt.
- Keine unendliche Skalierung, keine Pflicht-Grindspirale.
- Unlock-Tempo ist planbar und fuer Balancing leicht justierbar.

## Waehrung: Terrarium-Wissen (TW)
TW wird pro Run berechnet und sofort gutgeschrieben.

## Reward-Formel (v1)
```text
TW = base
   + race_component
   + bet_component
   + event_component
   + placement_bonus
   + streak_breaker_bonus

base = 6
race_component = min(6, races_finished)
bet_component = min(4, successful_bets)
event_component = min(4, events_resolved / 2, abgerundet)
placement_bonus = 5 bei Run-Sieg, sonst 0
streak_breaker_bonus = 2 wenn letzter Run verloren und dieser gewonnen
```

### Erwartungswerte
- Niederlage mit 4 Rennen, 2 erfolgreichen Wetten, 3 Events: ~13 TW
- Solider Sieg: 18-22 TW
- Sehr guter Sieg mit hoher Interaktion: 23-25 TW (Deckel durch Caps)

## Kostenleitplanke
- Fruehe Unlocks: 10-16 TW
- Mid Unlocks: 18-28 TW
- Spaete Unlocks / Challenges: 30-45 TW

Damit entsteht:
- erster waehlbarer Unlock meist nach Run 1-2
- volles Grundspiel nach ca. 6-8 Runs
- tiefe Spezialoptionen ab Run 9+

## Meilenstein-Belohnungen (zusatzlich zu TW)
- Milestone A: +8 TW
- Milestone B: +10 TW
- Milestone C: +12 TW
- Challenge-Sieg: +1 kosmetischer Token oder +1 Codex-Stempel (kein Stat-Buff)

## Anti-Grind-Mechaniken
- **Weekly Soft Cap (optional spaeter):** nach sehr vielen Runs sinkt nur der Bonusanteil, nie der Basisanteil.
- **Catch-up:** bei 3 Niederlagen in Folge +2 TW einmalig pro Folge.
- **No dead runs:** Minimum 8 TW pro Run, wenn bis Rennen 2 gespielt wurde.

## Kaufmodell
- Waehlbarer Shop mit 3 Kandidaten pro Meta-Session.
- 1x kostenlose "Angebot neu mischen" pro Meta-Session.
- Keine Rueckgabe noetig, da Pools kuratiert und risikoarm bleiben.

## Keine Paywall-Logik
- Keine Premium-Waehrung.
- Keine Time-Gates.
- Keine Energie-Mechanik.
- Keine "kostenpflichtige" Reaktivierung von Progression.

## Tuning-Hebel fuer spaeter
- `base` und Caps anpassen (Progressionstempo)
- Kostenkurve je Unlock-Tier
- Milestone-Boni
- Angebotsgroesse (2-4 Optionen)
- Challenge-Reward-Typen (nur Vielfalt/Kosmetik)
