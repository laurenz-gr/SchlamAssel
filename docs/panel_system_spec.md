# Panel System Spec (verbindlich)

## Semantische Typen

| Typ | Theme-Variation | Wann nutzen | Max. pro Screen |
|-----|-----------------|-------------|-----------------|
| **Primärpanel** | `PanelPrimary` | Eine **Haupt**-Fläche: große Karte, zentrale Entscheidung, einziger „Objekt“-Rahmen | **1** |
| **Sekundärpanel** | `PanelSecondary` | Gruppierte Inhalte unterhalb des Fokus, Vergleichs-Spalten | **1–2** |
| **Inset / Infofläche** | `PanelInset` | Kurzinfos, Stat-Zeile, eingelassene Lesespalte | **0–2** |
| **Tooltip** | `PanelTooltip` | existierend | nach Bedarf |
| **Card (selectable)** | `CardSelectableNormal` / `Hover` / `Selected` | Shop, wählbare Angebote | **3–5** (Shop) |
| **Badge / Chip** | `Chip` | Budget, Rarity, Tags, „Renn 2/3“ | **beliebig**, klein |
| **Banner / Header** | `BannerHeader` | Screen-Titel-Zeile ohne volle Box um alles | **0–1** |
| **Modal** | `ModalPanel` | Bestätigen, Blocker | **0–1** |
| **Footer Action Bar** | `FooterBar` / `PanelSecondary` schmal | Primär/Sekundär-CTA | **1** |

## Aussehen (Flat-Phase, bis Ninepatch da ist)

- **Primär**: stärkster Kontrast (Border 2px, Gold/Moss-Akzent), `content_margin` 16–18.
- **Sekundär**: hellere Fläche oder schwächerer Border — **sofort** unterscheidbar von Primär.
- **Inset**: dunkler, 1px innen, **kleineres** Padding (8–12) — liest sich wie „eingelassen“.
- **Chip**: kompakt, 4–6px Radius oder **0** (hart pixelig).
- **Card selectable**: Normal &lt; Hover &lt; Selected; **Selected** = Goldrand + leichte Helligkeit.

## Border / Shadow / Inset

- **Shadow**: nur bei Primär/Modal leicht (1–2px Offset, 30–40% Schwarz) — nicht überall.
- **Radius**: Default **4–6px** für Flats; **0–2px** für Chips; große 10px-Radien nur für Modals oder explizit „weich“ markierte Screens.

## Harte Regeln

- Nicht **jeden** Text in ein Panel packen — Titel + Untertitel oft **ohne** Box (Outline am Text).
- **1 starker Container** statt 3 gleichwertiger `PanelCard`.
- **Box-in-Box** max. Tiefe **2** (Primär → Inset), nicht mehr ohne Review.

## Godot-Mapping

- `res://ui/components/panel_primary.tscn` → `theme_type_variation = &"PanelPrimary"`
- `res://ui/components/panel_secondary.tscn` → `PanelSecondary`
- `res://ui/components/card_selectable.tscn` → wechselt Variation per State

---

## Explizit prüfen: welche Boxen weg?

- **HeaderBar** als volles Panel: durch **BannerHeader** (Titel frei, Chips rechts) oder Primär nur für Titelzeile ersetzbar.
- **Odds**: kein volles `PanelCard` — **Inset** oder Zahlen + Chips.
- **Shop**: drei gleiche `PanelCard` → drei **CardSelectable** mit unterschiedlichem **Hintergrundton** (Rarity).
