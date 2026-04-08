extends Control
class_name RaceOfferSelectPanel

signal race_offer_confirmed(offer_dict: Dictionary)
signal help_requested(title_key: String, body_key: String, screen_pos: Vector2)
signal help_cleared()

var _presented: Array = []
var _confirm_gate_revision: int = 0
var _confirm_gate_open: bool = false

@onready var _title: Label = $Margin/VBox/Title
@onready var _hint: Label = $Margin/VBox/Hint
@onready var _selected_preview: RichTextLabel = $Margin/VBox/SelectedPreview
@onready var _list: ItemList = $Margin/VBox/List
@onready var _confirm: Button = $Margin/VBox/Confirm


func _ready() -> void:
	_title.text = tr("UI_RACE_OFFER_SELECT_TITLE")
	_hint.text = tr("UI_RACE_OFFER_SELECT_HINT")
	_confirm.text = tr("UI_RACE_OFFER_CONFIRM")
	_confirm.tooltip_text = tr("TOOLTIP_RACE_OFFER_CONFIRM")
	_confirm.pressed.connect(confirm_selection)
	_list.tooltip_text = tr("TOOLTIP_RACE_OFFER_LIST")
	_list.item_selected.connect(_on_select)
	_list.item_activated.connect(_on_activate)
	_selected_preview.text = tr("UI_RACE_OFFER_SELECT_HINT")


func _format_offer_line(n: Dictionary) -> String:
	var path := str(n.get("track_path", ""))
	var tname := ""
	if path != "" and ResourceLoader.exists(path):
		var tres: Resource = load(path)
		if tres is TrackData:
			tname = (tres as TrackData).localized_name()
	if tname.is_empty():
		tname = "—"
	var risk := str(n.get("risk", ""))
	var ntype := str(n.get("type", "race"))
	return tr("UI_RACE_OFFER_LINE") % [tname, _localized_risk(risk), _localized_type(ntype)]


func present(offers: Array) -> void:
	_confirm_gate_revision += 1
	_confirm_gate_open = false
	_confirm.disabled = true
	_presented.clear()
	_list.clear()
	for n_variant in offers:
		if not (n_variant is Dictionary):
			continue
		var n: Dictionary = n_variant
		_presented.append(n.duplicate(true))
	var i := 0
	for n_variant in _presented:
		var n: Dictionary = n_variant
		var line := _format_offer_line(n)
		_list.add_item(line)
		var purse := str(n.get("reward_hint", "")).strip_edges()
		if not purse.is_empty():
			_list.set_item_tooltip(i, purse)
		i += 1
	_list.deselect_all()
	if _list.item_count > 0:
		_list.select(0)
		_on_select(0)
	call_deferred("_arm_initial_focus_and_confirm_gate", _confirm_gate_revision)


func _arm_initial_focus_and_confirm_gate(revision: int) -> void:
	if revision != _confirm_gate_revision or not is_inside_tree():
		return
	_list.grab_focus()
	await get_tree().create_timer(0.16).timeout
	if revision != _confirm_gate_revision or not is_inside_tree():
		return
	_confirm_gate_open = true
	_confirm.disabled = false


func _localized_risk(risk: String) -> String:
	match risk:
		"safe":
			return tr("UI_NODE_RISK_SAFE")
		"risky":
			return tr("UI_NODE_RISK_RISKY")
		_:
			return tr("UI_NODE_RISK_BALANCED")


func _localized_type(t: String) -> String:
	match t:
		"boss":
			return tr("UI_NODE_TYPE_BOSS")
		"elite":
			return tr("UI_NODE_TYPE_ELITE")
		"event":
			return tr("UI_NODE_TYPE_EVENT")
		_:
			return tr("UI_NODE_TYPE_RACE")


func _offer_at(idx: int) -> Dictionary:
	if idx < 0 or idx >= _presented.size():
		return {}
	return _presented[idx] as Dictionary


func _on_select(_idx: int) -> void:
	var offer := _offer_at(_idx)
	if offer.is_empty():
		_selected_preview.text = tr("UI_RACE_OFFER_SELECT_HINT")
		return
	_selected_preview.text = _format_offer_preview(offer)


func _on_activate(idx: int) -> void:
	if not _confirm_gate_open:
		return
	_confirm_index(idx)


func confirm_selection() -> void:
	if not _confirm_gate_open:
		return
	var sel := _list.get_selected_items()
	if sel.is_empty():
		return
	_confirm_index(sel[0])


func _confirm_index(idx: int) -> void:
	var offer := _offer_at(idx)
	if offer.is_empty():
		return
	race_offer_confirmed.emit(offer.duplicate(true))


func _format_offer_preview(offer: Dictionary) -> String:
	var path := str(offer.get("track_path", ""))
	var tname := "—"
	if not path.is_empty() and ResourceLoader.exists(path):
		var tres := load(path)
		if tres is TrackData:
			tname = (tres as TrackData).localized_name()
	var risk := _localized_risk(str(offer.get("risk", "balanced")))
	var ntype := _localized_type(str(offer.get("type", "race")))
	var reward_hint := str(offer.get("reward_hint", "")).strip_edges()
	var details := "[b]%s[/b]\n%s · %s" % [tname, risk, ntype]
	if not reward_hint.is_empty():
		details += "\n%s" % reward_hint
	return details
