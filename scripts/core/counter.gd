class_name Counter
extends Node
## Serve flow: sugar/snack taps, pour, resolve the cup against the front customer.

signal serve_resolved(zone: String)
signal tray_changed(sugar: int, snack: bool)

var anna: Anna
var meter: PourMeter
var spawner: CustomerSpawner
var days: DayManager
var service: Node
var sugar: int = 0
var snack: bool = false


func wire(p_service: Node, p_anna: Anna, p_meter: PourMeter, p_spawner: CustomerSpawner, p_days: DayManager) -> void:
	service = p_service
	anna = p_anna
	meter = p_meter
	spawner = p_spawner
	days = p_days
	anna.tapped.connect(_on_tap)
	anna.pour_started.connect(_on_pour_started)
	anna.pour_released.connect(_on_pour_released)


func _pour_allowed() -> bool:
	for m: ShiftMutator in days.mutators:
		if not m.pour_enabled():
			return false
	return days.running or days.elapsed >= days.duration


func _on_tap(station: int) -> void:
	for m: ShiftMutator in days.mutators:
		if m.on_pour_tap():
			return
	match station:
		Anna.SUGAR:
			sugar = (sugar % Balance.MAX_SUGAR) + 1
			service.say("%s x%d" % [TextBank.UI.sugar, sugar], MeshKit.CREAM.darkened(0.4))
			Audio.play_sfx("tick", 1.0 + sugar * 0.15)
			tray_changed.emit(sugar, snack)
		Anna.SNACK:
			snack = not snack
			service.say(TextBank.UI.snack + (" +" if snack else " -"), MeshKit.MUSTARD.darkened(0.3))
			Audio.play_sfx("pop")
			tray_changed.emit(sugar, snack)


func _on_pour_started() -> void:
	if spawner.front() == null:
		service.say(TextBank.UI.no_customer, MeshKit.CHILLI)
		anna.cancel_pour()
		return
	if not _pour_allowed():
		service.say(TextBank.UI.pour_blocked, MeshKit.CHILLI)
		anna.cancel_pour()
		return
	var green: float = Balance.GREEN_WIDTH * (Balance.KETTLE_GREEN_MULT if GameState.has_upgrade("kettle") else 1.0)
	var speed: float = Balance.marker_speed(days.day)
	for m: ShiftMutator in days.mutators:
		green *= m.green_mult()
		speed *= m.speed_mult()
	meter.start(speed, green)
	Audio.play_sfx("pour")


func _on_pour_released() -> void:
	if not meter.is_active():
		return
	var q: float = meter.release()
	resolve(q)


func force_red() -> void:
	meter.cancel()
	anna.cancel_pour()
	if spawner.front() != null:
		resolve(0.0, true)


func resolve(raw_q: float, forced: bool = false) -> void:
	var c: Customer = spawner.front()
	if c == null:
		return
	var q: float = raw_q
	if not forced:
		for m: ShiftMutator in days.mutators:
			q = m.modify_pour_quality(q)
		var sweet_ok: bool = GameState.has_upgrade("stirrer") or sugar == c.order.sweetness
		if not sweet_ok:
			q -= Balance.SWEETNESS_PENALTY
		if c.order.snack != "" and not snack:
			q -= Balance.MISSING_SNACK_PENALTY
	q = clampf(q, 0.0, 1.0)
	var zone: String = Scoring.zone(q)
	var caught_change: bool = c.order_was_changed and sugar == c.order.sweetness
	spawner.remove(c)
	_spawn_cup(c, zone)
	if c.is_kumar():
		c.receive_serve(q)
	else:
		service.pay_customer(c, q, zone, caught_change)
		c.receive_serve(q)
	sugar = 0
	snack = false
	tray_changed.emit(sugar, snack)
	for m: ShiftMutator in days.mutators:
		m.on_serve_done()
	serve_resolved.emit(zone)


func _spawn_cup(c: Customer, zone: String) -> void:
	var cup: Node3D = ModelLib.cup(c.get_parent() as Node3D, c.order.color())
	cup.position = c.position + Vector3(0, 1.0, -0.5)
	Juice.pop_in(cup, 0.2)
	Juice.squash(cup, 0.3)
	Audio.play_sfx("clink" if zone != "red" else "buzzer")
	var tw: Tween = cup.create_tween()
	tw.tween_interval(0.5)
	tw.tween_callback(Juice.pop_out.bind(cup))
