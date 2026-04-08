extends SceneTree


func _initialize() -> void:
	# CACHE_MODE_IGNORE: Hauptszene nicht dauerhaft im globalen Resource-Cache halten.
	var packed_res = ResourceLoader.load(
		"res://scenes/main/main.tscn", "",
		ResourceLoader.CACHE_MODE_IGNORE
	)
	var packed: PackedScene = packed_res as PackedScene
	if packed == null:
		push_error("LoadMainUICheck: main scene failed to load.")
		quit(1)
		return
	var inst := packed.instantiate()
	packed_res = null
	if inst == null:
		push_error("LoadMainUICheck: main scene failed to instantiate.")
		quit(1)
		return
	get_root().add_child(inst)
	await process_frame
	print("LoadMainUICheck: OK")
	get_root().remove_child(inst)
	inst.queue_free()
	await process_frame
	await process_frame
	quit(0)
