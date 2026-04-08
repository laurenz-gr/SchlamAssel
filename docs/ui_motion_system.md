# UI-Motion- und Transition-System (SchlamAssel / Godot 4)

## 1. Audit: aktueller Stand (Codebasis)

| Bereich | Befund |
|--------|--------|
| **Screen-Routing** | `UiRouter.show_screen()` schaltet nur `visible` um — **keine** Ein-/Ausblend-Motion, kein gemeinsamer Rhythmus. |
| **Overlays** | Pause (`UiPauseMenuOverlay`), Confirm: sichtbar/unsichtbar ohne kontrollierte Emergence/Dim. |
| **Interaktion** | `UiCardSelectable` nutzt Theme-Variationen (Normal/Hover/Selected) — **ohne** ergänzendes Motion-Feedback (Scale/Modulate). |
| **Tweens** | Punktuell: Meta-Kauf (`UiMetaScreen` Modulate-Flash), VFX-Manager — **nicht** zentral tokenisiert. |
| **Legacy** | `scripts/managers/gui_manager.gd` mit Fade-Overlay — **parallel** zum neuen `UiGuiManager`/`UiRouter`, nicht der aktive Hauptpfad. |
| **Accessibility** | Vor dieser Arbeit: kein persistiertes Reduced-Motion-Flag — jetzt: `GameState.ui_reduced_motion` + Signal (siehe `ui_motion_accessibility.md`). |

**Fazit:** Es fehlt eine **konsistente Motion-Sprache**, **Screen-Transitions** und **wiederverwendbare Presets**. Die technische Grundlage liegt unter `res://ui/motion/`.

---

## 2. Motion-Leitlinie des Spiels

1. **Motion erklärt Zustand** — Orientierung (wo bin ich?), Feedback (was hat geklickt?), Hierarchie (was ist primär?).
2. **Kurz vor lang** — Mikrointeraktionen 90–200 ms; Screen-Wechsel gesamt typisch **≤ 400–500 ms** effektiv wahrgenommen, ohne „Leerlauf“.
3. **Unterbrechbar** — Neue Interaktion bricht oder ersetzt laufende Tweens sinnvoll (`kill()` + neu); keine blockierenden „Cinematics“ in der UI.
4. **Eine Easing-Familie** — Primär `CUBIC OUT`, sekundär `QUAD OUT`, Screen leicht `SINE OUT` — **kein** wildes Mischen mit `BACK`/`ELASTIC`, außer punktuell für Rewards.
5. **Pixelart-tauglich** — Präzise, snappy Bewegungen; kleine Distanzen; **keine** smartphone-typischen, weichen Vollbild-Slides.
6. **Lesbarkeit zuerst** — Kein Wackeln auf Text; keine Animation, die Auswahl oder Odds verschleiert.
7. **Sparsamkeit** — Kein Dauer-Bounce; Hintergrund nur subtil idle, wenn es die Stimmung trägt und Performance passt.

---

## 3. Code-Anker

| Datei | Rolle |
|-------|--------|
| `godot/ui/motion/ui_motion.gd` | Tokens (ms, Distanz, Alpha, Scale), Easing-Helfer, `reduced_motion()` |
| `godot/ui/motion/ui_tween_helpers.gd` | Fade, Slide, Pop, Press, Stagger |
| `godot/ui/motion/ui_animation_presets.gd` | Benannte Presets (`PresetName`) |
| `godot/ui/motion/ui_transition_manager.gd` | Optionale orchestrierte Screen-Crossfade-Kette + Busy-Flag |
| `godot/ui/motion/ui_motion_debug.gd` | Optional Logging |

**Integration:** `UiTransitionManager` als Kind von `UiGuiManager` einhängen, `configure(UiRouter)` aufrufen; bei Screen-Wechsel `transition_to_screen(from_id, to_id, from_ctrl, to_ctrl)` statt direkt `show_screen` (siehe `screen_transition_map.md`).

---

## 4. Priorisierung der Umsetzung

### Must-have (sofort) — *High impact / low cost*

- Button **Press** (Compression) + Hover-Scale oder Theme+leichte Scale (`UiAnimationPresets.BUTTON_PRESS`).
- **Card Select/Deselect** mit einem Settle-Pulse (`CARD_SELECT` / `CARD_DESELECT`).
- **Screen-Fade** (Out → Router → In) via `UiTransitionManager` für die häufigsten Wechsel.
- **Modal/Pause:** Dim + Panel-Emerge (Preset `MODAL_OPEN`/`CLOSE`).
- **Stagger** für Hauptmenü- und Shop-Listen (`stagger_children_fade_in`).

### Sehr sinnvoll danach — *High impact / medium cost*

