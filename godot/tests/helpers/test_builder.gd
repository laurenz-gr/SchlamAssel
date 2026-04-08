extends RefCounted

const RUN_STATE_SCRIPT := preload("res://scripts/managers/run_state.gd")

static func run_state_default() -> Node:
	var run_state: Node = RUN_STATE_SCRIPT.new()
	run_state.call("start_new_run")
	return run_state

static func assels_default() -> Array[AsselData]:
	return [
		load("res://data/assels/moosblitz.tres") as AsselData,
		load("res://data/assels/kies_kaethe.tres") as AsselData,
		load("res://data/assels/kork_karl.tres") as AsselData
	]

static func track_moss() -> TrackData:
	return load("res://data/tracks/feuchtes_moosoval.tres") as TrackData
