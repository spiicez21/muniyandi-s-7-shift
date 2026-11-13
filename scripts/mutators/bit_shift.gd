class_name BitShift
extends ShiftMutator
## Day 2: the glass is a 4-bit number. Tap +1, Left SHIFT << 1, Right SHIFT >> 1.

var value: int = 0


func _init() -> void:
	day_title = TextBank.DAY_TITLES[1]
	day_blurb = TextBank.DAY_HELP[1]


func modify_order(order: Order, _ctype: String) -> void:
	order.fill = randi_range(1, Balance.BIT_MAX)


func on_pour_tap() -> bool:
	if ctx.anna.station != Anna.KETTLE:
		return false
	_apply_value(value + 1, TextBank.BIT.tap)
	return true


func on_shift_pressed(side: String) -> void:
	if side == "left":
		_apply_value(value << 1, TextBank.BIT.left)
	elif side == "right":
		_apply_value(value >> 1, TextBank.BIT.right)


func _apply_value(v: int, text: String) -> void:
	if v > Balance.BIT_MAX:
		value = 0
		say(TextBank.BIT.overflow, MeshKit.CHILLI)
		Audio.play_sfx("buzzer")
		Juice.shake_camera(Balance.SHAKE_MILESTONE)
		ctx.force_red_serve()
		return
	value = v
	say(text, MeshKit.TEAL)
	Audio.play_sfx("tick", 1.0 + value * 0.05)


func modify_pour_quality(q: float) -> float:
	var front: Customer = ctx.front_customer()
	if front == null or front.order.fill == 0:
		return q
	var diff: int = absi(front.order.fill - value)
	if diff == 0:
		return q
	return minf(q, Balance.Q_GREEN - 0.05 - 0.1 * diff)


func on_serve_done() -> void:
	value = 0


func status_text() -> String:
	var bits: String = ""
	for i: int in range(3, -1, -1):
		bits += "#" if (value >> i) & 1 else "."
	var front: Customer = ctx.front_customer() if ctx else null
	var target: String = str(front.order.fill) if front and front.order.fill > 0 else "-"
	return "Glass [%s] = %d   Target: %s" % [bits, value, target]
