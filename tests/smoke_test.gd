extends Node
## Headless smoke test: auto-plays each campaign day and one Endless wave with a
## "decent" bot, then prints the day stats. Exits 1 on failure.
## Run: godot --headless --path . res://tests/smoke_test.tscn

const SPEED: float = 8.0
const SERVE_EVERY: float = 2.0

var _day: int = 1
var _t: float = 0.0
var _phase: String = "start"
var _failures: int = 0
var _results: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_parent().remove_child.call_deferred(self)
	get_tree().root.add_child.call_deferred(self)
	Engine.time_scale = SPEED
	_gs().reset_run()


func _gs() -> Node:
	return get_tree().root.get_node("GameState")


func _process(delta: float) -> void:
	_t += delta
	match _phase:
		"start":
			_gs().day = _day
			_gs().wallet = 0
			get_tree().change_scene_to_file("res://scenes/service.tscn")
			_phase = "play"
			_t = 0.0
		"play":
			var s: Node = get_tree().current_scene
			if s is Service:
				_bot(s as Service)
			elif s != null and s.scene_file_path.ends_with("day_end.tscn"):
				_record()
			elif s != null and s.scene_file_path.ends_with("game_over.tscn"):
				_results.append("Day %d: LOST (%s)" % [_day, _gs().loss_reason])
				_next()
	if _phase == "done":
		for r: String in _results:
			print(r)
		print("SMOKE TEST ", "FAILED" if _failures > 0 else "PASSED")
		Engine.time_scale = 1.0
		get_tree().quit(1 if _failures > 0 else 0)
		return



func _bot(s: Service) -> void:
	if _t < SERVE_EVERY:
		return
	_t = 0.0
	var c: Customer = s.spawner.front()
	if c == null:
		return
	s.counter.sugar = c.order.sweetness
	s.counter.snack = c.order.snack != ""
	for m: ShiftMutator in s.days.mutators:
		if m is BitShift:
			(m as BitShift).value = c.order.fill
	if c.is_kumar():
		s.counter.resolve(0.1)
	else:
		s.counter.resolve(randf_range(0.6, 1.0))
	for m: ShiftMutator in s.days.mutators:
		if not m is BitShift and not m is RealityShift:
			m.on_shift_pressed("left")


func _record() -> void:
	var st: Dictionary = _gs().last_stats
	_results.append("Day %d: earned %d / target %d, serves %d, acc %.2f, stars %d, passed %s" % [
		_day, st.earned, st.target, st.serves, st.accuracy, st.stars, st.passed])
	if st.serves == 0:
		_failures += 1
	_next()


func _next() -> void:
	_day += 1
	if _day > 7:
		_phase = "done"
	else:
		_gs().reset_run()
		_phase = "start"
