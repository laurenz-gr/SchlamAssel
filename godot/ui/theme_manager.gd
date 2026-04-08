extends Node
class_name ThemeManager

const MAIN_THEME := preload("res://ui/theme/main_theme.tres")
const FONT_ROLES := preload("res://ui/theme/font_roles.tres")

signal language_changed(locale: String)
signal theme_changed(theme_id: String)


func apply_theme(root: Control) -> void:
	var t: Theme = MAIN_THEME
	if FONT_ROLES is UiFontRoles:
		var roles: UiFontRoles = FONT_ROLES
		if roles.font_ui != null:
			t = MAIN_THEME.duplicate()
			roles.apply_default_font_to_theme(t)
	root.theme = t
	theme_changed.emit("main")

func set_locale(locale: String) -> void:
	TranslationServer.set_locale(locale)
	language_changed.emit(locale)
