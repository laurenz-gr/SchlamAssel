extends Control
class_name UiPreRaceScreen

signal start_race_requested(payload: Dictionary)

const EXACTA_STAKE := 3
const SPLIT_STAKE := 2

const ASSEL_PATHS: Array[String] = [
	"res://data/assels/moosblitz.tres",
	"res://data/assels/kork_karl.tres",
	"res://data/assels/kies_kaethe.tres",
	"res://data/assels/kugelmax.tres",
	"res://data/assels/schwarm_susi.tres",
	"res://data/assels/troepfel_toni.tres",
]

const _PRE_EVENT_SFX_BY_ID: Dictionary = {
	"event_bookmaker_inspection": "sfx_event_bookmaker_inspection_01",
	"event_power_outage": "sfx_event_power_outage_01",
	"event_humidity_burst": "sfx_event_humidity_burst_01",
	"event_sponsor_dare": "sfx_event_sponsor_dare_01",
}

var _assels: Array[AsselData] = []
var _track: TrackData
var _win_probs: PackedFloat32Array = PackedFloat32Array()
var _place_probs: PackedFloat32Array = PackedFloat32Array()
var _win_odds: PackedFloat32Array = PackedFloat32Array()
var _place_odds: PackedFloat32Array = PackedFloat32Array()

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _loadout_row: VBoxContainer = $SafeArea/Layout/LoadoutRow
@onready var _loadout_title: Label = $SafeArea/Layout/LoadoutRow/LoadoutTitle
@onready var _loadout_flow: HFlowContainer = $SafeArea/Layout/LoadoutRow/LoadoutFlow
@onready var _pre_event_strip: Label = $SafeArea/Layout/PreEventStrip
@onready var _extra_bets_box: VBoxContainer = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/ExtraBetsBox
@onready var _extra_bets_header: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/ExtraBetsBox/ExtraHeader
@onready var _exacta_check: CheckBox = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/ExtraBetsBox/ExactaRow/ExactaCheck
@onready var _exacta_second: OptionButton = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/ExtraBetsBox/ExactaRow/ExactaSecond
@onready var _split_check: CheckBox = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/ExtraBetsBox/SplitCheck
@onready var _body_scroll: ScrollContainer = $SafeArea/Layout/BodyScroll
@onready var _participants_label: Label = $SafeArea/Layout/BodyScroll/BodyFlow/LeftColumn/ParticipantsLabel
@onready var _hero_line: Label = $SafeArea/Layout/BodyScroll/BodyFlow/MiddleColumn/HeroLine
@onready var _details_toggle: CheckBox = $SafeArea/Layout/BodyScroll/BodyFlow/MiddleColumn/DetailsToggle
@onready var _details_label: RichTextLabel = $SafeArea/Layout/BodyScroll/BodyFlow/MiddleColumn/DetailsLabel
@onready var _track_preview: Control = $SafeArea/Layout/BodyScroll/BodyFlow/LeftColumn/TrackPreviewPanel
@onready var _roster: Control = $SafeArea/Layout/BodyScroll/BodyFlow/LeftColumn/PreRaceRosterPanel
@onready var _trait_chip: Control = $SafeArea/Layout/BodyScroll/BodyFlow/MiddleColumn/TraitsFlow/TraitChip
@onready var _bet_header: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/BetHeader
@onready var _win_label: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/WinRow/WinLabel
@onready var _win_pick: OptionButton = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/WinRow/WinPick
@onready var _win_stake_label: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/WinRow/WinStakeLab
@onready var _place_label: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/PlaceRow/PlaceLabel
@onready var _place_pick: OptionButton = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/PlaceRow/PlacePick
@onready var _place_stake_label: Label = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/PlaceRow/PlaceStakeLab
@onready var _win_stake: SpinBox = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/WinRow/WinStake
@onready var _place_stake: SpinBox = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/PlaceRow/PlaceStake
@onready var _place_row: Control = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BettingBox/PlaceRow
@onready var _odds_panel: Control = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/OddsPanel
@onready var _start: Button = $SafeArea/Layout/BodyScroll/BodyFlow/RightColumn/BetButton

