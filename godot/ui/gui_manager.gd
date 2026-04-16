extends Control
class_name UiGuiManager

const UI_SCREENS := {
	"title": &"title",
	"menu": &"main_menu",
	"race_offer_select": &"race_offer_select",
	"pre_race": &"pre_race",
	"race": &"race",
	"result": &"result",
	"shop": &"shop",
	"meta": &"meta",
	"settings": &"settings",
	"info": &"info",
	"end_run": &"end_run",
}

const OVERLAY_PAUSE := &"pause"
const OVERLAY_CONFIRM := &"confirm"

## Race-/UI-Ambience, die pro Screen neu synchronisiert wird (nicht der globale Soundtrack).
const _AMBIENCE_LOOPS_TO_SYNC: Array[String] = [
	"race.crowd.loop",
	"race.scuttle.loop",
	"ambience.heat_lamp.buzz",
]

const _GLOBAL_SOUNDTRACK_EVENT := "music.soundtrack.loop"
const _SHOP_MUSIC_EVENT := "music.shop.loop"
const _CREDITS_MUSIC_EVENT := "music.credits.loop"

const ASSEL_PATHS: Array[String] = [
	"res://data/assels/moosblitz.tres",
	"res://data/assels/kork_karl.tres",
	"res://data/assels/kies_kaethe.tres",
	"res://data/assels/kugelmax.tres",
	"res://data/assels/schwarm_susi.tres",
	"res://data/assels/troepfel_toni.tres",
]

const _POST_EVENT_SFX_BY_ID: Dictionary = {
	"event_feeder_spill": "sfx_event_feeder_spill_01",
	"event_rival_sabotage": "sfx_event_rival_sabotage_01",
	"event_illegal_mod_deal": "sfx_event_illegal_mod_deal_01",
}

@onready var _theme_manager: Node = $ThemeManager
@onready var _router: Node = $UiRouter
@onready var _transition_manager: UiTransitionManager = $UiTransitionManager
@onready var _notification_manager: Node = $NotificationManager
@onready var _scale_root: Control = $UiScaleRoot
@onready var _title: Control = $UiScaleRoot/ScreenLayer/TitleScreen
@onready var _menu: Control = $UiScaleRoot/ScreenLayer/MainMenuScreen
@onready var _race_offer_select: Control = $UiScaleRoot/ScreenLayer/RaceOfferSelectScreen
@onready var _pre_race: Control = $UiScaleRoot/ScreenLayer/PreRaceScreen
@onready var _race: Control = $UiScaleRoot/ScreenLayer/RaceScreen
@onready var _result: Control = $UiScaleRoot/ScreenLayer/ResultScreen
@onready var _shop: Control = $UiScaleRoot/ScreenLayer/ShopScreen
@onready var _meta: Control = $UiScaleRoot/ScreenLayer/MetaScreen
@onready var _settings: Control = $UiScaleRoot/ScreenLayer/SettingsScreen
@onready var _info: Control = $UiScaleRoot/ScreenLayer/InfoScreen
@onready var _end_run: Control = $UiScaleRoot/ScreenLayer/EndRunScreen
@onready var _pause_overlay: Control = $UiScaleRoot/OverlayLayer/PauseMenuOverlay
@onready var _confirm_modal: Control = $UiScaleRoot/OverlayLayer/ConfirmModal

var _last_race_won: bool = false
var _return_screen_after_settings: StringName = &"main_menu"
var _last_placements: Array[int] = []
var _last_result_summary: String = ""
var _last_result_reason: String = ""
var _last_result_summary_bb: String = ""
var _last_result_summary_one_line: String = ""
var _last_result_why_bb: String = ""
var _last_result_why_bb_short: String = ""
var _mid_event_kinds: PackedStringArray = PackedStringArray()
var _last_end_run_victory: bool = false
var _pending_reopen_pause: bool = false
var _pending_confirm_action: StringName = &""
var _run_successful_bets_total: int = 0
var _run_bet_types_used: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_theme_manager.call("apply_theme", self)
	if GameState.preferred_locale != "":
		_theme_manager.call("set_locale", GameState.preferred_locale)
	_router.call("configure", {
		UI_SCREENS.title: _title,
		UI_SCREENS.menu: _menu,
		UI_SCREENS.race_offer_select: _race_offer_select,
		UI_SCREENS.pre_race: _pre_race,
		UI_SCREENS.race: _race,
		UI_SCREENS.result: _result,
		UI_SCREENS.shop: _shop,
		UI_SCREENS.meta: _meta,
		UI_SCREENS.settings: _settings,
		UI_SCREENS.info: _info,
		UI_SCREENS.end_run: _end_run,
	}, {
		OVERLAY_PAUSE: _pause_overlay,
		OVERLAY_CONFIRM: _confirm_modal,
	})
	_transition_manager.configure(_router)
	_transition_manager.transition_finished.connect(_on_ui_transition_finished)
	_wire_signals()
	GameState.ui_scale_changed.connect(_apply_ui_scale)
	RunState.resume_snapshot_changed.connect(_on_resume_snapshot_changed)
	_scale_root.resized.connect(_on_scale_root_resized)
	_router.call("show_screen", UI_SCREENS.title)
	call_deferred("_apply_ui_scale")
	call_deferred("_sync_screen_music", UI_SCREENS.title)


