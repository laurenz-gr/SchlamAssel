extends Node
## PNG-Screenshots zentraler UI-Screens je Locale (visueller Smoke-Check, headless-fähig via SubViewport).
## Aufruf: godot4 --path godot res://scripts/dev/localization_visual_snapshots_runner.tscn
## (Mit --headless liefert der Dummy-Renderer keine Viewport-Textures → leere PNGs.)

const LOCALES: PackedStringArray = ["de", "en"]
const ASSEL_PATHS: Array[String] = [
	"res://data/assels/moosblitz.tres",
	"res://data/assels/kork_karl.tres",
	"res://data/assels/kies_kaethe.tres",
]
const TRACK_PATH := "res://data/tracks/feuchtes_moosoval.tres"


func _ready() -> void:
	await _run_snapshots()
	get_tree().quit(0)


func _run_snapshots() -> void:
	var out_dir: String = _output_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var width: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var height: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 720))

	var vp := SubViewport.new()
	vp.name = "SnapshotViewport"
	vp.size = Vector2i(width, height)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)

	var host := Control.new()
	vp.add_child(host)
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.offset_left = 0
	host.offset_top = 0
	host.offset_right = 0
	host.offset_bottom = 0
	host.custom_minimum_size = Vector2(width, height)

	var rs: Node = get_node_or_null("/root/RunState")
	var gs: Node = get_node_or_null("/root/GameState")

	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		print("--- Snapshots locale: %s ---" % locale)
		if rs != null and rs.has_method("start_new_run"):
			rs.call("start_new_run")
		_seed_game_over(rs)
		await _shot(
			vp,
			host,
			out_dir,
			locale,
			"01_main_menu",
			"res://ui/screens/main_menu_screen.tscn"
		)
		await _shot(vp, host, out_dir, locale, "02_game_over", "res://scenes/meta/game_over_screen.tscn")
		await _shot_hud(vp, host, out_dir, locale)
		await _shot_pre_race(vp, host, out_dir, locale)
		await _shot_betting(vp, host, out_dir, locale)
		await _shot_stable(vp, host, out_dir, locale, rs)
		await _shot_shop(vp, host, out_dir, locale, rs, gs)
		await _shot_result(vp, host, out_dir, locale)

	vp.queue_free()
	print("--- Fertig: PNGs unter %s ---" % out_dir)


func _output_dir() -> String:
	var gp: String = ProjectSettings.globalize_path("res://")
	if gp.ends_with("/"):
		gp = gp.substr(0, gp.length() - 1)
	return gp.path_join("localization_snapshots")


func _seed_game_over(run_state: Node) -> void:
	if run_state == null:
		return
	run_state.set("end_screen_won", true)
	run_state.set("end_screen_reason", tr("END_REASON_VICTORY") % "Snapshot: Telemetry kurz.")
	run_state.set("budget", 42)


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var r := load(p)
		if r is AsselData:
			out.append(r)
	return out


func _await_draw() -> void:
	# In --headless kann RenderingServer.frame_post_draw hängen; process_frame reicht für Layout+Raster.
	for _i in 4:
		await get_tree().process_frame


func _shot(
	vp: SubViewport, host: Control, out_dir: String, locale: String, stem: String, scene_path: String
) -> void:
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("Snapshot: Szene fehlt %s" % scene_path)
		return
	var inst: Node = packed.instantiate()
	if not (inst is Control):
		push_error("Snapshot: kein Control %s" % scene_path)
		return
	var c: Control = inst as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_%s.png" % [locale, stem]))
	c.queue_free()
	await get_tree().process_frame


