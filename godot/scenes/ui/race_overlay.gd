extends Control

@onready var _title: Label = $Panel/Margin/VBox/Header/Title
@onready var _position: Label = $Panel/Margin/VBox/Header/Position
@onready var _track_turns: Label = $Panel/Margin/VBox/TrackTurns
@onready var _trigger: Label = $Panel/Margin/VBox/Trigger
@onready var _boss_phase_rule: RichTextLabel = $Panel/Margin/VBox/BossPhaseRule
@onready var _events: RichTextLabel = $Panel/Margin/VBox/Events

var _names: PackedStringArray = PackedStringArray()
var _player_idx: int = 0
var _event_lines: Array[String] = []


func begin_race(names: PackedStringArray, player_idx: int, track_turn_count: int = -1) -> void:
	_names = names
	_player_idx = clampi(player_idx, 0, max(0, names.size() - 1))
	_event_lines.clear()
	clear_boss_phase_rule()
	_title.text = tr("UI_RACE_OVERLAY_TITLE")
	_position.text = tr("UI_RACE_OVERLAY_POSITION") % "-"
	if _track_turns != null:
		if track_turn_count >= 0:
			_track_turns.text = tr("UI_RACE_OVERLAY_TURNS") % track_turn_count
			_track_turns.visible = true
		else:
			_track_turns.visible = false
	_trigger.text = tr("UI_RACE_OVERLAY_TRIGGER") % "-"
	_events.text = ""


func set_player_position(rank_human: int) -> void:
	_position.text = tr("UI_RACE_OVERLAY_POSITION") % str(rank_human)


func set_trigger(kind: String) -> void:
	_trigger.text = tr("UI_RACE_OVERLAY_TRIGGER") % _kind_label(kind)


func add_event_line(text: String) -> void:
	if text.strip_edges().is_empty():
		return
	_event_lines.append("• %s" % text)
	if _event_lines.size() > 4:
		_event_lines = _event_lines.slice(_event_lines.size() - 4, _event_lines.size())
	_events.text = "\n".join(_event_lines)


func show_finish(order: Array[int]) -> void:
	if order.is_empty():
		return
	var rank := order.find(_player_idx) + 1
	var winner_idx := order[0]
	var winner := _names[winner_idx] if winner_idx >= 0 and winner_idx < _names.size() else "-"
	_position.text = tr("UI_RACE_OVERLAY_POSITION") % str(rank)
	_trigger.text = tr("UI_RACE_OVERLAY_WINNER") % winner
	clear_boss_phase_rule()


func set_boss_phase_rule(phase_idx: int, phase_total: int) -> void:
	if phase_idx <= 0 or phase_total <= 0:
		clear_boss_phase_rule()
		return
	var header := tr("UI_RACE_OVERLAY_BOSS_PHASE_HEADER") % [phase_idx, phase_total]
	var rule := _boss_phase_rule_text(phase_idx)
	_boss_phase_rule.text = "[b]%s[/b]\n%s" % [header, rule]
	_boss_phase_rule.visible = true


func clear_boss_phase_rule() -> void:
	if _boss_phase_rule == null:
		return
	_boss_phase_rule.visible = false
	_boss_phase_rule.text = ""


func _boss_phase_rule_text(phase_idx: int) -> String:
	match phase_idx:
		1:
			return tr("UI_BOSS_PHASE_RULE_1")
		2:
			return tr("UI_BOSS_PHASE_RULE_2")
		3:
			return tr("UI_BOSS_PHASE_RULE_3")
		_:
			return ""


func _kind_label(kind: String) -> String:
	match kind:
		"drop":
			return tr("UI_RACE_TRIGGER_DROP")
		"heat":
			return tr("UI_RACE_TRIGGER_HEAT")
		"gravel":
			return tr("UI_RACE_TRIGGER_GRAVEL")
		"food":
			return tr("UI_RACE_TRIGGER_FOOD")
		"pack":
			return tr("UI_RACE_TRIGGER_PACK")
		"draft":
			return tr("UI_RACE_TRIGGER_DRAFT")
		_:
			return kind
