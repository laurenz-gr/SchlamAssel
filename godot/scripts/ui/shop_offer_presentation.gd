extends RefCounted
class_name ShopOfferPresentation

## Zuordnung Relikt-*.tres-Stammname → vorhandene Pixel-Icons unter `res://assets/ui/`.
const _RELIC_ICON_BY_STEM: Dictionary = {
	"relic_moss": "relic_moss_bush.png",
	"relic_moss_compass": "relic_moss_bush.png",
	"relic_fog": "relic_mist_sprayer.png",
	"relic_book": "relic_lucky_pebble.png",
	"relic_cork": "relic_moss_bush.png",
	"relic_bait_forceps": "relic_lucky_pebble.png",
	"relic_condensation_jar": "relic_mist_sprayer.png",
	"relic_illegal_heat_coil": "relic_mist_sprayer.png",
	"relic_signal_lamp_plus": "relic_lucky_pebble.png",
	"relic_terrarium_map": "relic_moss_bush.png",
}

const _GENERIC_UPGRADE_ICON := "ui_stall_panel.png"

## Vergleichs-Hooks (Übersetzungsschlüssel UI_SHOP_HOOK_*) — Angebot → Effektart.
const _HOOK_KEY_BY_EFFECT: Dictionary = {
	UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS: "UI_SHOP_HOOK_OUTSIDER",
	UpgradeData.EffectKind.MID_RACE_SPRINT: "UI_SHOP_HOOK_EARLY",
	UpgradeData.EffectKind.MOISTURE_FIT_PCT: "UI_SHOP_HOOK_EARLY",
	UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS: "UI_SHOP_HOOK_SAFE",
	UpgradeData.EffectKind.EXTRA_TRAIT_SLOT: "UI_SHOP_HOOK_SAFE",
	UpgradeData.EffectKind.RELIC_FOG_SPRAYER: "UI_SHOP_HOOK_OUTSIDER",
	UpgradeData.EffectKind.RELIC_LUCKY_MOSS: "UI_SHOP_HOOK_SAFE",
	UpgradeData.EffectKind.RELIC_BOOKMAKER_MISTAKE: "UI_SHOP_HOOK_OUTSIDER",
	UpgradeData.EffectKind.RELIC_CORK_TRAINING: "UI_SHOP_HOOK_EARLY",
}


static func hook_translation_key(u: UpgradeData) -> String:
	if u == null:
		return ""
	return str(_HOOK_KEY_BY_EFFECT.get(u.effect_kind, "UI_SHOP_HOOK_SAFE"))


static func hook_line(u: UpgradeData) -> String:
	var k := hook_translation_key(u)
	if k.is_empty():
		return ""
	return TranslationServer.translate(k)


static func icon_for_upgrade(u: UpgradeData) -> Texture2D:
	if u == null:
		return null
	if u.shop_icon != null:
		return u.shop_icon
	var path := u.resource_path
	if path.is_empty():
		return GameAssetPaths.load_texture(GameAssetPaths.ui_texture_path(_GENERIC_UPGRADE_ICON))
	var stem := path.get_file().get_basename()
	if u.is_relic:
		var fn: String = str(_RELIC_ICON_BY_STEM.get(stem, "relic_moss_bush.png"))
		var tex := GameAssetPaths.load_texture(GameAssetPaths.ui_texture_path(fn))
		if tex != null:
			return tex
	return GameAssetPaths.load_texture(GameAssetPaths.ui_texture_path(_GENERIC_UPGRADE_ICON))


static func rarity_translation_key(u: UpgradeData) -> String:
	if u == null:
		return "UI_RARITY_COMMON"
	if u.is_relic:
		return "UI_RARITY_RARE"
	match u.effect_kind:
		UpgradeData.EffectKind.MOISTURE_FIT_PCT, UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS:
			return "UI_RARITY_COMMON"
		UpgradeData.EffectKind.MID_RACE_SPRINT, UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS:
			return "UI_RARITY_UNCOMMON"
		_:
			return "UI_RARITY_RARE"


static func badge_label(u: UpgradeData) -> String:
	return TranslationServer.translate("UI_SHOP_CATEGORY_RELIC") if u.is_relic else TranslationServer.translate("UI_SHOP_CATEGORY_UPGRADE")


static func cost_for_upgrade(u: UpgradeData) -> int:
	if u == null:
		return 0
	if int(u.shop_cost) > 0:
		return int(u.shop_cost)
	if u.is_relic:
		return 3
	match u.effect_kind:
		UpgradeData.EffectKind.MID_RACE_SPRINT, UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS, UpgradeData.EffectKind.EXTRA_TRAIT_SLOT:
			return 2
		_:
			return 1


static func accent_color_for_offer(u: UpgradeData) -> Color:
	if u == null:
		return UiColors.RARITY_COMMON
	var tier := UiColors.RARITY_COMMON
	if u.is_relic:
		tier = UiColors.RARITY_RARE
	else:
		match u.effect_kind:
			UpgradeData.EffectKind.MOISTURE_FIT_PCT, UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS:
				tier = UiColors.RARITY_COMMON
			UpgradeData.EffectKind.MID_RACE_SPRINT, UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS:
				tier = UiColors.RARITY_UNCOMMON
			_:
				tier = UiColors.RARITY_RARE
	if u.placeholder_color != Color.GRAY:
		return Color(
			u.placeholder_color.r * 0.55 + tier.r * 0.45,
			u.placeholder_color.g * 0.55 + tier.g * 0.45,
			u.placeholder_color.b * 0.55 + tier.b * 0.45,
			1.0
		)
	return tier
