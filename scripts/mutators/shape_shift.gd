class_name ShapeShift
extends ShiftMutator
## Day 7: orders change mid-serve, Kumar wears everything, Vatti Velu visits.

var _hero: float = 0.0
var _used: bool = false
var _velu_sent: bool = false
var velu_ok: bool = false


func _init() -> void:
	day_title = TextBank.DAY_TITLES[6]
	day_blurb = TextBank.DAY_HELP[6]


func _process(delta: float) -> void:
	if ctx == null:
		return
	if _hero > 0.0:
		_hero -= delta
		GameState.set_combo(maxi(GameState.combo, Balance.HERO_POWER_COMBO))
	if not _velu_sent and not GameState.endless_mode and ctx.elapsed() >= Balance.VELU_ARRIVAL:
		_velu_sent = true
		ctx.spawn_special("velu")


func modify_order(order: Order, ctype: String) -> void:
	if ctype != "velu" and randf() < Balance.SHAPE_CHANCE:
		order.set_meta("shape", true)


func on_shift_pressed(_side: String) -> void:
	if _used:
		say(TextBank.SHAPE.used)
		return
	_used = true
	_hero = Balance.HERO_POWER_TIME
	say(TextBank.SHAPE.hero, MeshKit.MUSTARD)
	Audio.play_sfx("combo")
	Juice.feedback(ctx.anna.global_position, "large")


func status_text() -> String:
	if _hero > 0.0:
		return "HERO MODE %.1fs" % _hero
	var s: String = "Hero power: %s" % ("used" if _used else "ready (SHIFT)")
	if _velu_sent:
		s += "   Velu: %s" % ("served!" if velu_ok else "waiting...")
	return s
