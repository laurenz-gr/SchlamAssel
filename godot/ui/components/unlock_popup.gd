extends PanelContainer
class_name UiUnlockPopup

signal accepted

@onready var _title: Label = $Margin/Layout/Title
@onready var _text: RichTextLabel = $Margin/Layout/Body
@onready var _button: Button = $Margin/Layout/ConfirmButton

func _ready() -> void:
	_button.pressed.connect(_on_confirm)
	visible = false

func present(payload: Dictionary) -> void:
	visible = true
	_title.text = tr(str(payload.get("title_key", "UI_UNLOCK_TITLE")))
	var lines: PackedStringArray = payload.get("lines", PackedStringArray())
	_text.text = "\n".join(lines)

func _on_confirm() -> void:
	visible = false
	accepted.emit()
