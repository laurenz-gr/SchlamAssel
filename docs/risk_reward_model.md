# Risk/Reward-Modell

Dieses Dokument verbindet **Wetten**, **Run-Navigation** (Nodes), **Druck** und **Budget** zu einem konsistenten Risk/Reward-Rahmen.

## 1. Ebenen von Risiko

| Ebene | Beispiel | Belohnung | Bestrafung |
|-------|----------|-----------|------------|
| **Wette Win** | Hoher Stake auf Außenseiter | Hoher Payout | Totalverlust Einsatz |
| **Wette Place** | Stake auf Podest-Nähe | Moderater Payout | Oft geringerer Verlust als Win |
| **Extra-Bet** | Underdog / Checkpoint / Event-Trigger | Hohe Mults (konfigurationsabhängig) | Stake weg; teils +Druck (`main.gd` pressure bei Typen 1,3) |
| **Node-Wahl** | Elite, Risk-Payout-Regeln | Höhere Rewards / besondere Regeln | Mehr Varianz, spezielle Flops |
| **Relikt-Nebenwirkungen** | z. B. illegale Heat Coil | Power | +Druck |

## 2. Budget als Lebensleiste

- Start: `RunState.START_BUDGET` (aktuell 25).
- Bankrott (`budget <= 0`): Run-Ende nach Rennen (siehe `main.gd`).

**Policy:** Ein einzelnes Rennen soll den Run **selten** ohne vorherige Entscheidungsfehler/Risiko-Wahl beenden. Mehrere kleine Verluste oder ein bewusstes All-in sind ok.

## 3. Risk/Reward-Balancing-Regeln

1. **Kein Pflicht-High-Risk:** Sichere Optionen müssen **spielbar** bleiben (auch wenn nicht EV-optimal).
2. **High-Risk muss sich anfühlen:** Sichtbar höhere Quote oder spezieller Reward — nicht nur „verstecktes EV“.
3. **Stack-Limits:** Relikte + temporäre Odds-Mults + Außenseiter-Bonus brauchen implizite oder explizite Caps (siehe `balance_risks_manifest.json`).
4. **Druck** (`pressure`): Riskante Aktionen erhöhen Druck; System muss **Senkungs-Pfade** bieten (Events, Shop, klare UI), sonst degeneriert zu reiner Strafe (`balancing_risks.md`).

## 4. Comeback

Comeback ist möglich über:

- Platz-Payouts bei Teilerfolg
- `next_race_budget_bonus`, Event-Rewards
- Günstige Shop-Angebote (sofern im Slice)
- Trainings-Investition, die nächste Strecken wendet

**Ziel:** Nach einem schlechten Rennen soll der Spieler noch **1–2 sinnvolle** Entscheidungen haben, nicht nur Hoffnung.

## 5. Messgrößen

- Budget-Verteilung nach jedem Rennen (Median, P10, P90)
- Anteil Runs mit Budget &lt; 5 vor Rennen 3
- Gewinnrate bei „All-in Win“ vs. „konservativ“

Siehe `data/reward_balance_manifest.json` und `run_pacing_balance.md`.