var _entry_tween: Tween
var _roster_idx_before_select: int = 0


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if k.keycode == KEY_F10:
			GameState.debug_numeric_odds_overlay = not GameState.debug_numeric_odds_overlay
			if not _assels.is_empty():
				_refresh_selected_panels(clampi(RunState.player_assel_index, 0, _assels.size() - 1))
			get_viewport().set_input_as_handled()


func _ready() -> void:
	_apply_bet_copy(2)
	_participants_label.tooltip_text = tr("UI_TOOLTIP_PRE_RACE_GRID_SHORT")
	_exacta_check.toggled.connect(_on_exacta_toggled)
	_split_check.toggled.connect(_on_split_toggled)
	_start.pressed.connect(_on_start_pressed)
	_details_toggle.visible = false
	_details_label.visible = false
	_roster.assel_selected.connect(_on_roster_selected)
	_win_pick.item_selected.connect(_on_bet_target_changed)
	_place_pick.item_selected.connect(_on_bet_target_changed)
	_win_stake.value_changed.connect(_on_bet_stake_changed)
	_place_stake.value_changed.connect(_on_bet_stake_changed)
	get_viewport().size_changed.connect(_apply_viewport_layout)
	_apply_viewport_layout()
	if _loadout_title:
		_loadout_title.text = tr("UI_RUN_LOADOUT_TITLE")
	if _extra_bets_header:
		_extra_bets_header.tooltip_text = tr("UI_PRE_RACE_EXTRA_BETS_TIP")
	# Casual-Default: weniger Auswahl, schneller ins Rennen.
	_extra_bets_box.visible = false
	_place_row.visible = false
	present_from_state()


func _on_details_toggled(_pressed: bool) -> void:
	_apply_details_visibility()


func _apply_details_visibility() -> void:
	_details_label.visible = false


func _wire_pre_race_focus() -> void:
	var controls: Array[Control] = []
	if _roster != null and _roster.visible:
		controls.append(_roster)
	if _win_pick != null and _win_pick.visible:
		controls.append(_win_pick)
	if _win_stake != null and _win_stake.visible:
		controls.append(_win_stake)
	if _place_pick != null and _place_pick.visible:
		controls.append(_place_pick)
	if _place_stake != null and _place_stake.visible:
		controls.append(_place_stake)
	if _exacta_check != null and _exacta_check.visible:
		controls.append(_exacta_check)
	if _exacta_second != null and _exacta_second.visible:
		controls.append(_exacta_second)
	if _split_check != null and _split_check.visible:
		controls.append(_split_check)
	if _start != null and _start.visible:
		controls.append(_start)
	for i in controls.size():
		var c := controls[i]
		c.focus_mode = Control.FOCUS_ALL
		c.focus_neighbor_top = NodePath("") if i <= 0 else c.get_path_to(controls[i - 1])
		c.focus_neighbor_bottom = NodePath("") if i >= controls.size() - 1 else c.get_path_to(controls[i + 1])
	if _win_pick != null and _win_pick.visible:
		_win_pick.grab_focus()
	elif not controls.is_empty():
		controls[0].grab_focus()


func _apply_viewport_layout() -> void:
	if _body_scroll:
		_body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO


func refresh_run_header_only() -> void:
	if _header and _header.has_method("present"):
		_header.call("present", {
			"title_key": "UI_SCREEN_PRE_RACE_TITLE",
			"budget": RunState.budget,
			"race_index": RunState.current_race_index + 1,
			"race_total": RunState.RACES_PER_RUN,
			"show_tw": true,
			"tw_balance": GameState.get_tw_balance(),
		})


func refresh_after_budget_changed() -> void:
	refresh_run_header_only()
	if not _assels.is_empty() and _win_pick.item_count > 0:
		_normalize_bet_stakes()
		_refresh_bet_odds_panel()
	_start.disabled = RunState.budget <= 0 or not _bets_are_valid()


