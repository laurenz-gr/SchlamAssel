# Pixel-UI — Motion-Richtung

## Stil-Ziel

Kurz, **präzise**, leicht **snappy** — assoziiert mit Arcade/Pixel-Ästhetik, nicht mit Material-Design oder SaaS-Onboarding.

## Harmonieren mit Pixelfonts & Panels

- **Bewegung entlang der Pixelachse** (vorzugsweise ganzzahlige `position`-Offsets nach `floor()`).
- **Keine** subpixeligen Text-Positionen durch Tween (Text in `Label`/`RichTextLabel` nicht dauerhaft verschieben); lieber **Container** bewegen oder **modulate**.
- **Theme-„Ninepatch“-Panels** skalieren nur über **UI-Scale** (`GameState.ui_scale`), nicht pro Frame animieren.
- **Sprites:** Wenn UI-Icons Pixel-art sind, **kein** weiches Subpixel-Scaling während der Bewegung; Scale-Tweens nur **kurz** und nah bei `1.0`.

## Bewegungen, die gut funktionieren

- Kurze **Fade** (Alpha).
- Kleine **Slide** (12–36 px).
- **Scale** 0,94–1,06 für Pop/Press.
- **Stagger** mit 28–56 ms auf **Container-Kindern**, nicht auf jedem Buchstaben.

## Bewegungen, die man vermeiden sollte

- Lange **ease-in-out** auf Vollbild-Flächen („schwammig“).
- **Blur** als Übergang (teuer, wirkt un-pixelig).
- Starke **Rotation** von UI-Text.
- **Elastic/Back** standardmäßig (nur Rewards).

## Lesbarkeit

- Keine gleichzeitige Animation von **Zahlen** und **starkem** Layout-Shift.
- Odds und Budget: höchstens **ein** kurzer Zähler- oder Fade-Step; wenn unsicher: **statisch**.

## Technik

- `canvas_items` Stretch mit `ui_scale` — Motion nutzt dieselbe Basis, keine zusätzlichen `scale`-Spiele auf Root ohne Grund.
- Shader: nur sparsam; bevorzugt **Tween** auf `modulate`/`position`/`scale` von `Control`.