func _exit_tree() -> void:
	RacePresentation.stop_race_ambience()
	AudioManager.stop_all_playback()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel"):
		return
	if _router.call("is_overlay_visible", OVERLAY_CONFIRM):
		_pending_confirm_action = &""
		_confirm_modal.call("hide_modal")
		_router.call("set_overlay_visible", OVERLAY_CONFIRM, false)
		get_viewport().set_input_as_handled()
		return
	if _router.call("is_overlay_visible", OVERLAY_PAUSE):
		_close_pause_menu()
		get_viewport().set_input_as_handled()
		return
	if _can_open_pause_menu():
		_open_pause_menu()
		get_viewport().set_input_as_handled()


func _can_open_pause_menu() -> bool:
	var current: Variant = _router.call("current_screen")
	if not (current is StringName):
		return false
	return (
		current == UI_SCREENS.race_offer_select
		or current == UI_SCREENS.pre_race
		or current == UI_SCREENS.race
		or current == UI_SCREENS.result
		or current == UI_SCREENS.shop
	)


func _open_pause_menu() -> void:
	if AudioManager.has_event("ui.pause.open"):
		AudioManager.play_event("ui.pause.open", {"volume_db": -8.0})
	get_tree().paused = true
	_pause_overlay.call("open_overlay")
	_router.call("set_overlay_visible", OVERLAY_PAUSE, true)


func _close_pause_menu() -> void:
	if AudioManager.has_event("ui.pause.close"):
		AudioManager.play_event("ui.pause.close", {"volume_db": -8.0})
	get_tree().paused = false
	_pause_overlay.call("close_overlay")
	_router.call("set_overlay_visible", OVERLAY_PAUSE, false)


func _on_pause_resume() -> void:
	_close_pause_menu()


func _on_pause_settings() -> void:
	_pending_reopen_pause = true
	_close_pause_menu()
	_on_open_settings()


func _on_pause_quit_to_menu() -> void:
	_pending_confirm_action = &"quit_menu"
	_confirm_modal.call("present", tr("UI_CONFIRM_QUIT_TO_MENU_BODY"), tr("UI_ACTION_CONFIRM"), tr("UI_ACTION_BACK"))
	_router.call("set_overlay_visible", OVERLAY_CONFIRM, true)


func _on_confirm_confirmed() -> void:
	var action := _pending_confirm_action
	_pending_confirm_action = &""
	_router.call("set_overlay_visible", OVERLAY_CONFIRM, false)
	match action:
		&"new_run_overwrite":
			RunState.clear_resume_snapshot()
			_start_new_run_flow()
		&"quit_menu":
			RacePresentation.stop_race_ambience()
			RunState.clear_resume_snapshot()
			get_tree().paused = false
			_router.call("set_overlay_visible", OVERLAY_PAUSE, false)
			_pause_overlay.call("close_overlay")
			_go_to_screen(UI_SCREENS.menu, func() -> void:
				_menu.call("present_from_state")
			)
		&"quit_app":
			get_tree().quit()
		_:
			pass


func _on_confirm_cancelled() -> void:
	_pending_confirm_action = &""
	_router.call("set_overlay_visible", OVERLAY_CONFIRM, false)


func _on_ui_transition_finished(to_id: StringName) -> void:
	match to_id:
		UI_SCREENS.menu:
			if _menu.has_method("play_entry_motion"):
				_menu.call("play_entry_motion")
		UI_SCREENS.shop:
			if _shop.has_method("play_entry_motion"):
				_shop.call("play_entry_motion")
		UI_SCREENS.race_offer_select:
			if _race_offer_select.has_method("play_entry_motion"):
				_race_offer_select.call("play_entry_motion")
		UI_SCREENS.pre_race:
			if _pre_race.has_method("play_entry_motion"):
				_pre_race.call("play_entry_motion")
		UI_SCREENS.result:
			if _result.has_method("play_entry_motion"):
				_result.call("play_entry_motion")
		UI_SCREENS.meta:
			if _meta.has_method("play_entry_motion"):
				_meta.call("play_entry_motion")
		UI_SCREENS.info:
			if _info.has_method("play_entry_motion"):
				_info.call("play_entry_motion")
		UI_SCREENS.end_run:
			if _end_run.has_method("play_entry_motion"):
				_end_run.call("play_entry_motion")
		UI_SCREENS.title:
			if _title.has_method("play_entry_motion"):
				_title.call("play_entry_motion")
		UI_SCREENS.settings:
			if _settings.has_method("play_entry_motion"):
				_settings.call("play_entry_motion")
		_:
			pass
	_sync_screen_music(to_id)


