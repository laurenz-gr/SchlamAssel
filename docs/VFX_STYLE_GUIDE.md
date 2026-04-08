# VFX Style Guide - SchlamAssel

## 1) VFX-Stil passend zur Pixelart
VFX muessen Pixelart unterstuetzen, nicht uebermalen. Der Stil ist klein, lesbar, lebendig und leicht schmuddelig-organisch. Effekte sollen klar kommunizieren, was im Spiel passiert, ohne die Asseln oder UI zu verdecken.

Leitprinzip:
- "Game-feel first": Lesbarkeit vor Spektakel.
- Kurze, praegnante Effekte statt flauschiger Dauernebel.
- Organische Mikrobewegung statt sauberer Sci-Fi-Glow-Aesthetik.

## 2) Formensprache
- Runde bis unregelmaessige Mikroformen (Tropfen, Spritzer, Kies-Partikel).
- Kurze Linien/Striche fuer Geschwindigkeit und Impact.
- Wobble-/Sternformen fuer Stolpern und Trait-Procs.
- Karten-/UI-Effekte eher geometrisch (Puls, Ring, Flash), aber nicht steril.

## 3) Farbregeln
Farbfamilien:
- **Moos/Organisch**: gruenlich, gedaempft.
- **Feucht/Wasser**: cyan/teal-akzentuiert, sparsam.
- **Staub/Kies**: beige-braun, niedrige Saettigung.
- **UI-Akzent positiv**: warmes gelb/bernstein.
- **UI-Akzent negativ**: stumpfes violett-rot, nicht knallrot.

Regeln:
- Pro Effekt maximal 1 Hauptfarbe + 1 Akzentfarbe.
- Kein durchgehender Neon-Look.
- Alpha nicht zu weich machen; Pixelkanten erhalten.

## 4) Einsatz von Partikeln
- Partikelanzahl klein halten (2D-Pixel-Look).
- Lebensdauer kurz und klar strukturiert.
- Geschwindigkeit und Ausrichtung vom Gameplay ableiten.
- Loops nur fuer Umwelt-/Dauerzustaende (z. B. heat shimmer), nicht fuer jede Interaktion.

## 5) Screen Feedback
- **Micro feedback** fuer Hover/Selection (klein, schnell, praezise).
- **Mid feedback** fuer Gameplay-Aktionen (Odds update, trait proc).
- **Strong feedback** fuer Ergebnis-Momente (payout burst, victory/defeat).

Kein Fullscreen-Blitz fuer Standardaktionen. Kamera-/Screen-Effekte sparsam und nur bei hoher Bedeutung.

## 6) UI-VFX vs. Race-VFX
### UI-VFX
- klar, sauber, kurz.
- eher radial/geometrisch.
- keine starke Partikelstreuung.

### Race-VFX
- organischer, chaotischer, materialbezogen.
- Bewegung entlang der Assel-Richtung.
- mehr kleine Partikel (Staub, Feuchte, Reibung), aber begrenzt.

## 7) Lesbarkeitsregeln
- Effekt muss in <= 200 ms erkennbar sein.
- Wichtige Gameplay-Infos nie durch VFX verdecken.
- Bei mehreren gleichzeitigen Effekten Priorisierung:
  1) spielrelevante Race-Hinweise
  2) Outcome/HUD-Feedback
  3) Ambient-Decoration
- Kontrast gegen Hintergrund immer testen (hell/dunkel-terrain Varianten).

## 8) Was vermieden werden soll
- Zu viele additive Glows.
- Langsame, milchige Overlays ueber dem gesamten Spielfeld.
- Realistische Rauchsimulationen ohne Pixelbezug.
- Zu grosse Sprite-Sheets fuer Mini-Events.
- VFX, die laenger laufen als der Gameplay-Impuls selbst.

## 9) Must-have und Nice-to-have
### Must-have
- speed_trail
- wet_splash
- dust_gravel_kick
- stumble_wobble_star
- lamp_heat_shimmer
- reward_sparkle
- card_reveal_flash
- payout_burst
- victory_burst
- defeat_poof
- hover_glow
- selection_ring
- trait_proc_pop
- odds_update_pulse

### Nice-to-have
- Wettervarianten (leichte Kondensationpartikel)
- seltene kritische Trait-Proc-Varianten
- transitions mit subtilen wipe/bloom-Akzenten
