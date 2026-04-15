extends Node
## Zentrale Audio-API:
## - lädt `audio_manifest.json`
## - spielt Events per ID
## - verwaltet Loop-Instanzen (Music/Ambience)

signal manifest_loaded(asset_count: int, source_path: String)
signal audio_event_missing(event_id: String)
signal audio_played(event_id: String, filename: String)

const _CATEGORY_DIR := {
	"music": "res://assets_audio/music",
	"stings": "res://assets_audio/stings",
	"sfx_ui": "res://assets_audio/sfx/ui",
	"sfx_race": "res://assets_audio/sfx/race",
	"sfx_ambience": "res://assets_audio/sfx/ambience"
}

const _CATEGORY_BUS := {
	"music": "Music",
	"stings": "Stings",
	"sfx_ui": "SFX_UI",
	"sfx_race": "SFX_Race",
	"sfx_ambience": "SFX_Ambience"
}

var _rng := RandomNumberGenerator.new()
var _assets_by_id: Dictionary = {}
var _active_loops: Dictionary = {}
var _active_players: Dictionary = {}
var _last_variant_by_id: Dictionary = {}
var _missing_stream_warned: Dictionary = {}
var _manifest_source_path: String = ""
var _music_duck_active: bool = false
var _music_duck_restore_db: float = 0.0
var _music_duck_request_token: int = 0


func _ready() -> void:
	_rng.randomize()
	reload_manifest()


func reload_manifest() -> bool:
	stop_all_playback()
	_assets_by_id.clear()
	_active_loops.clear()
	_active_players.clear()
	_last_variant_by_id.clear()
	_missing_stream_warned.clear()
	_manifest_source_path = ""
	var manifest := _load_manifest_dict()
	if manifest.is_empty():
		push_warning("AudioManager: Kein gültiges Manifest gefunden.")
		return false
	var assets: Array = manifest.get("assets", [])
	for raw in assets:
		if not (raw is Dictionary):
			continue
		var entry := raw as Dictionary
		var event_id := str(entry.get("id", "")).strip_edges()
		if event_id.is_empty():
			continue
		_assets_by_id[event_id] = entry.duplicate(true)
	manifest_loaded.emit(_assets_by_id.size(), _manifest_source_path)
	return true


func has_event(event_id: String) -> bool:
	return _assets_by_id.has(event_id)


func play_event(event_id: String, options: Dictionary = {}) -> AudioStreamPlayer:
	if not _assets_by_id.has(event_id):
		audio_event_missing.emit(event_id)
		push_warning("AudioManager: Unbekannte Event-ID `%s`." % event_id)
		return null
	var entry := _assets_by_id[event_id] as Dictionary
	var is_loop := bool(entry.get("loop", false))
	if is_loop and _active_loops.has(event_id):
		var existing := _active_loops[event_id] as AudioStreamPlayer
		if is_instance_valid(existing):
			var mix_existing := float(entry.get("mix_gain_db", 0.0))
			existing.volume_db = mix_existing + float(options.get("volume_db", 0.0))
			if not existing.playing:
				existing.play()
			return existing
		_active_loops.erase(event_id)
	var selected_filename := _pick_filename(event_id, entry, options)
	var stream := _load_stream(entry, selected_filename)
	if stream == null:
		audio_event_missing.emit(event_id)
		if not _missing_stream_warned.has(event_id):
			_missing_stream_warned[event_id] = true
			push_warning("AudioManager: Datei für `%s` nicht ladbar (%s)." % [event_id, selected_filename])
		return null
	var player := AudioStreamPlayer.new()
	player.stream = _prepare_stream_for_playback(stream, is_loop)
	player.bus = str(options.get("bus", _resolve_bus(entry)))
	var mix_gain_db := float(entry.get("mix_gain_db", 0.0))
	player.volume_db = mix_gain_db + float(options.get("volume_db", 0.0))
	var category := str(entry.get("category", ""))
	var pitch_min := float(options.get("pitch_min", entry.get("pitch_min", 1.0)))
	var pitch_max := float(options.get("pitch_max", entry.get("pitch_max", 1.0)))
	if not is_loop and not options.has("pitch_min") and not options.has("pitch_max") and not entry.has("pitch_min") and not entry.has("pitch_max"):
		match category:
			"sfx_ui":
				pitch_min = 0.97
				pitch_max = 1.03
			"sfx_race":
				pitch_min = 0.995
				pitch_max = 1.005
			"sfx_ambience":
				pitch_min = 0.98
				pitch_max = 1.02
	var volume_jitter_db := float(options.get("volume_jitter_db", entry.get("volume_jitter_db", 0.0)))
	if not is_loop and not options.has("volume_jitter_db") and not entry.has("volume_jitter_db"):
		match category:
			"sfx_ui":
				volume_jitter_db = 0.8
			"sfx_race":
				volume_jitter_db = 0.25
			_:
				volume_jitter_db = 0.0
	if pitch_max < pitch_min:
		var swap := pitch_min
		pitch_min = pitch_max
		pitch_max = swap
	player.pitch_scale = _rng.randf_range(pitch_min, pitch_max)
	if volume_jitter_db > 0.0:
		player.volume_db += _rng.randf_range(-volume_jitter_db, volume_jitter_db)
	add_child(player)
	_register_player(event_id, player, is_loop)
	if is_loop:
		_active_loops[event_id] = player
		player.finished.connect(func() -> void:
			if _active_loops.get(event_id, null) != player:
				return
			if not is_instance_valid(player):
				return
			player.play()
		)
	else:
		player.finished.connect(func() -> void:
			_release_player(player)
		)
	player.play(float(options.get("from_position", 0.0)))
	_maybe_request_music_duck(entry, options, is_loop)
	audio_played.emit(event_id, selected_filename)
	return player


