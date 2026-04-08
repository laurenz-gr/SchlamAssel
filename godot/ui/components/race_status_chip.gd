extends PanelContainer
class_name UiRaceStatusChip

@onready var _title: Label = $Margin/Layout/Title


func present(data: Dictionary) -> void:
	var key := str(data.get("title_key", ""))
	_title.text = tr(key) if key != "" else str(data.get("title", ""))
