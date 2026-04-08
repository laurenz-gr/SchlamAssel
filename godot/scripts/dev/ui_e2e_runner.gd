extends Node
## Headless UI-E2E: isolierte Panels + Main-Flow (Signals wie im echten Run).
## Als normale Szene starten (Autoloads verfügbar): godot4 --headless --path godot res://scripts/dev/ui_e2e_runner.tscn

const MAIN_FLOW_RESULT_TIMEOUT_MS := 90_000
## GuiManager: Screen-Fade Out+In (~0,16+0,2 s); Headless braucht genügend Frames bis Router-Ziel stabil ist.
const MAIN_FLOW_POST_UI_FRAMES := 36
const LOCALES: PackedStringArray = ["de", "en"]

var _fails: int = 0
var _checks: int = 0
var _phase: int = 0
var _locale_idx: int = 0

var _hud: Control
var _result: Control
var _overlay: Control
var _unlock: Control
var _meta: Control

var _main_inst: Node
var _mf_step: int = 0
var _mf_frame_left: int = 0
var _mf_deadline_ms: int = 0


func _ready() -> void:
	print("--- SchlamAssel UI E2E (headless, scene runner) ---")
	TranslationServer.set_locale(LOCALES[0])
	print("--- UI E2E locale: %s ---" % LOCALES[0])
	get_tree().process_frame.connect(_on_process_frame)


func _viewport_root() -> Window:
	return get_tree().root