func _shot_hud(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var packed: PackedScene = load("res://scenes/ui/hud.tscn") as PackedScene
	var c: Control = packed.instantiate() as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var track: TrackData = (load(TRACK_PATH) as TrackData).duplicate(true)
	if c.has_method("set_budget"):
		c.call("set_budget", 17)
	if c.has_method("set_race_info"):
		c.call("set_race_info", 2, 3)
	if c.has_method("set_track_info"):
		c.call("set_track_info", track)
	if c.has_method("set_risk_level"):
		c.call("set_risk_level", tr("UI_HUD_ECON_MID"))
	if c.has_method("flash_announcement"):
		c.call("flash_announcement", tr("HUD_ANNOUNCE_PRE_EVENT") % ["E1", "D1", "Train", "FX"])
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_03_hud.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _shot_pre_race(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var packed: PackedScene = load("res://scenes/ui/pre_race_panel.tscn") as PackedScene
	var c: PreRacePanel = packed.instantiate() as PreRacePanel
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var assels := _load_assels()
	var track: TrackData = (load(TRACK_PATH) as TrackData).duplicate(true)
	c.present(assels, track, 0)
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_04_pre_race.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _shot_betting(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var packed: PackedScene = load("res://scenes/ui/betting_panel.tscn") as PackedScene
	var c: BettingPanel = packed.instantiate() as BettingPanel
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var assels := _load_assels()
	var track: TrackData = (load(TRACK_PATH) as TrackData).duplicate(true)
	var win_odds := PackedFloat32Array()
	var place_odds := PackedFloat32Array()
	for j in range(assels.size()):
		win_odds.append(3.2 + float(j) * 0.4)
		place_odds.append(1.7 + float(j) * 0.1)
	c.present(assels, track, 24, win_odds, place_odds, 2)
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_05_betting.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _shot_stable(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: Node) -> void:
	var packed: PackedScene = load("res://scenes/ui/stable_panel.tscn") as PackedScene
	var c: Control = packed.instantiate() as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var assels := _load_assels()
	if not assels.is_empty() and c.has_method("present") and rs != null and rs.has_method("player_training_summary"):
		c.call("present", assels[0], rs.call("player_training_summary"))
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_06_stable.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _shot_shop(
	vp: SubViewport, host: Control, out_dir: String, locale: String, rs: Node, gs: Node
) -> void:
	var packed: PackedScene = load("res://scenes/ui/shop_panel.tscn") as PackedScene
	var c: Control = packed.instantiate() as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var keys := PackedStringArray()
	if gs != null and gs.has_method("unlocked_relic_keys"):
		keys = gs.call("unlocked_relic_keys")
	var offers: Array[UpgradeData] = []
	if rs != null:
		var rng: RandomNumberGenerator = rs.get("rng") as RandomNumberGenerator
		offers = RewardGenerator.pick_shop_offers(rs, rng, keys)
	if c.has_method("present"):
		c.call("present", offers)
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_07_shop.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _shot_result(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var packed: PackedScene = load("res://scenes/ui/result_panel.tscn") as PackedScene
	var c: Control = packed.instantiate() as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	var assels := _load_assels()
	var n1: String = assels[0].localized_name() if assels.size() > 0 else "A"
	var n2: String = assels[1].localized_name() if assels.size() > 1 else "B"
	var trk: TrackData = load(TRACK_PATH) as TrackData
	c.call(
		"present_data",
		{
			"title": tr("RESULT_TITLE"),
			"outcome": tr("UI_RESULT_OUTCOME_LOSS"),
			"summary": tr("RESULT_SECTION_PLACEMENTS") + "\n" + (tr("RESULT_PLACEMENT_LINE") % [1, n1, " ★"]) + "\n" + (tr("RESULT_PLACEMENT_LINE") % [2, n2, ""]),
			"events": tr("RESULT_EVENT_HEADER")
			% [tr("EVENT_POST_SPONSOR_TIP_TITLE"), tr("EVENT_POST_SPONSOR_TIP_DESC")],
			"why": tr("RESULT_WHY_LINE") % [22.5, tr("RESULT_WHY_FIT_MID"), trk.localized_name()]
		}
	)
	await _await_draw()
	_save_viewport_png(vp, out_dir.path_join("%s_08_result.png" % locale))
	c.queue_free()
	await get_tree().process_frame


func _save_viewport_png(vp: SubViewport, absolute_path: String) -> void:
	var tex = vp.get_texture()
	if tex == null:
		push_error("Snapshot: SubViewport-Texture null")
		return
	var img: Image = tex.get_image()
	if img == null:
		push_error("Snapshot: get_image() null")
		return
	img.flip_y()
	var err: Error = img.save_png(absolute_path)
	if err != OK:
		push_error("Snapshot: save_png fehlgeschlagen %s err=%d" % [absolute_path, err])
	else:
		print("  wrote %s" % absolute_path)
