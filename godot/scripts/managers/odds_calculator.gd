extends RefCounted
class_name OddsCalculator

## Quoten aus Stats, Streckenfit, Traits; kleine Zufallskomponente + Run-Modifikatoren.

const BASE_NOISE := 0.08

## Platzquoten: zusaetzlicher Buchmacher-Faktor auf die Sieg-Overround, weil `place_p` aus
## `place_probabilities_from_win` die reale Top-2/3-Trefferquote in der Tick-Sim typisch
## unterschätzt. Mit `integer_payout_from_decimal_odds` (Floor) zusammen kalibrieren.
const PLACE_EXTRA_OVERROUND := 2.2


static func _safe_track(t: TrackData) -> TrackData:
	return t if t != null else TrackData.new()


static func _surface_key(t: TrackData) -> String:
	var safe_t := _safe_track(t)
	match safe_t.surface_type:
		TrackData.SurfaceType.MOSS:
			return "moss"
		TrackData.SurfaceType.BARK:
			return "bark"
		TrackData.SurfaceType.GRAVEL:
			return "gravel"
		_:
			return "mixed"


static func track_fit_score(a: AsselData, t: TrackData, moisture_bonus: float) -> float:
	var safe_t := _safe_track(t)
	var hum := safe_t.humidity
	var moisture_fit: float = 1.0 - absf(a.moisture_affinity + moisture_bonus - hum)
	var surf := _surface_key(safe_t)
	var surf_fit: float = 0.0
	match surf:
		"moss":
			surf_fit = a.surface_affinity_moss
		"bark":
			surf_fit = a.surface_affinity_bark
		"gravel":
			surf_fit = a.surface_affinity_gravel
		_:
			surf_fit = (a.surface_affinity_moss + a.surface_affinity_bark + a.surface_affinity_gravel) / 3.0
	var turn_fit: float = a.cornering * 0.12 * float(safe_t.turn_count)
	var heat_stress: float = maxf(0.0, safe_t.temperature - 0.55) * (1.0 - a.moisture_affinity * 0.5)
	return moisture_fit * 2.2 + surf_fit * 2.0 + turn_fit - heat_stress * 1.4


static func trait_score_bonus(a: AsselData, t: TrackData) -> float:
	var safe_t := _safe_track(t)
	var s := 0.0
	for trait_data in a.traits:
		if trait_data == null:
			continue
		s += trait_data.moisture_score_bonus * safe_t.humidity
		s += trait_data.moss_affinity_bonus * (1.0 if safe_t.surface_type == TrackData.SurfaceType.MOSS else 0.35)
		s += trait_data.bark_affinity_bonus * (1.0 if safe_t.surface_type == TrackData.SurfaceType.BARK else 0.35)
		s += trait_data.gravel_affinity_bonus * (1.0 if safe_t.surface_type == TrackData.SurfaceType.GRAVEL else 0.35)
		s += trait_data.cornering_bonus * float(safe_t.turn_count) * 0.15
		s += trait_data.narrow_track_bonus * (1.0 if safe_t.surface_type == TrackData.SurfaceType.CARDBOARD else 0.2)
		if trait_data.heat_penalty_mult != 0.0 and safe_t.temperature > 0.55:
			s += trait_data.heat_penalty_mult * (safe_t.temperature - 0.55) * 3.0
	return s


static func _has_trait(a: AsselData, key: String) -> bool:
	for trait_data in a.traits:
		if trait_data and trait_data.trait_key == key:
			return true
	return false


static func _synergy_bonus(a: AsselData, t: TrackData, run: RunState, assel_index: int) -> float:
	var safe_t := _safe_track(t)
	var s := 0.0
	if run.relic_fog_sprayer and _has_trait(a, "mooslaeufer"):
		s += 0.45 * safe_t.humidity
	if run.relic_cork_training and (safe_t.surface_type == TrackData.SurfaceType.BARK or safe_t.surface_type == TrackData.SurfaceType.CARDBOARD):
		if _has_trait(a, "einroller") or _has_trait(a, "tunnelblick"):
			s += 0.55
	if run.mid_race_sprint_bonus > 0.0 and a.acceleration >= 5.5:
		s += 0.35
	if run.outsider_odds_bonus > 0.0 and _has_trait(a, "pulkgeist"):
		s += 0.2
	if assel_index == run.player_assel_index:
		s += run.player_training_speed * 0.3
		s += run.player_training_acceleration * 0.28
		s += run.player_training_stamina * 0.24
		s += run.player_training_cornering * 0.24
	return s