func _stop_ambience_for_screen_change() -> void:
	AudioManager.stop_events(_AMBIENCE_LOOPS_TO_SYNC)


func _sync_screen_music(screen_id: StringName) -> void:
	_stop_ambience_for_screen_change()
	if screen_id != UI_SCREENS.shop and AudioManager.has_event(_SHOP_MUSIC_EVENT):
		AudioManager.stop_event(_SHOP_MUSIC_EVENT)
	if screen_id != UI_SCREENS.info and AudioManager.has_event(_CREDITS_MUSIC_EVENT):
		AudioManager.stop_event(_CREDITS_MUSIC_EVENT)
	match screen_id:
		UI_SCREENS.shop:
			if AudioManager.has_event(_GLOBAL_SOUNDTRACK_EVENT):
				AudioManager.stop_event(_GLOBAL_SOUNDTRACK_EVENT)
			if AudioManager.has_event(_SHOP_MUSIC_EVENT):
				AudioManager.play_event(_SHOP_MUSIC_EVENT, {"volume_db": -10.0})
		UI_SCREENS.info:
			if AudioManager.has_event(_GLOBAL_SOUNDTRACK_EVENT):
				AudioManager.stop_event(_GLOBAL_SOUNDTRACK_EVENT)
			if AudioManager.has_event(_CREDITS_MUSIC_EVENT):
				AudioManager.play_event(_CREDITS_MUSIC_EVENT, {"volume_db": -14.0})
		UI_SCREENS.title, UI_SCREENS.menu:
			_play_global_soundtrack_if_available(-8.0)
		UI_SCREENS.race_offer_select, UI_SCREENS.pre_race:
			_play_global_soundtrack_if_available(-12.0)
		UI_SCREENS.race:
			var db := -10.0
			if RunState.special_rule_flags.has("rule_boss_phases"):
				db = -16.0
			_play_global_soundtrack_if_available(db)
		UI_SCREENS.result, UI_SCREENS.meta, UI_SCREENS.end_run, UI_SCREENS.settings:
			_play_global_soundtrack_if_available(-16.0)
		_:
			pass


func _play_global_soundtrack_if_available(volume_db: float) -> void:
	if not AudioManager.has_event(_GLOBAL_SOUNDTRACK_EVENT):
		return
	AudioManager.play_event(_GLOBAL_SOUNDTRACK_EVENT, {"volume_db": volume_db})


func _on_scale_root_resized() -> void:
	_scale_root.pivot_offset = _scale_root.size * 0.5


func _apply_ui_scale(_unused: float = 0.0) -> void:
	var sc := GameState.ui_scale
	_scale_root.scale = Vector2(sc, sc)
	_scale_root.pivot_offset = _scale_root.size * 0.5


func _on_settings_audio_changed(linear: float) -> void:
	GameState.set_master_volume_linear_and_save(linear)


func _on_settings_ui_scale_changed(scale_factor: float) -> void:
	GameState.set_ui_scale_and_save(scale_factor)


func _wire_signals() -> void:
	_title.connect("start_requested", _on_title_start)
	_title.connect("settings_requested", _on_open_settings)
	_menu.connect("new_run_requested", _on_new_run)
	_menu.connect("continue_requested", _on_continue_run)
	_race_offer_select.connect("race_offer_confirmed", _on_race_offer_confirmed)
	_menu.connect("meta_requested", _on_open_meta)
	_menu.connect("settings_requested", _on_open_settings)
	_menu.connect("info_requested", _on_open_info)
	_menu.connect("quit_requested", _on_menu_quit)
	_pre_race.connect("start_race_requested", _on_pre_race_start)
	_race.connect("race_completed", _on_race_completed)
	_race.connect("race_event_kind", _on_race_mid_event)
	_race.connect("race_log_line", _on_race_log_line)
	_result.connect("continue_requested", _on_result_continue)
	_shop.connect("purchase_requested", _on_shop_purchase)
	_shop.connect("skip_requested", _on_shop_skip)
	_meta.connect("close_requested", _on_meta_close)
	_meta.connect("unlock_purchased", _on_meta_unlock_purchased)
	_settings.connect("language_changed", _on_settings_language_changed)
	_settings.connect("closed", _on_settings_closed)
	_settings.connect("audio_level_changed", _on_settings_audio_changed)
	_settings.connect("ui_scale_changed", _on_settings_ui_scale_changed)
	_info.connect("close_requested", _on_info_close)
	_end_run.connect("acknowledged", _on_end_run_acknowledged)
	_end_run.connect("menu_requested", _on_end_run_menu_requested)
	_pause_overlay.connect("resume_pressed", _on_pause_resume)
	_pause_overlay.connect("settings_pressed", _on_pause_settings)
	_pause_overlay.connect("quit_to_menu_pressed", _on_pause_quit_to_menu)
	_confirm_modal.connect("confirmed", _on_confirm_confirmed)
	_confirm_modal.connect("cancelled", _on_confirm_cancelled)
	RunState.budget_changed.connect(_on_budget_changed)


