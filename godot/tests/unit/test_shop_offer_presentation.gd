extends GutTest


func test_hook_key_maps_effect_kinds() -> void:
	var u := UpgradeData.new()
	u.effect_kind = UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS
	assert_eq(ShopOfferPresentation.hook_translation_key(u), "UI_SHOP_HOOK_OUTSIDER")
	u.effect_kind = UpgradeData.EffectKind.MID_RACE_SPRINT
	assert_eq(ShopOfferPresentation.hook_translation_key(u), "UI_SHOP_HOOK_EARLY")
	u.effect_kind = UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS
	assert_eq(ShopOfferPresentation.hook_translation_key(u), "UI_SHOP_HOOK_SAFE")
	u.effect_kind = UpgradeData.EffectKind.EXTRA_TRAIT_SLOT
	assert_eq(ShopOfferPresentation.hook_translation_key(u), "UI_SHOP_HOOK_SAFE")


func test_hook_line_is_translated() -> void:
	var u := UpgradeData.new()
	u.effect_kind = UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS
	var line := ShopOfferPresentation.hook_line(u)
	assert_false(line.is_empty())
	assert_true(line.length() > 8)
