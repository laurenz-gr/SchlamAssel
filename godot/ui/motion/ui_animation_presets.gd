class_name UiAnimationPresets
extends Object
## Benannte Presets — Einsatzorte und Parameter siehe docs/ui_animation_tokens.md

enum PresetName {
	BUTTON_HOVER,
	BUTTON_PRESS,
	CARD_REVEAL,
	CARD_SELECT,
	CARD_DESELECT,
	TOOLTIP_APPEAR,
	MODAL_OPEN,
	MODAL_CLOSE,
	SCREEN_FADE_SLIDE_IN,
	SCREEN_FADE_SLIDE_OUT,
	REWARD_POP,
	TOAST_IN,
	TOAST_OUT,
}


static func run_preset(
	preset: PresetName,
	target: Control,
	tree_node: Node,
	extra: Dictionary = {}
) -> Tween:
	match preset:
		PresetName.BUTTON_HOVER:
			# Theme + leichte Scale — hier nur Scale-Hinweis, Hover meist Theme
			var s := Vector2(UiMotion.SCALE_HOVER, UiMotion.SCALE_HOVER)
			return UiTweenHelpers.pop_scale(target, tree_node, s, UiMotion.MS_ULTRA_FAST)
		PresetName.BUTTON_PRESS:
			return UiTweenHelpers.press_compress(target, tree_node)
		PresetName.CARD_REVEAL:
			var orig_pos := target.position
			target.position = orig_pos + Vector2(0, float(UiMotion.SLIDE_SHORT))
			target.modulate.a = 0.0
			var twr := tree_node.create_tween()
			twr.set_parallel(true)
			var tr1 := twr.tween_property(target, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_NORMAL))
			UiMotion.apply_primary_ease(tr1)
			var tr2 := twr.tween_property(target, "position", orig_pos, UiMotion.ms(UiMotion.MS_NORMAL))
			UiMotion.apply_primary_ease(tr2)
			return twr
		PresetName.CARD_SELECT:
			var tw := tree_node.create_tween()
			var t := tw.tween_property(target, "scale", Vector2.ONE * 1.01, UiMotion.ms(UiMotion.MS_FAST))
			UiMotion.apply_primary_ease(t)
			tw.tween_property(target, "scale", Vector2.ONE, UiMotion.ms(UiMotion.MS_NORMAL)).set_trans(
				UiMotion.EASE_SNAP_TRANS
			).set_ease(Tween.EASE_OUT)
			return tw
		PresetName.CARD_DESELECT:
			return UiTweenHelpers.pop_scale(target, tree_node, Vector2.ONE * 0.99, UiMotion.MS_FAST)
		PresetName.TOOLTIP_APPEAR:
			return UiTweenHelpers.fade_in(target, tree_node, UiMotion.MS_FAST)
		PresetName.MODAL_OPEN:
			target.scale = Vector2.ONE * UiMotion.SCALE_POP_IN_START
			target.modulate.a = 0.0
			var twm := tree_node.create_tween()
			twm.set_parallel(true)
			var t1 := twm.tween_property(target, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
			UiMotion.apply_screen_ease(t1)
			var t2 := twm.tween_property(target, "scale", Vector2.ONE, UiMotion.ms(UiMotion.MS_SCREEN_IN))
			UiMotion.apply_primary_ease(t2)
			return twm
		PresetName.MODAL_CLOSE:
			return UiTweenHelpers.fade_out(target, tree_node, UiMotion.MS_FAST)
		PresetName.SCREEN_FADE_SLIDE_IN:
			var from := Vector2(0, float(UiMotion.SLIDE_SCREEN))
			if extra.has("from"):
				from = extra["from"] as Vector2
			return UiTweenHelpers.slide_from_offset(target, tree_node, from, UiMotion.MS_SCREEN_IN, false)
		PresetName.SCREEN_FADE_SLIDE_OUT:
			return UiTweenHelpers.fade_out(target, tree_node, UiMotion.MS_SCREEN_OUT)
		PresetName.REWARD_POP:
			return UiTweenHelpers.pop_scale(
				target, tree_node, Vector2.ONE * UiMotion.SCALE_BADGE_POP, UiMotion.MS_NORMAL
			)
		PresetName.TOAST_IN:
			return UiTweenHelpers.slide_from_offset(
				target, tree_node, Vector2(0, float(UiMotion.SLIDE_MEDIUM)), UiMotion.MS_FAST, false
			)
		PresetName.TOAST_OUT:
			return UiTweenHelpers.fade_out(target, tree_node, UiMotion.MS_FAST)
		_:
			return tree_node.create_tween()
