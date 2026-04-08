extends Node
class_name GuiManager
## Manages base panels, modal stack, and overlays.

@export var fade_duration: float = 0.16
@export var fade_peak_alpha: float = 0.2

var _base_panels: Dictionary = {}
var _overlay_panels: Dictionary = {}
var _modal_stack: Array[StringName] = []
var _fade_overlay: ColorRect
var _active_key: StringName = &""


func setup(panels: Dictionary, fade_overlay: ColorRect = null) -> void:
	setup_layers(panels, {}, fade_overlay)


func setup_layers(base_panels: Dictionary, overlays: Dictionary = {}, fade_overlay: ColorRect = null) -> void:
	_base_panels = {}
	for key in base_panels.keys():
		var panel = base_panels[key]
		if panel is Control:
			_base_panels[key] = panel
	_overlay_panels = {}
	for key in overlays.keys():
		var panel = overlays[key]
		if panel is Control:
			_overlay_panels[key] = panel
	_modal_stack.clear()
	_fade_overlay = fade_overlay
	if _fade_overlay:
		_fade_overlay.visible = false
		_fade_overlay.modulate.a = 0.0
	hide_all_overlays()


func switch_to(target_key: StringName) -> void:
	switch_base(target_key)


func switch_base(target_key: StringName) -> void:
	if not _base_panels.has(target_key):
		return
	if target_key == _active_key:
		_set_only_base_visible(target_key)
		return
	if _fade_overlay == null:
		_set_only_base_visible(target_key)
		_active_key = target_key
		return

	var tween := create_tween()
	_fade_overlay.visible = true
	tween.tween_property(_fade_overlay, "modulate:a", fade_peak_alpha, fade_duration * 0.5)
	tween.tween_callback(func(): _set_only_base_visible(target_key))
	tween.tween_property(_fade_overlay, "modulate:a", 0.0, fade_duration * 0.5)
	tween.tween_callback(func(): _fade_overlay.visible = false)
	_active_key = target_key


func set_overlay_visible(key: StringName, visible: bool) -> void:
	if not _overlay_panels.has(key):
		return
	var panel: Control = _overlay_panels[key]
	panel.visible = visible


func hide_all_overlays() -> void:
	for key in _overlay_panels.keys():
		var panel: Control = _overlay_panels[key]
		panel.visible = false


func push_modal(modal_key: StringName) -> void:
	if _modal_stack.has(modal_key):
		return
	_modal_stack.append(modal_key)
	set_overlay_visible(modal_key, true)


func pop_modal(modal_key: StringName = &"") -> void:
	if _modal_stack.is_empty():
		return
	var key := modal_key
	if key == &"":
		key = _modal_stack[_modal_stack.size() - 1]
	_modal_stack.erase(key)
	set_overlay_visible(key, false)


func _set_only_base_visible(target_key: StringName) -> void:
	for key in _base_panels.keys():
		var panel: Control = _base_panels[key]
		panel.visible = key == target_key
