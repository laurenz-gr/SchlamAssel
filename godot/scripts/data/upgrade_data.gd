extends Resource
class_name UpgradeData

enum EffectKind {
	MOISTURE_FIT_PCT,
	NEXT_RACE_BUDGET_PLUS,
	MID_RACE_SPRINT,
	OUTSIDER_ODDS_BONUS,
	EXTRA_TRAIT_SLOT,
	RELIC_FOG_SPRAYER,
	RELIC_LUCKY_MOSS,
	RELIC_BOOKMAKER_MISTAKE,
	RELIC_CORK_TRAINING
}

@export var upgrade_name: String = ""
@export var description: String = ""
@export var is_relic: bool = false
@export var shop_cost: int = 0
@export var effect_kind: EffectKind = EffectKind.MOISTURE_FIT_PCT
@export var effect_value: float = 0.1
@export var placeholder_color: Color = Color.GRAY
## Optional: eigenes Shop-Karten-Icon. Wenn leer, nutzt ShopOfferPresentation die Dateizuordnung.
@export var shop_icon: Texture2D


func localized_name() -> String:
	return tr(upgrade_name)


func localized_description() -> String:
	return tr(description)
