# UI-Motion — VFX-Hooks

**Prinzip:** UI bleibt lesbar; VFX ist **Garnierung**, nicht Hauptinformation.

## Erlaubte Kopplungen

| Kontext | VFX | Hinweis |
|---------|-----|---------|
| Reward / TW-Gewinn | kurze Partikel / Sternchen am Icon | 1×, kurz |
| Unlock | kleiner Ring-Flash oder Icon-Pulse | nicht fullscreen |
| Shop-Kauf | Badge-Update + optional Spark an TW-Zeile | schon teilweise Modulate in Meta |
| Race-Event | bestehende Race-UI; kurzes Pop am Feed | kein Screen-Shake |
| Result-Sieg | dezentes Konfetti oder Sterne **hinter** Text | Lesbarkeit |

## Preset-Matrix

| Preset | VFX |
|--------|-----|
| ButtonPress | nein |
| CardSelect | optional 1 Partikel |
| RewardPop | **ja** (wenn Reward-Kontext) |
| ModalOpen | nein (außer spezielles Intro) |
| Screen-Fade | nein |

## Performance

- Keine Partikel pro Listenzeile beim Scroll.
- Pooling über `VfxManager` (bestehend); keine neuen Shader pro Screen.

## Reduced Motion

- Partikel **reduzieren** oder durch statisches Icon ersetzen.
- Keine großen Flächen-Shader.
