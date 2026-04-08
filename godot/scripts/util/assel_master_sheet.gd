extends RefCounted
class_name AsselMasterSheet

## Layout von `assets/assels/{id}_master_sheet.png` (24×24 Zellen, 4 Spalten × 6 Zeilen).
## Reihenfolge entspricht Aseprite-Tags / Godot-SpriteFrames: idle, run, hit, special, win, lose.

const CELL: int = 24
const COLS: int = 4
const ROW_IDLE: int = 0
const ROW_RUN: int = 1
const ROW_HIT: int = 2
const ROW_SPECIAL: int = 3
const ROW_WIN: int = 4
const ROW_LOSE: int = 5


static func slice(sheet: Texture2D, col: int, row: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = sheet
	t.region = Rect2(col * CELL, row * CELL, CELL, CELL)
	# Godot 4.6: kein filter_nearest auf AtlasTexture; Pixel-Filter über TextureRect/CanvasItem.texture_filter.
	return t


static func row_frame_count(row: int) -> int:
	match row:
		ROW_IDLE, ROW_HIT, ROW_WIN:
			return 3
		ROW_LOSE:
			return 2
		_:
			return COLS
