extends Control
class_name BettingPanel
signal bets_confirmed(win_idx: int, win_stake: int, place_idx: int, place_stake: int, extra_bets: Dictionary)
signal help_requested(title_key: String, body_key: String, screen_pos: Vector2)
signal help_cleared()

@onready var _win_pick: OptionButton = $Content/VBox/WinRow/OptionButton
@onready var _win_stake: SpinBox = $Content/VBox/WinRow/SpinBox
@onready var _place_pick: OptionButton = $Content/VBox/PlaceRow/OptionButton
@onready var _place_stake: SpinBox = $Content/VBox/PlaceRow/SpinBox
@onready var _place_label: Label = $Content/VBox/PlaceRow/Label
@onready var _win_icon: TextureRect = $Content/VBox/FavoritesRow/WinIcon
@onready var _place_icon: TextureRect = $Content/VBox/FavoritesRow/PlaceIcon
@onready var _odds: RichTextLabel = $Content/VBox/Odds
@onready var _confirm: TextureButton = $Content/VBox/Confirm
@onready var _vbox: VBoxContainer = $Content/VBox

var _assels: Array[AsselData] = []
var _track: TrackData
var _win_odds: PackedFloat32Array = PackedFloat32Array()
var _place_odds: PackedFloat32Array = PackedFloat32Array()
var _budget: int = 0
var _place_slots: int = 2
var _extra_type_pick: OptionButton
var _extra_target_pick: OptionButton
var _extra_stake: SpinBox
var _win_probs: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	_win_pick.tooltip_text = tr("TOOLTIP_BET_WIN_PICK")
	_place_pick.tooltip_text = tr("TOOLTIP_BET_PLACE_PICK")
	_win_stake.tooltip_text = tr("TOOLTIP_BET_WIN_STAKE")
	_place_stake.tooltip_text = tr("TOOLTIP_BET_PLACE_STAKE")
	_confirm.tooltip_text = tr("TOOLTIP_BET_CONFIRM")
	_confirm.pressed.connect(_on_confirm)
	_confirm.mouse_entered.connect(_on_confirm_hovered)
	_confirm.mouse_entered.connect(func() -> void:
		_emit_help("UI_BETTING_TITLE", "TOOLTIP_BET_CONFIRM")
	)
	_confirm.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_win_pick.mouse_entered.connect(func() -> void:
		_emit_help("UI_BETTING_TITLE", "TOOLTIP_BET_WIN_PICK")
	)
	_win_pick.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_place_pick.mouse_entered.connect(func() -> void:
		_emit_help("UI_BETTING_TITLE", "TOOLTIP_BET_PLACE_PICK")
	)
	_place_pick.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_win_stake.mouse_entered.connect(func() -> void:
		_emit_help("UI_BETTING_TITLE", "TOOLTIP_BET_WIN_STAKE")
	)
	_win_stake.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_place_stake.mouse_entered.connect(func() -> void:
		_emit_help("UI_BETTING_TITLE", "TOOLTIP_BET_PLACE_STAKE")
	)
	_place_stake.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_win_pick.item_selected.connect(func(_i): _refresh_odds_label())
	_place_pick.item_selected.connect(func(_i): _refresh_odds_label())
	_win_stake.value_changed.connect(func(_v): _refresh_odds_label())
	_place_stake.value_changed.connect(func(_v): _refresh_odds_label())
	_ensure_extra_bet_controls()


func _refresh_assel_portraits() -> void:
	if _assels.is_empty():
		_win_icon.texture = null
		_place_icon.texture = null
		return
	var w := clampi(_win_pick.selected, 0, _assels.size() - 1)
	var p := clampi(_place_pick.selected, 0, _assels.size() - 1)
	var aw := _assels[w]
	var ap := _assels[p]
	_win_icon.texture = GameAssetPaths.load_texture(
		GameAssetPaths.assel_texture_path(aw.resolve_sprite_id(), "idle")
	)
	_place_icon.texture = GameAssetPaths.load_texture(
		GameAssetPaths.assel_texture_path(ap.resolve_sprite_id(), "idle")
	)


func present(
	assels: Array[AsselData],
	track: TrackData,
	budget: int,
	win_odds: PackedFloat32Array,
	place_odds: PackedFloat32Array,
	place_slots: int,
	win_probs: PackedFloat32Array = PackedFloat32Array()
) -> void:
	_assels = assels
	_track = track
	_budget = budget
	_win_odds = win_odds
	_place_odds = place_odds
	_win_probs = win_probs
	_place_slots = maxi(2, place_slots)
	_place_label.text = tr("UI_BETTING_PLACE_BET") % _place_slots
	_win_pick.clear()
	_place_pick.clear()
	if _extra_target_pick != null:
		_extra_target_pick.clear()
	for a in assels:
		_win_pick.add_item(a.localized_name())
		_place_pick.add_item(a.localized_name())
		if _extra_target_pick != null:
			_extra_target_pick.add_item(a.localized_name())
	if _win_pick.item_count > 0:
		_win_pick.select(0)
	if _place_pick.item_count > 0:
		_place_pick.select(0)
	_win_stake.max_value = budget
	_place_stake.max_value = budget
	_win_stake.value = mini(5, budget)
	_place_stake.value = mini(3, maxi(0, budget - int(_win_stake.value)))
	if _extra_stake != null:
		_extra_stake.max_value = budget
		_extra_stake.value = mini(2, maxi(0, budget - int(_win_stake.value) - int(_place_stake.value)))
	if _extra_target_pick != null and _extra_target_pick.item_count > 0:
		_extra_target_pick.select(0)
	_refresh_odds_label()
	_refresh_assel_portraits()


