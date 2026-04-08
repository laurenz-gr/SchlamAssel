extends CanvasLayer
class_name TooltipManager

@onready var _panel: Control = $TooltipPanel
var _priority: int = -9999
var _close_ticket: int = 0

func _ready() -> void:
	_panel.visible = false

func show_simple(title_key: String, body_key: String, anchor_pos: Vector2, priority: int = 0) -> void:
	show_rich({"title_key": title_key, "body_key": body_key, "anchor_pos": anchor_pos, "priority": priority, "mode": "simple"})

func show_rich(payload: Dictionary) -> void:
	var candidate_priority: int = int(payload.get("priority", 0))
	if _panel.visible and candidate_priority < _priority:
		return
	_priority = candidate_priority
	_close_ticket += 1
	var data := {
		"title": tr(str(payload.get("title_key", "UI_TOOLTIP_DEFAULT_TITLE"))),
		"body": tr(str(payload.get("body_key", "UI_TOOLTIP_DEFAULT_BODY"))),
		"lines": payload.get("lines", PackedStringArray()),
	}
	if _panel.has_method("present"):
		_panel.call("present", data)
	_panel.visible = true
	_position_tooltip(payload.get("anchor_pos", get_viewport().get_mouse_position()))

func hide_local(priority_threshold: int = 9999) -> void:
	if _priority > priority_threshold:
		return
	_priority = -9999
	_panel.visible = false

func _position_tooltip(anchor_pos: Vector2) -> void:
	var viewport_rect := get_viewport().get_visible_rect()
	var preferred := anchor_pos + Vector2(14, 14)
	var tooltip_size := _panel.size
	if tooltip_size.x <= 0.0:
		tooltip_size = Vector2(340, 140)
	if preferred.x + tooltip_size.x > viewport_rect.size.x:
		preferred.x = viewport_rect.size.x - tooltip_size.x - 8
	if preferred.y + tooltip_size.y > viewport_rect.size.y:
		preferred.y = anchor_pos.y - tooltip_size.y - 8
	_panel.position = Vector2(max(8.0, preferred.x), max(8.0, preferred.y))