func _assert_true(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("PASS - %s" % label)
	else:
		_fails += 1
		push_error("FAIL - %s" % label)


func _assert_substr(haystack: String, needle: String, label: String) -> void:
	_assert_true(haystack.find(needle) >= 0, "%s (expected substring: %s)" % [label, needle])


func _finish() -> void:
	get_tree().process_frame.disconnect(_on_process_frame)
	if _fails == 0:
		print("OK: %d UI checks passed." % _checks)
		get_tree().quit(0)
	else:
		push_error("FAIL: %d/%d UI checks failed." % [_fails, _checks])
		get_tree().quit(1)


func _cleanup_node(n: Node) -> void:
	if n != null and is_instance_valid(n):
		n.queue_free()


func _main_flow_cleanup() -> void:
	_cleanup_node(_main_inst)
	_main_inst = null


func _on_process_frame() -> void:
	match _phase:
		0:
			_phase = 1
		1:
			_test_hud_start()
			_phase = 2
		2:
			_test_hud_assert()
			_cleanup_node(_hud)
			_hud = null
			_test_result_start()
			_phase = 3
		3:
			_test_result_assert()
			_cleanup_node(_result)
			_result = null
			_test_overlay_start()
			_phase = 4
		4:
			_test_overlay_assert()
			_cleanup_node(_overlay)
			_overlay = null
			_test_unlock_start()
			_phase = 5
		5:
			_test_unlock_assert()
			_cleanup_node(_unlock)
			_unlock = null
			_test_meta_start()
			_phase = 6
		6:
			_test_meta_assert()
			_cleanup_node(_meta)
			_meta = null
			_phase = 7
			_mf_step = 0
		7:
			if _main_flow_tick():
				_phase = 8
		8:
			_locale_idx += 1
			if _locale_idx < LOCALES.size():
				TranslationServer.set_locale(LOCALES[_locale_idx])
				print("--- UI E2E locale: %s ---" % LOCALES[_locale_idx])
				_phase = 1
			else:
				_test_smoke_main_packed_scene()
				_finish()


func _test_hud_start() -> void:
	var packed := load("res://scenes/ui/hud.tscn") as PackedScene
	_hud = packed.instantiate() as Control
	_viewport_root().add_child(_hud)


func _test_hud_assert() -> void:
	if _hud != null and _hud.has_method("set_risk_level"):
		_hud.call("set_risk_level", "Test")
		var risk_lbl: Label = _hud.get_node("Bar/RiskInfo") as Label
		_assert_true(
			risk_lbl.text == tr("HUD_RISK_FORMAT") % "Test",
			"HUD risk line matches HUD_RISK_FORMAT for current locale"
		)


func _test_result_start() -> void:
	var packed := load("res://scenes/ui/result_panel.tscn") as PackedScene
	_result = packed.instantiate() as Control
	_viewport_root().add_child(_result)


func _test_result_assert() -> void:
	_result.call(
		"present_data",
		{
			"title": "T",
			"outcome": "O",
			"summary": "[b]S[/b]",
			"events": "E",
			"why": "W"
		}
	)
	var title: Label = _result.get_node("Margin/VBox/Title") as Label
	var summary: RichTextLabel = _result.get_node("Margin/VBox/Split/Left/SummaryText") as RichTextLabel
	_assert_true(title.text == "T", "Result title from payload")
	_assert_true(summary.text.find("S") >= 0, "Result summary BBCode applied")
	var st: Label = _result.get_node("Margin/VBox/Split/Left/SummaryTitle") as Label
	_assert_true(st.text == tr("UI_RESULT_SECTION_WHAT"), "Result section title localized")


func _test_overlay_start() -> void:
	var packed := load("res://scenes/ui/race_overlay.tscn") as PackedScene
	_overlay = packed.instantiate() as Control
	_viewport_root().add_child(_overlay)


func _test_overlay_assert() -> void:
	var names := PackedStringArray(["A", "B"])
	_overlay.call("begin_race", names, 0)
	_overlay.call("set_player_position", 2)
	var pos: Label = _overlay.get_node("Panel/Margin/VBox/Header/Position") as Label
	_assert_substr(pos.text, "2", "Race overlay position updates")


func _test_unlock_start() -> void:
	var packed := load("res://scenes/ui/unlock_panel.tscn") as PackedScene
	_unlock = packed.instantiate() as Control
	_viewport_root().add_child(_unlock)


func _test_unlock_assert() -> void:
	_unlock.call("present", PackedStringArray(), "")
	var body: RichTextLabel = _unlock.get_node("Panel/Margin/VBox/Body") as RichTextLabel
	_assert_substr(body.text, tr("UI_UNLOCK_NONE"), "Unlock panel empty state localized")


func _test_meta_start() -> void:
	var packed := load("res://scenes/ui/meta_progression_panel.tscn") as PackedScene
	_meta = packed.instantiate() as Control
	_viewport_root().add_child(_meta)


func _test_meta_assert() -> void:
	_meta.call("present")
	var summary: RichTextLabel = _meta.get_node("Panel/Margin/VBox/Summary") as RichTextLabel
	_assert_true(not summary.text.is_empty(), "Meta panel summary non-empty")
	var tw_prefix := str(tr("UI_META_LAST_RUN_TW")).split(":")[0]
	_assert_substr(summary.text, tw_prefix, "Meta panel TW line localized")


func _main_flow_tick() -> bool:
	match _mf_step:
		0:
			RunState.start_new_run()
			var packed := load("res://scenes/main/main.tscn") as PackedScene
			_assert_true(packed != null, "main.tscn loads for flow")
			_main_inst = packed.instantiate()
			_assert_true(_main_inst != null, "main instantiates for flow")
			_viewport_root().add_child(_main_inst)
			_mf_step = 1
			_mf_frame_left = 4
			return false
		1:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var node_select := _main_inst.get_node("Body/RaceOfferSelectPanel") as Control
			_assert_true(node_select.visible, "Main flow: Race offer select visible after warmup")
			var node_select_panel := _main_inst.get_node("Body/RaceOfferSelectPanel") as Node
			var offers: Array = RunState.race_offers
			_assert_true(not offers.is_empty(), "Main flow: race offers available after warmup")
			if not offers.is_empty():
				node_select_panel.emit_signal(&"race_offer_confirmed", offers[0])
			_mf_frame_left = MAIN_FLOW_POST_UI_FRAMES
			_mf_step = 2
			return false
		2:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var pre2 := _main_inst.get_node("Body/PreRacePanel") as PreRacePanel
			_assert_true(pre2.visible, "Main flow: PreRace visible after offer confirm")
			pre2.help_requested.emit("UI_PRE_RACE_TITLE", "TOOLTIP_PRE_RACE_LIST", Vector2.ZERO)
			_mf_step = 3
			_mf_frame_left = 4
			return false
		3:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var tip3 := _main_inst.get_node("TooltipPanel") as TooltipPanel
			_assert_true(tip3.visible, "Main flow: tooltip visible after help_requested")
			var pre3 := _main_inst.get_node("Body/PreRacePanel") as PreRacePanel
			pre3.help_cleared.emit()
			_mf_step = 4
			_mf_frame_left = 3
			return false
		4:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var tip4 := _main_inst.get_node("TooltipPanel") as TooltipPanel
			_assert_true(not tip4.visible, "Main flow: tooltip hidden after help_cleared")
			var pre4 := _main_inst.get_node("Body/PreRacePanel") as PreRacePanel
			pre4.selection_confirmed.emit(0)
			_mf_step = 5
			_mf_frame_left = MAIN_FLOW_POST_UI_FRAMES
			return false
		5:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var bet := _main_inst.get_node("Body/BettingPanel") as Control
			_assert_true(bet.visible, "Main flow: Betting visible after selection_confirmed (post-fade)")
			_mf_step = 6
			return false
		6:
			var bet2 := _main_inst.get_node("Body/BettingPanel") as BettingPanel
			bet2.bets_confirmed.emit(0, 1, 0, 1, {})
			_mf_deadline_ms = Time.get_ticks_msec() + MAIN_FLOW_RESULT_TIMEOUT_MS
			_mf_step = 7
			return false
		7:
			var res := _main_inst.get_node("Body/ResultPanel") as Control
			if res.visible:
				var tl: Label = res.get_node("Margin/VBox/Title") as Label
				var sum: RichTextLabel = res.get_node("Margin/VBox/Split/Left/SummaryText") as RichTextLabel
				if tl.text == tr("RESULT_TITLE") and sum.text.length() > 12:
					var place_head := (
						tr("RESULT_SECTION_PLACEMENTS").replace("[b]", "").replace("[/b]", "")
					)
					_assert_substr(
						sum.text,
						place_head,
						"Main flow: result summary has placements section (localized)"
					)
					_assert_true(not res.get_node("Margin/VBox/Outcome").text.is_empty(), "Main flow: result outcome non-empty")
					_mf_step = 8
					_mf_frame_left = 2
					return false
			if Time.get_ticks_msec() > _mf_deadline_ms:
				_assert_true(false, "Main flow: timeout waiting for result panel after race")
				_mf_step = 90
			return false
		8:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var res2 := _main_inst.get_node("Body/ResultPanel") as Control
			res2.emit_signal(&"acknowledged")
			_mf_step = 9
			_mf_frame_left = MAIN_FLOW_POST_UI_FRAMES
			return false
		9:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var stable := _main_inst.get_node("Body/StablePanel") as Control
			_assert_true(stable.visible, "Main flow: Stable visible after result ack (post-fade)")
			var st := _main_inst.get_node("Body/StablePanel") as Node
			st.emit_signal(&"choice_picked", "sprint")
			_mf_step = 10
			_mf_frame_left = MAIN_FLOW_POST_UI_FRAMES
			return false
		10:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var shop := _main_inst.get_node("Body/ShopPanel") as Control
			_assert_true(shop.visible, "Main flow: Shop visible after stable choice (post-fade)")
			_mf_step = 11
			return false
		11:
			var offers := RewardGenerator.pick_shop_offers(RunState, RunState.rng, GameState.unlocked_relic_keys())
			_assert_true(offers.size() > 0, "Main flow: shop offers non-empty")
			var pick: UpgradeData = null
			for u in offers:
				if u != null:
					pick = u
					break
			_assert_true(pick != null, "Main flow: at least one UpgradeData offer")
			var sh := _main_inst.get_node("Body/ShopPanel") as Node
			sh.emit_signal(&"upgrade_picked", pick)
			_mf_step = 12
			_mf_frame_left = MAIN_FLOW_POST_UI_FRAMES
			return false
		12:
			_mf_frame_left -= 1
			if _mf_frame_left > 0:
				return false
			var node_select_2 := _main_inst.get_node("Body/RaceOfferSelectPanel") as Control
			_assert_true(node_select_2.visible, "Main flow: Race offer select again after shop (race 2, post-fade)")
			_assert_true(RunState.current_race_index == 1, "Main flow: RunState advanced to race index 1")
			_mf_step = 90
			return false
		90:
			_main_flow_cleanup()
			return true
		_:
			push_error("Main flow: invalid _mf_step %d" % _mf_step)
			_main_flow_cleanup()
			return true


func _test_smoke_main_packed_scene() -> void:
	var packed := load("res://scenes/main/main.tscn") as PackedScene
	_assert_true(packed != null, "main.tscn still loads (smoke)")
	var inst := packed.instantiate() as Node
	_assert_true(inst != null, "main.tscn instantiates (smoke)")
	if inst:
		inst.queue_free()
