# UI-Motion — Audio-Hooks

**Prinzip:** Sparsam, konsistent, keine Sound-Spam-Hölle. Pro Nutzeraktion höchstens **ein** kurzer UI-Sound, Ausnahmen nur bei Rewards.

## Erlaubte Events (Beispiele)

| Moment | Sound-Idee | Lautstärke | Hinweis |
|--------|------------|------------|---------|
| Hover (optional) | leiser „tick“ | sehr niedrig | Nur auf Desktop mit Maus; oft **weglassen** |
| Select / Fokus | kurzer „tick“ | niedrig | Gamepad: sinnvoll |
| Primär-Press | „click“ / Assel-Foley | normal | Mit `BUTTON_PRESS` synchron (~0–30 ms) |
| Confirm / Kauf | „thump“ / Kassen-Sound | normal | Ein Shot |
| Reward / Unlock | „sparkle“ / TW-Chime | etwas höher | Max. 1× pro Ereignis |
| Pause öffnen | kurzer „whoosh“ | niedrig | Optional |
| Screen-Transition | sehr kurzer „sting“ | niedrig | **Optional**; bei Reduced Motion oft **aus** |

## Kopplung an Presets (Richtlinie)

| Preset | SFX |
|--------|-----|
| ButtonHover | optional / meist **nein** |
| ButtonPress | **ja** (kurz) |
| CardSelect | **ja** (tick) oder nein wenn schon Press-Sound auf Button |
| CardDeselect | nein |
| ModalOpen | optional whoosh |
| ModalClose | optional leise |
| ScreenFade* | optional sting |
| ToastIn | optional |
| RewardPop | **ja** bei echtem Reward |

## Anti-Patterns

- Gleicher Sound auf **Hover + Press + Select** in derselben Karte.
- Looping UI-Ambience auf Buttons.
- Lauter Sting bei **jedem** Screen-Wechsel.

## Implementierung

- Über `AudioManager`-Methoden (bestehende Busse nutzen); keine neuen Player pro Button ohne Pooling-Strategie.
- Reduced Motion: Audio **nicht** kürzen, außer „whoosh“/Transition-Stings optional abschaltbar (Geschmackssache; dokumentiert als optional).
