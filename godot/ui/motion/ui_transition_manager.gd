class_name UiTransitionManager
extends Node
## Orchestriert Screen-Wechsel mit Fade; verhindert Doppel-Triggers via busy-Flag.
## after_swap: direkt nach show_screen (Ziel noch alpha 0). after_fade_in: nach Einblendung.

signal transition_started(from_id: StringName, to_id: StringName)
signal transition_finished(to_id: StringName)

@export var enabled: bool = true

var _router: Node = null
var _busy: bool = false
var _current_tween: Tween = null


func configure(router: Node) -> void:
	_router = router


func is_busy() -> bool:
	return _busy


func cancel_current() -> void:
	if _current_tween != null and _current_tween.is_valid():
		_current_tween.kill()
	_current_tween = null
	_busy = false


func transition_to_screen(
	from_id: StringName,
	to_id: StringName,
	from_node: Control,
	to_node: Control,
	instant_if_reduced: bool = true,
	after_swap: Callable = Callable(),
	after_fade_in: Callable = Callable()
) -> void:
	if _router == null:
		push_warning("UiTransitionManager: router not configured")
		return
	if _busy:
		return
	if from_id == to_id:
		if after_swap.is_valid():
			after_swap.call()
		if after_fade_in.is_valid():
			after_fade_in.call()
		transition_finished.emit(to_id)
		return
	if not enabled:
		_router.call("show_screen", to_id)
		_reset_modulate(from_node, to_node)
		if after_swap.is_valid():
			after_swap.call()
		if after_fade_in.is_valid():
			after_fade_in.call()
		transition_finished.emit(to_id)
		return
	if instant_if_reduced and UiMotion.reduced_motion():
		_router.call("show_screen", to_id)
		_reset_modulate(from_node, to_node)
		if after_swap.is_valid():
			after_swap.call()
		if after_fade_in.is_valid():
			after_fade_in.call()
		transition_finished.emit(to_id)
		return

	_busy = true
	transition_started.emit(from_id, to_id)
	if _current_tween != null and _current_tween.is_valid():
		_current_tween.kill()
	_current_tween = null
	_current_tween = create_tween()
	_current_tween.set_parallel(false)

	from_node.modulate.a = 1.0
	var t_out := _current_tween.tween_property(from_node, "modulate:a", 0.0, UiMotion.ms(UiMotion.MS_SCREEN_OUT))
	UiMotion.apply_primary_ease(t_out)

	_current_tween.tween_callback(func() -> void:
		_router.call("show_screen", to_id)
		to_node.modulate.a = 0.0
		if after_swap.is_valid():
			after_swap.call()
	)

	var t_in := _current_tween.tween_property(to_node, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_screen_ease(t_in)

	_current_tween.tween_callback(func() -> void:
		_reset_modulate(from_node, to_node)
		if after_fade_in.is_valid():
			after_fade_in.call()
		_busy = false
		_current_tween = null
		transition_finished.emit(to_id)
	)


static func _reset_modulate(from_node: Control, to_node: Control) -> void:
	from_node.modulate.a = 1.0
	to_node.modulate.a = 1.0