func _on_title_start() -> void:
	_go_to_screen(UI_SCREENS.menu, func() -> void:
		_menu.call("present_from_state")
	)


func _on_new_run() -> void:
	if RunState.has_resume_snapshot():
		_pending_confirm_action = &"new_run_overwrite"
		_confirm_modal.call("present", tr("UI_CONFIRM_NEW_RUN_OVERWRITE"), tr("UI_ACTION_CONFIRM"), tr("UI_ACTION_BACK"))
		_router.call("set_overlay_visible", OVERLAY_CONFIRM, true)
		return
	_start_new_run_flow()


func _start_new_run_flow() -> void:
	RunState.start_new_run()
	_mid_event_kinds.clear()
	_run_successful_bets_total = 0
	_run_bet_types_used.clear()
	_go_to_race_offer_select(true, true)


func _on_race_offer_confirmed(_offer: Dictionary) -> void:
	RunState.set_player_chosen_race_offer(_offer)
	_go_to_screen(UI_SCREENS.pre_race, func() -> void:
		_pre_race.call("present_from_state")
		RunState.save_resume_snapshot("pre_race")
	)


func _on_pre_race_start(_payload: Dictionary) -> void:
	var assels := _load_assels()
	if assels.is_empty() or RunState.selected_track == null:
		_notification_manager.call("push_warning", "UI_RACE_SETUP_FAILED")
		return
	if RunState.win_bet_stake > 0:
		_run_bet_types_used["bet.win"] = true
	if RunState.place_bet_stake > 0:
		_run_bet_types_used["bet.place"] = true
	if int(RunState.extra_bets.get("stake", 0)) > 0:
		match int(RunState.extra_bets.get("type", -1)):
			4:
				_run_bet_types_used["bet.exacta"] = true
			5:
				_run_bet_types_used["bet.split"] = true
			_:
				pass
	_mid_event_kinds.clear()
	RunState.last_race_event_log = PackedStringArray()
	var race_seed: int = RunState.rng.randi()
	RunState.active_race_seed = race_seed
	RunState.save_resume_snapshot("race")
	var prepare_race := func() -> void:
		_race.call("present_from_state")
	var after_fade_race := func() -> void:
		_race.call("start_visual_race", assels, RunState.selected_track, RunState, RunState.player_assel_index, race_seed)
	_go_to_screen(UI_SCREENS.race, prepare_race, Callable(), after_fade_race)


func _on_race_log_line(line: String) -> void:
	RunState.last_race_event_log.append(line)


func _on_race_mid_event(kind: String) -> void:
	_mid_event_kinds.append(kind)


func _on_race_completed(order: Array[int]) -> void:
	_last_placements = order
	RunState.apply_race_aftereffects(_mid_event_kinds)
	var player_rank: int = order.find(RunState.player_assel_index) + 1
	var trk: TrackData = RunState.selected_track as TrackData
	if trk != null:
		var post_event := RunEventSystem.pick_post_race_event(
			trk,
			player_rank,
			RunState.rng,
			GameState.unlocked_event_keys()
		)
		RunState.last_post_race_event_id = str(post_event.get("id", ""))
		var post_reasons := RunEventSystem.apply_post_race_event(post_event, RunState, player_rank)
		for line in post_reasons:
			var ps := str(line).strip_edges()
			if not ps.is_empty():
				RunState.last_race_event_log.append(ps)
		_play_post_event_audio(RunState.last_post_race_event_id)
	_last_race_won = player_rank == 1
	RacePresentation.on_result_sting(_last_race_won)
	var assels := _load_assels()
	var place_slots := 3 if assels.size() >= 5 else 2
	var place_hit := false
	for i in mini(place_slots, order.size()):
		if RunState.place_bet_target == order[i]:
			place_hit = true
			break
	var winner: int = order[0] if not order.is_empty() else -1
	var win_hit := RunState.win_bet_target == winner
	var payout := 0
	if win_hit:
		payout += OddsCalculator.integer_payout_from_decimal_odds(RunState.win_bet_stake, RunState.cached_win_odds)
		_run_successful_bets_total += 1
	if place_hit:
		payout += OddsCalculator.integer_payout_from_decimal_odds(RunState.place_bet_stake, RunState.cached_place_odds)
		_run_successful_bets_total += 1
	var extra_res: Dictionary = _resolve_extra_bet_for_ui(order)
	var extra_payout := int(extra_res.get("payout", 0))
	if bool(extra_res.get("hit", false)):
		_run_successful_bets_total += 1
	var total_payout := payout + extra_payout
	RunState.budget += total_payout
	var had_wager := (
		RunState.win_bet_stake > 0
		or RunState.place_bet_stake > 0
		or int(RunState.extra_bets.get("stake", 0)) > 0
	)
	if total_payout > 0 and AudioManager.has_event("economy.payout.gain"):
		AudioManager.play_event("economy.payout.gain", {"volume_db": -4.5})
	elif had_wager and AudioManager.has_event("economy.payout.loss"):
		AudioManager.play_event("economy.payout.loss", {"volume_db": -5.0})
	_last_result_summary_bb = _format_result_summary_bb(order, assels, player_rank, total_payout, win_hit, place_hit, place_slots)
	var extra_line := str(extra_res.get("line", ""))
	if not extra_line.is_empty():
		_last_result_summary_bb += "\n\n[i]%s[/i]" % extra_line
	_last_result_summary_one_line = _format_result_summary_one_screen(player_rank, total_payout, assels.size())
	_last_result_why_bb_short = _format_result_why_bb_short(order, assels)
	_last_result_why_bb = _format_result_why_bb_full(order, assels)
	_last_result_summary = _last_result_summary_bb
	_last_result_reason = _last_result_why_bb
	var summary_extra := _finish_summary_payload(order, assels, player_rank, total_payout, win_hit, place_hit, place_slots)
	RunState.active_race_seed = 0
	RunState.last_result_payload = {
		"player_won": _last_race_won,
		"budget_after": RunState.budget,
		"summary_bb": _last_result_summary_bb,
		"summary_one_line": _last_result_summary_one_line,
		"why_bb": _last_result_why_bb,
		"why_bb_short": _last_result_why_bb_short,
		"why_bb_full": _last_result_why_bb,
		"finish_summary": summary_extra,
	}
	RunState.save_resume_snapshot("result")
	_go_to_screen(
		UI_SCREENS.result,
		func() -> void:
			_result.call("present_payload", RunState.last_result_payload)
	)


