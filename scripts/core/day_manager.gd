class_name DayManager
extends Node
## Owns the day timer, the active mutators and the day's stats.

signal day_finished(stats: Dictionary)

const MUTATOR_SCRIPTS: Array[Script] = [
	preload("res://scripts/mutators/work_shift.gd"), preload("res://scripts/mutators/bit_shift.gd"),
	preload("res://scripts/mutators/position_shift.gd"), preload("res://scripts/mutators/reality_shift.gd"),
	preload("res://scripts/mutators/blame_shift.gd"), preload("res://scripts/mutators/gear_shift.gd"),
	preload("res://scripts/mutators/shape_shift.gd"),
]
const ENDLESS_POOL: Array[int] = [0, 1, 3, 4, 5, 6]  # Day 3 siren excluded

var day: int = 1
var duration: float = Balance.SERVICE_TIME
var elapsed: float = 0.0
var running: bool = false
var mutators: Array[ShiftMutator] = []
var stats: Dictionary = {}
var _grace: float = 0.0


func setup(for_day: int) -> void:
	day = for_day
	stats = {
		"earned": 0, "tips": 0, "serves": 0, "good": 0, "accuracy": 1.0, "kumar_seen": 0,
		"kumar_caught": 0, "free_today": 0, "stars": 0, "passed": false, "target": Balance.target_for_day(day),
	}
	if GameState.endless_mode:
		duration = Balance.ENDLESS_WAVE_TIME
		var pool: Array[int] = ENDLESS_POOL.duplicate()
		pool.shuffle()
		for i: int in Balance.ENDLESS_MUTATORS:
			_add_mutator(pool[i])
	else:
		duration = Balance.SERVICE_TIME
		_add_mutator(day - 1)


func _add_mutator(index: int) -> void:
	var m: ShiftMutator = MUTATOR_SCRIPTS[index].new()
	m.name = m.day_title.replace(" ", "")
	add_child(m)
	mutators.append(m)


func begin(service: Node) -> void:
	for m: ShiftMutator in mutators:
		m.on_day_start(service)
	running = true


## Endless: first mutator gets Left SHIFT, second gets Right SHIFT (docs/03).
func route_shift(side: String) -> void:
	if mutators.size() == 1:
		mutators[0].on_shift_pressed(side)
		return
	var idx: int = 0 if side == "left" else 1
	if idx < mutators.size():
		mutators[idx].on_shift_pressed(side)


func time_left() -> float:
	return maxf(0.0, duration - elapsed)


func record_serve(zone: String, money: int, tip: int) -> void:
	stats.serves += 1
	if zone != "red":
		stats.good += 1
	stats.earned += money + tip
	stats.tips += tip


func tick(delta: float, queue_empty: bool) -> void:
	if not running:
		return
	elapsed += delta
	if elapsed >= duration:
		_grace += delta
		if queue_empty or _grace >= Balance.GRACE_TIME:
			finish()


func finish() -> void:
	if not running:
		return
	running = false
	for m: ShiftMutator in mutators:
		m.on_day_end()
	stats.accuracy = float(stats.good) / float(stats.serves) if stats.serves > 0 else 0.0
	stats.passed = stats.earned >= stats.target and GameState.hearts > 0
	for m: ShiftMutator in mutators:
		if m is ShapeShift and not (m as ShapeShift).velu_ok and not GameState.endless_mode:
			stats.passed = false
			stats.velu_failed = true
	stats.stars = Scoring.stars(stats)
	day_finished.emit(stats)
