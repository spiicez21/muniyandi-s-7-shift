extends Node
## Run state that survives scene changes.

signal money_changed(new_value: int)
signal hearts_changed(new_value: int)
signal combo_changed(new_value: int)
signal day_started(day: int)
signal day_ended(success: bool)
signal run_lost(reason: String)
signal run_won(ending: String)

var day: int = 1
var wallet: int = 0
var debt_repaid: int = 0
var hearts: int = Balance.START_HEARTS
var combo: int = 0
var peak_combo: int = 0
var free_teas_given: int = 0
var kumar_chased: int = 0
var upgrades: Dictionary = {}
var stars_by_day: Array[int] = []
var endless_mode: bool = false
var endless_wave: int = 0
var endless_total: int = 0
var last_stats: Dictionary = {}
var loss_reason: String = ""
var ending: String = ""
var _snapshot: Dictionary = {}


func reset_run() -> void:
	day = 1
	wallet = 0
	debt_repaid = 0
	hearts = Balance.START_HEARTS
	combo = 0
	peak_combo = 0
	free_teas_given = 0
	kumar_chased = 0
	upgrades = {}
	stars_by_day = []
	endless_mode = false
	endless_wave = 0
	endless_total = 0
	last_stats = {}
	loss_reason = ""
	ending = ""
	_snapshot = {}


func start_endless() -> void:
	reset_run()
	endless_mode = true
	day = Balance.DAYS


## Called when a campaign day begins; stores a snapshot for "Retry This Day".
func reset_for_day() -> void:
	if not endless_mode:
		hearts = Balance.START_HEARTS
	set_combo(0)
	_snapshot = {
		"day": day, "wallet": wallet, "debt_repaid": debt_repaid, "peak_combo": peak_combo,
		"free_teas_given": free_teas_given, "kumar_chased": kumar_chased,
		"upgrades": upgrades.duplicate(), "stars_by_day": stars_by_day.duplicate(),
	}
	hearts_changed.emit(hearts)
	money_changed.emit(wallet)
	day_started.emit(day)


func restore_day_snapshot() -> void:
	if _snapshot.is_empty():
		return
	day = _snapshot.day
	wallet = _snapshot.wallet
	debt_repaid = _snapshot.debt_repaid
	peak_combo = _snapshot.peak_combo
	free_teas_given = _snapshot.free_teas_given
	kumar_chased = _snapshot.kumar_chased
	upgrades = _snapshot.upgrades.duplicate()
	stars_by_day = _snapshot.stars_by_day.duplicate()
	loss_reason = ""


func add_money(amount: int) -> void:
	wallet = maxi(0, wallet + amount)
	if endless_mode and amount > 0:
		endless_total += amount
	money_changed.emit(wallet)


func set_combo(value: int) -> void:
	combo = maxi(0, value)
	peak_combo = maxi(peak_combo, combo)
	combo_changed.emit(combo)


func lose_heart() -> void:
	if hearts <= 0:
		return
	hearts -= 1
	hearts_changed.emit(hearts)
	if hearts <= 0:
		lose_run("hearts")


func lose_run(reason: String) -> void:
	if loss_reason != "":
		return
	loss_reason = reason
	run_lost.emit(reason)


func repay(amount: int) -> int:
	var paid: int = mini(amount, mini(wallet, debt_left()))
	wallet -= paid
	debt_repaid += paid
	money_changed.emit(wallet)
	return paid


func debt_left() -> int:
	return maxi(0, Balance.DEBT_TOTAL - debt_repaid)


func has_upgrade(id: String) -> bool:
	return upgrades.get(id, false)


func buy_upgrade(id: String) -> bool:
	var cost: int = Balance.UPGRADES[id].cost
	if has_upgrade(id) or wallet < cost:
		return false
	wallet -= cost
	upgrades[id] = true
	money_changed.emit(wallet)
	return true


func total_stars() -> int:
	var s: int = 0
	for v: int in stars_by_day:
		s += v
	return s


func grade() -> String:
	var s: int = total_stars()
	if s >= Balance.GRADE_S:
		return "S"
	if s >= Balance.GRADE_A:
		return "A"
	if s >= Balance.GRADE_B:
		return "B"
	return "C"


## Decides the ending after the final shop. Kind path adds the envelope first.
func resolve_ending() -> String:
	if free_teas_given >= 1 and free_teas_given < Balance.FOOLED_FREE_TEAS:
		debt_repaid += Balance.KIND_ENVELOPE
	if debt_repaid < Balance.DEBT_TOTAL:
		ending = "failed"
	elif free_teas_given == 0:
		ending = "strict"
	elif free_teas_given < Balance.FOOLED_FREE_TEAS:
		ending = "kind"
	else:
		ending = "fooled"
	if ending != "failed":
		run_won.emit(ending)
	return ending
