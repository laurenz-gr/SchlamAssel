class_name UiTweenHelpers
extends Object
## Wiederverwendbare Tween-Bausteine (Fade, Slide, Pop). Interrupt: vorherige Tweens am Node killen.

static func kill_motion_tweens(target: Object) -> void:
	if target is Node:
		var n := target as Node
		for i in n.get_child_count():
			var ch: Variant = n.get_child(i)
			if not (ch is Tween):
				continue
			var tw := ch as Tween
			if tw.is_valid():
				tw.kill()


static func fade_to(
	target: CanvasItem,
	tree_node: Node,
	alpha: float,
	duration_ms: int,
	ease_primary: bool = true
) -> Tween:
	var tw := tree_node.create_tween()
	var sec := UiMotion.ms(duration_ms)
	var t := tw.tween_property(target, "modulate:a", alpha, sec)
	if ease_primary:
		UiMotion.apply_primary_ease(t)
	else:
		UiMotion.apply_screen_ease(t)
	return tw


static func fade_in(target: CanvasItem, tree_node: Node, duration_ms: int = UiMotion.MS_FAST) -> Tween:
	target.modulate.a = 0.0
	return fade_to(target, tree_node, 1.0, duration_ms, true)


static func fade_out(target: CanvasItem, tree_node: Node, duration_ms: int = UiMotion.MS_FAST) -> Tween:
	return fade_to(target, tree_node, 0.0, duration_ms, true)


static func slide_from_offset(
	target: Control,
	tree_node: Node,
	from_offset: Vector2,
	duration_ms: int,
	reset_position_after: bool = false
) -> Tween:
	var orig := target.position
	target.position = orig + from_offset
	var tw := tree_node.create_tween()
	var t := tw.tween_property(target, "position", orig, UiMotion.ms(duration_ms))
	UiMotion.apply_screen_ease(t)
	if reset_position_after:
		tw.tween_callback(func() -> void: target.position = orig)
	return tw


static func pop_scale(
	target: Control,
	tree_node: Node,
	from_scale: Vector2,
	duration_ms: int
) -> Tween:
	var orig := target.scale
	target.scale = from_scale
	var tw := tree_node.create_tween()
	var t := tw.tween_property(target, "scale", orig, UiMotion.ms(duration_ms))
	UiMotion.apply_primary_ease(t)
	return tw


static func press_compress(target: Control, tree_node: Node) -> Tween:
	var orig := target.scale
	var tw := tree_node.create_tween()
	tw.tween_property(target, "scale", orig * UiMotion.SCALE_PRESS, UiMotion.ms(UiMotion.MS_ULTRA_FAST)).set_trans(
		UiMotion.EASE_SNAP_TRANS
	).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "scale", orig, UiMotion.ms(UiMotion.MS_FAST)).set_trans(UiMotion.EASE_SNAP_TRANS).set_ease(
		Tween.EASE_OUT
	)
	return tw


static func stagger_children_fade_in(
	container: Control,
	tree_node: Node,
	duration_ms: int,
	stagger_ms: int
) -> Tween:
	var vis: Array[CanvasItem] = []
	for c in container.get_children():
		if c is CanvasItem:
			var ci := c as CanvasItem
			if ci.visible:
				vis.append(ci)
	if vis.is_empty():
		return null
	if UiMotion.reduced_motion():
		for ci in vis:
			ci.modulate.a = 1.0
		return null
	for ci in vis:
		ci.modulate.a = 0.0
	var seq := tree_node.create_tween()
	var first := true
	for ci in vis:
		if not first and stagger_ms > 0:
			seq.tween_interval(UiMotion.ms(stagger_ms))
		first = false
		var t := seq.tween_property(ci, "modulate:a", 1.0, UiMotion.ms(duration_ms))
		UiMotion.apply_primary_ease(t)
	return seq


## Explizite Liste (z. B. Header → Zeilen → Footer), Reihenfolge = Array-Reihenfolge.
static func stagger_fade_in_canvas_items(
	items: Array[CanvasItem],
	host: Node,
	duration_ms: int,
	stagger_ms: int
) -> Tween:
	if items.is_empty():
		return null
	if UiMotion.reduced_motion():
		for ci in items:
			ci.modulate.a = 1.0
		return null
	for ci in items:
		ci.modulate.a = 0.0
	var seq := host.create_tween()
	var first := true
	for ci in items:
		if not first and stagger_ms > 0:
			seq.tween_interval(UiMotion.ms(stagger_ms))
		first = false
		var t := seq.tween_property(ci, "modulate:a", 1.0, UiMotion.ms(duration_ms))
		UiMotion.apply_primary_ease(t)
	return seq
