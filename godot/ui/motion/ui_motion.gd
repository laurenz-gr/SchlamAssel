class_name UiMotion
extends Object
## Zentrale Motion-Tokens, Easing-Profile und Accessibility-Hilfen für die Pixel-UI.
## Siehe docs/ui_animation_tokens.md und docs/ui_motion_system.md

#region Dauer (ms) — verbindlich für Presets
const MS_ULTRA_FAST := 90
const MS_FAST := 140
const MS_NORMAL := 200
const MS_SLOW := 280
## Screen-Wechsel (Ein-/Ausblendsequenz gesamt ~2× Anteil, aber gekappt)
const MS_SCREEN_OUT := 160
const MS_SCREEN_IN := 200
const MS_SCREEN_CROSS := 320
#endregion

#region Stagger / Rhythmus
const STAGGER_MS_TIGHT := 28
const STAGGER_MS_LIST := 40
const STAGGER_MS_HERO := 56
#endregion

#region Distanzen (px, vor UI-Scale; Control.position-Offsets gerne pixelgenau halten)
const SLIDE_SHORT := 12
const SLIDE_MEDIUM := 24
const SLIDE_SCREEN := 36
#endregion

#region Alpha
const ALPHA_DIM_BACKDROP := 0.55
const ALPHA_DISABLED := 0.55
const ALPHA_GHOST := 0.72
#endregion

#region Scale (behutsam; Pixel-UI vermeidet große Sprünge)
const SCALE_HOVER := 1.02
const SCALE_PRESS := 0.97
const SCALE_POP_IN_START := 0.94
const SCALE_BADGE_POP := 1.06
const SCALE_CARD_SELECTED := 1.0
#endregion

#region Easing — konsistente Familie (kein wildes Mischen)
## Primär: schnelle, klare Antwort
const EASE_PRIMARY_TRANS := Tween.TRANS_CUBIC
const EASE_PRIMARY_EASE := Tween.EASE_OUT
## Sekundär: leichter, kürzer
const EASE_SECONDARY_TRANS := Tween.TRANS_QUAD
const EASE_SECONDARY_EASE := Tween.EASE_OUT
## Screen: etwas weicher, aber nicht „schleimig“
const EASE_SCREEN_TRANS := Tween.TRANS_SINE
const EASE_SCREEN_EASE := Tween.EASE_OUT
## Snappy Rückstellungen (Press, Deselect)
const EASE_SNAP_TRANS := Tween.TRANS_QUAD
const EASE_SNAP_EASE := Tween.EASE_IN_OUT
#endregion


static func _game_state() -> Node:
	var ml := Engine.get_main_loop()
	if ml == null:
		return null
	return ml.root.get_node_or_null(^"GameState") as Node


static func reduced_motion() -> bool:
	var gs := _game_state()
	if gs == null:
		return false
	return bool(gs.get("ui_reduced_motion"))


static func ms(duration_ms: int, factor: float = 1.0) -> float:
	var d := int(round(float(duration_ms) * factor))
	if reduced_motion():
		d = int(round(float(d) * 0.35))
		d = maxi(d, 1)
	return d / 1000.0


static func stagger_step_ms(base_ms: int) -> int:
	if reduced_motion():
		return 0
	return base_ms


static func should_skip_nonessential() -> bool:
	return reduced_motion()


static func apply_primary_ease(tween: PropertyTweener) -> PropertyTweener:
	return tween.set_trans(EASE_PRIMARY_TRANS).set_ease(EASE_PRIMARY_EASE)


static func apply_secondary_ease(tween: PropertyTweener) -> PropertyTweener:
	return tween.set_trans(EASE_SECONDARY_TRANS).set_ease(EASE_SECONDARY_EASE)


static func apply_screen_ease(tween: PropertyTweener) -> PropertyTweener:
	return tween.set_trans(EASE_SCREEN_TRANS).set_ease(EASE_SCREEN_EASE)


static func apply_snap_ease(tween: PropertyTweener) -> PropertyTweener:
	return tween.set_trans(EASE_SNAP_TRANS).set_ease(EASE_SNAP_EASE)