func present_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	RunState.extra_bets.clear()
	_exacta_check.button_pressed = false
	_split_check.button_pressed = false
	_assels = _load_assels()
	_track = _resolve_track_for_state()
	RunState.selected_track = _track
	RunState.reset_race_temporary_modifiers()
	var ev_title := ""
	if _track != null:
		var pre_event := RunEventSystem.pick_pre_race_event(
			_track,
			RunState.rng,
			GameState.unlocked_event_keys(),
			RunState.climate_streak_type
		)
		RunState.last_pre_race_event_id = str(pre_event.get("id", ""))
		var pre_reasons := RunEventSystem.apply_pre_race_event(pre_event, RunState)
		RunState.last_event_reason_lines = pre_reasons
		_play_pre_event_audio(RunState.last_pre_race_event_id)
		ev_title = _compact_event_title(tr(str(pre_event.get("title_key", ""))))
	else:
		RunState.last_event_reason_lines.clear()

	var stipend_added: int = RunState.grant_broke_stipend_if_needed()
	var strip_parts: Array[String] = []
	if stipend_added > 0:
		strip_parts.append(tr("UI_BROKE_STIPEND_LINE") % stipend_added)
	if not ev_title.is_empty():
		strip_parts.append(ev_title)
	if strip_parts.is_empty():
		_pre_event_strip.visible = false
		_pre_event_strip.text = ""
	else:
		_pre_event_strip.visible = true
		_pre_event_strip.text = "\n".join(strip_parts)

	refresh_run_header_only()
	_loadout_row.visible = true

	_participants_label.text = tr("UI_PRE_RACE_PARTICIPANTS_ROSTER")

	if _track:
		_track_preview.present(_track, RunState.current_race_index)
		_track_preview.tooltip_text = tr("UI_TOOLTIP_PRE_RACE_TRACK")

	if _assels.is_empty():
		if _hero_line:
			_hero_line.text = ""
		_details_toggle.visible = false
		_details_label.text = ""
		_details_label.tooltip_text = ""
		_trait_chip.call("present", {"title_key": "UI_TRAIT_NONE"})
		_odds_panel.call("present", {"title_key": "UI_ODDS_UNAVAILABLE"})
		_start.disabled = true
		_wire_pre_race_focus()
		_refresh_loadout_strip()
		return

	_recompute_odds()
	var idx: int = clampi(RunState.player_assel_index, 0, _assels.size() - 1)
	RunState.player_assel_index = idx
	_apply_bet_copy(_current_place_slots())
	_roster.present(_assels, idx, _track, RunState, _win_probs)
	_fill_bet_target_picks(idx)
	_apply_default_stakes()
	_normalize_bet_stakes()
	_refresh_extra_bets_ui(idx)
	_extra_bets_box.visible = false
	_refresh_selected_panels(idx)

	_start.disabled = RunState.budget <= 0 or not _bets_are_valid()
	_details_toggle.visible = false
	_apply_details_visibility()
	_wire_pre_race_focus()
	_refresh_loadout_strip()


func _play_pre_event_audio(event_id: String) -> void:
	var sfx_id := str(_PRE_EVENT_SFX_BY_ID.get(event_id, ""))
	if not sfx_id.is_empty() and AudioManager.has_event(sfx_id):
		AudioManager.play_event(sfx_id, {"volume_db": -9.0})


func _refresh_loadout_strip() -> void:
	if _loadout_flow == null:
		return
	for c in _loadout_flow.get_children():
		c.queue_free()
	var chips: PackedStringArray = RunState.active_loadout_chip_labels()
	if chips.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = tr("RUN_LOADOUT_EMPTY")
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.modulate = Color(0.58, 0.62, 0.68, 1)
		_loadout_flow.add_child(empty_lbl)
	else:
		for s in chips:
			var lab := Label.new()
			lab.text = s
			lab.add_theme_font_size_override("font_size", 12)
			_loadout_flow.add_child(lab)


