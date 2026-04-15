extends RefCounted
class_name GameAssetPaths

## Zentrale Pfade zu generierten Pixel-Assets (`assets/` am Projektroot, Symlink unter `godot/assets`).


static func assel_texture_path(sprite_id: String, frame: String) -> String:
	var sid := sprite_id.strip_edges()
	return "res://assets/assels/%s_%s.png" % [sid, frame]


static func assel_master_sheet_path(sprite_id: String) -> String:
	return "res://assets/assels/%s_master_sheet.png" % sprite_id.strip_edges()


static func ui_texture_path(filename: String) -> String:
	return "res://assets/ui/%s" % filename


static func trait_texture_path(trait_key: String) -> String:
	return "res://assets/traits/%s.png" % trait_key.strip_edges()


## Seitenansicht-Rennbahn: Kulisse + Kachel pro `TrackData.surface_type`.
const _TRACK_TILE_BY_SURFACE: Dictionary = {
	TrackData.SurfaceType.MOSS: "moss_oval_tile.png",
	TrackData.SurfaceType.BARK: "cork_spiral_tile.png",
	TrackData.SurfaceType.GRAVEL: "gravel_channel_tile.png",
	TrackData.SurfaceType.CARDBOARD: "cardboard_sprint_tile.png",
	TrackData.SurfaceType.LAMP_ARENA: "lamp_track_tile.png",
}


static func track_tile_path(surface: TrackData.SurfaceType) -> String:
	var fn: String = str(_TRACK_TILE_BY_SURFACE.get(surface, "moss_oval_tile.png"))
	return "res://assets/tracks/%s" % fn


static func race_backdrop_path() -> String:
	return "res://assets/backgrounds/terrarium_race_backdrop.png"


## Kurzes Event-Overlay im Race-Viewport (`race_scene.gd`), unabhängig vom VfxManager.
const _RACE_EVENT_OVERLAY: Dictionary = {
	"drop": "res://assets/race/event_water.png",
	"heat": "res://assets/race/event_lamp_beam.png",
	"gravel": "res://assets/race/event_gravel.png",
	"food": "res://assets/race/event_crumbs.png",
	"pack": "res://assets/race/event_bird_shadow.png",
	"draft": "res://assets/effects/speed_boost.png",
}


static func race_event_overlay_path(kind: String) -> String:
	var k := kind.strip_edges()
	return str(_RACE_EVENT_OVERLAY.get(k, ""))


static func load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D
