extends Control
class_name UiMetaScreen

signal close_requested
signal unlock_purchased(unlock_name: String)

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _stat: Control = $SafeArea/Layout/ProgressRows/StatRow
@onready var _tw_stat: Control = $SafeArea/Layout/ProgressRows/TwRow
@onready var _unlock_history: Control = $SafeArea/Layout/UnlockHistory
@onready var _challenge_panel: VBoxContainer = $SafeArea/Layout/ChallengePanel
@onready var _challenge_title: Label = $SafeArea/Layout/ChallengePanel/ChallengeTitle
@onready var _challenge_hint: Label = $SafeArea/Layout/ChallengePanel/ChallengeHint
@onready var _challenge_rows: VBoxContainer = $SafeArea/Layout/ChallengePanel/ChallengeRows
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/FooterActionBar
@onready var _shop_title: Label = $SafeArea/Layout/UnlockShop/Margin/Layout/Title
@onready var _shop_hint: Label = $SafeArea/Layout/UnlockShop/Margin/Layout/Hint
@onready var _unlock_scroll: ScrollContainer = $SafeArea/Layout/UnlockShop/Margin/Layout/ScrollContainer
@onready var _unlock_rows: VBoxContainer = $SafeArea/Layout/UnlockShop/Margin/Layout/ScrollContainer/UnlockRows
@onready var _row_template: PanelContainer = $SafeArea/Layout/UnlockShop/Margin/Layout/ScrollContainer/UnlockRows/RowTemplate
@onready var _footer_row: Control = $SafeArea/Layout/Footer

var _feedback_tween: Tween
var _entry_tween: Tween


func _ready() -> void:
	_footer.present({"primary_key": "UI_ACTION_BACK", "secondary_hidden": true, "primary_disabled": false})
	_footer.primary_pressed.connect(func(_payload: Dictionary): close_requested.emit())
	_row_template.visible = false
	present_from_state()


