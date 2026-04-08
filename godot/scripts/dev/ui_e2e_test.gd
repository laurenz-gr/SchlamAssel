extends SceneTree
## @deprecated Nutze stattdessen die Szene `res://scripts/dev/ui_e2e_runner.tscn` (Autoloads + Main-Flow).
## Grund: `godot -s` parst abhängige Skripte vor Autoloads; Panel-Signale fehlen dann.


func _initialize() -> void:
	push_error(
		"ui_e2e_test.gd ist deprecated. Starte: godot4 --headless --path godot res://scripts/dev/ui_e2e_runner.tscn"
	)
	quit(2)
