class_name WorkShift
extends ShiftMutator
## Day 1: morning vs night shift. Energy drains; SHIFT drinks a strong chai.

const SKY_MORNING: Color = Color("#FFD9A0")
const SKY_NIGHT: Color = MeshKit.NIGHT

var energy: float = Balance.WORK_ENERGY_START
var cooldown: float = 0.0
var _night: bool = false


func _init() -> void:
	day_title = TextBank.DAY_TITLES[0]
	day_blurb = TextBank.DAY_HELP[0]


func _process(delta: float) -> void:
	if ctx == null:
		return
	var drain: float = (Balance.WORK_ENERGY_START - Balance.WORK_ENERGY_END) / Balance.SERVICE_TIME
	energy = maxf(0.0, energy - drain * delta)
	cooldown = maxf(0.0, cooldown - delta)
	var t: float = ctx.progress()
	ctx.set_sky(SKY_MORNING.lerp(SKY_NIGHT, t))
	ctx.anna.set_sleepy(1.0 - energy / Balance.WORK_ENERGY_START)
	if not _night and t >= 0.5:
		_night = true
		say(TextBank.WORK.night)


func on_shift_pressed(_side: String) -> void:
	if cooldown > 0.0:
		say(TextBank.WORK.cooldown, MeshKit.CHILLI)
		return
	energy = minf(Balance.WORK_ENERGY_START, energy + Balance.WORK_BOOST)
	cooldown = Balance.WORK_BOOST_COOLDOWN
	say(TextBank.WORK.boost, MeshKit.TEAL)
	Audio.play_sfx("pour", 1.4)
	Juice.jelly(ctx.anna)


func green_mult() -> float:
	return lerpf(Balance.WORK_GREEN_MIN, 1.0, clampf(energy / Balance.WORK_ENERGY_START, 0.0, 1.0))


func patience_mult() -> float:
	return Balance.WORK_NIGHT_PATIENCE if _night else 1.0


func tip_mult() -> float:
	return Balance.WORK_NIGHT_TIP if _night else 1.0


func status_text() -> String:
	var cd: String = "ready" if cooldown <= 0.0 else "%ds" % ceili(cooldown)
	return "%s  Energy %d%%  Boost: %s" % ["NIGHT" if _night else "MORNING", roundi(energy), cd]
