extends PanelContainer
class_name UiOddsPanel

signal bet_option_changed(payload: Dictionary)

@onready var _title: Label = $Margin/Layout/Title
@onready var _debug_line: Label = $Margin/Layout/DebugLine

func present(data: Dictionary) -> void:
	var key := str(data.get("title_key", ""))
	_title.text = tr(key) if key != "" else str(data.get("title", ""))
	var dbg := str(data.get("debug_line", ""))
	if dbg.is_empty():
		_debug_line.visible = false
		_debug_line.text = ""
	else:
		_debug_line.visible = true
		_debug_line.text = dbg

func emit_action() -> void:
	bet_option_changed.emit({"id": "odds_panel", "node": self})
