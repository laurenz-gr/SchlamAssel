extends PanelContainer
class_name UiAsselSelectCard

signal assel_selected(index: int)

@onready var _portrait: TextureRect = $Margin/Layout/Row/Portrait
@onready var _name_label: Label = $Margin/Layout/Row/TextCol/NameLabel
@onready var _style_label: Label = $Margin/Layout/Row/TextCol/StyleLabel
@onready var _hint_label: Label = $Margin/Layout/Row/TextCol/HintLabel
@onready var _badge: Label = $Margin/Layout/BadgeRow/YourPickBadge

var _index: int = -1


func _ready() -> void:
	gui_input.connect(_on_gui_input)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		assel_selected.emit(_index)
		return
	if event is InputEventKey and event.pressed and event.is_action("ui_accept"):
		assel_selected.emit(_index)
		accept_event()


func present(data: Dictionary) -> void:
	_index = int(data.get("index", -1))
	var a: AsselData = data.get("assel") as AsselData
	var selected: bool = bool(data.get("selected", false))
	var t: TrackData = data.get("track") as TrackData
	var run: RunState = data.get("run") as RunState
	var win_p: float = float(data.get("win_prob", 0.18))
	if a == null:
		return
	_name_label.text = a.localized_name()
	_name_label.tooltip_text = "%s\n%s" % [a.localized_name(), a.localized_species_style()]
	_style_label.visible = false
	if t != null and run != null:
		_hint_label.text = tr(OddsCalculator.presentation_win_chance_bucket_key(win_p)) + " · " + tr(
			OddsCalculator.presentation_track_fit_tier_key(OddsCalculator.track_fit_score_for_ui(a, t, run))
		)
	else:
		_hint_label.text = ""
	var idle_path := GameAssetPaths.assel_texture_path(a.resolve_sprite_id(), "idle")
	_portrait.texture = GameAssetPaths.load_texture(idle_path)
	_badge.visible = selected
	_badge.text = tr("UI_PRE_RACE_YOUR_PICK")
	_apply_selected_visuals(selected)


func set_selected_only(selected: bool) -> void:
	_badge.visible = selected
	_apply_selected_visuals(selected)


func _apply_selected_visuals(selected: bool) -> void:
	var sb := get_theme_stylebox("panel") as StyleBoxFlat
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_top = 8
	sb.content_margin_right = 10
	sb.content_margin_bottom = 8
	if selected:
		sb.border_color = Color(0.95, 0.82, 0.35, 1.0)
		sb.set_border_width_all(3)
		sb.bg_color = Color(0.09, 0.24, 0.22, 0.9)
	else:
		sb.border_color = Color(0.32, 0.62, 0.58, 0.55)
		sb.set_border_width_all(1)
		sb.bg_color = Color(0.06, 0.15, 0.17, 0.78)
	add_theme_stylebox_override("panel", sb)


func get_assel_index() -> int:
	return _index
