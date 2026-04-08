extends PanelContainer
class_name UiTooltipPanel

@onready var _title: Label = $Content/Title
@onready var _body: Label = $Content/Body
@onready var _extra: RichTextLabel = $Content/ExtraLines

func present(data: Dictionary) -> void:
	_title.text = str(data.get("title", ""))
	_body.text = str(data.get("body", ""))
	var lines: PackedStringArray = data.get("lines", PackedStringArray())
	if lines.size() > 0:
		_extra.visible = true
		_extra.text = "
".join(lines)
	else:
		_extra.visible = false
		_extra.text = ""
