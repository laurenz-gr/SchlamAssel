extends Control
class_name RaceOfferSelectPanel

signal race_offer_confirmed(offer_dict: Dictionary)

var _presented: Array = []
var _confirm_gate_revision: int = 0
var _confirm_gate_open: bool = false
var _selected_idx: int = -1
var _offer_buttons: Array[BaseButton] = []

@onready var _title: Label = $Margin/VBox/Title
@onready var _hint: Label = $Margin/VBox/Hint
@onready var _selected_preview: RichTextLabel = $Margin/VBox/SelectedPreview
@onready var _offer_scroll: ScrollContainer = $Margin/VBox/OfferScroll
@onready var _offer_rows: VBoxContainer = $Margin/VBox/OfferScroll/OfferRows
@onready var _confirm: Button = $Margin/VBox/Confirm


func _ready() -> void:
	_title.text = tr("UI_RACE_OFFER_SELECT_TITLE")
	_hint.text = tr("UI_RACE_OFFER_SELECT_HINT")
	_hint.visible = false
	_confirm.text = tr("UI_RACE_OFFER_CONFIRM")
	_confirm.tooltip_text = tr("TOOLTIP_RACE_OFFER_CONFIRM")
	_confirm.pressed.connect(confirm_selection)
	_offer_scroll.tooltip_text = tr("TOOLTIP_RACE_OFFER_LIST")
	_selected_preview.bbcode_enabled = true
	_selected_preview.fit_content = true
	_selected_preview.custom_minimum_size = Vector2(0, 36)
	_selected_preview.text = ""


func _track_data(n: Dictionary) -> TrackData:
	var path := str(n.get("track_path", ""))
	if path != "" and ResourceLoader.exists(path):
		var tres: Resource = load(path)
		if tres is TrackData:
			return tres as TrackData
	return null


func _track_name(n: Dictionary) -> String:
	var track := _track_data(n)
	if track != null:
		return track.localized_name()
	return "—"


func _offer_vibe_line(risk: String, ntype: String) -> String:
	match ntype:
		"boss":
			return tr("UI_RACE_OFFER_VIBE_BOSS")
		"elite":
			return tr("UI_RACE_OFFER_VIBE_ELITE")
		"event":
			return tr("UI_RACE_OFFER_VIBE_EVENT")
		_:
			match risk:
				"safe":
					return tr("UI_RACE_OFFER_VIBE_SAFE")
				"risky":
					return tr("UI_RACE_OFFER_VIBE_RISKY")
				_:
					return tr("UI_RACE_OFFER_VIBE_BALANCED")


func _format_offer_card_text(n: Dictionary) -> String:
	var tname := _track_name(n)
	var risk := str(n.get("risk", "balanced"))
	var ntype := str(n.get("type", "race"))
	var track := _track_data(n)
	var detail := ""
	if track != null:
		detail = "%s • %s" % [
			tr(OddsCalculator.track_surface_tag_key(track)),
			tr("TRACK_PREVIEW_STATS_WEATHER") % [
				int(round(track.humidity * 100.0)),
				int(round(track.temperature * 100.0)),
			],
		]
	return "%s\n%s\n%s" % [tname, _offer_vibe_line(risk, ntype), detail]


func _apply_pinboard_card_style(btn: Button, _idx: int) -> void:
	btn.flat = false
	var base := StyleBoxFlat.new()
	base.bg_color = Color(0.08, 0.2, 0.21, 0.78)
	base.border_color = Color(0.52, 0.86, 0.79, 0.48)
	base.set_border_width_all(2)
	base.set_corner_radius_all(7)
	base.content_margin_left = 14
	base.content_margin_top = 12
	base.content_margin_right = 14
	base.content_margin_bottom = 12
	btn.add_theme_stylebox_override("normal", base)
	var hover := base.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.1, 0.27, 0.27, 0.9)
	hover.border_color = Color(0.62, 0.95, 0.86, 0.72)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := base.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.12, 0.31, 0.28, 0.94)
	pressed.border_color = Color(0.96, 0.78, 0.32, 0.92)
	pressed.set_border_width_all(2)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", pressed)
	btn.add_theme_color_override("font_color", Color(0.87, 1.0, 0.95, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.95, 1.0, 0.97, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.9, 0.55, 1.0))
	btn.custom_minimum_size = Vector2(0, 76)


func _clear_offers() -> void:
	for c in _offer_rows.get_children():
		c.queue_free()
	_offer_buttons.clear()
	_selected_idx = -1


func present(offers: Array) -> void:
	_confirm_gate_revision += 1
	_confirm_gate_open = false
	_confirm.disabled = true
	_presented.clear()
	_clear_offers()
	for n_variant in offers:
		if not (n_variant is Dictionary):
			continue
		var n: Dictionary = n_variant
		_presented.append(n.duplicate(true))
	var group := ButtonGroup.new()
	for i in range(_presented.size()):
		var n: Dictionary = _presented[i]
		var btn := Button.new()
		btn.toggle_mode = true
		btn.button_group = group
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = _format_offer_card_text(n)
		btn.add_theme_font_size_override("font_size", 15)
		_apply_pinboard_card_style(btn, i)
		var purse := str(n.get("reward_hint", "")).strip_edges()
		if not purse.is_empty():
			btn.tooltip_text = purse
		btn.toggled.connect(_on_offer_toggled.bind(i))
		_offer_rows.add_child(btn)
		_offer_buttons.append(btn)
	if _offer_buttons.size() > 0:
		_offer_buttons[0].button_pressed = true
		_selected_idx = 0
		_update_reward_preview()
	call_deferred("_arm_initial_focus_and_confirm_gate", _confirm_gate_revision)


func _on_offer_toggled(pressed: bool, idx: int) -> void:
	if not pressed:
		return
	_selected_idx = idx
	_update_reward_preview()


func _update_reward_preview() -> void:
	var offer := _offer_at(_selected_idx)
	if offer.is_empty():
		_selected_preview.text = ""
		return
	var purse := str(offer.get("reward_hint", "")).strip_edges()
	if purse.is_empty():
		_selected_preview.visible = false
		_selected_preview.text = ""
		return
	_selected_preview.visible = true
	_selected_preview.text = "[i]%s[/i]" % (tr("UI_RACE_OFFER_REWARD_REMINDER") % purse)


func _offer_at(idx: int) -> Dictionary:
	if idx < 0 or idx >= _presented.size():
		return {}
	return _presented[idx] as Dictionary


func _arm_initial_focus_and_confirm_gate(revision: int) -> void:
	if revision != _confirm_gate_revision or not is_inside_tree():
		return
	if not _offer_buttons.is_empty():
		_offer_buttons[0].grab_focus()
	await get_tree().create_timer(0.16).timeout
	if revision != _confirm_gate_revision or not is_inside_tree():
		return
	_confirm_gate_open = true
	_confirm.disabled = false


func confirm_selection() -> void:
	if not _confirm_gate_open:
		return
	if _selected_idx < 0:
		return
	_confirm_index(_selected_idx)


func _confirm_index(idx: int) -> void:
	var offer := _offer_at(idx)
	if offer.is_empty():
		return
	race_offer_confirmed.emit(offer.duplicate(true))
