extends PanelContainer
class_name UiScreenHeader

## Banner-Header: Titel ohne volle „Formular-Box“; optional Slots für Chips rechts.

@onready var _title: Label = $Margin/Layout/Title
@onready var _chip_row: HBoxContainer = $Margin/Layout/ChipRow


func _ready() -> void:
	_chip_row.hide()


func present_title(title_key: String) -> void:
	_title.text = tr(title_key) if title_key != "" else ""


func set_chips_visible(v: bool) -> void:
	_chip_row.visible = v


func get_chip_row() -> HBoxContainer:
	return _chip_row
