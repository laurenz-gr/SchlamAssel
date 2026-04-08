extends RefCounted
class_name DeterministicRng

static func with_seed(rng_seed: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	return rng