## Nach Screen-Transition (UiTransitionManager.transition_finished → pre_race).
func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	items.append(_loadout_row as CanvasItem)
	items.append(_body_scroll as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_TIGHT
	)


func _on_roster_selected(idx: int) -> void:
	var clamped: int = clampi(idx, 0, _assels.size() - 1)
	_roster_idx_before_select = RunState.player_assel_index
	RunState.player_assel_index = clamped
	_sync_bet_picks_after_roster_change(_roster_idx_before_select, clamped)
	_roster.set_highlight_only(clamped)
	if AudioManager.has_event("ui.card.flip"):
		AudioManager.play_event("ui.card.flip", {"volume_db": -9.0})
	_refresh_extra_bets_ui(clamped)
	_refresh_selected_panels(clamped)
	_normalize_bet_stakes()
	_start.disabled = RunState.budget <= 0 or not _bets_are_valid()


func _pick_selected_assel_index(ob: OptionButton) -> int:
	if ob.item_count <= 0:
		return -1
	return int(ob.get_item_id(ob.selected))


func _select_pick_by_assel_index(ob: OptionButton, assel_idx: int) -> void:
	for i in ob.item_count:
		if int(ob.get_item_id(i)) == assel_idx:
			ob.select(i)
			return


func _fill_bet_target_picks(default_idx: int) -> void:
	_win_pick.clear()
	_place_pick.clear()
	for i in _assels.size():
		var nm := _assels[i].localized_name()
		_win_pick.add_item(nm, i)
		_place_pick.add_item(nm, i)
	_select_pick_by_assel_index(_win_pick, default_idx)
	_select_pick_by_assel_index(_place_pick, default_idx)


func _refresh_bet_odds_panel() -> void:
	if _assels.is_empty() or _win_pick.item_count <= 0:
		return
	var widx := _pick_selected_assel_index(_win_pick)
	var pidx := _pick_selected_assel_index(_place_pick)
	if widx < 0 or pidx < 0:
		return
	var w_assel: AsselData = _assels[widx]
	var win_p_w: float = _win_probs[widx] if widx < _win_probs.size() else 0.18
	var win_odd: float = _win_odds[widx] if widx < _win_odds.size() else 1.8
	var place_odd: float = _place_odds[pidx] if pidx < _place_odds.size() else 1.4
	var place_slots := _current_place_slots()
	var explain := OddsCalculator.explain_odds(w_assel, _track, RunState, widx)
	var dbg := ""
	if GameState.debug_numeric_odds_overlay:
		dbg = OddsCalculator.debug_odds_numeric_line(
			w_assel, _track, RunState, widx, win_p_w, win_odd, place_odd
		)
	_odds_panel.call("present", {
		"title": tr("UI_ODDS_PREVIEW_COMPACT") % [win_odd, place_slots, place_odd],
		"debug_line": dbg,
	})
	_odds_panel.tooltip_text = explain


func _sync_bet_picks_after_roster_change(prev_roster: int, new_roster: int) -> void:
	if _win_pick.item_count <= 0:
		return
	if _pick_selected_assel_index(_win_pick) == prev_roster:
		_select_pick_by_assel_index(_win_pick, new_roster)
	if _pick_selected_assel_index(_place_pick) == prev_roster:
		_select_pick_by_assel_index(_place_pick, new_roster)


func _extra_stake_reserved() -> int:
	if _exacta_check.button_pressed and GameState.has_meta_unlock("unlock.bet_exacta_duo"):
		var sec := _selected_exacta_second_assel_index()
		if sec >= 0:
			return EXACTA_STAKE
	elif _split_check.button_pressed and GameState.has_meta_unlock("unlock.bet_split_swing"):
		return SPLIT_STAKE
	return 0


func _bet_pool() -> int:
	return maxi(0, RunState.budget - _extra_stake_reserved())


