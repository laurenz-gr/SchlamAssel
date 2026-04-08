extends GutTest

const ROUTER_SCRIPT := preload("res://ui/ui_router.gd")


func test_overlay_visibility_tracks_pause_and_confirm() -> void:
	var router: Node = ROUTER_SCRIPT.new()
	add_child_autofree(router)
	var main_scr := Control.new()
	var pause_ov := Control.new()
	var confirm_ov := Control.new()
	router.add_child(main_scr)
	router.add_child(pause_ov)
	router.add_child(confirm_ov)
	pause_ov.visible = false
	confirm_ov.visible = false
	router.call("configure", {&"main": main_scr}, {&"pause": pause_ov, &"confirm": confirm_ov})
	assert_false(router.call("is_overlay_visible", &"pause"))
	router.call("set_overlay_visible", &"pause", true)
	assert_true(router.call("is_overlay_visible", &"pause"))
	router.call("set_overlay_visible", &"confirm", true)
	assert_true(router.call("is_overlay_visible", &"confirm"))
	router.call("set_overlay_visible", &"pause", false)
	assert_false(router.call("is_overlay_visible", &"pause"))


func test_gui_manager_scene_has_end_run_and_overlays() -> void:
	var packed: PackedScene = load("res://ui/gui_manager.tscn")
	assert_not_null(packed)
	var root: Node = packed.instantiate()
	add_child_autofree(root)
	assert_not_null(root.get_node_or_null("UiScaleRoot/ScreenLayer/RaceOfferSelectScreen"))
	assert_not_null(root.get_node_or_null("UiScaleRoot/ScreenLayer/InfoScreen"))
	assert_not_null(root.get_node_or_null("UiScaleRoot/ScreenLayer/EndRunScreen"))
	assert_not_null(root.get_node_or_null("UiScaleRoot/OverlayLayer/PauseMenuOverlay"))
	assert_not_null(root.get_node_or_null("UiScaleRoot/OverlayLayer/ConfirmModal"))
