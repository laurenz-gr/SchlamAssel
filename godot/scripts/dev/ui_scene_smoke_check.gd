extends SceneTree

const SCENES := [
	"res://scenes/ui/pre_race_panel.tscn",
	"res://scenes/ui/betting_panel.tscn",
	"res://scenes/ui/race_overlay.tscn",
	"res://scenes/ui/result_panel.tscn",
	"res://scenes/ui/shop_panel.tscn"
]


func _initialize() -> void:
	var root := Control.new()
	get_root().add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for scene_path in SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			push_error("UISmoke: failed to load %s" % scene_path)
			quit(1)
			return
		var inst := packed.instantiate()
		if not (inst is Control):
			push_error("UISmoke: not a Control scene %s" % scene_path)
			quit(1)
			return
		root.add_child(inst)
		(inst as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		await process_frame
		inst.queue_free()
		await process_frame
	print("UISmoke: OK")
	quit(0)
