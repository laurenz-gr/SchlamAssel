extends SceneTree

const SCENES := [
	"res://scenes/meta/title_screen.tscn",
	"res://scenes/ui/hud.tscn",
	"res://scenes/ui/pre_race_panel.tscn",
	"res://scenes/ui/betting_panel.tscn",
	"res://scenes/ui/shop_panel.tscn",
	"res://scenes/ui/stable_panel.tscn",
	"res://scenes/ui/result_panel.tscn",
	"res://scenes/meta/game_over_screen.tscn",
	"res://ui/screens/title_screen.tscn",
	"res://ui/screens/main_menu_screen.tscn",
	"res://ui/screens/meta_screen.tscn",
	"res://ui/screens/pre_race_screen.tscn",
	"res://ui/screens/race_screen.tscn",
	"res://ui/screens/result_screen.tscn",
	"res://ui/screens/shop_screen.tscn",
	"res://ui/screens/settings_screen.tscn",
	"res://ui/screens/end_run_screen.tscn",
]

const LOCALES := ["de", "en"]


func _initialize() -> void:
	var total_issues: int = 0
	var width: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var height: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	# Feste Fläche (0,0,w,h): kein FULL_RECT + size — vermeidet Anchor/Size-Warnungen der GUI.
	var root: Control = Control.new()
	get_root().add_child(root)
	root.custom_minimum_size = Vector2(width, height)
	root.size = Vector2(width, height)

	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		print("--- Locale: %s ---" % locale)
		seed_game_over_state()
		for scene_path in SCENES:
			var packed: PackedScene = load(scene_path) as PackedScene
			if packed == null:
				push_error("LayoutCheck: Szene nicht ladbar: %s" % scene_path)
				total_issues += 1
				continue
			var inst: Node = packed.instantiate()
			if not (inst is Control):
				push_warning("LayoutCheck: Szene ist kein Control: %s" % scene_path)
				inst.queue_free()
				continue
			var c: Control = inst as Control
			root.add_child(c)
			c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			await process_frame
			await process_frame
			var issues: int = inspect_scene(c, scene_path, locale)
			total_issues += issues
			c.queue_free()
			await process_frame

	print("--- Layout check done: %d issue(s) ---" % total_issues)
	get_root().remove_child(root)
	root.queue_free()
	await process_frame
	await process_frame
	quit(0 if total_issues == 0 else 1)


func seed_game_over_state() -> void:
	var run_state := get_root().get_node_or_null("RunState")
	if run_state == null:
		return
	run_state.set("end_screen_won", true)
	run_state.set(
		"end_screen_reason",
		tr("END_REASON_VICTORY") % "Telemetry: FavWin 58.3% | PlaceROI 1.17 | TopCombo heat+pack."
	)
	run_state.set("budget", 123)


func inspect_scene(root_control: Control, scene_path: String, locale: String) -> int:
	var issues: int = 0
	for node in collect_controls(root_control):
		if node is Label:
			issues += inspect_label(node as Label, scene_path, locale)
		elif node is Button:
			issues += inspect_button(node as Button, scene_path, locale)
	print("%s [%s]: %d issue(s)" % [scene_path, locale, issues])
	return issues


func collect_controls(root_control: Control) -> Array[Control]:
	var out: Array[Control] = []
	var stack: Array[Node] = [root_control]
	while not stack.is_empty():
		var n: Node = stack.pop_back() as Node
		for ch in n.get_children():
			stack.append(ch)
		if n is Control:
			out.append(n as Control)
	return out


func inspect_label(lbl: Label, scene_path: String, locale: String) -> int:
	var t: String = lbl.text.strip_edges()
	if t.is_empty():
		return 0
	var min_size: Vector2 = lbl.get_combined_minimum_size()
	var size: Vector2 = lbl.size
	var wraps: bool = lbl.autowrap_mode != TextServer.AUTOWRAP_OFF
	var problem: bool = false
	if wraps:
		if min_size.y > size.y + 1.0:
			problem = true
	else:
		if min_size.x > size.x + 1.0:
			problem = true
	if problem:
		print(
			"OVERFLOW label %s [%s] node=%s size=(%.1f,%.1f) min=(%.1f,%.1f) text='%s'"
			% [scene_path, locale, lbl.get_path(), size.x, size.y, min_size.x, min_size.y, t]
		)
		return 1
	return 0


func inspect_button(btn: Button, scene_path: String, locale: String) -> int:
	var t: String = btn.text.strip_edges()
	if t.is_empty():
		return 0
	var min_size: Vector2 = btn.get_combined_minimum_size()
	var size: Vector2 = btn.size
	if min_size.x > size.x + 1.0 or min_size.y > size.y + 1.0:
		print(
			"OVERFLOW button %s [%s] node=%s size=(%.1f,%.1f) min=(%.1f,%.1f) text='%s'"
			% [scene_path, locale, btn.get_path(), size.x, size.y, min_size.x, min_size.y, t]
		)
		return 1
	return 0
