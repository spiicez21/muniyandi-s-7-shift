class_name PositionShift
extends ShiftMutator
## Day 3: siren events. Press SHIFT within the window to slide the cart away.

var _next: int = 0
var _window: float = -1.0
var _hidden: float = 0.0
var fails: int = 0


func _init() -> void:
	day_title = TextBank.DAY_TITLES[2]
	day_blurb = TextBank.DAY_HELP[2]


func _process(delta: float) -> void:
	if ctx == null:
		return
	if _next < Balance.SIREN_TIMES.size() and ctx.elapsed() >= Balance.SIREN_TIMES[_next] and _window < 0.0:
		_next += 1
		_window = Balance.SIREN_WINDOW
		say(TextBank.SIREN.warn, MeshKit.CHILLI)
		Audio.play_sfx("siren")
	if _window >= 0.0:
		_window -= delta
		if _window < 0.0:
			_fail()
	if _hidden > 0.0:
		_hidden -= delta
		if _hidden <= 0.0:
			ctx.slide_cart(false)


func on_shift_pressed(_side: String) -> void:
	if _window < 0.0:
		return
	_window = -1.0
	_hidden = Balance.SIREN_HIDE
	ctx.slide_cart(true)
	say(TextBank.SIREN.ok, MeshKit.TEAL)
	Audio.play_sfx("whistle", 1.3)


func _fail() -> void:
	fails += 1
	say(TextBank.SIREN.fail, MeshKit.CHILLI)
	Audio.play_sfx("buzzer")
	Juice.shake_camera(Balance.SHAKE_MILESTONE)
	ctx.fine(Balance.SIREN_FINE)
	if fails >= Balance.SIREN_FAILS_TO_LOSE:
		GameState.lose_run("siren")
	else:
		GameState.lose_heart()


func pour_enabled() -> bool:
	return _hidden <= 0.0


func patience_paused() -> bool:
	return _hidden > 0.0


func status_text() -> String:
	if _window >= 0.0:
		return "SIREN! Press SHIFT: %.1fs" % _window
	if _hidden > 0.0:
		return "Hiding behind the wall..."
	return "Sirens survived: %d/%d   Misses: %d" % [_next - fails, Balance.SIREN_TIMES.size(), fails]
