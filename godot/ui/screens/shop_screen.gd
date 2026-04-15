extends Control
class_name UiShopScreen

signal purchase_requested(item_id: String, cost: int)
signal skip_requested()

const _SHOP_SELECT_EVENT_ID := "ui.button.click"

var _offers: Array[UpgradeData] = []
var _offer_costs: Array[int] = []
var _selected_offer_index: int = 0
var _purchase_committing: bool = false
var _last_preview_sound_index: int = -1

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _loadout_row: Control = $SafeArea/Layout/LoadoutRow
@onready var _loadout_flow: HFlowContainer = $SafeArea/Layout/LoadoutRow/LoadoutFlow
@onready var _loadout_title: Label = $SafeArea/Layout/LoadoutRow/LoadoutTitle
@onready var _hint_row: Control = $SafeArea/Layout/HintRow
@onready var _hint: Label = $SafeArea/Layout/HintRow/ShopHint
@onready var _reroll_button: Button = $SafeArea/Layout/HintRow/RerollButton
@onready var _cards_row: HBoxContainer = $SafeArea/Layout/Cards
@onready var _footer_row: Control = $SafeArea/Layout/Footer
@onready var _relic_card: UiRelicCard = $SafeArea/Layout/Cards/RelicCard
@onready var _reward_card: UiRewardCard = $SafeArea/Layout/Cards/RewardCard
@onready var _offer_card3: UiRelicCard = $SafeArea/Layout/Cards/OfferCard3
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/ActionFooter

var _entry_tween: Tween


func _ready() -> void:
	if _loadout_title:
		_loadout_title.text = tr("UI_RUN_LOADOUT_TITLE")
	_reroll_button.pressed.connect(_on_reroll_pressed)
	_footer.primary_pressed.connect(_on_take_offer)
	_footer.secondary_pressed.connect(_on_skip_offer)
	_relic_card.selected.connect(_on_offer_slot_chosen.bind(0))
	_reward_card.claimed.connect(_on_offer_slot_chosen.bind(1))
	_offer_card3.selected.connect(_on_offer_slot_chosen.bind(2))
	present_from_state()


