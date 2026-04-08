extends PanelContainer
class_name UiNotificationToast

@onready var _label: Label = $Margin/Label

func present(text: String, kind: String = "info") -> void:
	_label.text = text
	if kind == "warning":
		modulate = Color(1.0, 0.93, 0.82, 1.0)
	elif kind == "success":
		modulate = Color(0.86, 1.0, 0.9, 1.0)
	else:
		modulate = Color(1, 1, 1, 1)
