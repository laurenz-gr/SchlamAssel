extends Node
class_name UiRouter

signal screen_changed(screen_id: StringName)
signal overlay_changed(overlay_id: StringName, visible: bool)

var _screen_nodes: Dictionary = {}
var _overlay_nodes: Dictionary = {}
var _current_screen: StringName = &""


func configure(screen_nodes: Dictionary, overlay_nodes: Dictionary = {}) -> void:
	_screen_nodes = {}
	_overlay_nodes = {}
	for key in screen_nodes.keys():
		if screen_nodes[key] is Control:
			_screen_nodes[key] = screen_nodes[key]
	for key in overlay_nodes.keys():
		if overlay_nodes[key] is Control:
			_overlay_nodes[key] = overlay_nodes[key]


func show_screen(screen_id: StringName) -> void:
	if not _screen_nodes.has(screen_id):
		push_warning("UiRouter: unknown screen '%s'" % screen_id)
		return
	for key in _screen_nodes.keys():
		var node: Control = _screen_nodes[key]
		node.visible = key == screen_id
	_current_screen = screen_id
	screen_changed.emit(screen_id)


func set_overlay_visible(overlay_id: StringName, is_visible: bool) -> void:
	if not _overlay_nodes.has(overlay_id):
		return
	var overlay: Control = _overlay_nodes[overlay_id]
	overlay.visible = is_visible
	overlay_changed.emit(overlay_id, is_visible)


func is_overlay_visible(overlay_id: StringName) -> bool:
	if not _overlay_nodes.has(overlay_id):
		return false
	return (_overlay_nodes[overlay_id] as Control).visible


func current_screen() -> StringName:
	return _current_screen
