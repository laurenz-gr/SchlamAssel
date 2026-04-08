extends GutTest

const SHOP_SCREEN_SCENE := preload("res://ui/screens/shop_screen.tscn")


func _shop_slots(screen: Control) -> Array[Control]:
	return [
		screen.get_node("SafeArea/Layout/Cards/RelicCard") as Control,
		screen.get_node("SafeArea/Layout/Cards/RewardCard") as Control,
		screen.get_node("SafeArea/Layout/Cards/OfferCard3") as Control,
	]


func test_shop_grabs_focus_for_selected_offer_slot() -> void:
	RunState.start_new_run()
	var screen := SHOP_SCREEN_SCENE.instantiate()
	add_child_autofree(screen)
	screen.call("present_from_state")
	await get_tree().process_frame

	var slots := _shop_slots(screen)
	assert_eq(screen.get("_selected_offer_index"), 0)
	assert_true(slots[0].has_focus())

	screen.call("_on_offer_slot_chosen", 1, {})
	await get_tree().process_frame

	assert_eq(screen.get("_selected_offer_index"), 1)
	assert_true(slots[1].has_focus())


func test_shop_does_not_commit_purchase_without_valid_selection() -> void:
	RunState.start_new_run()
	var screen := SHOP_SCREEN_SCENE.instantiate()
	add_child_autofree(screen)
	screen.call("present_from_state")
	screen.set("_selected_offer_index", -1)

	screen.call("_emit_purchase_if_ready")

	assert_false(screen.get("_purchase_committing"))

