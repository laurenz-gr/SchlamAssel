extends Node
## PNG-Screenshots des GuiManager-UI-Stacks (Title → … → End Run), je Locale.
## Aufruf: godot4 --path godot res://scripts/dev/gui_stack_visual_snapshots_runner.tscn
## Ausgabe: godot/gui_stack_snapshots/{locale}_gui_##_*.png
## Hinweis: Ohne GPU-Rendering (z. B. headless mit Dummy) bleiben PNGs leer.

const LOCALES: PackedStringArray = ["de", "en"]


func _ready() -> void:
	await _run_all()
	get_tree().quit(0)


func _run_all() -> void:
	var out_dir: String = _output_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var width: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var height: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 720))

	var vp := SubViewport.new()
	vp.name = "GuiStackSnapshotViewport"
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

	var rs: RunState = RunState

	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		print("--- Gui-Stack Snapshots: %s ---" % locale)
		rs.start_new_run()
		rs.budget = 24
		await _shot_title(vp, host, out_dir, locale)
		await _shot_main_menu(vp, host, out_dir, locale)
		await _shot_race_offer_select(vp, host, out_dir, locale)
		await _shot_pre_race(vp, host, out_dir, locale, rs)
		await _shot_race(vp, host, out_dir, locale, rs)
		await _shot_result(vp, host, out_dir, locale, rs)
		await _shot_shop(vp, host, out_dir, locale, rs)
		await _shot_settings(vp, host, out_dir, locale)
		await _shot_meta(vp, host, out_dir, locale)
		await _shot_end_run(vp, host, out_dir, locale, rs)

	vp.queue_free()
	print("--- Fertig: %s ---" % out_dir)


func _output_dir() -> String:
	var gp: String = ProjectSettings.globalize_path("res://")
	if gp.ends_with("/"):
		gp = gp.substr(0, gp.length() - 1)
	return gp.path_join("gui_stack_snapshots")


func _await_draw() -> void:
	for _i in 6:
		await get_tree().process_frame


func _mount(host: Control, scene_path: String) -> Control:
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("GuiStackSnapshot: Szene fehlt %s" % scene_path)
		return null
	var inst: Node = packed.instantiate()
	if not (inst is Control):
		push_error("GuiStackSnapshot: kein Control %s" % scene_path)
		return null
	var c: Control = inst as Control
	host.add_child(c)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	return c


func _save_png(vp: SubViewport, absolute_path: String) -> void:
	var tex = vp.get_texture()
	if tex == null:
		push_error("GuiStackSnapshot: Viewport-Texture null")
		return
	var img: Image = tex.get_image()
	if img == null:
		push_error("GuiStackSnapshot: get_image() null")
		return
	img.flip_y()
	var err: Error = img.save_png(absolute_path)
	if err != OK:
		push_error("GuiStackSnapshot: save_png %s err=%d" % [absolute_path, err])
	else:
		print("  wrote %s" % absolute_path)


func _unmount(host: Control, c: Control) -> void:
	if c != null and is_instance_valid(c):
		c.queue_free()
	await get_tree().process_frame


func _shot_title(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var c := _mount(host, "res://ui/screens/title_screen.tscn")
	if c == null:
		return
	if c.has_method("refresh_from_state"):
		c.call("refresh_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_01_title.png" % locale))
	await _unmount(host, c)


func _shot_main_menu(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var c := _mount(host, "res://ui/screens/main_menu_screen.tscn")
	if c == null:
		return
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_02_main_menu.png" % locale))
	await _unmount(host, c)


func _shot_race_offer_select(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var c := _mount(host, "res://ui/screens/race_offer_select_screen.tscn")
	if c == null:
		return
	if c.has_method("present"):
		c.call("present")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_03_race_offer_select.png" % locale))
	await _unmount(host, c)


func _shot_pre_race(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: RunState) -> void:
	if not rs.race_offers.is_empty():
		rs.set_player_chosen_race_offer(rs.race_offers[0])
	var c := _mount(host, "res://ui/screens/pre_race_screen.tscn")
	if c == null:
		return
	if c.has_method("present_from_state"):
		c.call("present_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_04_pre_race.png" % locale))
	await _unmount(host, c)


func _shot_race(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: RunState) -> void:
	RunState.last_race_event_log = PackedStringArray(["Test", tr("UI_RACE_STATUS_RUNNING")])
	var c := _mount(host, "res://ui/screens/race_screen.tscn")
	if c == null:
		return
	if c.has_method("present_from_state"):
		c.call("present_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_05_race.png" % locale))
	await _unmount(host, c)


func _shot_result(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: RunState) -> void:
	var c := _mount(host, "res://ui/screens/result_screen.tscn")
	if c == null:
		return
	if c.has_method("present_payload"):
		c.call(
			"present_payload",
			{
				"player_won": false,
				"budget_after": rs.budget,
				"summary_bb": tr("UI_RESULT_EMPTY"),
				"summary_one_line": "Payout +0 · Rank 3/6",
				"why_bb": tr("UI_RESULT_REASON_LOSS"),
				"why_bb_short": tr("UI_RESULT_REASON_LOSS"),
				"why_bb_full": tr("UI_RESULT_REASON_LOSS"),
				"finish_summary": {
					"winner_name": "…",
					"your_pick_name": "…",
					"your_rank_text": tr("UI_FINISH_RANK_PLACE") % [3, 6],
					"payout_summary": "",
				},
			}
		)
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_06_result.png" % locale))
	await _unmount(host, c)


func _shot_shop(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: RunState) -> void:
	var c := _mount(host, "res://ui/screens/shop_screen.tscn")
	if c == null:
		return
	if c.has_method("present_from_state"):
		c.call("present_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_07_shop.png" % locale))
	await _unmount(host, c)


func _shot_settings(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var c := _mount(host, "res://ui/screens/settings_screen.tscn")
	if c == null:
		return
	if c.has_method("present_from_state"):
		c.call("present_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_08_settings.png" % locale))
	await _unmount(host, c)


func _shot_meta(vp: SubViewport, host: Control, out_dir: String, locale: String) -> void:
	var c := _mount(host, "res://ui/screens/meta_screen.tscn")
	if c == null:
		return
	if c.has_method("present_from_state"):
		c.call("present_from_state")
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_09_meta.png" % locale))
	await _unmount(host, c)


func _shot_end_run(vp: SubViewport, host: Control, out_dir: String, locale: String, rs: RunState) -> void:
	var c := _mount(host, "res://ui/screens/end_run_screen.tscn")
	if c == null:
		return
	if c.has_method("present"):
		c.call("present", true, rs.budget)
	await _await_draw()
	_save_png(vp, out_dir.path_join("%s_gui_10_end_run.png" % locale))
	await _unmount(host, c)