func _apply_default_stakes() -> void:
	var pool := _bet_pool()
	_win_stake.max_value = maxi(0, pool)
	_place_stake.max_value = maxi(0, pool)
	var ws := mini(3, pool)
	var ps := 0
	_win_stake.set_value_no_signal(ws)
	_place_stake.set_value_no_signal(ps)


func _on_bet_stake_changed(_v: float) -> void:
	_normalize_bet_stakes()


func _on_bet_target_changed(_idx: int) -> void:
	_refresh_bet_odds_panel()
	_start.disabled = RunState.budget <= 0 or not _bets_are_valid()


func _normalize_bet_stakes() -> void:
	var pool := _bet_pool()
	_win_stake.max_value = maxi(0, pool)
	_place_stake.max_value = maxi(0, pool)
	var ws := clampi(int(_win_stake.value), 0, pool)
	var ps := clampi(int(_place_stake.value), 0, pool)
	while ws + ps > pool:
		if ws >= ps and ws > 0:
			ws -= 1
		elif ps > 0:
			ps -= 1
		else:
			break
	_win_stake.set_value_no_signal(ws)
	_place_stake.set_value_no_signal(ps)
	_start.disabled = RunState.budget <= 0 or not _bets_are_valid()


func _bets_are_valid() -> bool:
	var pool := _bet_pool()
	if pool <= 0:
		return false
	return int(_win_stake.value) + int(_place_stake.value) >= 1


func _on_exacta_toggled(pressed: bool) -> void:
	if pressed:
		_split_check.button_pressed = false
	_normalize_bet_stakes()


func _on_split_toggled(pressed: bool) -> void:
	if pressed:
		_exacta_check.button_pressed = false
	_normalize_bet_stakes()


func _refresh_extra_bets_ui(selected_idx: int) -> void:
	var has_ex := GameState.has_meta_unlock("unlock.bet_exacta_duo")
	var has_sp := GameState.has_meta_unlock("unlock.bet_split_swing")
	_extra_bets_box.visible = has_ex or has_sp
	_exacta_check.visible = has_ex
	_exacta_second.visible = has_ex
	_split_check.visible = has_sp
	if not has_ex:
		_exacta_check.button_pressed = false
	if not has_sp:
		_split_check.button_pressed = false
	if has_ex and not _assels.is_empty():
		_exacta_second.clear()
		for i in _assels.size():
			if i == selected_idx:
				continue
			_exacta_second.add_item(_assels[i].localized_name(), i)
		if _exacta_second.item_count > 0:
			_exacta_second.select(0)


func _selected_exacta_second_assel_index() -> int:
	if _exacta_second.item_count <= 0:
		return -1
	return int(_exacta_second.get_item_id(_exacta_second.selected))


func _refresh_selected_panels(idx: int) -> void:
	var selected_assel: AsselData = _assels[idx]
	var win_p: float = _win_probs[idx] if idx < _win_probs.size() else 0.18
	if _hero_line:
		_hero_line.text = tr("UI_PRE_RACE_HERO_HEADLINE") % selected_assel.localized_name()
	_details_label.text = ""
	_details_label.tooltip_text = ""

	if selected_assel.traits.size() > 0 and selected_assel.traits[0] is TraitData:
		var trait_data: TraitData = selected_assel.traits[0]
		_trait_chip.call("present", {"title": trait_data.localized_display_name()})
		_trait_chip.tooltip_text = tr("UI_TRAIT_RARITY_TIP") % [trait_data.rarity, trait_data.localized_description()]
	else:
		_trait_chip.call("present", {"title_key": "UI_TRAIT_NONE"})
		_trait_chip.tooltip_text = tr("UI_TOOLTIP_PRE_RACE_NO_TRAIT")

	_refresh_bet_odds_panel()


func _compact_event_title(value: String) -> String:
	var text := value.strip_edges()
	if text.begins_with("Vor dem Rennen:"):
		text = text.trim_prefix("Vor dem Rennen:").strip_edges()
	if text.begins_with("Pre-race:"):
		text = text.trim_prefix("Pre-race:").strip_edges()
	return text


