extends Resource
class_name TrackData

enum SurfaceType { MOSS, BARK, GRAVEL, CARDBOARD, LAMP_ARENA }

@export var track_name: String = ""
@export var length: float = 100.0
@export var surface_type: SurfaceType = SurfaceType.MOSS
@export var humidity: float = 0.5
@export var temperature: float = 0.5
@export var turn_count: int = 2
@export var hazards: int = 1
@export var event_chance: float = 0.15
@export var visual_theme: String = ""
@export var is_boss_track: bool = false
@export var description: String = ""


func localized_name() -> String:
	return tr(track_name)


func localized_description() -> String:
	return tr(description)