static func base_performance(a: AsselData, t: TrackData, run: RunState, rng: RandomNumberGenerator, assel_index: int) -> float:
	var safe_t := _safe_track(t)
	var speed := a.base_speed
	var acc := a.acceleration
	var sta := a.stamina
	var corner := a.cornering
	var moisture_bonus := run.moisture_fit_bonus
	if assel_index == run.player_assel_index:
		speed += run.player_training_speed
		acc += run.player_training_acceleration
		sta += run.player_training_stamina
		corner += run.player_training_cornering
		speed += run.race_temp_player_speed_bonus
		corner += run.race_temp_player_cornering_bonus
		speed += run.event_speed_mod
		acc += run.event_acceleration_mod
		sta += run.event_stamina_mod
		corner += run.event_cornering_mod
		moisture_bonus += run.event_moisture_mod
	var core := speed * 0.35 + sta * 0.25 + corner * 0.2 + acc * 0.2
	var fit := track_fit_score(a, safe_t, moisture_bonus)
	if run.relic_fog_sprayer:
		fit += 0.35 * safe_t.humidity
	if run.relic_cork_training and safe_t.surface_type == TrackData.SurfaceType.BARK:
		fit += 0.6
	var traits := trait_score_bonus(a, safe_t)
	var synergy := _synergy_bonus(a, safe_t, run, assel_index)
	var noise_scale := BASE_NOISE + float(safe_t.hazards) * 0.008 + safe_t.event_chance * 0.03
	var noise := (rng.randf() - 0.5) * 2.0 * noise_scale
	if run.relic_lucky_moss and rng.randf() < 0.25:
		noise += 0.12
	return core + fit + traits + synergy + noise


