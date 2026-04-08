extends PanelContainer
class_name UiCardSelectable

## Referenz-Komponente: wählbare Karte (Shop, ggf. Roster-Zellen).
signal card_pressed(payload: Dictionary)

var _selected: bool = false
var _hovering: bool = false
var _motion_tween: Tween


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resized.connect(_on_resized_pivot)
	_on_resized_pivot()
	_refresh_variation()


func _on_resized_pivot() -> void:
	pivot_offset = size * 0.5


func set_selected(v: bool) -> void:
	var changed := _selected != v
	_selected = v
	_refresh_variation()
	if changed:
		_play_select_motion()


func _play_select_motion() -> void:
	if UiMotion.reduced_motion():
		return
	if _motion_tween != null and _motion_tween.is_valid():
		_motion_tween.kill()
	if _selected:
		_motion_tween = UiAnimationPresets.run_preset(UiAnimationPresets.PresetName.CARD_SELECT, self, self)
	else:
		_motion_tween = UiAnimationPresets.run_preset(UiAnimationPresets.PresetName.CARD_DESELECT, self, self)


func is_selected() -> bool:
	return _selected


func _on_mouse_entered() -> void:
	_hovering = true
	_refresh_variation()


func _on_mouse_exited() -> void:
	_hovering = false
	_refresh_variation()


func _on_focus_entered() -> void:
	_refresh_variation()


func _on_focus_exited() -> void:
	_refresh_variation()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			card_pressed.emit({"node": self})
			accept_event()
	elif event is InputEventKey and event.pressed and event.is_action("ui_accept"):
		card_pressed.emit({"node": self})
		accept_event()


func _refresh_variation() -> void:
	if _selected:
		theme_type_variation = &"CardSelectableSelected"
	elif _hovering or has_focus():
		theme_type_variation = &"CardSelectableHover"
	else:
		theme_type_variation = &"CardSelectableNormal"
