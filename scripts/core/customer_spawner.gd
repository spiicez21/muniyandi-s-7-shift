class_name CustomerSpawner
extends Node3D
## Spawns customers into a queue lane in front of the counter.

signal customer_spawned(customer: Customer)
signal queue_changed

const FRONT: Vector3 = Vector3(0.0, 0.0, 1.9)
const STEP: Vector3 = Vector3(1.45, 0.0, 0.35)
const ENTRY: Vector3 = Vector3(9.0, 0.0, 2.6)
const FRIEND_INTERVAL: float = 20.0

var day: int = 1
var running: bool = false
var mutators: Array[ShiftMutator] = []
var queue: Array[Customer] = []
var max_queue: int = Balance.QUEUE_MAX
var no_kumar: bool = false
var _timer: float = 1.0
var _kumar_cooldown: float = 0.0
var _friends_left: int = 0
var _friend_timer: float = FRIEND_INTERVAL


func start(for_day: int, muts: Array[ShiftMutator]) -> void:
	day = for_day
	mutators = muts
	running = true
	_timer = 1.0
	if day >= Balance.DAYS and not GameState.endless_mode and GameState.free_teas_given >= Balance.FOOLED_FREE_TEAS:
		_friends_left = Balance.FOOLED_FRIENDS


func _process(delta: float) -> void:
	_kumar_cooldown = maxf(0.0, _kumar_cooldown - delta)
	if not running:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = _interval()
		_spawn_random()
	if _friends_left > 0:
		_friend_timer -= delta
		if _friend_timer <= 0.0 and queue.size() < Balance.QUEUE_MAX:
			_friend_timer = FRIEND_INTERVAL
			_friends_left -= 1
			spawn("kumar")


func _interval() -> float:
	var t: float = Balance.spawn_interval(day)
	if GameState.has_upgrade("banner"):
		t *= Balance.BANNER_SPAWN_MULT
	for m: ShiftMutator in mutators:
		t /= m.spawn_mult()
	return maxf(t, Balance.SPAWN_INTERVAL_MIN * 0.5)


func _spawn_random() -> void:
	if queue.size() >= max_queue:
		return
	for m: ShiftMutator in mutators:
		var forced: String = m.spawn_override()
		if forced != "":
			spawn(forced)
			return
	if not no_kumar and _kumar_cooldown <= 0.0 and _active_kumars() < _max_kumars() and randf() < Balance.kumar_chance(day):
		spawn("kumar")
		return
	spawn(_weighted_type())


func _weighted_type() -> String:
	var pool: Array = []
	var total: int = 0
	for row: Array in Balance.CUSTOMER_TABLE:
		if day >= row[2]:
			pool.append(row)
			total += row[1]
	var r: int = randi() % total
	for row: Array in pool:
		r -= row[1]
		if r < 0:
			return row[0]
	return "normal"


func _max_kumars() -> int:
	return 2 if day >= Balance.DAYS or GameState.free_teas_given >= Balance.FOOLED_FREE_TEAS else 1


func _active_kumars() -> int:
	var n: int = 0
	for c: Customer in queue:
		if c.is_kumar():
			n += 1
	return n


func patience_for(ctype: String) -> float:
	var p: float = Balance.PATIENCE.get(ctype, 20.0)
	p *= 1.0 - Balance.PATIENCE_DAY_SCALE * (day - 1)
	if GameState.has_upgrade("radio"):
		p *= Balance.RADIO_PATIENCE_MULT
	for m: ShiftMutator in mutators:
		p *= m.patience_mult()
	return p


func spawn(ctype: String) -> Customer:
	var order: Order = Order.random(day, ctype)
	for m: ShiftMutator in mutators:
		m.modify_order(order, ctype)
	var c: Customer
	if ctype == "kumar":
		var k: FreeloaderKumar = FreeloaderKumar.new()
		var fog: bool = false
		for m: ShiftMutator in mutators:
			if m.has_method("is_fog") and m.is_fog():
				fog = true
		var tell: float = Balance.KUMAR_TELL_TIME_BELL if GameState.has_upgrade("bell") else Balance.KUMAR_TELL_TIME
		k.setup_costume(FreeloaderKumar.pick_costume(day if day < Balance.DAYS else 99, fog), tell)
		c = k
	else:
		c = Customer.new()
	if ctype == "ghost":
		order.tip_mult = Balance.GHOST_TIP_MULT
	elif ctype == "hero":
		order.tip_mult = Balance.HERO_TIP_MULT
	c.setup(ctype, order, patience_for(ctype))
	if order.has_meta("shape"):
		c.pending_change = Balance.SHAPE_DELAY
	c.position = ENTRY
	add_child(c)
	queue.append(c)
	c.tree_exiting.connect(_on_customer_gone.bind(c))
	_relayout()
	customer_spawned.emit(c)
	return c


## Called when a customer starts leaving so the queue shuffles forward at once.
func remove(c: Customer) -> void:
	if queue.has(c):
		queue.erase(c)
		if c.is_kumar():
			_kumar_cooldown = maxf(_kumar_cooldown, 3.0)
		_relayout()


func chase_cooldown() -> void:
	_kumar_cooldown = Balance.KUMAR_CHASE_COOLDOWN


func _on_customer_gone(c: Customer) -> void:
	remove(c)


func front() -> Customer:
	return queue[0] if not queue.is_empty() else null


func set_paused(p: bool) -> void:
	for c: Customer in queue:
		c.paused = p


func _relayout() -> void:
	for i: int in queue.size():
		queue[i].at_front = i == 0
		queue[i].refresh_bubble()
		queue[i].hop_to(FRONT + STEP * i)
	queue_changed.emit()


func clear_all() -> void:
	running = false
	for c: Customer in queue.duplicate():
		c.leave(false)
	queue.clear()