func stop_event(event_id: String) -> void:
	if not _active_loops.has(event_id):
		return
	var p := _active_loops[event_id] as AudioStreamPlayer
	if is_instance_valid(p):
		p.stop()
		p.queue_free()
	_active_loops.erase(event_id)


func stop_events(event_ids: Array[String]) -> void:
	for event_id in event_ids:
		stop_event(event_id)


func stop_all_loops() -> void:
	var ids: Array[String] = []
	for key in _active_loops.keys():
		ids.append(str(key))
	for event_id in ids:
		stop_event(event_id)


func stop_all_playback() -> void:
	var ids: Array[int] = []
	for key in _active_players.keys():
		ids.append(int(key))
	for id in ids:
		var meta: Variant = _active_players.get(id, null)
		if not (meta is Dictionary):
			continue
		var player := (meta as Dictionary).get("player", null) as AudioStreamPlayer
		_release_player(player)


func _exit_tree() -> void:
	stop_all_playback()


func _register_player(event_id: String, player: AudioStreamPlayer, is_loop: bool) -> void:
	if player == null:
		return
	var instance_id := player.get_instance_id()
	_active_players[instance_id] = {
		"player": player,
		"event_id": event_id,
		"is_loop": is_loop,
	}
	player.tree_exiting.connect(func() -> void:
		_forget_player_by_id(instance_id)
	)


func _release_player(player: AudioStreamPlayer) -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.playing:
		player.stop()
	if player.get_parent() != null:
		player.queue_free()
	else:
		_forget_player_by_id(player.get_instance_id())


func _forget_player_by_id(instance_id: int) -> void:
	if not _active_players.has(instance_id):
		return
	var meta := _active_players[instance_id] as Dictionary
	var event_id := str(meta.get("event_id", ""))
	var was_loop := bool(meta.get("is_loop", false))
	if was_loop and _active_loops.get(event_id, null) == meta.get("player", null):
		_active_loops.erase(event_id)
	_active_players.erase(instance_id)


func _pick_filename(event_id: String, entry: Dictionary, options: Dictionary) -> String:
	var forced := str(options.get("force_filename", "")).strip_edges()
	if not forced.is_empty():
		_last_variant_by_id[event_id] = forced
		return forced
	var candidates := _list_candidate_filenames(entry)
	if candidates.is_empty():
		return ""
	var existing: Array[String] = []
	for cand_name in candidates:
		var path := _resolve_audio_path(entry, cand_name)
		if not path.is_empty() and ResourceLoader.exists(path):
			existing.append(cand_name)
	if not existing.is_empty():
		candidates = existing
	if candidates.size() == 1:
		_last_variant_by_id[event_id] = candidates[0]
		return candidates[0]
	var previous := str(_last_variant_by_id.get(event_id, ""))
	var choice := candidates[_rng.randi_range(0, candidates.size() - 1)]
	if candidates.size() > 1 and choice == previous:
		choice = candidates[(candidates.find(choice) + 1) % candidates.size()]
	_last_variant_by_id[event_id] = choice
	return choice


