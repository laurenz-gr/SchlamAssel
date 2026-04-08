extends Control

# Legacy entry point kept for backwards compatibility.
# Redirects immediately to the new modular UI stack.
func _ready() -> void:
	get_tree().change_scene_to_file("res://ui/gui_manager.tscn")