func _resolve_extra_bet_for_ui(order: Array[int]) -> Dictionary:
	var stake := maxi(0, int(RunState.extra_bets.get("stake", 0)))
	if stake <= 0:
		return {"hit": false, "payout": 0, "line": ""}
	var btype := int(RunState.extra_bets.get("type", -1))
	var hit := false
	var mult := 2.0
	var label := ""
	match btype:
		4:
			label = tr("UI_BET_TYPE_EXACTA")
			mult = 4.5
			var a := int(RunState.extra_bets.get("exacta_first", -1))
			var b := int(RunState.extra_bets.get("exacta_second", -1))
			hit = order.size() >= 2 and order[0] == a and order[1] == b
		5:
			label = tr("UI_BET_TYPE_SPLIT_SWING")
			mult = 3.2
			var chk := RunState.last_checkpoint_leader
			hit = chk >= 0 and order.size() > 0 and order[0] != chk
		_:
			return {"hit": false, "payout": 0, "line": ""}
	var payout_amt := OddsCalculator.integer_payout_from_decimal_odds(stake, mult) if hit else 0
	var state_text := tr("RESULT_HIT") if hit else tr("RESULT_MISS")
	return {
		"hit": hit,
		"payout": payout_amt,
		"line": tr("RESULT_EXTRA_BET_LINE") % [label, stake, state_text, payout_amt]
	}


func _format_result_summary_bb(
	_order: Array[int],
	assels: Array[AsselData],
	_player_rank: int,
	_payout: int,
	win_hit: bool,
	place_hit: bool,
	place_slots: int
) -> String:
	var win_txt := tr("RESULT_HIT") if win_hit else tr("RESULT_MISS")
	var place_txt := tr("RESULT_HIT") if place_hit else tr("RESULT_MISS")
	var win_name := "—"
	if RunState.win_bet_target >= 0 and RunState.win_bet_target < assels.size():
		win_name = assels[RunState.win_bet_target].localized_name()
	var place_name := "—"
	if RunState.place_bet_target >= 0 and RunState.place_bet_target < assels.size():
		place_name = assels[RunState.place_bet_target].localized_name()
	return "\n".join([
		tr("UI_RESULT_BB_WIN_BET_LINE") % [win_name, RunState.win_bet_stake, win_txt],
		tr("UI_RESULT_BB_PLACE_BET_LINE") % [place_name, place_slots, RunState.place_bet_stake, place_txt],
	])


func _format_result_summary_one_screen(player_rank: int, payout: int, field_size: int) -> String:
	return tr("UI_RESULT_SUMMARY_ONE_SCREEN") % [player_rank, field_size, payout]


func _format_result_why_bb_short(order: Array[int], assels: Array[AsselData]) -> String:
	var track_res: Resource = RunState.selected_track
	if track_res == null or not (track_res is TrackData):
		return tr("UI_RESULT_REASON_LOSS") if not _last_race_won else tr("UI_RESULT_REASON_WIN")
	var t := track_res as TrackData
	var pick_idx := RunState.win_bet_target
	if pick_idx < 0 or pick_idx >= assels.size():
		pick_idx = clampi(RunState.player_assel_index, 0, maxi(0, assels.size() - 1))
	var picked: AsselData = assels[pick_idx]
	var para := OddsCalculator.result_why_paragraph(picked, t, RunState, pick_idx, order, _mid_event_kinds)
	var lines := para.split("\n", false)
	var short_parts: Array[String] = []
	for i in mini(2, lines.size()):
		var s := str(lines[i]).strip_edges()
		if not s.is_empty():
			short_parts.append(s)
	if short_parts.is_empty():
		return tr("UI_RESULT_REASON_LOSS") if not _last_race_won else tr("UI_RESULT_REASON_WIN")
	var joined := " · ".join(short_parts)
	if joined.length() > 220:
		return joined.substr(0, 217).strip_edges() + "…"
	return joined


