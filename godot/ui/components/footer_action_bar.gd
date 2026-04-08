extends PanelContainer
class_name UiFooterActionBar

signal primary_pressed(payload: Dictionary)
signal secondary_pressed(payload: Dictionary)

@onready var _primary: Button = $Margin/Layout/PrimaryButton
@onready var _secondary: Button = $Margin/Layout/SecondaryButton


func primary_button() -> Button:
	return _primary


func secondary_button() -> Button:
	return _secondary


func _ready() -> void:
	_primary.button_down.connect(_on_primary_down)
	_secondary.button_down.connect(_on_secondary_down)
	_primary.pressed.connect(func(): primary_pressed.emit({"action": "primary"}))
	_secondary.pressed.connect(func(): secondary_pressed.emit({"action": "secondary"}))

func _on_primary_down() -> void:
	if _primary.disabled:
		return
	_play_button_press(_primary)


func _on_secondary_down() -> void:
	if _secondary.disabled or not _secondary.visible:
		return
	_play_button_press(_secondary)


func _play_button_press(btn: Button) -> void:
	if UiMotion.reduced_motion():
		return
	UiAnimationPresets.run_preset(UiAnimationPresets.PresetName.BUTTON_PRESS, btn, self)


func present(data: Dictionary) -> void:
	if data.has("primary_key"):
		_primary.text = _translate_with_args(str(data["primary_key"]), data.get("primary_args", []))
	if bool(data.get("secondary_hidden", false)):
		_secondary.visible = false
	else:
		_secondary.visible = true
		if data.has("secondary_key"):
			_secondary.text = _translate_with_args(str(data["secondary_key"]), data.get("secondary_args", []))
	if data.has("primary_disabled"):
		_primary.disabled = bool(data["primary_disabled"])


func _translate_with_args(key: String, args_variant: Variant) -> String:
	var base := tr(key)
	if typeof(args_variant) != TYPE_ARRAY:
		return base
	var args: Array = args_variant as Array
	return base % args if not args.is_empty() else base
