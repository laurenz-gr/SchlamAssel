# UI Cleanup — VFX Needs

> Ergänzt `data/ui_vfx_manifest.json`.

## Must-have (subtil, 60fps-freundlich)

| VFX-ID | Ort | Beschreibung |
|--------|-----|--------------|
| `vfx_ui_selection_pulse` | Shop selected | einmaliger leichter Gold-Puls am Rahmen |
| `vfx_ui_roster_pick_ring` | Pre-Race | kurzer Ring um gewählte Assel-Zelle |
| `vfx_ui_cta_ready` | Footer | dezentes Glow wenn Shop-Auswahl valide |

## Should-have

- `vfx_ui_menu_dust_mote` — 1–2 Pixel-Partikel im Hauptmenü-Hintergrund (sehr sparsam).

## Vermeiden

- Vollbild-Blur oder schwere Post-Processing-Overlays — passt nicht zu Pixel-Ästhetik.
