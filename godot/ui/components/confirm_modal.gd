extends Control
class_name UiConfirmModal

signal confirmed
signal cancelled

@onready var _dim: ColorRect = $Dim
@onready var _panel: Control = $Layout
@onready var _body: Label = $Layout/Margin/VBox/Body
@onready var _cancel: Button = $Layout/Margin/VBox/Buttons/CancelButton
@onready var _confirm: Button = $Layout/Margin/VBox/Buttons/ConfirmButton

var _tween: Tween
var _closing: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_dim.modulate = Color(1, 1, 1, 0)
	_panel.modulate = Color(1, 1, 1, 1)
	_panel.scale = Vector2.ONE
	_panel.resized.connect(_on_panel_resized)
	_on_panel_resized()
	_cancel.pressed.connect(func() -> void: _close_with_result(false))
	_confirm.pressed.connect(func() -> void: _close_with_result(true))


func _on_panel_resized() -> void:
	_panel.pivot_offset = _panel.size * 0.5


func present(message: String, confirm_text: String, cancel_text: String) -> void:
	_closing = false
	_body.text = message
	_confirm.text = confirm_text
	_cancel.text = cancel_text
	visible = true
	if UiMotion.reduced_motion():
		_dim.modulate.a = 1.0
		_panel.modulate.a = 1.0
		_panel.scale = Vector2.ONE
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_dim.modulate.a = 0.0
	_panel.modulate.a = 0.0
	_panel.scale = Vector2.ONE * UiMotion.SCALE_POP_IN_START
	_tween = create_tween()
	_tween.set_parallel(true)
	var td := _tween.tween_property(_dim, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_screen_ease(td)
	var tp := _tween.tween_property(_panel, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_primary_ease(tp)
	var ts := _tween.tween_property(_panel, "scale", Vector2.ONE, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_primary_ease(ts)


## Sofort schließen ohne Signal (z. B. ui_cancel) — gleiche Wirkung wie bisher.
func hide_modal() -> void:
	_closing = false
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = false
	_reset_visuals()


func _close_with_result(was_confirm: bool) -> void:
	if _closing:
		return
	_closing = true
	if UiMotion.reduced_motion():
		hide_modal()
		_emit_result(was_confirm)
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var d: float = UiMotion.ms(UiMotion.MS_FAST)
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_dim, "modulate:a", 0.0, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "modulate:a", 0.0, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "scale", Vector2.ONE * UiMotion.SCALE_POP_IN_START, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(
		Tween.EASE_IN
	)
	_tween.set_parallel(false)
	_tween.tween_callback(func() -> void:
		_closing = false
		hide_modal()
		_emit_result(was_confirm)
	)


func _emit_result(was_confirm: bool) -> void:
	if was_confirm:
		confirmed.emit()
	else:
		cancelled.emit()


func _reset_visuals() -> void:
	_dim.modulate.a = 0.0
	_panel.modulate.a = 1.0
	_panel.scale = Vector2.ONE