func _format_result_why_bb_full(order: Array[int], assels: Array[AsselData]) -> String:
	var track_res: Resource = RunState.selected_track
	if track_res == null or not (track_res is TrackData):
		return tr("UI_RESULT_REASON_LOSS") if not _last_race_won else tr("UI_RESULT_REASON_WIN")
	var t := track_res as TrackData
	var pick_idx := RunState.win_bet_target
	if pick_idx < 0 or pick_idx >= assels.size():
		pick_idx = clampi(RunState.player_assel_index, 0, maxi(0, assels.size() - 1))
	var picked: AsselData = assels[pick_idx]
	var parts: Array[String] = []
	parts.append(
		OddsCalculator.result_why_paragraph(picked, t, RunState, pick_idx, order, _mid_event_kinds)
	)
	if RunState.player_assel_index >= 0 and RunState.player_assel_index < assels.size():
		var pm := PostMortem.build_lines(
			t,
			assels[RunState.player_assel_index],
			RunState.player_assel_index,
			order,
			_mid_event_kinds
		)
		var cap := mini(1, pm.size())
		for i in cap:
			parts.append(str(pm[i]))
	var joined := "\n\n".join(parts)
	if joined.length() > 420:
		return joined.substr(0, 417) + "…"
	return joined


func _finish_summary_payload(
	order: Array[int],
	assels: Array[AsselData],
	player_rank: int,
	payout: int,
	win_hit: bool,
	place_hit: bool,
	place_slots: int
) -> Dictionary:
	var winner := "—"
	if not order.is_empty() and order[0] >= 0 and order[0] < assels.size():
		winner = assels[order[0]].localized_name()
	var pick_idx := RunState.win_bet_target
	if pick_idx < 0 or pick_idx >= assels.size():
		pick_idx = clampi(RunState.player_assel_index, 0, maxi(0, assels.size() - 1))
	var your_name := assels[pick_idx].localized_name() if pick_idx >= 0 and pick_idx < assels.size() else "—"
	var rank_txt := tr("UI_FINISH_RANK_PLACE") % [player_rank, assels.size()]
	var payout_txt := tr("UI_FINISH_PAYOUT_QUAL") % [
		payout,
		tr("UI_FINISH_HIT_WIN") if win_hit else tr("UI_FINISH_MISS_WIN"),
		tr("UI_FINISH_HIT_PLACE") % place_slots if place_hit else tr("UI_FINISH_MISS_PLACE") % place_slots,
	]
	return {
		"winner_name": winner,
		"your_pick_name": your_name,
		"your_rank_text": rank_txt,
		"payout_summary": payout_txt,
	}


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var res: Resource = load(p)
		if res is AsselData:
			out.append(res)
	return out


func _on_result_continue() -> void:
	if RunState.current_race_index >= RunState.RACES_PER_RUN - 1:
		_finalize_run_to_meta()
		return
	_go_to_screen(UI_SCREENS.shop, func() -> void:
		_shop.call("present_from_state")
		RunState.save_resume_snapshot("shop")
	)


func _on_shop_purchase(item_path: String, cost: int) -> void:
	var buy_cost := maxi(0, cost)
	if buy_cost > RunState.budget:
		_notification_manager.call("push_warning", "UI_SHOP_BUY_BLOCKED")
		if AudioManager.has_event("ui.error"):
			AudioManager.play_event("ui.error", {"volume_db": -7.0})
		return
	RunState.budget -= buy_cost
	if AudioManager.has_event("shop.upgrade.choose"):
		AudioManager.play_event("shop.upgrade.choose", {"volume_db": -8.0})
	if ResourceLoader.exists(item_path):
		var loaded: Resource = load(item_path)
		if loaded is UpgradeData:
			RunState.apply_upgrade(loaded as UpgradeData)
	RunState.advance_after_shop()
	if RunState.is_run_finished():
		_finalize_run_to_meta()
		return
	_go_to_race_offer_select()


func _on_shop_skip() -> void:
	if AudioManager.has_event("ui.cancel"):
		AudioManager.play_event("ui.cancel", {"volume_db": -6.0})
	RunState.advance_after_shop()
	if RunState.is_run_finished():
		_finalize_run_to_meta()
		return
	_go_to_race_offer_select()


