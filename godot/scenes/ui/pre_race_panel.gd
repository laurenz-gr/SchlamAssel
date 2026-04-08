extends Control
class_name PreRacePanel
signal selection_confirmed(assel_index: int)
signal help_requested(title_key: String, body_key: String, screen_pos: Vector2)
signal help_cleared()

@onready var _list: ItemList = $Content/VBox/Split/ItemList
@onready var _details: RichTextLabel = $Content/VBox/Split/Details
@onready var _track_box: RichTextLabel = $Content/VBox/TrackBox
@onready var _confirm: Button = $Content/VBox/Confirm

var _assels: Array[AsselData] = []
var _track: TrackData


func _ready() -> void:
	_list.tooltip_text = tr("TOOLTIP_PRE_RACE_LIST")
	_details.tooltip_text = tr("TOOLTIP_PRE_RACE_DETAILS")
	_track_box.tooltip_text = tr("TOOLTIP_PRE_RACE_TRACK")
	_confirm.tooltip_text = tr("TOOLTIP_PRE_RACE_CONFIRM")
	_list.item_selected.connect(_on_item)
	_list.item_clicked.connect(func(_idx: int, _at_pos: Vector2, _mb: int) -> void:
		_emit_help("UI_PRE_RACE_TITLE", "TOOLTIP_PRE_RACE_LIST")
	)
	_list.mouse_entered.connect(func() -> void:
		_emit_help("UI_PRE_RACE_TITLE", "TOOLTIP_PRE_RACE_LIST")
	)
	_list.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_details.mouse_entered.connect(func() -> void:
		_emit_help("UI_PRE_RACE_TITLE", "TOOLTIP_PRE_RACE_DETAILS")
	)
	_details.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_track_box.mouse_entered.connect(func() -> void:
		_emit_help("UI_PRE_RACE_TITLE", "TOOLTIP_PRE_RACE_TRACK")
	)
	_track_box.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_confirm.pressed.connect(_on_confirm)
	_update_confirm_state()


func present(assels: Array[AsselData], track: TrackData, player_idx: int) -> void:
	_assels = assels
	_track = track
	_list.clear()
	for a in assels:
		var p := GameAssetPaths.assel_texture_path(a.resolve_sprite_id(), "idle")
		var icon := GameAssetPaths.load_texture(p)
		_list.add_item(tr("UI_PRE_RACE_LIST_ENTRY") % [a.localized_name(), a.localized_species_style()], icon)
	_list.select(clampi(player_idx, 0, maxi(0, assels.size() - 1)))
	_fill_track(track)
	_refresh_details(_list.get_selected_items()[0] if _list.get_selected_items().size() > 0 else 0)
	_update_confirm_state()


func _fill_track(t: TrackData) -> void:
	if t == null:
		_track_box.text = ""
		return
	_track_box.text = (
		tr("UI_TRACK_BOX")
		% [
			t.localized_name(),
			_surface_name(t.surface_type),
			t.humidity * 100.0,
			t.temperature * 100.0,
			t.turn_count,
			t.event_chance * 100.0,
			t.localized_description()
		]
	)
	if not RunState.active_track_mods.is_empty():
		var mods: Array[String] = []
		for mod_id in RunState.active_track_mods:
			mods.append(_track_mod_label(mod_id))
		_track_box.text += "\n" + tr("UI_TRACKMODS_ACTIVE") % ", ".join(mods)
	if not RunState.special_rule_flags.is_empty():
		var rules: Array[String] = []
		for rule_id in RunState.special_rule_flags:
			rules.append(_rule_label(rule_id))
		_track_box.text += "\n" + tr("UI_SPECIAL_RULE_ACTIVE") % ", ".join(rules)
	if RunState.special_rule_flags.has("rule_boss_phases"):
		_track_box.text += "\n" + tr("UI_BOSS_PHASES_PREVIEW_HEADER")
		for phase_idx in range(1, 4):
			_track_box.text += "\n" + tr("UI_BOSS_PHASE_PREVIEW_LINE") % [phase_idx, _boss_phase_rule_line(phase_idx)]


func _boss_phase_rule_line(phase_idx: int) -> String:
	match phase_idx:
		1:
			return tr("UI_BOSS_PHASE_RULE_1")
		2:
			return tr("UI_BOSS_PHASE_RULE_2")
		3:
			return tr("UI_BOSS_PHASE_RULE_3")
		_:
			return ""


func _surface_name(st: TrackData.SurfaceType) -> String:
	match st:
		TrackData.SurfaceType.MOSS:
			return tr("TRACK_SURFACE_MOSS")
		TrackData.SurfaceType.BARK:
			return tr("TRACK_SURFACE_BARK")
		TrackData.SurfaceType.GRAVEL:
			return tr("TRACK_SURFACE_GRAVEL")
		TrackData.SurfaceType.CARDBOARD:
			return tr("TRACK_SURFACE_CARDBOARD")
		_:
			return tr("TRACK_SURFACE_LAMP")


func _on_item(idx: int) -> void:
	_refresh_details(idx)
	_update_confirm_state()


func _refresh_details(idx: int) -> void:
	if idx < 0 or idx >= _assels.size():
		return
	var a := _assels[idx]
	var tt := ""
	for trait_data in a.traits:
		if trait_data:
			var ip := GameAssetPaths.trait_texture_path(trait_data.trait_key)
			var lead := ""
			if ResourceLoader.exists(ip):
				lead = "[img width=18]%s[/img] " % ip
			tt += tr("UI_PRE_RACE_TRAIT_LINE") % [lead, trait_data.localized_display_name(), trait_data.localized_description()]
	_details.text = (
		tr("UI_PRE_RACE_DETAILS")
		% [
			a.localized_name(),
			a.localized_species_style(),
			a.localized_description(),
			a.base_speed,
			a.acceleration,
			a.stamina,
			a.cornering,
			a.moisture_affinity,
			a.surface_affinity_moss,
			a.surface_affinity_bark,
			a.surface_affinity_gravel,
			tt
		]
	)


func _on_confirm() -> void:
	var sel := _list.get_selected_items()
	if sel.is_empty():
		return
	selection_confirmed.emit(sel[0])


func _update_confirm_state() -> void:
	_confirm.disabled = _list.get_selected_items().is_empty()


func _emit_help(title_key: String, body_key: String) -> void:
	help_requested.emit(title_key, body_key, get_global_mouse_position())


func _track_mod_label(mod_id: String) -> String:
	match mod_id:
		"trackmod.wet_pockets":
			return tr("TRACKMOD_WET_POCKETS_NAME")
		"trackmod.dust_lanes":
			return tr("TRACKMOD_DUST_LANES_NAME")
		"trackmod.lamp_hotspots":
			return tr("TRACKMOD_LAMP_HOTSPOTS_NAME")
		"trackmod.toy_tunnels":
			return tr("TRACKMOD_TOY_TUNNELS_NAME")
		"trackmod.bait_checkpoints":
			return tr("TRACKMOD_BAIT_CHECKPOINTS_NAME")
		_:
			return mod_id


func _rule_label(rule_id: String) -> String:
	match rule_id:
		"rule_elite_risk":
			return tr("SPECIAL_ELITE_RISK_CUP_NAME")
		"rule_blackout":
			return tr("SPECIAL_BLACKOUT_SPRINT_NAME")
		"rule_boss_phases":
			return tr("SPECIAL_TERRARIUM_GAUNTLET_NAME")
		"rule_risk_payout":
			return tr("UI_RULE_RISK_PAYOUT")
		_:
			return rule_id
