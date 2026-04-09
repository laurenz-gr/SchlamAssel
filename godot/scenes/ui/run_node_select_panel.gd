extends Control
class_name RunNodeSelectPanel

signal node_confirmed(node_dict: Dictionary)
signal help_requested(title_key: String, body_key: String, screen_pos: Vector2)
signal help_cleared()

@onready var _title: Label = $Margin/VBox/Title
@onready var _hint: Label = $Margin/VBox/Hint
@onready var _list: ItemList = $Margin/VBox/List
@onready var _confirm: Button = $Margin/VBox/Confirm


func _ready() -> void:
	_title.text = tr("UI_RUN_NODE_SELECT_TITLE")
	_hint.text = tr("UI_RUN_NODE_SELECT_HINT")
	_confirm.text = tr("UI_RUN_NODE_CONFIRM")
	_confirm.tooltip_text = ""
	_confirm.pressed.connect(confirm_selection)
	_confirm.mouse_entered.connect(func() -> void:
		_emit_help("UI_RUN_NODE_SELECT_TITLE", "UI_RUN_NODE_SELECT_HINT")
	)
	_confirm.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)
	_list.tooltip_text = ""
	_list.item_selected.connect(_on_select)
	_list.item_activated.connect(_on_activate)
	_list.mouse_entered.connect(func() -> void:
		_emit_help("UI_RUN_NODE_SELECT_TITLE", "UI_RUN_NODE_SELECT_HINT")
	)
	_list.mouse_exited.connect(func() -> void:
		help_cleared.emit()
	)


func _format_node_list_line(risk: String, ntype: String) -> String:
	var mode := _localized_risk(risk)
	if ntype == "race":
		return mode
	return "%s · %s" % [mode, _localized_type(ntype)]


func present(nodes: Array) -> void:
	_list.clear()
	for n_variant in nodes:
		if not (n_variant is Dictionary):
			continue
		var n: Dictionary = n_variant
		var risk := str(n.get("risk", ""))
		var ntype := str(n.get("type", "race"))
		var line := _format_node_list_line(risk, ntype)
		_list.add_item(line)
	_list.deselect_all()
	if _list.item_count > 0:
		_list.select(0)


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


func _node_at(idx: int) -> Dictionary:
	if idx < 0 or idx >= RunState.run_nodes.size():
		return {}
	return RunState.run_nodes[idx]


func _on_select(_idx: int) -> void:
	_emit_help("UI_RUN_NODE_SELECT_TITLE", "UI_RUN_NODE_SELECT_HINT")


func _on_activate(idx: int) -> void:
	_confirm_index(idx)


func confirm_selection() -> void:
	var sel := _list.get_selected_items()
	if sel.is_empty():
		return
	_confirm_index(sel[0])


func _confirm_index(idx: int) -> void:
	var node := _node_at(idx)
	if node.is_empty():
		return
	node_confirmed.emit(node.duplicate(true))


func _emit_help(title_key: String, body_key: String) -> void:
	help_requested.emit(title_key, body_key, get_global_mouse_position())
