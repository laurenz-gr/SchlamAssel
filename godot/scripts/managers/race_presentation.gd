extends Node
## Bindet `data/race_vfx_manifest.json` (und optional race_audio_manifest) an Audio/Vfx im GuiManager-Rennfluss.

const _VFX_MANIFEST_PATH := "res://../data/race_vfx_manifest.json"
const _VFX_FALLBACK := "res://data/race_vfx_manifest.json"

var _vfx_by_kind: Dictionary = {}
var _loops_started: bool = false
var _mid_event_audio_global_cooldown_until_ms: int = 0
var _mid_event_audio_by_kind_until_ms: Dictionary = {}


func _ready() -> void:
	_reload_vfx_manifest()


func _reload_vfx_manifest() -> void:
	var d := _load_json(_VFX_MANIFEST_PATH)
	if d.is_empty():
		d = _load_json(_VFX_FALLBACK)
	_vfx_by_kind.clear()
	var raw: Variant = d.get("by_event_kind", {})
	if raw is Dictionary:
		for k in (raw as Dictionary).keys():
			_vfx_by_kind[str(k)] = (raw as Dictionary)[k]


func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		f = FileAccess.open(path.replace("res://../data/", "res://data/"), FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary


func stop_race_ambience() -> void:
	for loop_id: String in ["race.crowd.loop", "race.scuttle.loop"]:
		AudioManager.stop_event(loop_id)
	_loops_started = false


func start_race_ambience_loops() -> void:
	if _loops_started:
		return
	_loops_started = true
	if AudioManager.has_event("race.crowd.loop"):
		AudioManager.play_event("race.crowd.loop", {"volume_db": -9.0})
	if AudioManager.has_event("race.scuttle.loop"):
		AudioManager.play_event("race.scuttle.loop", {"volume_db": -11.0})
	if AudioManager.has_event("race.assel.idle"):
		AudioManager.play_event("race.assel.idle", {"volume_db": -14.0})


func play_countdown_tick() -> void:
	AudioManager.play_event("race.countdown.tick", {"volume_db": -3.0})


func play_go_and_start_ambience(race_canvas: CanvasItem) -> void:
	if AudioManager.has_event("race.go.click"):
		AudioManager.play_event("race.go.click", {"volume_db": -1.0})
	else:
		AudioManager.play_event("race.start", {"volume_db": -1.0})
	start_race_ambience_loops()
	if is_instance_valid(race_canvas):
		VfxManager.spawn_event("vfx.transitions.race_intro_wipe", race_canvas, {"size_px": 30.0, "duration": 0.25})


## Nur SFX (ohne Vfx), z. B. für den klassischen main.gd-Rennpfad mit eigenem Overlay.
func play_mid_race_event_sfx(kind: String) -> void:
	_play_mid_event_audio(kind)


func on_mid_event(kind: String, race_canvas: CanvasItem) -> void:
	_play_mid_event_audio(kind)
	var spec: Variant = _vfx_by_kind.get(kind, null)
	if spec is Dictionary:
		var vid := str((spec as Dictionary).get("vfx_id", ""))
		var dur := float((spec as Dictionary).get("duration_s", 0.35))
		if not vid.is_empty() and VfxManager.has_event(vid):
			VfxManager.spawn_event(
				vid,
				race_canvas,
				{"duration": dur, "size_px": 26.0}
			)
			return
	_spawn_mid_event_vfx_fallback(kind, race_canvas)


func _play_mid_event_audio(kind: String) -> void:
	var now := Time.get_ticks_msec()
	if now < _mid_event_audio_global_cooldown_until_ms:
		return
	var by_kind_until := int(_mid_event_audio_by_kind_until_ms.get(kind, 0))
	if now < by_kind_until:
		return
	_mid_event_audio_global_cooldown_until_ms = now + 420
	_mid_event_audio_by_kind_until_ms[kind] = now + 900
	match kind:
		"drop":
			AudioManager.play_event("race.moisture.splash", {"volume_db": -7.0})
		"heat":
			if AudioManager.has_event("race.assel.stress"):
				AudioManager.play_event("race.assel.stress", {"volume_db": -8.0})
		"gravel":
			AudioManager.play_event("race.assel.collision", {"volume_db": -7.0})
		"food":
			AudioManager.play_event("race.crumb.pickup", {"volume_db": -8.0})
		"pack":
			AudioManager.play_event("race.assel.stumble", {"volume_db": -8.0})
		"draft":
			AudioManager.play_event("race.crowd.cheer.small", {"volume_db": -10.0})
		_:
			pass


func _spawn_mid_event_vfx_fallback(kind: String, race_canvas: CanvasItem) -> void:
	if not is_instance_valid(race_canvas):
		return
	match kind:
		"drop":
			VfxManager.spawn_event("vfx.race.wet_splash", race_canvas, {"size_px": 22.0})
		"heat":
			VfxManager.spawn_event("vfx.weather.lamp_heat_shimmer", race_canvas, {"size_px": 40.0, "duration": 0.45})
		"gravel":
			VfxManager.spawn_event("vfx.race.dust_gravel_kick", race_canvas, {"size_px": 24.0})
		"food":
			VfxManager.spawn_event("vfx.race.trait_proc_pop", race_canvas, {"size_px": 22.0})
		"pack":
			VfxManager.spawn_event("vfx.race.stumble_wobble_star", race_canvas, {"size_px": 24.0})
		"draft":
			VfxManager.spawn_event("vfx.race.speed_trail", race_canvas, {"size_px": 28.0, "duration": 0.2})
		_:
			pass


func on_finish_line() -> void:
	stop_race_ambience()
	if AudioManager.has_event("race.finish.line"):
		AudioManager.play_event("race.finish.line", {"volume_db": -2.0})


func on_rank_change(previous_rank: int, new_rank: int) -> void:
	if previous_rank < 1 or new_rank < 1:
		return
	if new_rank == 1 and previous_rank > 1 and AudioManager.has_event("race.lead.change"):
		AudioManager.play_event("race.lead.change", {"volume_db": -3.0})
	elif _is_notable_rank_change(previous_rank, new_rank) and new_rank < previous_rank and AudioManager.has_event("race.overtake.swish"):
		AudioManager.play_event("race.overtake.swish", {"volume_db": -4.0})


func is_notable_rank_change(previous_rank: int, new_rank: int) -> bool:
	return _is_notable_rank_change(previous_rank, new_rank)


func _is_notable_rank_change(previous_rank: int, new_rank: int) -> bool:
	if previous_rank < 1 or new_rank < 1 or previous_rank == new_rank:
		return false
	if new_rank == 1 or previous_rank == 1:
		return true
	if (previous_rank > 3 and new_rank <= 3) or (previous_rank <= 3 and new_rank > 3):
		return true
	return abs(previous_rank - new_rank) >= 2


func on_result_sting(player_won: bool) -> void:
	if player_won:
		if AudioManager.has_event("race.sting.win"):
			AudioManager.play_event("race.sting.win", {"volume_db": -2.0})
	else:
		if AudioManager.has_event("race.sting.lose"):
			AudioManager.play_event("race.sting.lose", {"volume_db": -2.0})
