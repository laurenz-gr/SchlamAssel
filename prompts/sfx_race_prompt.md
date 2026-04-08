# Prompt - Race SFX

## Ziel
Erzeuge Race-SFX fuer Start, Bewegung, Kollisionen und Eventfeedback in kurzen 2D-Rennen mit Asseln. Fokus auf Lesbarkeit, Charakter und hohe Wiederholbarkeit.

## Stilbeschreibung
- organisch, kiesig, feucht, kleinformatig
- knackige Transienten, kurze Ausklaenge
- spuerbarer Materialbezug (Kork, Kies, Moos, Feuchtigkeit)
- verspielt, aber nicht cartoonhaft ueberdreht

## Technische Anforderungen
- Format: WAV (PCM)
- one-shots fuer Event-Sounds
- hohe Konsistenz in Pegel und Spektrum
- Variationen fuer haeufige Race-Events

## Negativvorgaben
- keine zu langen Tails
- keine massiven "cinematic impacts"
- kein ueberzeichneter Slapstick-Stil
- keine identischen Wiederholungen bei Scuttle/Countdown

## Konkrete Ausgabeliste
1. `sfx_race_start_01.wav`, `sfx_race_start_02.wav`
2. `sfx_race_start_countdown_01.wav` bis `sfx_race_start_countdown_03.wav`
3. `sfx_race_crowd_cheer_small_01.wav`, `sfx_race_crowd_cheer_small_02.wav`
4. `sfx_race_crowd_cheer_win_01.wav`, `sfx_race_crowd_cheer_win_02.wav`
5. `sfx_race_assel_scuttle_01.wav` bis `sfx_race_assel_scuttle_04.wav`
6. `sfx_race_assel_stumble_01.wav` bis `sfx_race_assel_stumble_03.wav`
7. `sfx_race_assel_collision_01.wav` bis `sfx_race_assel_collision_03.wav`
8. `sfx_race_moisture_splash_01.wav` bis `sfx_race_moisture_splash_03.wav`
9. `sfx_race_crumb_pickup_01.wav`, `sfx_race_crumb_pickup_02.wav`

## Naming-Hinweise
- Prefix `sfx_race_`
- Eventnamen klar in snake_case
- zweistellige Variantenummer
- Ausgabe als `.wav`

## Kopierbarer Prompt
Erzeuge ein Race-SFX-Set als WAV-Dateien fuer "SchlamAssel". Das Spiel ist ein 2D-Pixelart-Renn-Management mit Asseln im Terrarium. Soundcharakter: organisch, kiesig, feucht, kurz und lesbar; keine epischen Impacts und kein Slapstick. Liefere genau diese Dateien: sfx_race_start_01.wav, sfx_race_start_02.wav; sfx_race_start_countdown_01.wav bis sfx_race_start_countdown_03.wav; sfx_race_crowd_cheer_small_01.wav, sfx_race_crowd_cheer_small_02.wav; sfx_race_crowd_cheer_win_01.wav, sfx_race_crowd_cheer_win_02.wav; sfx_race_assel_scuttle_01.wav bis sfx_race_assel_scuttle_04.wav; sfx_race_assel_stumble_01.wav bis sfx_race_assel_stumble_03.wav; sfx_race_assel_collision_01.wav bis sfx_race_assel_collision_03.wav; sfx_race_moisture_splash_01.wav bis sfx_race_moisture_splash_03.wav; sfx_race_crumb_pickup_01.wav, sfx_race_crumb_pickup_02.wav.