func _list_candidate_filenames(entry: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var base_name := str(entry.get("filename", "")).strip_edges()
	if not base_name.is_empty():
		out.append(base_name)
	var vars_raw: Array = entry.get("variations", [])
	for v in vars_raw:
		var s := str(v).strip_edges()
		if not s.is_empty():
			out.append(s)
	return out


func _resolve_bus(entry: Dictionary) -> String:
	var category := str(entry.get("category", ""))
	return str(_CATEGORY_BUS.get(category, "Master"))


func _load_stream(entry: Dictionary, filename: String) -> AudioStream:
	if filename.is_empty():
		return null
	var path := _resolve_audio_path(entry, filename)
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		return null
	var res := load(path)
	return res as AudioStream


func _prepare_stream_for_playback(stream: AudioStream, is_loop: bool) -> AudioStream:
	if stream == null or not is_loop:
		return stream
	# Defensive: Stream-Importe können Looping verlieren; erzwingt Loop für Dauerschleifen.
	if stream is AudioStreamWAV:
		var wav := (stream as AudioStreamWAV).duplicate(true) as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		return wav
	if stream is AudioStreamMP3:
		var mp3 := (stream as AudioStreamMP3).duplicate(true) as AudioStreamMP3
		mp3.loop = true
		return mp3
	return stream


func _resolve_audio_path(entry: Dictionary, filename: String) -> String:
	var category := str(entry.get("category", "")).strip_edges()
	var base := str(_CATEGORY_DIR.get(category, "")).strip_edges()
	if base.is_empty():
		return ""
	return "%s/%s" % [base, filename]


func _load_manifest_dict() -> Dictionary:
	for p in _manifest_candidates():
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var text := f.get_as_text()
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			_manifest_source_path = p
			return parsed as Dictionary
	return {}


func _maybe_request_music_duck(entry: Dictionary, options: Dictionary, is_loop: bool) -> void:
	if is_loop:
		return
	var duck_db := float(options.get("duck_music_db", entry.get("duck_music_db", 0.0)))
	var duck_ms := int(options.get("duck_ms", entry.get("duck_ms", 0)))
	if duck_ms <= 0 and str(entry.get("category", "")) == "stings":
		duck_ms = 650
	if is_zero_approx(duck_db) and str(entry.get("category", "")) == "stings":
		duck_db = -4.0
	if duck_db >= 0.0 or duck_ms <= 0:
		return
	_request_music_duck(duck_db, duck_ms)


func _request_music_duck(depth_db: float, hold_ms: int) -> void:
	var music_bus_idx := AudioServer.get_bus_index("Music")
	if music_bus_idx < 0:
		return
	if not _music_duck_active:
		_music_duck_restore_db = AudioServer.get_bus_volume_db(music_bus_idx)
		_music_duck_active = true
	var target_db := _music_duck_restore_db + depth_db
	if target_db < AudioServer.get_bus_volume_db(music_bus_idx):
		AudioServer.set_bus_volume_db(music_bus_idx, target_db)
	_music_duck_request_token += 1
	var token := _music_duck_request_token
	var wait_s := maxi(0.05, float(hold_ms) / 1000.0)
	var timer := get_tree().create_timer(wait_s)
	timer.timeout.connect(func() -> void:
		if token != _music_duck_request_token:
			return
		AudioServer.set_bus_volume_db(music_bus_idx, _music_duck_restore_db)
		_music_duck_active = false
	)


func _manifest_candidates() -> Array[String]:
	var paths: Array[String] = []
	# Lokale Kopie im Godot-Projekt (optional).
	paths.append("res://data/audio_manifest.json")
	# Standard-Layout: Manifest liegt im Repo-Root unter data/ (wie GameState-Meta-Manifeste).
	paths.append("res://../data/audio_manifest.json")
	var project_root := ProjectSettings.globalize_path("res://")
	var repo_root := project_root.path_join("..").simplify_path()
	paths.append(repo_root.path_join("data/audio_manifest.json"))
	return paths
