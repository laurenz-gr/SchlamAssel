extends Button
class_name UiBetButton

signal bet_pressed(payload: Dictionary)

func present(data: Dictionary) -> void:
	var key := str(data.get("title_key", ""))
	text = tr(key) if key != "" else str(data.get("title", ""))

func emit_action() -> void:
	bet_pressed.emit({"id": "bet_button", "node": self})
