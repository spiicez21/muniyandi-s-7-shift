class_name BlameShift
extends ShiftMutator
## Day 5: mistakes create a blame bubble. SHIFT throws it at the current target.

const TARGETS: Array[String] = ["Dog", "Auto Anna", "Kumar", "Kalyani"]

var believe: Dictionary = {}
var _target: int = 0
var _pending: float = -1.0


func _init() -> void:
	day_title = TextBank.DAY_TITLES[4]
	day_blurb = TextBank.DAY_HELP[4]
	for t: String in TARGETS:
		believe[t] = 100.0


func _process(delta: float) -> void:
	if ctx == null:
		return
	var cap: float = 100.0 + (Balance.DOG_BELIEVE_BONUS if GameState.has_upgrade("dog") else 0.0)
	for t: String in TARGETS:
		believe[t] = minf(cap, believe[t] + Balance.BLAME_RECOVERY * delta)
	if _pending >= 0.0:
		_pending -= delta
		if _pending < 0.0:
			GameState.lose_heart()
			Audio.play_sfx("buzzer")


func intercept_heart_loss() -> bool:
	if _pending >= 0.0:
		GameState.lose_heart()  # a second mistake while one is pending isn't absorbed
		return true
	_pending = Balance.BLAME_WINDOW
	say(TextBank.BLAME_PROMPT, MeshKit.CHILLI)
	return true


func on_shift_pressed(_side: String) -> void:
	if _pending < 0.0:
		return
	_pending = -1.0
	var who: String = TARGETS[_target]
	var cost: float = randf_range(Balance.BLAME_COST_MIN, Balance.BLAME_COST_MAX)
	if believe[who] >= cost:
		believe[who] -= cost
		say(TextBank.BLAME[who], MeshKit.TEAL)
		if who == "Kalyani":
			say(TextBank.KALYANI_SCOLD, MeshKit.CHILLI)
		Audio.play_sfx("bark" if who == "Dog" else "pop")
	else:
		believe[who] = 0.0
		say(TextBank.BLAME_FAIL, MeshKit.CHILLI)
		GameState.lose_heart()
		Audio.play_sfx("bark")
		ctx.scare_queue()


## Rotate the target each customer so one target can't be spammed.
func on_serve_done() -> void:
	_target = (_target + 1) % TARGETS.size()


func status_text() -> String:
	var who: String = TARGETS[_target]
	var s: String = "Blame target: %s (%d%%)" % [who, roundi(believe[who])]
	if _pending >= 0.0:
		s = "BLAME BUBBLE! SHIFT in %.1fs  ->  " % _pending + s
	return s
