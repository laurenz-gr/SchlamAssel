extends Resource
class_name TraitData

## Ein Trait mit lesbaren Modifikatoren; spezielle Logik über trait_key in Simulator/Odds.

@export var trait_key: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var rarity: int = 1
@export var placeholder_color: Color = Color.WHITE

## Modifikatoren (additiv auf interne Scores, außer wo anders vermerkt)
@export var moisture_score_bonus: float = 0.0
@export var moss_affinity_bonus: float = 0.0
@export var bark_affinity_bonus: float = 0.0
@export var gravel_affinity_bonus: float = 0.0
@export var cornering_bonus: float = 0.0
@export var hazard_resist: float = 0.0
@export var heat_penalty_mult: float = 0.0
@export var narrow_track_bonus: float = 0.0
@export var pack_proximity_bonus: float = 0.0
@export var food_event_bonus: float = 0.0


func localized_display_name() -> String:
	return tr(display_name)


func localized_description() -> String:
	return tr(description)
