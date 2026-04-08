extends Resource
class_name UiFontRoles

## Font A: Titel, Buttons, UI-Labels, Kartenköpfe (Pixel-/pixelnah).
@export var font_ui: Font

## Optional Font B: längere Fließtexte (Tooltips, Lore). Wenn null, font_ui überall.
@export var font_reading: Font

## Optional: nur Display-Größen (Logo-Screen); wenn null → font_ui.
@export var font_display: Font


func resolve_ui_font() -> Font:
	return font_ui


func resolve_reading_font() -> Font:
	return font_reading if font_reading != null else font_ui


func apply_default_font_to_theme(theme: Theme) -> void:
	var f: Font = resolve_ui_font()
	if f != null:
		theme.default_font = f