func _on_start_pressed() -> void:
	if RunState.budget <= 0 or _assels.is_empty():
		return
	_normalize_bet_stakes()
	var player_idx: int = clampi(RunState.player_assel_index, 0, _assels.size() - 1)
	var win_idx := _pick_selected_assel_index(_win_pick)
	var place_idx := _pick_selected_assel_index(_place_pick)
	if win_idx < 0 or place_idx < 0:
		return
	var extra_stake := 0
	var extra: Dictionary = {}
	if _exacta_check.button_pressed and GameState.has_meta_unlock("unlock.bet_exacta_duo"):
		var sec := _selected_exacta_second_assel_index()
		if sec >= 0:
			extra_stake = EXACTA_STAKE
			extra = {"stake": EXACTA_STAKE, "type": 4, "exacta_first": win_idx, "exacta_second": sec}
	elif _split_check.button_pressed and GameState.has_meta_unlock("unlock.bet_split_swing"):
		extra_stake = SPLIT_STAKE
		extra = {"stake": SPLIT_STAKE, "type": 5}
	var pool := RunState.budget - extra_stake
	var ws := int(_win_stake.value)
	var ps := int(_place_stake.value)
	if ws + ps < 1 or ws + ps > pool:
		return
	RunState.win_bet_target = win_idx
	RunState.place_bet_target = place_idx
	RunState.win_bet_stake = ws
	RunState.place_bet_stake = ps
	if RunState.win_bet_stake + RunState.place_bet_stake + extra_stake > RunState.budget:
		return
	RunState.extra_bets = extra.duplicate(true) if extra_stake > 0 else {}
	RunState.cached_win_odds = _win_odds[win_idx] if win_idx < _win_odds.size() else 1.8
	RunState.cached_place_odds = _place_odds[place_idx] if place_idx < _place_odds.size() else 1.4
	RunState.last_win_prob = _win_probs[win_idx] if win_idx < _win_probs.size() else 0.2
	RunState.budget -= (RunState.win_bet_stake + RunState.place_bet_stake + extra_stake)
	start_race_requested.emit({
		"assel_index": player_idx,
		"track_name": _track.localized_name() if _track else "",
		"win_odds": RunState.cached_win_odds,
		"place_odds": RunState.cached_place_odds,
	})


func _recompute_odds() -> void:
	if _assels.is_empty() or _track == null:
		return
	var base_rules := 0.93 if GameState.is_house_rules_plus_active() else 1.0
	var late_race := 1.0 - 0.035 * float(RunState.current_race_index)
	var house_mult: float = clampf(base_rules * late_race, 0.72, 1.0)
	var pack: Dictionary = OddsCalculator.compute_betting_odds_arrays(
		_assels, _track, RunState, RunState.rng, house_mult
	)
	_win_probs = pack["win_probs"]
	_place_probs = pack["place_probs"]
	_win_odds = pack["win_odds"]
	_place_odds = pack["place_odds"]


func _current_place_slots() -> int:
	return 3 if _assels.size() >= 5 else 2


func _apply_bet_copy(place_slots: int) -> void:
	if _bet_header:
		_bet_header.text = tr("UI_PRE_RACE_BET_HEADER")
	if _win_label:
		_win_label.text = tr("UI_PRE_RACE_BET_WIN")
	if _place_label:
		_place_label.text = tr("UI_BETTING_PLACE_BET") % place_slots
	if _win_stake_label:
		_win_stake_label.text = tr("UI_PRE_RACE_STAKE_SHORT")
	if _place_stake_label:
		_place_stake_label.text = tr("UI_PRE_RACE_STAKE_SHORT")
	_start.text = tr("UI_ACTION_CONFIRM_BET")
	_start.tooltip_text = tr("UI_TOOLTIP_PRE_RACE_START_SHORT")


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var res: Resource = load(p)
		if res is AsselData:
			out.append(res)
	return out


func _resolve_track_for_state() -> TrackData:
	var r := RunBranchResolver.resolve_for_next_race(RunState)
	return r["track"] as TrackData