func _refresh_odds_label() -> void:
	if _assels.is_empty():
		_confirm.disabled = true
		return
	var w := _win_pick.selected
	var p := _place_pick.selected
	if w < 0:
		w = 0
	if p < 0:
		p = 0
	var ws := 1.0
	var ps := 1.0
	if w < _win_odds.size():
		ws = _win_odds[w]
	if p < _place_odds.size():
		ps = _place_odds[p]
	_odds.text = (
		tr("UI_BETTING_ODDS_TEXT")
		% [
			_assels[w].localized_name(),
			ws,
			_assels[p].localized_name(),
			_place_slots,
			ps,
			int(_win_stake.value + _place_stake.value),
			_budget
		]
	)
	var extra_total := int(_extra_stake.value) if _extra_stake != null else 0
	if _extra_type_pick != null and _extra_type_pick.selected >= 0:
		var extra_type := _extra_type_pick.get_item_id(_extra_type_pick.selected)
		_odds.text += "\n" + tr("UI_BETTING_EXTRA_LINE") % [_extra_type_label(extra_type), extra_total]
	if w >= 0 and w < _win_probs.size() and _win_probs[w] < 0.2:
		_odds.text += "\n[color=#c8e6ff]" + tr("UI_BETTING_OUTSIDER_ODDS_ACTIVE") + "[/color]"
	if w >= 0 and w < _assels.size() and _track != null:
		_odds.text += "\n" + OddsCalculator.explain_odds(_assels[w], _track, RunState, w)
	var total := int(_win_stake.value + _place_stake.value + extra_total)
	var remaining := _budget - total
	_odds.text += "\n" + (tr("HUD_BUDGET") % maxi(0, remaining))
	_confirm.disabled = total <= 0 or total > _budget
	_refresh_assel_portraits()


func _on_confirm() -> void:
	var total := int(_win_stake.value + _place_stake.value + (_extra_stake.value if _extra_stake != null else 0.0))
	if total > _budget:
		AudioManager.play_event("ui.error")
		VfxManager.spawn_event("vfx.ui.odds_update_pulse", self, {"size_px": 28.0, "duration": 0.22})
		return
	AudioManager.play_event("ui.confirm")
	var extras := {
		"type": _extra_type_pick.get_item_id(_extra_type_pick.selected) if _extra_type_pick != null else 0,
		"target": _extra_target_pick.selected if _extra_target_pick != null else -1,
		"stake": int(_extra_stake.value) if _extra_stake != null else 0
	}
	bets_confirmed.emit(_win_pick.selected, int(_win_stake.value), _place_pick.selected, int(_place_stake.value), extras)


func _on_confirm_hovered() -> void:
	AudioManager.play_event("ui.button.hover", {"volume_db": -6.0})


func _emit_help(title_key: String, body_key: String) -> void:
	help_requested.emit(title_key, body_key, get_global_mouse_position())


func _ensure_extra_bet_controls() -> void:
	if _extra_type_pick != null:
		return
	var row := HBoxContainer.new()
	row.name = "ExtraBetRow"
	row.add_theme_constant_override("separation", 10)
	var label := Label.new()
	label.text = "UI_BETTING_EXTRA_BET"
	row.add_child(label)
	_extra_type_pick = OptionButton.new()
	_extra_type_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_extra_type_pick.add_item(tr("UI_BET_TYPE_TOP2"), 0)
	_extra_type_pick.add_item(tr("UI_BET_TYPE_UNDERDOG"), 1)
	_extra_type_pick.add_item(tr("UI_BET_TYPE_CHECKPOINT"), 2)
	_extra_type_pick.add_item(tr("UI_BET_TYPE_EVENT_TRIGGER"), 3)
	row.add_child(_extra_type_pick)
	_extra_target_pick = OptionButton.new()
	_extra_target_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_extra_target_pick)
	_extra_stake = SpinBox.new()
	_extra_stake.min_value = 0
	_extra_stake.max_value = 999
	_extra_stake.rounded = true
	row.add_child(_extra_stake)
	_vbox.add_child(row)
	_vbox.move_child(row, _vbox.get_child_count() - 2)
	_extra_type_pick.item_selected.connect(func(_i: int) -> void: _refresh_odds_label())
	_extra_target_pick.item_selected.connect(func(_i: int) -> void: _refresh_odds_label())
	_extra_stake.value_changed.connect(func(_v: float) -> void: _refresh_odds_label())


func _extra_type_label(extra_type: int) -> String:
	match extra_type:
		0:
			return tr("UI_BET_TYPE_TOP2")
		1:
			return tr("UI_BET_TYPE_UNDERDOG")
		2:
			return tr("UI_BET_TYPE_CHECKPOINT")
		3:
			return tr("UI_BET_TYPE_EVENT_TRIGGER")
		_:
			return tr("COMMON_DASH")