func present_from_state() -> void:
	_purchase_committing = false
	_last_preview_sound_index = -1
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_reset_shop_layer_opacity()
	_header.call("present", {
		"title_key": "UI_SCREEN_SHOP_TITLE",
		"budget": RunState.budget,
		"race_index": RunState.current_race_index + 1,
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	_hint.text = tr("UI_SHOP_HINT")
	_hint.visible = not _hint.text.is_empty()
	var can_reroll := RunState.shop_offer_rerolls_remaining > 0
	_reroll_button.visible = GameState.has_meta_unlock("unlock.relic_ledger_clip")
	_reroll_button.disabled = not can_reroll
	_reroll_button.text = tr("UI_SHOP_REROLL_OFFERS") % RunState.shop_offer_rerolls_remaining
	_offers = RewardGenerator.pick_shop_offers(RunState, RunState.rng, GameState.unlocked_relic_keys())
	_offer_costs.clear()
	for u in _offers:
		_offer_costs.append(ShopOfferPresentation.cost_for_upgrade(u))
	_selected_offer_index = 0 if not _offers.is_empty() else -1
	_apply_footer_state()
	var slots: Array[Control] = [_relic_card, _reward_card, _offer_card3]
	for i in slots.size():
		var has: bool = i < _offers.size()
		var card: Control = slots[i]
		card.visible = has
		card.mouse_filter = Control.MOUSE_FILTER_STOP if has else Control.MOUSE_FILTER_IGNORE
		if has:
			_present_offer_on_card(card, _offers[i])
		elif card.has_method("set_selected"):
			card.call("set_selected", false)
	_sync_card_selection()
	_refresh_loadout_strip()
	_wire_shop_focus()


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


func _apply_footer_state() -> void:
	var selected_cost := _selected_offer_cost()
	var can_buy := selected_cost <= RunState.budget and selected_cost >= 0
	var primary_key := "UI_ACTION_TAKE_OFFER"
	if selected_cost > 0:
		primary_key = "UI_ACTION_TAKE_OFFER_COST"
	_hint.text = tr("UI_SHOP_HINT") if selected_cost <= 0 else tr("UI_SHOP_HINT_COST") % [selected_cost, RunState.budget]
	_footer.present({
		"primary_key": primary_key,
		"primary_args": [selected_cost],
		"secondary_key": "UI_ACTION_SKIP",
		"primary_disabled": _offers.is_empty() or _selected_offer_index < 0 or _purchase_committing or not can_buy,
	})


func _on_reroll_pressed() -> void:
	if RunState.shop_offer_rerolls_remaining <= 0:
		return
	RunState.shop_offer_rerolls_remaining -= 1
	if AudioManager.has_event(_SHOP_SELECT_EVENT_ID):
		AudioManager.play_event(_SHOP_SELECT_EVENT_ID, {"volume_db": -10.0})
	present_from_state()


func _reset_shop_layer_opacity() -> void:
	for n in [_header, _loadout_row, _hint_row, _hint, _reroll_button, _cards_row, _footer_row]:
		if n is CanvasItem:
			var ci := n as CanvasItem
			ci.modulate = Color(ci.modulate.r, ci.modulate.g, ci.modulate.b, 1.0)
	for c in _cards_row.get_children():
		if c is CanvasItem:
			var cc := c as CanvasItem
			cc.modulate = Color(cc.modulate.r, cc.modulate.g, cc.modulate.b, 1.0)


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	_reset_shop_layer_opacity()
	var items: Array[CanvasItem] = []
	for node in [_header, _loadout_row, _hint_row, _cards_row, _footer_row]:
		if node is CanvasItem:
			var ci := node as CanvasItem
			if ci.visible:
				items.append(ci)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _present_offer_on_card(card: Control, offer: UpgradeData) -> void:
	var title_text := offer.localized_name()
	var tagline := _shop_offer_tagline(offer)
	var cost := ShopOfferPresentation.cost_for_upgrade(offer)
	var category_badge := "%s · %d" % [ShopOfferPresentation.badge_label(offer), cost]
	card.call("present", {
		"title": title_text,
		"tagline": tagline,
		"category_badge": category_badge,
		"icon": ShopOfferPresentation.icon_for_upgrade(offer),
		"accent_color": ShopOfferPresentation.accent_color_for_offer(offer),
	})
	var full_desc := offer.localized_description()
	if full_desc.is_empty():
		card.tooltip_text = tr("UI_TOOLTIP_SHOP_CARD")
	else:
		card.tooltip_text = "%s\n\n%s" % [title_text, full_desc]


func _shop_offer_tagline(offer: UpgradeData) -> String:
	var raw := offer.localized_description().replace("\n", " ").strip_edges()
	var cost := ShopOfferPresentation.cost_for_upgrade(offer)
	if not raw.is_empty():
		raw = "%s (%s %d)" % [raw, tr("UI_LABEL_BUDGET"), cost]
	const MAX := 160
	if raw.is_empty():
		return ""
	if raw.length() > MAX:
		return raw.substr(0, MAX - 1) + "…"
	return raw


func _sync_card_selection() -> void:
	var slots: Array[Control] = [_relic_card, _reward_card, _offer_card3]
	for c in slots:
		if c.has_method("set_selected"):
			c.call("set_selected", false)
	if _selected_offer_index < 0 or _selected_offer_index >= slots.size():
		return
	var pick: Control = slots[_selected_offer_index]
	if _selected_offer_index >= _offers.size():
		return
	if pick.has_method("set_selected"):
		pick.call("set_selected", true)


func consume_selected_offer() -> UpgradeData:
	if _offers.is_empty() or _selected_offer_index < 0:
		return null
	_selected_offer_index = clampi(_selected_offer_index, 0, _offers.size() - 1)
	return _offers[_selected_offer_index]


func _selected_offer_cost() -> int:
	if _offers.is_empty() or _selected_offer_index < 0:
		return 0
	_selected_offer_index = clampi(_selected_offer_index, 0, _offers.size() - 1)
	if _selected_offer_index < 0 or _selected_offer_index >= _offer_costs.size():
		return 0
	return maxi(0, int(_offer_costs[_selected_offer_index]))


func _on_offer_slot_chosen(arg1: Variant, arg2: Variant = null) -> void:
	var index := -1
	if arg1 is int:
		index = int(arg1)
	elif arg2 is int:
		index = int(arg2)
	if index < 0 or index >= _offers.size():
		return
	_selected_offer_index = index
	_sync_card_selection()
	_play_offer_preview_audio(index)
	var slots: Array[Control] = [_relic_card, _reward_card, _offer_card3]
	if index < slots.size() and slots[index] != null:
		slots[index].grab_focus()
	_apply_footer_state()


func _wire_shop_focus() -> void:
	var slots: Array[Control] = [_relic_card, _reward_card, _offer_card3]
	var vis: Array[Control] = []
	for c in slots:
		if c.visible:
			vis.append(c)
	for i in vis.size():
		var c: Control = vis[i]
		c.focus_neighbor_left = NodePath("") if i <= 0 else c.get_path_to(vis[i - 1])
		c.focus_neighbor_right = NodePath("") if i >= vis.size() - 1 else c.get_path_to(vis[i + 1])
	if vis.is_empty():
		return
	var primary: Button = _footer.primary_button()
	var secondary: Button = _footer.secondary_button()
	if primary == null:
		return
	for c in vis:
		c.focus_neighbor_bottom = c.get_path_to(primary)
	primary.focus_neighbor_top = primary.get_path_to(vis[0])
	if secondary != null and secondary.visible:
		secondary.focus_neighbor_top = secondary.get_path_to(vis[0])
		primary.focus_neighbor_left = primary.get_path_to(secondary)
		secondary.focus_neighbor_right = secondary.get_path_to(primary)
	else:
		primary.focus_neighbor_left = NodePath("")
	var initial: int = clampi(_selected_offer_index, 0, vis.size() - 1)
	vis[initial].grab_focus()


func _on_take_offer(_payload: Dictionary) -> void:
	_emit_purchase_if_ready()


func _on_skip_offer(_payload: Dictionary) -> void:
	if _purchase_committing:
		return
	skip_requested.emit()


func _emit_purchase_if_ready() -> void:
	if _purchase_committing or _offers.is_empty() or _selected_offer_index < 0:
		return
	var selected_cost := _selected_offer_cost()
	if selected_cost > RunState.budget:
		if AudioManager.has_event("ui.error"):
			AudioManager.play_event("ui.error", {"volume_db": -7.0})
		return
	var selected: UpgradeData = consume_selected_offer()
	if selected == null:
		return
	_purchase_committing = true
	_apply_footer_state()
	_play_offer_confirm_audio(selected)
	purchase_requested.emit(selected.resource_path, selected_cost)


func _play_offer_preview_audio(index: int) -> void:
	if index < 0 or index >= _offers.size():
		return
	if index == _last_preview_sound_index:
		return
	_last_preview_sound_index = index
	if AudioManager.has_event(_SHOP_SELECT_EVENT_ID):
		AudioManager.play_event(_SHOP_SELECT_EVENT_ID, {"volume_db": -10.0})


func _play_offer_confirm_audio(offer: UpgradeData) -> void:
	if offer == null:
		return
	if AudioManager.has_event("shop.upgrade.choose"):
		AudioManager.play_event("shop.upgrade.choose", {"volume_db": -10.0})
