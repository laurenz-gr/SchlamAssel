extends PanelContainer
class_name UiTrackInfoPanel

signal opened_details(payload: Dictionary)

@onready var _title: Label = $Margin/Layout/Title

func present(data: Dictionary) -> void:
	var key := str(data.get("title_key", ""))
	_title.text = tr(key) if key != "" else str(data.get("title", ""))

func emit_action() -> void:
	opened_details.emit({"id": "track_info_panel", "node": self})