func present_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_shop_title.text = tr("UI_META_PROGRESSION_TITLE")
	_shop_hint.text = tr("UI_META_PROGRESSION_HINT")
	_challenge_title.text = tr("UI_META_CHALLENGES_TITLE")
	_challenge_hint.text = tr("UI_META_CHALLENGES_HINT")
	_header.call("present", {
		"title_key": "UI_SCREEN_META_TITLE",
		"budget": RunState.budget,
		"race_index": maxi(1, RunState.current_race_index + 1),
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	_stat.call("present", {"title": GameState.localized_meta_summary()})
	_tw_stat.call("present", {"title": tr("UI_META_TW_BALANCE") % GameState.get_tw_balance()})
	var hist_limit := 8 if GameState.has_meta_unlock("unlock.comfort_event_log_plus") else 3
	var hist := "%s\n%s" % [
		GameState.localized_unlock_summary(),
		GameState.localized_recent_history(hist_limit),
	]
	if GameState.has_meta_unlock("auto.meta_codex_unlock"):
		hist = "%s\n\n%s" % [hist, GameState.localized_meta_codex_stub()]
	_unlock_history.call("present", {"title": hist})
	_rebuild_challenge_toggles()
	_rebuild_unlock_rows()


## Nach Screen-Transition (UiTransitionManager.transition_finished → meta).
func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	items.append(_stat as CanvasItem)
	items.append(_tw_stat as CanvasItem)
	items.append(_unlock_history as CanvasItem)
	if _challenge_panel.visible:
		items.append(_challenge_panel as CanvasItem)
	items.append(_shop_title as CanvasItem)
	items.append(_shop_hint as CanvasItem)
	var row_items: Array[CanvasItem] = []
	for c in _unlock_rows.get_children():
		if c == _row_template:
			continue
		if c is CanvasItem and c.visible:
			row_items.append(c as CanvasItem)
	if row_items.is_empty():
		items.append(_unlock_scroll as CanvasItem)
	elif row_items.size() <= 6:
		for c in row_items:
			items.append(c)
	else:
		items.append(_unlock_scroll as CanvasItem)
	items.append(_footer_row as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _rebuild_unlock_rows() -> void:
	for c in _unlock_rows.get_children():
		if c == _row_template:
			continue
		c.queue_free()
	var rows := GameState.get_meta_progression_rows()
	for row_data in rows:
		var card := _row_template.duplicate() as PanelContainer
		card.visible = true
		_apply_row_data(card, row_data)
		_unlock_rows.add_child(card)


func _apply_row_data(card: PanelContainer, row: Dictionary) -> void:
	var unlock_id := str(row.get("id", ""))
	var entry: Dictionary = row.get("entry", {})
	var owned := bool(row.get("owned", false))
	var condition_met := bool(row.get("condition_met", false))
	var cost := int(row.get("cost_tw", 0))
	var can_purchase := bool(row.get("can_purchase", false))
	var effect := str(entry.get("gameplay_effect", ""))
	var cond_raw := str(entry.get("unlock_condition", ""))

	var name_label := card.get_node("Margin/Layout/Name") as Label
	var badge_label := card.get_node("Margin/Layout/Badge") as Label
	var details_label := card.get_node("Margin/Layout/Details") as RichTextLabel
	var status_label := card.get_node("Margin/Layout/Actions/Status") as Label
	var buy_button := _get_buy_button(card)

	name_label.text = str(entry.get("name", unlock_id))
	details_label.text = tr("UI_META_OPTION_DETAILS") % [effect, cost]
	var pool_hint := GameState.meta_unlock_pool_preview_hint(unlock_id)
	if not pool_hint.is_empty():
		details_label.text += "\n[i]%s[/i]" % pool_hint

	if owned:
		badge_label.visible = true
		badge_label.text = tr("UI_META_BADGE_UNLOCKED")
		badge_label.scale = Vector2.ONE
		badge_label.modulate = Color(1, 1, 1, 1)
		buy_button.text = tr("UI_META_PURCHASED")
		buy_button.disabled = true
		status_label.text = ""
		card.modulate = Color(0.92, 0.95, 0.92, 1.0)
		return

	if not condition_met:
		badge_label.visible = true
		badge_label.text = tr("UI_META_BADGE_LOCKED")
		badge_label.scale = Vector2.ONE
		badge_label.modulate = Color(1, 1, 1, 1)
		buy_button.text = tr("UI_META_PURCHASE")
		buy_button.disabled = true
		status_label.text = tr("UI_META_ROW_LOCKED_STATUS") % GameState.localized_meta_unlock_condition(cond_raw)
		card.modulate = Color(0.72, 0.74, 0.78, 1.0)
		return

	badge_label.visible = true
	badge_label.text = tr("UI_META_BADGE_NEW")
	badge_label.scale = Vector2.ONE
	badge_label.modulate = Color(1, 1, 1, 1)
	buy_button.text = tr("UI_META_PURCHASE")
	card.modulate = Color.WHITE
	if can_purchase:
		status_label.text = ""
		buy_button.disabled = false
	else:
		status_label.text = tr("UI_META_OPTION_NOT_AFFORDABLE") % [cost - GameState.get_tw_balance()]
		buy_button.disabled = true

	buy_button.pressed.connect(_on_buy_row_pressed.bind(card, unlock_id))


func _get_buy_button(card: PanelContainer) -> Button:
	return card.get_node("Margin/Layout/Actions/BuyButton") as Button


func _on_buy_row_pressed(_card: PanelContainer, unlock_id: String) -> void:
	if unlock_id.is_empty():
		return
	if not GameState.purchase_meta_unlock(unlock_id):
		return
	var label := GameState.localized_meta_unlock_label(unlock_id)
	_stat.call("present", {"title": GameState.localized_meta_summary()})
	_tw_stat.call("present", {"title": tr("UI_META_TW_BALANCE") % GameState.get_tw_balance()})
	_play_purchase_feedback_tw_only()
	_rebuild_challenge_toggles()
	_rebuild_unlock_rows()
	unlock_purchased.emit(label)


func _rebuild_challenge_toggles() -> void:
	for c in _challenge_rows.get_children():
		c.queue_free()
	var ids := GameState.get_purchased_challenge_ids()
	if ids.is_empty():
		_challenge_panel.visible = false
		return
	_challenge_panel.visible = true
	for cid in ids:
		var row := HBoxContainer.new()
		var cb := CheckBox.new()
		cb.text = GameState.localized_meta_unlock_label(cid)
		cb.button_pressed = GameState.is_challenge_active(cid)
		cb.toggled.connect(_on_challenge_toggle.bind(cid))
		row.add_child(cb)
		_challenge_rows.add_child(row)


func _on_challenge_toggle(pressed: bool, challenge_id: String) -> void:
	GameState.set_challenge_active(challenge_id, pressed)
	_stat.call("present", {"title": GameState.localized_meta_summary()})


func _play_purchase_feedback_tw_only() -> void:
	if _feedback_tween != null and _feedback_tween.is_valid():
		_feedback_tween.kill()
	_tw_stat.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_feedback_tween = create_tween()
	_feedback_tween.tween_property(_tw_stat, "modulate", Color(0.88, 1.0, 0.9, 1.0), 0.08)
	_feedback_tween.tween_property(_tw_stat, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.14)