- Pre-Race: gestaffelte Karten + sanfte Info-Panel-Updates (State-Tween statt hartem Textwechsel).
- Result: rhythmischer Aufbau (Platzierung → Zahlen → CTA).
- Race: kurze Event-Pops, Status-Chip-Updates ohne Layout-Chaos.
- Tooltip/Toast: einheitliche Slide+Fade.

### Polishing — *High impact / high cost*

- Track-Preview / komplexe Screen-Choreografie mit `AnimationPlayer` nur wo Sequenz **fix** und selten geändert wird.
- Charaktervolle End-Run-/Meta-„Momente“ mit kurzer SFX/VFX-Kopplung (sparsam).

---

## 5. Kleinste starke Lösung („Minimal viable motion“)

1. **Button:** `BUTTON_PRESS` auf Primär-Buttons.
2. **Karten:** `CARD_SELECT` bei Auswahl; Theme bleibt Quelle der Wahrheit, Motion nur verstärkt.
3. **Screens:** `UiTransitionManager` mit einfachem **Fade** (bereits implementiert).
4. **Pause/Modal:** `MODAL_OPEN` auf Panel-Root; Backdrop-Dim separat (ColorRect-Alpha).
5. **Menü + Shop:** einmaliges `stagger_children_fade_in` beim `present_from_state`.

Das liefert **sofort** spürbare Qualität ohne Refactor aller Screens.

---

## 6. Die 10 wichtigsten UI-Animationen

1. Primär-Button **Press compress**
2. **Card select settle** (+ optional Deselect)
3. **Screen cross-fade** (Out/In)
4. **Modal / Pause emerge** + Backdrop-Dim
5. **Stagger reveal** (Menü / Shop)
6. **Toast** slide + fade
7. **Tooltip** fade + mini-lift
8. **CTA emphasis** wenn Auswahl gültig (modulate/scale einmalig)
9. **Result placement** reveal (gestaffelt)
10. **Reward / Badge pop** (kurz, `REWARD_POP`)

---

## 7. Wichtigste noch fehlende Übergänge / Feedbacks

- **Alle** reinen `visible`-Flips ohne Fade (Router) — adressiert durch `UiTransitionManager`.
- Pause/Settings: **kein** Dim/Emerge — Presets + Backdrop.
- Karten: nur Farbe/Theme, **kein** Motion — `CARD_*` Presets an `UiCardSelectable`/`AsselSelectCard` anbinden.
- Race-Overlay: Event-Zeilen **pop** kurz ein (eine Zeile Preset, kein Spam).

---

## 8. UX-Reflexion: wo Motion Wert hat — und wo nicht

| Situation | Wert | Hinweis |
|-----------|------|---------|
| Screen-Wechsel | **Hoch** | Orientierung; Fade kurz halten. |
| Auswahl Karte/Assel | **Hoch** | Sofortiges, kurzes Feedback. |
| Hover auf dichten Listen | **Mittel** | Subtil; kein konstantes Pulsieren. |
| Reine Informations-Labels | **Niedrig** | Kein Shake; höchstens einmaliges Reveal. |
| Odds/Zahlen | **Vorsicht** | Keine Animation, die Ziffern „springen“ lässt während Lesen. |
| Dauerhafte Idle-Animation auf Buttons | **Negativ** | Vermeiden. |

Motion, die **nur** dekorativ ist und keine Orientierung/Feedback liefert, **entfernen** oder auf Reduced Motion **abschalten**.

---

## 9. Definition of Done — UI-Motion-System

- [ ] `UiMotion`-Tokens sind die **einzige** maßgebliche Quelle für UI-Dauern in neuem Code (keine Magic Numbers).
- [ ] Screen-Wechsel nutzen **einen** definierten Übergang (Fade oder dokumentierte Variante) + **Spam-Schutz** (Busy/Debounce).
- [ ] Buttons und Auswahl-Karten haben **mindestens** Press bzw. Select-Feedback.
- [ ] `GameState.ui_reduced_motion` reduziert Dauer und entfernt nicht-essentielle Bewegungen (siehe `ui_motion_accessibility.md`).
- [ ] Performance: keine massiven Shader/Blur-Ketten; bevorzugt `modulate`, `position`, `scale`.
- [ ] `screen_transition_map.md` und `interactive_feedback_motion.md` sind mit dem Spielablauf abgeglichen.
- [ ] Audio/VFX nur an dokumentierten Hooks (`ui_motion_audio_hooks.md` / `ui_motion_vfx_hooks.md`).

---

## 10. Abschluss: Motion-Leitlinie (Kurzfassung)

**Kurz, klar, pixelig, unterbrechbar.** Primäraktionen spürbar, Sekundäres zurückhaltend, Screens mit einem gemeinsamen Fade-Rhythmus, Lesbarkeit und Reduced Motion respektiert.
