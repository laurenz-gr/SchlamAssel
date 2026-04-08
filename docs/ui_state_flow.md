# UI State Flow

## Hauptfluss
1. Title (exklusiv)
2. Main Menu (exklusiv)
3. Run Start -> Pre-Race (exklusiv)
4. Race (exklusiv)
5. Result (exklusiv)
6. Shop / Upgrade (exklusiv)
7. Unlock / Reward (modal overlay)
8. Meta (exklusiv)
9. Settings (exklusiv)
10. Game Over / Victory (exklusiv)

## Parallel erlaubte Overlays
- Tooltip
- Notification Toast

## Modale Overlays
- Unlock Popup

## Persistente Hintergrund-Panels
- `HeaderBar` und `FooterActionBar` pro Screen (inhaltlich unterschiedlich, strukturell konsistent)
