# Font Pairing & Rules

## Auswahl primärer Pixel-UI-Font

**Kriterien**

- Klare Lesbarkeit bei 14–18 px in DE (Umlaute, ß).
- Stil: leicht verspielt, **nicht** ultradünn — passt zu Terrarium/Wettbüro.
- Lizenz: OFL oder projektkompatibel; Einbettung in Godot `DynamicFont` oder `FontFile`.

**Kandidaten-Typen** (konkrete Dateinamen beim Import festlegen):

1. **Kenney Pixel / ähnliche UI-Packs** — oft gut für Buttons.
2. **„Pixeloid“-Familien** — oft zu glatt; nur mit Outline testen.
3. **Custom**: Aus Aseprite-Font-Export — maximale Kohärenz, höherer Pflegeaufwand.

**Empfehlung für SchlamAssel**: Eine **einzige** primäre UI-Familie für Titel/Buttons/Labels; keine Font-Mischung pro Zeile.

## Paarung (Hybrid)

| Rolle | Font | Regel |
|-------|------|--------|
| Titel, Menü, Buttons, Chips | Pixel primär | Immer |
| BBCode-Fließtext (Pre-Race Details, Result „Warum“) | Optional sekundär | Nur wenn Zeilenlänge &gt; 3 Sätze und Lesbarkeit leidet |
| Zahlen (Quoten, Budget) | Gleiche wie Body oder **Tabular**-Variante | Keine zu schmalen Ziffern — Budget muss auf einen Blick lesbar sein |

## Größen (DE + EN)

- **Minimum Body**: 14 px bei 720p; unter 12 px nur für Badges.
- **Titel Screen / Hauptmenü**: 32–40 px einzeilig; zweizeilig mit `line_spacing` +4 px.
- **Button**: Mindesthöhe 44 px Touch-Ziel (`UiTypography.BUTTON_MIN_HEIGHT`) — Text vertikal zentriert.

## Regeln

1. **Keine** zwei konkurrierende Display-Fonts auf einem Screen.
2. **Fette** Stufen: lieber `outline` / Farbwechsel als zu viele Gewichte (Bitmap).
3. **Lange deutsche Wörter**: `autowrap_mode` + ausreichende `custom_minimum_size.width` auf Karten.
4. **RichTextLabel**: BBCode-`[font_size]` nur für Ausnahmen — Hierarchie primär über Theme-Varianten.

## Import-Checkliste (Godot)

- `multichannel_signed_distance_field` nur wenn bewusst für TTF; Bitmap oft **ohne** MSDF.
- Fallback für fehlende Glyphen testen (z. B. „…“, Umlaute).

## Dokumentationspflicht

- Gewählte Font-Datei + Lizenz in `README` oder Asset-README (nicht dieses File duplizieren — hier nur Regeln).
