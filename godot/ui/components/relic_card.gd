extends UiCardSelectable
class_name UiRelicCard

signal selected(payload: Dictionary)

@onready var _icon: TextureRect = $Margin/Layout/TopRow/Icon
@onready var _title: Label = $Margin/Layout/TopRow/TextCol/Title
@onready var _tagline: Label = $Margin/Layout/TopRow/TextCol/Tagline
@onready var _category_badge: PanelContainer = $Margin/Layout/CategoryBadge
@onready var _category_label: Label = $Margin/Layout/CategoryBadge/Margin/Label


func _ready() -> void:
	super._ready()
	card_pressed.connect(_on_card_pressed)


func _on_card_pressed(_payload: Dictionary) -> void:
	selected.emit({"id": "relic_card", "node": self})


func present(data: Dictionary) -> void:
	if data.has("title_key"):
		_title.text = tr(str(data["title_key"]))
	elif data.has("title"):
		_title.text = str(data["title"])
	else:
		_title.text = ""

	var tag := str(data.get("tagline", ""))
	if tag.is_empty():
		_tagline.visible = false
	else:
		_tagline.visible = true
		_tagline.text = tag

	var cb := str(data.get("category_badge", ""))
	if cb.is_empty():
		_category_badge.visible = false
	else:
		_category_badge.visible = true
		_category_label.text = cb

	var tex: Texture2D = data.get("icon", null) as Texture2D
	if tex == null:
		_icon.visible = false
	else:
		_icon.visible = true
		_icon.texture = tex

	var accent: Variant = data.get("accent_color", null)
	if accent is Color:
		_apply_chip_accent(accent as Color)
	else:
		_category_badge.remove_theme_stylebox_override("panel")


func _apply_chip_accent(c: Color) -> void:
	var base: StyleBox = _category_badge.get_theme_stylebox("panel")
	if base == null:
		return
	var sb := base.duplicate() as StyleBoxFlat
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.set_corner_radius_all(5)
		sb.set_border_width_all(1)
		sb.content_margin_left = 8
		sb.content_margin_top = 4
		sb.content_margin_right = 8
		sb.content_margin_bottom = 4
	sb.border_color = Color(c.r, c.g, c.b, 0.92)
	sb.bg_color = Color(c.r * 0.45, c.g * 0.55, c.b * 0.55, 0.28)
	_category_badge.add_theme_stylebox_override("panel", sb)
