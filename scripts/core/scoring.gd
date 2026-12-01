class_name Scoring
## Money from a serve (docs/06).


static func zone(q: float) -> String:
	if q >= Balance.Q_GREEN:
		return "green"
	if q >= Balance.Q_YELLOW:
		return "yellow"
	return "red"


## Returns {money, tip}. Red pays nothing.
static func calc(base_price: int, quality: float, combo: int, tip_mult: float = 1.0) -> Dictionary:
	var z: String = zone(quality)
	if z == "red":
		return {"money": 0, "tip": 0}
	var mult: float = Balance.combo_mult(combo)
	var pay: float = 1.0 if z == "green" else Balance.YELLOW_PAY
	var money: int = roundi(base_price * mult * pay)
	var tip: int = 0
	if z == "green" and randf() < Balance.TIP_CHANCE_GREEN * maxf(1.0, tip_mult):
		tip = roundi(base_price * Balance.TIP_FRACTION * tip_mult)
	return {"money": money, "tip": tip}


static func stars(stats: Dictionary) -> int:
	var s: int = 0
	if stats.passed:
		s += 1
	if stats.accuracy >= Balance.STAR_ACCURACY:
		s += 1
	if stats.kumar_seen == stats.kumar_caught and stats.free_today == 0:
		s += 1
	return s
