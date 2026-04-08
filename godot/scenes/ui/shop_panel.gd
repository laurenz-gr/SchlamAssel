extends Control
signal upgrade_picked(upgrade: UpgradeData)

@onready var _summary: RichTextLabel = $Content/VBox/BuildSummary
@onready var _grid: VBoxContainer = $Content/VBox/Offers


func present(offers: Array[UpgradeData]) -> void:
	_summary.text = _build_summary_text()
	for c in _grid.get_children():
		c.queue_free()
	for u in offers:
		if u == null:
			continue
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = absi(hash(u.upgrade_name)) % 6
		var card := NinePatchRect.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 96)
		card.texture = GameAssetPaths.load_texture(
			GameAssetPaths.ui_texture_path("upgrade_card_bg_%d.png" % idx)
		)
		card.patch_margin_left = 22
		card.patch_margin_top = 22
		card.patch_margin_right = 22
		card.patch_margin_bottom = 22
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 14)
		margin.add_theme_constant_override("margin_top", 12)
		margin.add_theme_constant_override("margin_right", 14)
		margin.add_theme_constant_override("margin_bottom", 12)
		card.add_child(margin)
		var inner := HBoxContainer.new()
		inner.add_theme_constant_override("separation", 12)
		margin.add_child(inner)
		var lbl := RichTextLabel.new()
		lbl.bbcode_enabled = true
		lbl.fit_content = true
		lbl.scroll_active = false
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.custom_minimum_size = Vector2(120, 0)
		var rarity := _rarity_label(u)
		var relevance := _relevance_label(u)
		var synergy := _synergy_hint(u)
		lbl.text = tr("UI_SHOP_CARD_RICH_TEXT") % [
			u.localized_name(),
			tr("UI_SHOP_RELIC_TAG") if u.is_relic else "",
			rarity,
			relevance,
			u.localized_description(),
			synergy
		]
		var btn := Button.new()
		btn.text = tr("UI_TAKE")
		btn.tooltip_text = tr("TOOLTIP_SHOP_TAKE_EXTENDED") % [tr("TOOLTIP_SHOP_TAKE"), synergy]
		btn.pressed.connect(func(): upgrade_picked.emit(u))
		inner.add_child(lbl)
		inner.add_child(btn)
		row.add_child(card)
		_grid.add_child(row)


func _build_summary_text() -> String:
	var training := RunState.player_training_summary() if RunState != null else "-"
	var aftereffect := RunState.aftereffect_summary() if RunState != null else "-"
	return tr("UI_SHOP_BUILD_SUMMARY") % [training, aftereffect]


func _rarity_label(u: UpgradeData) -> String:
	if u.is_relic:
		return tr("UI_RARITY_RARE")
	match u.effect_kind:
		UpgradeData.EffectKind.MOISTURE_FIT_PCT, UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS:
			return tr("UI_RARITY_COMMON")
		UpgradeData.EffectKind.MID_RACE_SPRINT, UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS:
			return tr("UI_RARITY_UNCOMMON")
		_:
			return tr("UI_RARITY_RARE")


func _relevance_label(u: UpgradeData) -> String:
	match u.effect_kind:
		UpgradeData.EffectKind.MOISTURE_FIT_PCT:
			return tr("UI_SHOP_BUILD_TRACK_FIT")
		UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS:
			return tr("UI_SHOP_BUILD_ECONOMY")
		UpgradeData.EffectKind.MID_RACE_SPRINT:
			return tr("UI_SHOP_BUILD_RACE_TEMPO")
		UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS:
			return tr("UI_SHOP_BUILD_BET_VALUE")
		UpgradeData.EffectKind.EXTRA_TRAIT_SLOT:
			return tr("UI_SHOP_BUILD_LONG_TERM")
		_:
			return tr("UI_SHOP_BUILD_FLEXIBLE")


func _synergy_hint(u: UpgradeData) -> String:
	match u.effect_kind:
		UpgradeData.EffectKind.MOISTURE_FIT_PCT:
			return tr("UI_SHOP_SYNERGY_MOISTURE")
		UpgradeData.EffectKind.NEXT_RACE_BUDGET_PLUS:
			return tr("UI_SHOP_SYNERGY_BUDGET")
		UpgradeData.EffectKind.MID_RACE_SPRINT:
			return tr("UI_SHOP_SYNERGY_MID_SPRINT")
		UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS:
			return tr("UI_SHOP_SYNERGY_OUTSIDER")
		UpgradeData.EffectKind.EXTRA_TRAIT_SLOT:
			return tr("UI_SHOP_SYNERGY_TRAIT_SLOT")
		UpgradeData.EffectKind.RELIC_FOG_SPRAYER:
			return tr("UI_SHOP_SYNERGY_RELIC_FOG")
		UpgradeData.EffectKind.RELIC_LUCKY_MOSS:
			return tr("UI_SHOP_SYNERGY_RELIC_MOSS")
		UpgradeData.EffectKind.RELIC_BOOKMAKER_MISTAKE:
			return tr("UI_SHOP_SYNERGY_RELIC_BOOK")
		UpgradeData.EffectKind.RELIC_CORK_TRAINING:
			return tr("UI_SHOP_SYNERGY_RELIC_CORK")
		_:
			return tr("UI_SHOP_SYNERGY_DEFAULT")