static func win_probabilities(assels: Array[AsselData], track: TrackData, run: RunState, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var raw: Array[float] = []
	for i in assels.size():
		var a := assels[i]
		raw.append(exp(base_performance(a, track, run, rng, i)))
	var sum := 0.0
	for v in raw:
		sum += v
	var out := PackedFloat32Array()
	if sum <= 0.0:
		var eq := 1.0 / float(assels.size())
		for _i in assels.size():
			out.append(eq)
		return out
	for v in raw:
		out.append(v / sum)
	return out


static func decimal_odds_from_prob(p: float, bookmaker_bonus: bool) -> float:
	var clamped: float = clampf(p, 0.025, 0.9)
	var overround := 1.08
	var o := 1.0 / (clamped * overround)
	if bookmaker_bonus:
		o *= 1.08
	return snappedf(maxf(1.1, o), 0.1)


## Platzwetten: höherer effektiver Overround als bei Sieg (`1.08 * PLACE_EXTRA_OVERROUND`).
static func place_decimal_odds_from_prob(p: float, bookmaker_bonus: bool) -> float:
	var clamped: float = clampf(p, 0.025, 0.9)
	var overround := 1.08 * PLACE_EXTRA_OVERROUND
	var o := 1.0 / (clamped * overround)
	if bookmaker_bonus:
		o *= 1.08
	return snappedf(maxf(1.1, o), 0.1)


## Ganzzahl-Auszahlung: Floor(stake * Quote). `ceil` wuerde bei kleinen Stakes (z. B. 1 x 1.1)
## kuenstlich auf 2 aufrunden und Place-/Win-EV stark verzerren.
static func integer_payout_from_decimal_odds(stake: int, decimal_odds: float) -> int:
	if stake <= 0 or decimal_odds <= 0.0:
		return 0
	return maxi(0, int(floor(float(stake) * decimal_odds + 1e-4)))


## Dezimalquoten für Wettphase: Softmax-Siegwahrscheinlichkeiten, Außenseiter-/Renn-Risiko nur auf Sieg,
## House-Rules-Mult optional auf Sieg und Platz (neuer UI-Pfad).
static func compute_betting_odds_arrays(
	assels: Array[AsselData],
	track: TrackData,
	run: RunState,
	rng: RandomNumberGenerator,
	house_mult: float = 1.0
) -> Dictionary:
	var book := run.relic_bookmaker_mistake
	var win_probs := win_probabilities(assels, track, run, rng)
	var place_probs := place_probabilities_from_win(win_probs)
	var win_odds := PackedFloat32Array()
	var place_odds := PackedFloat32Array()
	var favorite_idx := 0
	var hm := maxf(0.0, house_mult)
	for i in assels.size():
		var p: float = win_probs[i] if i < win_probs.size() else 0.16
		var outsider := 1.0 + run.outsider_odds_bonus if p < 0.2 else 1.0
		var race_risk := 1.0 + float(run.current_race_index) * 0.04
		var o: float = (
			decimal_odds_from_prob(p, book) * outsider * race_risk * run.race_temp_win_odds_mult * hm
		)
		win_odds.append(o)
		if p > (win_probs[favorite_idx] if favorite_idx < win_probs.size() else -1.0):
			favorite_idx = i
	for j in assels.size():
		var pp: float = place_probs[j] if j < place_probs.size() else 0.35
		var po: float = place_decimal_odds_from_prob(pp, book) * run.race_temp_place_odds_mult * hm
		place_odds.append(po)
	return {
		"win_probs": win_probs,
		"place_probs": place_probs,
		"win_odds": win_odds,
		"place_odds": place_odds,
		"favorite_idx": favorite_idx,
	}


static func place_probabilities_from_win(win_p: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in win_p.size():
		var boost := 0.0
		for j in win_p.size():
			if j == i:
				continue
			boost += win_p[j] * 0.35
		out.append(clampf(win_p[i] + boost * 0.5, 0.05, 0.75))
	var sum := 0.0
	for v in out:
		sum += v
	for k in out.size():
		out[k] = out[k] / sum
	return out


## Für UI-Texte (Pre-Race, Track-Preview, Result-Why).
static func track_fit_score_for_ui(a: AsselData, t: TrackData, run: RunState) -> float:
	var moisture := run.moisture_fit_bonus + run.event_moisture_mod
	return track_fit_score(a, t, moisture)


static func presentation_track_fit_tier_key(fit: float) -> String:
	if fit >= 4.2:
		return "RACE_COPY_FIT_STRONG"
	if fit >= 3.4:
		return "RACE_COPY_FIT_OK"
	return "RACE_COPY_FIT_WEAK"


static func presentation_variance_risk_key(t: TrackData) -> String:
	var safe_t := _safe_track(t)
	var v: float = safe_t.event_chance + float(safe_t.hazards) * 0.03
	if v >= 0.38:
		return "RACE_COPY_VAR_HIGH"
	if v >= 0.26:
		return "RACE_COPY_VAR_MID"
	return "RACE_COPY_VAR_LOW"


static func presentation_training_tier_key(run: RunState, assel_index: int) -> String:
	if assel_index != run.player_assel_index:
		return "RACE_COPY_TRAINING_NONE"
	var sum: float = (
		run.player_training_speed
		+ run.player_training_acceleration
		+ run.player_training_stamina
		+ run.player_training_cornering
	)
	if sum >= 2.5:
		return "RACE_COPY_TRAINING_HIGH"
	if sum >= 0.9:
		return "RACE_COPY_TRAINING_MID"
	return "RACE_COPY_TRAINING_LOW"


static func presentation_trait_impact_key(a: AsselData, t: TrackData) -> String:
	var b: float = trait_score_bonus(a, t)
	if b >= 0.55:
		return "RACE_COPY_TRAIT_STRONG"
	if b >= 0.2:
		return "RACE_COPY_TRAIT_OK"
	if b <= -0.15:
		return "RACE_COPY_TRAIT_BAD"
	return "RACE_COPY_TRAIT_NEUTRAL"


static func debug_odds_numeric_line(
	a: AsselData,
	t: TrackData,
	run: RunState,
	assel_index: int,
	win_p: float,
	win_odd: float,
	place_odd: float
) -> String:
	var idx := assel_index
	if idx < 0:
		idx = run.player_assel_index
	var fit := track_fit_score_for_ui(a, t, run)
	var trait_b := trait_score_bonus(a, t)
	var train_sum := 0.0
	if idx == run.player_assel_index:
		train_sum = (
			run.player_training_speed
			+ run.player_training_acceleration
			+ run.player_training_stamina
			+ run.player_training_cornering
		)
	var var_raw: float = t.event_chance + float(t.hazards) * 0.03
	return "dbg fit=%.2f trait=%.2f train=%.2f var=%.2f p=%.3f  dec=%.2f / %.2f" % [
		fit,
		trait_b,
		train_sum,
		var_raw,
		win_p,
		win_odd,
		place_odd,
	]


static func explain_odds(a: AsselData, t: TrackData, run: RunState, assel_index: int = -1) -> String:
	var idx := assel_index
	if idx < 0:
		idx = run.player_assel_index
	var fit := track_fit_score_for_ui(a, t, run)
	var parts: PackedStringArray = PackedStringArray()
	parts.append(TranslationServer.translate(presentation_track_fit_tier_key(fit)))
	parts.append(TranslationServer.translate(presentation_trait_impact_key(a, t)))
	parts.append(TranslationServer.translate(presentation_training_tier_key(run, idx)))
	parts.append(TranslationServer.translate(presentation_variance_risk_key(t)))
	return TranslationServer.translate("ODDS_EXPLAIN_QUAL_LINE") % [
		parts[0],
		parts[1],
		parts[2],
		parts[3],
	]


static func presentation_win_chance_bucket_key(p: float) -> String:
	if p >= 0.38:
		return "RACE_COPY_CHANCE_FAVORITE"
	if p >= 0.22:
		return "RACE_COPY_CHANCE_CONTENDER"
	if p >= 0.12:
		return "RACE_COPY_CHANCE_OUTSIDER"
	return "RACE_COPY_CHANCE_LONGSHOT"


static func _result_why_first_event_label(kind: String) -> String:
	match kind:
		"drop":
			return TranslationServer.translate("UI_RACE_TRIGGER_DROP")
		"heat":
			return TranslationServer.translate("UI_RACE_TRIGGER_HEAT")
		"gravel":
			return TranslationServer.translate("UI_RACE_TRIGGER_GRAVEL")
		"food":
			return TranslationServer.translate("UI_RACE_TRIGGER_FOOD")
		"pack":
			return TranslationServer.translate("UI_RACE_TRIGGER_PACK")
		"draft":
			return TranslationServer.translate("UI_RACE_TRIGGER_DRAFT")
		_:
			return kind


static func result_why_paragraph(
	picked: AsselData,
	t: TrackData,
	run: RunState,
	pick_idx: int,
	order: Array[int],
	event_kinds: PackedStringArray
) -> String:
	var placement := order.find(pick_idx) + 1
	var bucket := TranslationServer.translate(presentation_win_chance_bucket_key(run.last_win_prob))
	var fit_word := TranslationServer.translate(
		presentation_track_fit_tier_key(track_fit_score_for_ui(picked, t, run))
	)
	var lines: Array[String] = []
	lines.append(
		TranslationServer.translate("RESULT_WHY_QUAL_OPEN")
		% [picked.localized_name(), bucket, fit_word]
	)
	lines.append(TranslationServer.translate("RESULT_WHY_QUAL_TRACK") % t.localized_name())
	if placement > 0:
		lines.append(TranslationServer.translate("RESULT_WHY_QUAL_PLACE") % [placement])
	if not event_kinds.is_empty():
		var ev_label := _result_why_first_event_label(str(event_kinds[event_kinds.size() - 1]))
		lines.append(TranslationServer.translate("RESULT_WHY_QUAL_EVENTS") % ev_label)
	return "\n".join(lines)


static func pre_race_details_bb(a: AsselData, t: TrackData, run: RunState, _assel_index: int, win_p: float) -> String:
	var trait_block := ""
	for trait_data in a.traits:
		if trait_data:
			var ip := GameAssetPaths.trait_texture_path(trait_data.trait_key)
			var lead := ""
			if ResourceLoader.exists(ip):
				lead = "[img width=18]%s[/img] " % ip
			trait_block += TranslationServer.translate("UI_PRE_RACE_TRAIT_LINE") % [
				lead,
				trait_data.localized_display_name(),
				trait_data.localized_description(),
			]
	return TranslationServer.translate("UI_PRE_RACE_DETAILS_QUAL") % [
		a.localized_name(),
		a.localized_species_style(),
		a.localized_description(),
		TranslationServer.translate(presentation_track_fit_tier_key(track_fit_score_for_ui(a, t, run))),
		TranslationServer.translate(presentation_win_chance_bucket_key(win_p)),
		trait_block,
	]


static func bbcode_to_plain(s: String) -> String:
	var out := s
	while true:
		var img_start := out.find("[img")
		if img_start < 0:
			break
		var img_end := out.find("[/img]", img_start)
		if img_end < 0:
			break
		out = out.substr(0, img_start) + out.substr(img_end + 6)
	while true:
		var a := out.find("[")
		if a < 0:
			break
		var b := out.find("]", a)
		if b < 0:
			break
		out = out.substr(0, a) + out.substr(b + 1)
	return out.replace("\n\n\n", "\n\n").strip_edges()


static func pre_race_details_short_bb(a: AsselData, t: TrackData, run: RunState, _assel_index: int, win_p: float) -> String:
	var fit := TranslationServer.translate(presentation_track_fit_tier_key(track_fit_score_for_ui(a, t, run)))
	var bucket := TranslationServer.translate(presentation_win_chance_bucket_key(win_p))
	var trait_name := TranslationServer.translate("UI_TRAIT_NONE")
	if a.traits.size() > 0 and a.traits[0] is TraitData:
		trait_name = (a.traits[0] as TraitData).localized_display_name()
	return TranslationServer.translate("UI_PRE_RACE_DETAILS_SHORT") % [
		a.localized_name(),
		fit,
		bucket,
		trait_name,
	]


static func pre_race_hero_line_text(a: AsselData, t: TrackData, run: RunState, _assel_index: int, win_p: float) -> String:
	var fit := TranslationServer.translate(presentation_track_fit_tier_key(track_fit_score_for_ui(a, t, run)))
	var bucket := TranslationServer.translate(presentation_win_chance_bucket_key(win_p))
	return TranslationServer.translate("UI_PRE_RACE_HERO_LINE") % [
		a.localized_name(),
		a.localized_species_style(),
		fit,
		bucket,
	]


static func track_surface_tag_key(t: TrackData) -> String:
	match t.surface_type:
		TrackData.SurfaceType.MOSS:
			return "RACE_TAG_SURFACE_MOSS"
		TrackData.SurfaceType.BARK:
			return "RACE_TAG_SURFACE_BARK"
		TrackData.SurfaceType.GRAVEL:
			return "RACE_TAG_SURFACE_GRAVEL"
		TrackData.SurfaceType.CARDBOARD:
			return "RACE_TAG_SURFACE_CARDBOARD"
		_:
			return "RACE_TAG_SURFACE_MIXED"


static func track_humidity_tag_key(t: TrackData) -> String:
	if t.humidity >= 0.62:
		return "RACE_TAG_HUMID_WET"
	if t.humidity <= 0.38:
		return "RACE_TAG_HUMID_DRY"
	return "RACE_TAG_HUMID_MILD"


static func track_lamp_tag_key(t: TrackData) -> String:
	if t.temperature >= 0.58:
		return "RACE_TAG_LAMP_WARM"
	if t.temperature <= 0.38:
		return "RACE_TAG_LAMP_DIM"
	return "RACE_TAG_LAMP_MILD"


static func track_preview_secondary_line(t: TrackData) -> String:
	return TranslationServer.translate("TRACK_PREVIEW_TERRARIUM_LINE") % [
		TranslationServer.translate(track_humidity_tag_key(t)),
		TranslationServer.translate(track_lamp_tag_key(t)),
	]


static func track_preview_odds_spread_hint_line(race_index: int) -> String:
	if race_index <= 0:
		return ""
	return "\n" + TranslationServer.translate("TRACK_PREVIEW_ODDS_SPREAD_HINT")
