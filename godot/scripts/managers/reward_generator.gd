extends RefCounted
class_name RewardGenerator

const UPGRADE_PATHS: Array[String] = [
	"res://data/upgrades/moisture_fit.tres",
	"res://data/upgrades/budget_next.tres",
	"res://data/upgrades/mid_sprint.tres",
	"res://data/upgrades/outsider_odds.tres",
	"res://data/upgrades/extra_trait_slot.tres",
]

const RELIC_PATHS: Array[String] = [
	"res://data/upgrades/relic_fog.tres",
	"res://data/upgrades/relic_moss.tres",
	"res://data/upgrades/relic_book.tres",
	"res://data/upgrades/relic_cork.tres",
	"res://data/upgrades/relic_moss_compass.tres",
	"res://data/upgrades/relic_condensation_jar.tres",
	"res://data/upgrades/relic_signal_lamp_plus.tres",
	"res://data/upgrades/relic_bait_forceps.tres",
	"res://data/upgrades/relic_illegal_heat_coil.tres",
	"res://data/upgrades/relic_terrarium_map.tres",
]


static func pick_shop_offers(
	_run: RunState,
	rng: RandomNumberGenerator,
	unlocked_relic_keys: PackedStringArray = PackedStringArray(["relic_fog", "relic_book", "relic_cork", "relic_moss"])
) -> Array[UpgradeData]:
	var pool: Array[String] = UPGRADE_PATHS.duplicate()
	pool.shuffle()
	var relic_pool: Array[String] = RELIC_PATHS.duplicate()
	relic_pool = _filter_relic_pool(relic_pool, unlocked_relic_keys)
	relic_pool.shuffle()
	var out: Array[UpgradeData] = []
	var use_relic_row := rng.randf() < 0.45
	if use_relic_row:
		for i in mini(2, pool.size()):
			var res: Resource = load(pool[i])
			if res is UpgradeData:
				out.append(res)
		for j in mini(1, relic_pool.size()):
			var rres: Resource = load(relic_pool[j])
			if rres is UpgradeData:
				out.append(rres)
	else:
		for k in mini(3, pool.size()):
			var res2: Resource = load(pool[k])
			if res2 is UpgradeData:
				out.append(res2)
	while out.size() < 3:
		var fallback: Resource = load(UPGRADE_PATHS[0])
		if fallback is UpgradeData:
			out.append(fallback)
	for u in out:
		_apply_default_shop_cost(u)
	return out


static func _filter_relic_pool(paths: Array[String], unlocked_keys: PackedStringArray) -> Array[String]:
	var out: Array[String] = []
	for p in paths:
		var key := ""
		if p.ends_with("relic_fog.tres"):
			key = "relic_fog"
		elif p.ends_with("relic_book.tres"):
			key = "relic_book"
		elif p.ends_with("relic_cork.tres"):
			key = "relic_cork"
		elif p.ends_with("relic_moss.tres"):
			key = "relic_moss"
		elif p.ends_with("relic_moss_compass.tres"):
			key = "relic_moss_compass"
		if key.is_empty() or unlocked_keys.has(key):
			out.append(p)
	if out.is_empty():
		out.append("res://data/upgrades/relic_fog.tres")
	return out


static func _apply_default_shop_cost(u: UpgradeData) -> void:
	if u == null:
		return
	if int(u.shop_cost) > 0:
		return
	if u.is_relic:
		u.shop_cost = 3
		return
	match u.effect_kind:
		UpgradeData.EffectKind.MID_RACE_SPRINT, UpgradeData.EffectKind.OUTSIDER_ODDS_BONUS, UpgradeData.EffectKind.EXTRA_TRAIT_SLOT:
			u.shop_cost = 2
		_:
			u.shop_cost = 1
