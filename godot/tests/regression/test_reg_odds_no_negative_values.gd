extends GutTest

# Regression ID: REG-ODDS-NEGATIVE-BUDGET
# Covers: OD-003, OD-006


func test_decimal_odds_never_drop_below_minimum_even_for_extreme_inputs() -> void:
	var samples := [-10.0, -1.0, 0.0, 0.00001, 1.0, 10.0]
	for p in samples:
		var odds := OddsCalculator.decimal_odds_from_prob(p, false)
		assert_true(odds >= 1.1, "Decimal odds must be clamped >= 1.1 for p=%s" % str(p))
