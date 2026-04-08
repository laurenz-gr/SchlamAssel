extends Control
signal acknowledged()

@onready var _title: Label = $Panel/Margin/VBox/Title
@onready var _body: RichTextLabel = $Panel/Margin/VBox/Body
@onready var _btn: Button = $Panel/Margin/VBox/Button


func _ready() -> void:
	_title.text = tr("UI_UNLOCK_TITLE")
	_btn.text = tr("UI_CONTINUE")
	_btn.tooltip_text = tr("TOOLTIP_UNLOCK_CONTINUE")
	_btn.pressed.connect(func() -> void: acknowledged.emit())


func present(unlocks: PackedStringArray, reason_text: String = "") -> void:
	_title.text = tr("UI_UNLOCK_TITLE")
	var lines: Array[String] = []
	if not reason_text.strip_edges().is_empty():
		lines.append(reason_text)
	if unlocks.is_empty():
		lines.append(tr("UI_UNLOCK_NONE"))
	else:
		for item in unlocks:
			lines.append("• %s" % _localized_unlock_label(item))
	_body.text = "\n".join(lines)
	_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		acknowledged.emit()


func _localized_unlock_label(raw_unlock: String) -> String:
	var chunks := raw_unlock.split(":")
	if chunks.size() != 2:
		return raw_unlock
	var category := chunks[0]
	var key := chunks[1]
	if category == "meta":
		return GameState.localized_meta_unlock_label(key)
	match category:
		"tracks":
			return tr("UNLOCK_TRACK_%s" % key.to_upper())
		"relics":
			return tr("UNLOCK_RELIC_%s" % key.to_upper())
		"traits":
			return tr("UNLOCK_TRAIT_%s" % key.to_upper())
		"events":
			return tr("UNLOCK_EVENT_%s" % key.to_upper())
		_:
			return raw_unlock
