extends Control
class_name TooltipPanel

@onready var _title: Label = $Root/VBox/Title
@onready var _body: RichTextLabel = $Root/VBox/Body

@export var offset: Vector2 = Vector2(14, 14)
@export var max_width: float = 420.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide_tooltip()


func show_tooltip(title_text: String, body_text: String, anchor_pos: Vector2) -> void:
	_title.text = title_text
	_body.text = body_text
	_root_width_clamp()
	visible = true
	await get_tree().process_frame
	_place_near(anchor_pos)


func hide_tooltip() -> void:
	visible = false
	_title.text = ""
	_body.text = ""


func _root_width_clamp() -> void:
	var viewport_size := get_viewport_rect().size
	var target_width := minf(max_width, viewport_size.x * 0.4)
	$Root.custom_minimum_size.x = target_width


func _place_near(anchor_pos: Vector2) -> void:
	var rect_size: Vector2 = $Root.size
	var viewport := get_viewport_rect()
	var p := anchor_pos + offset
	p.x = clampf(p.x, 8.0, viewport.size.x - rect_size.x - 8.0)
	p.y = clampf(p.y, 8.0, viewport.size.y - rect_size.y - 8.0)
	position = p
