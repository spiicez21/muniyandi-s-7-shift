class_name RealityShift
extends ShiftMutator
## Day 4: CLEAR vs FOG. Fog: icy fast pour, lying labels, ghosts (tip x3), pay x2.
# TODO(jam): milk bouncing ball cut (docs/07 cut list item 6).

const FOG_SKY: Color = Color("#8E7FB8")
const CLEAR_SKY: Color = Color("#BFE3F2")

var fog: bool = false
var meter: float = 0.0
var _stun: float = 0.0


func _init() -> void:
	day_title = TextBank.DAY_TITLES[3]
	day_blurb = TextBank.DAY_HELP[3]


func on_day_start(service: Node) -> void:
	super.on_day_start(service)
	ctx.set_sky(CLEAR_SKY)


func _process(delta: float) -> void:
	if ctx == null:
		return
	_stun = maxf(0.0, _stun - delta)
	if fog:
		meter += delta / Balance.FOG_FILL_TIME
		ctx.set_wobble(sin(Time.get_ticks_msec() * 0.003) * 0.03)
		if meter >= 1.0:
			_toggle(false)
			_stun = Balance.FOG_STUN
			ctx.anna.stun(Balance.FOG_STUN)
			say(TextBank.FOG.stun, MeshKit.CHILLI)
	else:
		meter = maxf(0.0, meter - delta / Balance.FOG_FILL_TIME)


func on_shift_pressed(_side: String) -> void:
	if _stun > 0.0:
		return
	_toggle(not fog)


func _toggle(on: bool) -> void:
	fog = on
	ctx.set_sky(FOG_SKY if fog else CLEAR_SKY)
	ctx.set_wobble(0.0)
	ctx.relabel_orders()
	say(TextBank.FOG.fog if fog else TextBank.FOG.clear, FOG_SKY if fog else MeshKit.TEAL)
	Audio.play_sfx("whistle", 0.6 if fog else 1.2)


func modify_order(order: Order, _ctype: String) -> void:
	relabel(order)


func relabel(order: Order) -> void:
	order.label_override = TextBank.FOG_LABEL_SWAP.get(order.drink, "") if fog else ""


func spawn_override() -> String:
	return "ghost" if fog and randf() < Balance.GHOST_CHANCE else ""


func speed_mult() -> float:
	return Balance.FOG_ICE_SPEED if fog else 1.0


func money_mult() -> float:
	return Balance.FOG_PAY_MULT if fog else 1.0


func pour_enabled() -> bool:
	return _stun <= 0.0


func is_fog() -> bool:
	return fog


func status_text() -> String:
	return "%s   Fog meter %d%%" % ["FOG" if fog else "CLEAR", roundi(meter * 100.0)]