func _finalize_run_to_meta() -> void:
	RunState.clear_resume_snapshot()
	var run_metrics := {
		"races_finished": RunState.current_race_index + 1,
		"successful_bets": _run_successful_bets_total,
		"bet_types_used": _run_bet_types_used.size(),
		"challenge_won": false
	}
	GameState.register_run_result(
		_last_race_won,
		RunState.budget,
		"ui_refactor_flow",
		RunState.last_race_event_log.size(),
		run_metrics
	)
	_last_end_run_victory = RunState.budget > 0
	_go_to_screen(UI_SCREENS.end_run, func() -> void:
		_end_run.call("present", _last_end_run_victory, RunState.budget)
	)


func _on_end_run_acknowledged() -> void:
	_go_to_screen(UI_SCREENS.meta, func() -> void:
		_meta.call("present_from_state")
	)


func _on_end_run_menu_requested() -> void:
	_go_to_screen(UI_SCREENS.menu, func() -> void:
		_menu.call("present_from_state")
	)


func _on_open_meta() -> void:
	_go_to_screen(UI_SCREENS.meta, func() -> void:
		_meta.call("present_from_state")
	)


func _on_meta_close() -> void:
	_go_to_screen(UI_SCREENS.menu, func() -> void:
		_menu.call("present_from_state")
	)


func _on_meta_unlock_purchased(unlock_name: String) -> void:
	_notification_manager.call("push_success", "UI_META_PURCHASE_SUCCESS", [unlock_name])
	if AudioManager.has_event("meta.unlock.purchased"):
		AudioManager.play_event("meta.unlock.purchased", {"volume_db": -4.0})
	if AudioManager.has_event("sfx_meta_moisture_cycle_01"):
		AudioManager.play_event("sfx_meta_moisture_cycle_01", {"volume_db": -5.0})
	if AudioManager.has_event("sting_meta_moisture_cycle_01"):
		AudioManager.play_event("sting_meta_moisture_cycle_01", {"volume_db": -6.0})


func _on_open_settings() -> void:
	var current: Variant = _router.call("current_screen")
	if current is StringName and current != &"" and current != UI_SCREENS.title:
		_return_screen_after_settings = current
	else:
		_return_screen_after_settings = UI_SCREENS.menu
	_go_to_screen(UI_SCREENS.settings, func() -> void:
		_settings.call("present_from_state")
	)


func _play_post_event_audio(event_id: String) -> void:
	var sfx_id := str(_POST_EVENT_SFX_BY_ID.get(event_id, ""))
	if not sfx_id.is_empty() and AudioManager.has_event(sfx_id):
		AudioManager.play_event(sfx_id, {"volume_db": -9.0})


func _on_open_info() -> void:
	_go_to_screen(UI_SCREENS.info, func() -> void:
		_info.call("present_from_state")
	)


func _on_info_close() -> void:
	_go_to_screen(UI_SCREENS.menu, func() -> void:
		_menu.call("present_from_state")
	)


func _on_menu_quit() -> void:
	_pending_confirm_action = &"quit_app"
	_confirm_modal.call("present", tr("UI_CONFIRM_QUIT_APP_BODY"), tr("UI_ACTION_CONFIRM"), tr("UI_ACTION_BACK"))
	_router.call("set_overlay_visible", OVERLAY_CONFIRM, true)


func _on_continue_run() -> void:
	if not RunState.has_resume_snapshot() and not RunState.restore_resume_snapshot():
		_notification_manager.call("push_warning", "UI_NOTIFICATION_RESUME_UNAVAILABLE")
		return
	_resume_active_run()


func _resume_active_run() -> void:
	var phase := RunState.resume_phase
	if phase.is_empty():
		_notification_manager.call("push_warning", "UI_NOTIFICATION_RESUME_UNAVAILABLE")
		return
	match phase:
		"race_offer_select":
			_go_to_race_offer_select(false, false)
		"pre_race":
			_go_to_screen(UI_SCREENS.pre_race, func() -> void:
				_pre_race.call("present_from_state")
			)
		"race":
			var assels := _load_assels()
			if assels.is_empty() or RunState.selected_track == null:
				RunState.clear_resume_snapshot()
				_notification_manager.call("push_warning", "UI_NOTIFICATION_RESUME_UNAVAILABLE")
				return
			var resume_prepare := func() -> void:
				_race.call("present_from_state")
			var resume_start := func() -> void:
				_race.call(
					"start_visual_race",
					assels,
					RunState.selected_track,
					RunState,
					RunState.player_assel_index,
					RunState.active_race_seed
				)
			_go_to_screen(
				UI_SCREENS.race,
				resume_prepare,
				Callable(),
				resume_start
			)
		"result":
			if RunState.last_result_payload.is_empty():
				RunState.clear_resume_snapshot()
				_notification_manager.call("push_warning", "UI_NOTIFICATION_RESUME_UNAVAILABLE")
				return
			_go_to_screen(UI_SCREENS.result, func() -> void:
				_result.call("present_payload", RunState.last_result_payload)
			)
		"shop":
			_go_to_screen(UI_SCREENS.shop, func() -> void:
				_shop.call("present_from_state")
			)
		_:
			RunState.clear_resume_snapshot()
			_notification_manager.call("push_warning", "UI_NOTIFICATION_RESUME_UNAVAILABLE")


