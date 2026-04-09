extends Control
class_name UiRaceOfferSelectScreen

signal race_offer_confirmed(offer_dict: Dictionary)

@onready var _panel: Control = $SafeArea/VBox/RaceOfferSelectPanel
@onready var _header: Control = $SafeArea/VBox/HeaderBar

var _entry_tween: Tween


func _ready() -> void:
	_flatten_panel_margins_for_embedded_layout()
	if _panel.has_signal("race_offer_confirmed"):
		_panel.connect(
			"race_offer_confirmed",
			func(offer: Dictionary) -> void:
				race_offer_confirmed.emit(offer)
		)


func present() -> void:
	RunState.ensure_race_offers_for_next_race()
	if _header and _header.has_method("present"):
		_header.call("present", {
			"title_key": "UI_RACE_OFFER_HEADER_TITLE",
			"budget": RunState.budget,
			"race_index": RunState.current_race_index + 1,
			"race_total": RunState.RACES_PER_RUN,
			"show_tw": true,
			"tw_balance": GameState.get_tw_balance(),
		})
	if _panel.has_method("present"):
		_panel.call("present", RunState.race_offers)


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		[_header as CanvasItem, _panel as CanvasItem],
		self,
		UiMotion.MS_NORMAL,
		0
	)


func _flatten_panel_margins_for_embedded_layout() -> void:
	var margin := _panel.get_node_or_null("Margin")
	if margin is MarginContainer:
		var mc := margin as MarginContainer
		mc.add_theme_constant_override("margin_left", 0)
		mc.add_theme_constant_override("margin_top", 0)
		mc.add_theme_constant_override("margin_right", 0)
		mc.add_theme_constant_override("margin_bottom", 0)
