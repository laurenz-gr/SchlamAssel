extends Resource
class_name AsselData

@export var assel_name: String = ""
## Präfix der PNGs unter `res://assets/assels/` (z. B. moosblitz → moosblitz_idle.png).
@export var sprite_id: String = ""
@export var species_style: String = ""
@export var base_speed: float = 5.0
@export var acceleration: float = 4.0
@export var stamina: float = 5.0
@export var cornering: float = 4.0
@export var moisture_affinity: float = 0.5
@export var surface_affinity_moss: float = 0.5
@export var surface_affinity_bark: float = 0.5
@export var surface_affinity_gravel: float = 0.5
@export var weight: float = 1.0
@export var rarity: int = 1
@export var traits: Array[TraitData] = []
@export var portrait_color: Color = Color.SLATE_GRAY
@export var description: String = ""


func localized_name() -> String:
	return tr(assel_name)


func localized_species_style() -> String:
	return tr(species_style)


func localized_description() -> String:
	return tr(description)


func resolve_sprite_id() -> String:
	if not sprite_id.strip_edges().is_empty():
		return sprite_id.strip_edges()
	var s := assel_name.to_lower()
	s = s.replace("-", "_").replace(" ", "_")
	s = s.replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss")
	return s