func _go_to_race_offer_select(save_snapshot: bool = true, notify_run_started: bool = false) -> void:
	_go_to_screen(UI_SCREENS.race_offer_select, func() -> void:
		_race_offer_select.call("present")
		if save_snapshot:
			RunState.save_resume_snapshot("race_offer_select")
		if notify_run_started:
			_notification_manager.call("push_info", "UI_NOTIFICATION_RUN_STARTED")
	)


func _on_settings_language_changed(locale: String) -> void:
	GameState.set_locale_and_save(locale)
	_theme_manager.call("set_locale", locale)
	_notification_manager.call("push_success", "UI_NOTIFICATION_LANGUAGE_CHANGED")
	_refresh_visible_screen()


func _on_settings_closed() -> void:
	if _return_screen_after_settings == &"":
		_return_screen_after_settings = UI_SCREENS.menu
	var to := _return_screen_after_settings
	var after_swap_settings := func() -> void:
		_refresh_visible_screen()
	var after_fade_settings := func() -> void:
		if _pending_reopen_pause:
			_pending_reopen_pause = false
			get_tree().paused = true
			_pause_overlay.call("open_overlay")
			_router.call("set_overlay_visible", OVERLAY_PAUSE, true)
	_go_to_screen(to, Callable(), after_swap_settings, after_fade_settings)


func _on_budget_changed(_new_amount: int) -> void:
	_refresh_visible_screen()


func _refresh_visible_screen() -> void:
	var current: Variant = _router.call("current_screen")
	if not (current is StringName):
		return
	match current:
		UI_SCREENS.title:
			if _title.has_method("refresh_from_state"):
				_title.call("refresh_from_state")
		UI_SCREENS.menu:
			_menu.call("present_from_state")
		UI_SCREENS.race_offer_select:
			_race_offer_select.call("present")
		UI_SCREENS.pre_race:
			if _pre_race.has_method("refresh_after_budget_changed"):
				_pre_race.call("refresh_after_budget_changed")
			else:
				_pre_race.call("present_from_state")
		UI_SCREENS.race:
			_race.call("present_from_state")
		UI_SCREENS.result:
			if RunState.last_result_payload.is_empty():
				var why_f := _last_result_why_bb if _last_result_why_bb != "" else tr("UI_RESULT_REASON_LOSS")
				var why_s := _last_result_why_bb_short if _last_result_why_bb_short != "" else why_f
				_result.call("present_payload", {
					"player_won": _last_race_won,
					"budget_after": RunState.budget,
					"summary_bb": _last_result_summary_bb if _last_result_summary_bb != "" else tr("UI_RESULT_EMPTY"),
					"summary_one_line": _last_result_summary_one_line,
					"why_bb": why_f,
					"why_bb_short": why_s,
					"why_bb_full": why_f,
				})
			else:
				_result.call("present_payload", RunState.last_result_payload)
		UI_SCREENS.shop:
			_shop.call("present_from_state")
		UI_SCREENS.meta:
			_meta.call("present_from_state")
		UI_SCREENS.settings:
			_settings.call("present_from_state")
		UI_SCREENS.info:
			_info.call("present_from_state")
		UI_SCREENS.end_run:
			_end_run.call("present", _last_end_run_victory, RunState.budget)
		_:
			pass


func _screen_control(screen_id: StringName) -> Control:
	match screen_id:
		UI_SCREENS.title:
			return _title
		UI_SCREENS.menu:
			return _menu
		UI_SCREENS.race_offer_select:
			return _race_offer_select
		UI_SCREENS.pre_race:
			return _pre_race
		UI_SCREENS.race:
			return _race
		UI_SCREENS.result:
			return _result
		UI_SCREENS.shop:
			return _shop
		UI_SCREENS.meta:
			return _meta
		UI_SCREENS.settings:
			return _settings
		UI_SCREENS.info:
			return _info
		UI_SCREENS.end_run:
			return _end_run
		_:
			return _title


func _go_to_screen(
	to_id: StringName,
	prepare: Callable = Callable(),
	after_swap: Callable = Callable(),
	after_fade_in: Callable = Callable()
) -> void:
	var from_id: StringName = _router.call("current_screen") as StringName
	if prepare.is_valid():
		prepare.call()
	var from_n := _screen_control(from_id)
	var to_n := _screen_control(to_id)
	_transition_manager.transition_to_screen(from_id, to_id, from_n, to_n, true, after_swap, after_fade_in)


func _on_resume_snapshot_changed(_has_snapshot: bool) -> void:
	var current: Variant = _router.call("current_screen")
	if current == UI_SCREENS.menu or current == UI_SCREENS.title:
		_refresh_visible_screen()
