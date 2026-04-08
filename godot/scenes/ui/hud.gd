extends Control
## Obere Leiste: Budget, Rennen, Strecke, kurze Event-Zeile.

@onready var _budget: Label = $Bar/Budget
@onready var _race: Label = $Bar/RaceInfo
@onready var _track: Label = $Bar/TrackInfo
@onready var _risk: Label = $Bar/RiskInfo
@onready var _climate: Label = $ClimateTimeline
@onready var _announce: Label = $Announce

var _race_index: int = 1
var _race_total: int = 1
var _special_phase_idx: int = 0
var _special_phase_total: int = 0


func set_budget(v: int) -> void:
	_budget.text = tr("HUD_BUDGET") % v


func set_race_info(index_human: int, total: int) -> void:
	_race_index = index_human
	_race_total = total
	_refresh_race_info()


func set_track_info(t: TrackData) -> void:
	if t:
		_track.text = tr("HUD_TRACK_INFO") % t.localized_name()
	else:
		_track.text = tr("HUD_TRACK_INFO_EMPTY")


func flash_announcement(text: String) -> void:
	_announce.text = text


func set_risk_level(level: String) -> void:
	_risk.text = tr("HUD_RISK_FORMAT") % level


func set_climate_timeline(streak_type: String, remaining: int) -> void:
	var w := _climate_word(streak_type)
	var n: int = RunState.RACES_PER_RUN
	var filled := clampi(remaining, 0, n)
	var bar := ""
	for i in n:
		bar += "█" if i < filled else "░"
	_climate.text = tr("HUD_CLIMATE_TIMELINE") % [w, bar, filled, n]


func _climate_word(st: String) -> String:
	match st:
		"wet":
			return tr("HUD_CLIMATE_WET")
		"dry":
			return tr("HUD_CLIMATE_DRY")
		_:
			return tr("HUD_CLIMATE_MIXED")


func set_special_phase(phase_idx: int, phase_total: int, active: bool = true) -> void:
	if active:
		_special_phase_idx = maxi(1, phase_idx)
		_special_phase_total = maxi(1, phase_total)
	else:
		_special_phase_idx = 0
		_special_phase_total = 0
	_refresh_race_info()


func _refresh_race_info() -> void:
	_race.text = tr("HUD_RACE_INFO") % [_race_index, _race_total]
	if _special_phase_idx > 0:
		_race.text += " | " + (tr("UI_SPECIAL_RULE_PHASE") % [_special_phase_idx, _special_phase_total])
