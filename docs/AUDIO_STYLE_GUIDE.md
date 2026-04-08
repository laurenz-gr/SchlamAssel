# Audio Style Guide - SchlamAssel

## 1) Klangliche Gesamtidentitaet
SchlamAssel klingt wie ein kleines, lebendiges Terrarium mit Wettfieber: feucht, organisch, charmant schmuddelig und spielerisch spannend. Die Audio-Sprache bewegt sich zwischen "quirky Rennen" und "Management-Tension", ohne in epische Heldenpose oder reine Slapstick-Klamotte zu kippen.

Leitbild:
- **Skurril, aber liebevoll**: kleine Unebenheiten, handgemachte Details, keine sterile Perfektion.
- **Feucht-organisch**: Klicks, Tropfen, Schaben, Reiben, Moos-/Kies-Texturen.
- **Spielsystem im Fokus**: UI und Wett-Aktionen muessen sofort lesbar und befriedigend sein.
- **Spannung in kurzen Schueben**: Rennen verdichten, Menues atmen.

## 2) Audio-Tonalitaet
- **Grundton**: warm, trocken in den Mitten plus punktuell feuchte/klebrige Obertonelemente.
- **Charakter**: freundlich-verschroben, leicht nerdig, leicht dreckig.
- **Emotionale Achse**:
  - UI/Shop: neugierig, verspielt, taktil.
  - Race: nervoes, federnd, kompakt-druckvoll.
  - Boss/Tense: dichter, hektischer, engeres Stereo, mehr Puls.
  - Ergebnis: kurz, klar, belohnend oder sanft frustrierend.

## 3) Instrumentierungsrichtung
Empfohlene Kernpalette:
- **Melodisch/Hook**: Marimba, muted Glockenspiel, kurze Holzblock-Impulse, trockenes Pizzicato.
- **Rhythmisch**: kleine Percussion (wood taps, brush clicks, hand-perc), Tick-Elemente fuer Countdown.
- **Bass/Puls**: gedaempfte Bassimpulse (short pluck/sub-thump), nicht dominant.
- **Textur**: feuchte Foley-Layer (Tropfen, Reiben, Mikro-Spritzer), leise Lampen-Buzz-Anteile.
- **SFX-Fundament**: organische One-Shots mit klarer Transiente fuer Gameplay-Lesbarkeit.

## 4) Leitmotiv-Idee
Ein wiedererkennbares Motiv aus **3 bis 6 Noten**:
- Intervallcharakter: "ungewoehnlich, aber sofort merkbar" (z. B. kleiner Sprung + Sekundschritt).
- Rhythmik: synkopierter Mini-Hook (kurz-kurz-lang oder kurz-lang-kurz).
- Einsatz:
  - im Title deutlich,
  - im Race fragmentiert/rhythmisiert,
  - im Shop reduziert/leicht versetzt,
  - in Stings als verdichtetes Callout.

## 5) Signature-Sounds
Diese Soundmarker machen die Identitaet eindeutig:
- **Assel-Scuttle**: feines Mehrfachkratzen + minimaler feuchter Reibanteil.
- **Wett-Confirm**: trockener Klick + kurzer "chip" + subtile Nass-Textur.
- **Odds-Reveal**: sanfter spektraler Sweep mit Tick-Akzent.
- **Race-Start**: kurzer, federnder Startimpuls mit kleinem Luft-/Staubanteil.
- **Payout-Gain**: knackiger Positiv-Ping mit "kribbelndem" Ausklang.
- **Lampenhitze**: tiefer, unaufdringlicher Buzz als Wiedererkennungs-Ambience.

## 6) Do / Don'ts
### Do
- Kurze, gut lesbare Sounds mit klarer Attack.
- Fuer wichtige Events 2-4 Variationen verwenden.
- UI-Sounds tonal verwandt halten (gleiche Obertonfamilie).
- Musik in modularen Schichten denken (Base, Perc, Hook, Tension).
- Pausen zwischen Signalen zulassen.

### Don't
- Keine epischen Fantasy-Drums/Brass.
- Kein generischer 8-bit-Chiptune-Teppich.
- Keine Dauer-Melodie, die permanent Aufmerksamkeit bindet.
- Keine ueberlauten, spitzen SFX im 2-5 kHz Bereich.
- Keine identischen Wiederholungen fuer hochfrequente Events.

## 7) Lautheits- und Dichteprinzipien
Praktische Mix-Ziele (In-Game-Relation, nicht Mastering-Endnorm):
- **Music Bus**: Referenzpegel moderat, genug Headroom fuer SFX.
- **SFX Gameplay (kritisch)**: klar ueber Musik, aber ohne harte Spitzen.
- **UI**: praesent in Menues, im Rennen leicht reduziert.
- **Ambience**: stets unterhalb relevanter Interaktionssignale.

Dichte:
- Race-Phasen mit hoher Eventrate -> lieber kuerzere Samples, weniger Tail.
- Shop/UI -> mehr Luft, weniger gleichzeitige Layer.
- Boss -> Dichte erhoehen ueber Rhythmik und Puls, nicht nur Lautheit.

## 8) Bewusster Einsatz von Stille
Stille ist ein Feature, kein Lueckenfueller:
- Vor Race-Start (kurzer "Atemzug" vor Countdown).
- Direkt vor Ergebnis-Popup (Victory/Defeat wirkt staerker).
- In UI-Momenten mit Fokusentscheidung (Upgrade-/Relikt-Auswahl).
- Bei wiederholten Fehlaktionen kurz Sound ausduennen, um Fatigue zu vermeiden.

Ziel: Kontrast steigert Wirkung. Nicht alles muss permanent klingen.

## 9) Buses (Godot) & Platzhalter-Assets

Im Projekt nutzt `AudioManager` die Busse **Music**, **Stings**, **SFX\_UI**, **SFX\_Race**, **SFX\_Ambience** (siehe `default_bus_layout.tres` unter `godot/`). Mix-Ziele aus Abschnitt 7 daran ausrichten.

Für Continuous Integration und leere Arbeitskopien liegen unter `godot/assets_audio/**` stille **WAV**-Platzhalter für alle Manifest-Einträge aus `data/audio_manifest.json`. **Musik** und **Stings** verwenden ebenfalls WAV (Generator: `scripts/sync_audio_placeholders.py`). Finale Produktion kann wieder auf OGG wechseln, sobald echte Masters vorliegen.
