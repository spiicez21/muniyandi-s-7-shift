class_name Service
extends Node3D
## Main gameplay scene. Builds the world, wires signals and exposes a small
## API that mutators use (say, set_sky, slide_cart, fine, ...).

const CAMERA_POS: Vector3 = Vector3(3.4, 5.9, 8.2)  # tilted to show the side wall and roof
const CAMERA_LOOK: Vector3 = Vector3(0.4, 0.9, 0.3)
const CART_HIDE_X: float = -9.0

var anna: Anna
var spawner: CustomerSpawner
var days: DayManager
var counter: Counter
var hud: Hud
var camera: Camera3D
var _env: Environment
var _atmos: Atmosphere
var _cart: Node3D
var _ending: bool = false
var _tutorial: bool = false
var _tutorial_done: int = 0
const TUTORIAL_SERVES: int = 3


func _ready() -> void:
	_build_world()
	days = DayManager.new()
	days.name = "DayManager"
	add_child(days)
	days.setup(GameState.day)
	spawner = CustomerSpawner.new()
	spawner.name = "CustomerSpawner"
	add_child(spawner)
	anna = Anna.new()
	anna.name = "Anna"
	anna.position = Vector3(0, 0, -0.9)
	_cart.add_child(anna)
	hud = Hud.new()
	add_child(hud)
	counter = Counter.new()
	add_child(counter)
	counter.wire(self, anna, hud.meter, spawner, days)
	hud.bind(anna, counter)
	_tutorial = GameState.day == 1 and not GameState.endless_mode and not SaveData.data.get("tutorial_done", false)
	if _tutorial:
		spawner.max_queue = 1
		spawner.no_kumar = true
		hud.set_tutorial(1, TUTORIAL_SERVES)
		counter.serve_resolved.connect(_on_tutorial_serve)
	add_child(PauseMenu.new())
	if OS.is_debug_build():
		add_child(DebugPanel.new())
	spawner.customer_spawned.connect(_on_customer_spawned)
	days.day_finished.connect(_on_day_finished)
	GameState.run_lost.connect(_on_run_lost)
	GameState.combo_changed.connect(_on_combo_changed)
	GameState.reset_for_day()
	days.begin(self)
	spawner.start(GameState.day + GameState.endless_wave, days.mutators)
	hud.setup_day(days)
	Audio.start_music()
	Audio.play_track("day")
	Audio.start_ambience()


func _build_world() -> void:
	_atmos = Atmosphere.build(self)
	_env = _atmos.env
	camera = Camera3D.new()
	camera.fov = 50.0
	add_child(camera)
	camera.look_at_from_position(CAMERA_POS, CAMERA_LOOK)
	Juice.set_camera(camera)
	var parts: Dictionary = StageBuilder.build(self)
	_cart = parts.cart
	SignBoard.build_all(self, _cart)
	SignBoard.posters(_cart)
	add_child(AmbientLife.new())
	var fx: WorldFx = WorldFx.new()
	fx.setup(_cart)
	add_child(fx)
	Atmosphere.stall_lights(_cart)
	var mirror: PuddleReflection = PuddleReflection.new()
	mirror.setup(camera)
	add_child(mirror)
	SurfaceFx.set_reflection(mirror.get_texture())
	Atmosphere.add_grade(self)


## Full-screen grade between the 3D view and the HUD (HUD uses layer 1+).
func _add_color_grade() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 0
	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/color_grade.gdshader")
	rect.material = m
	layer.add_child(rect)
	add_child(layer)


func _process(delta: float) -> void:
	var paused: bool = false
	for m: ShiftMutator in days.mutators:
		paused = paused or m.patience_paused()
	spawner.set_paused(paused or _tutorial)  # tutorial: no patience pressure
	spawner.running = days.running and days.elapsed < days.duration
	days.tick(0.0 if _tutorial else delta, spawner.queue.is_empty())  # tutorial: day clock waits
	hud.update_status(days)
	_update_guide()
	if Input.is_action_just_pressed("shift_left"):
		days.route_shift("left")
	elif Input.is_action_just_pressed("shift_right"):
		days.route_shift("right")
	if Input.is_action_just_pressed("flag_kumar"):
		_flag_front()


func _on_customer_spawned(c: Customer) -> void:
	c.left_angry.connect(_on_left_angry)
	if c is FreeloaderKumar:
		days.stats.kumar_seen += 1
		var k: FreeloaderKumar = c
		k.chased.connect(_on_kumar_chased)
		k.drank_free.connect(_on_kumar_free)
		k.stole_cup.connect(_on_kumar_stole)


## Called by Counter for paying customers.
func pay_customer(c: Customer, q: float, zone: String, caught_change: bool) -> void:
	var tip_mult: float = c.order.tip_mult
	var money_mult: float = 1.0
	for m: ShiftMutator in days.mutators:
		tip_mult *= m.tip_mult()
		money_mult *= m.money_mult()
	var result: Dictionary = Scoring.calc(c.order.price(), q, GameState.combo, tip_mult)
	var money: int = roundi(result.money * money_mult)
	var tip: int = result.tip
	var pos: Vector3 = c.global_position + Vector3.UP * 2.4
	match zone:
		"green":
			GameState.set_combo(GameState.combo + 1)
			var perfect: bool = q >= 0.95
			if perfect:  # the big moment: gold text, freeze-frame, double confetti, flash
				Juice.float_text(pos + Vector3.UP * 0.3, "PERFECT CHAI!", Color("#FFD34D"), 84)
				Juice.hit_stop(Balance.HIT_STOP * 1.6)
				Audio.play_sfx("combo", 1.3)
			else:
				Juice.float_text(pos, TextBank.pick(TextBank.GREEN), MeshKit.GREEN_OK.darkened(0.2))
			Juice.feedback(pos, "medium")
			Juice.celebrate(c.global_position + Vector3.UP * 1.6, 2 if perfect else 1)
			if GameState.combo == Balance.STREAK_BONUS_COMBO:
				money += Balance.STREAK_BONUS
		"yellow":
			Juice.float_text(pos, TextBank.pick(TextBank.YELLOW), MeshKit.MUSTARD.darkened(0.2))
		"red":
			GameState.set_combo(0)
			Juice.float_text(pos, TextBank.pick(TextBank.RED), MeshKit.CHILLI)
			Audio.play_sfx("buzzer")
			_heart_loss()
	if caught_change and zone != "red":
		money += Balance.SHAPE_BONUS
		Juice.float_text(pos + Vector3.UP * 0.5, TextBank.SHAPE.caught, MeshKit.TEAL)
	if c.type == "velu" and zone == "green":
		for m: ShiftMutator in days.mutators:
			if m is ShapeShift:
				(m as ShapeShift).velu_ok = true
	days.record_serve(zone, money, tip)
	if money + tip > 0:
		GameState.add_money(money + tip)
		Juice.coin_fly(c.global_position + Vector3.UP, clampi((money + tip) / 10, 1, 6))
		Audio.play_sfx("coin", 1.0 + minf(GameState.combo, 12) * 0.045)  # pitch climbs with the combo
		Juice.float_text(pos + Vector3(0.9, -0.4, 0), "+Rs %d" % (money + tip), MeshKit.MUSTARD.darkened(0.25), 44)


func _heart_loss() -> void:
	for m: ShiftMutator in days.mutators:
		if m.intercept_heart_loss():
			return
	GameState.lose_heart()
	Juice.shake_camera(Balance.SHAKE_MILESTONE)


func _on_left_angry(c: Customer) -> void:
	spawner.remove(c)
	if c.is_kumar():
		return
	GameState.set_combo(0)
	_heart_loss()
	Audio.play_sfx("buzzer", 0.8)


func _on_kumar_chased(_k: FreeloaderKumar) -> void:
	GameState.kumar_chased += 1
	days.stats.kumar_caught += 1
	spawner.chase_cooldown()
	Audio.play_sfx("horn")


func _on_kumar_free(_k: FreeloaderKumar) -> void:
	GameState.free_teas_given += 1
	days.stats.free_today += 1


func _on_kumar_stole(k: FreeloaderKumar) -> void:
	spawner.remove(k)
	GameState.set_combo(0)
	Audio.play_sfx("buzzer", 1.3)


func _flag_front() -> void:
	var c: Customer = spawner.front()
	if c == null:
		return
	if c is FreeloaderKumar:
		say(TextBank.KUMAR_FLAGGED, MeshKit.TEAL)
		spawner.remove(c)
		(c as FreeloaderKumar).chase_off()
	else:
		GameState.set_combo(0)
		Juice.float_text(c.global_position + Vector3.UP * 2.6, TextBank.FLAG_WRONG, MeshKit.CHILLI)


func _on_combo_changed(combo: int) -> void:
	Audio.set_combo_layers(combo)
	if TextBank.COMBO.has(combo):
		say(TextBank.COMBO[combo], MeshKit.MUSTARD)
		Audio.play_sfx("combo")
		Juice.feedback(anna.global_position + Vector3.UP * 2.0, "large")


func _on_day_finished(stats: Dictionary) -> void:
	if _ending:
		return
	_ending = true
	GameState.last_stats = stats
	spawner.clear_all()
	Audio.play_sfx("whistle")
	await get_tree().create_timer(1.2).timeout
	if GameState.endless_mode:
		GameState.endless_wave += 1
		get_tree().change_scene_to_file("res://scenes/service.tscn")
	else:
		GameState.stars_by_day.append(stats.stars)
		get_tree().change_scene_to_file("res://scenes/day_end.tscn")


func _on_run_lost(_reason: String) -> void:
	if _ending:
		return
	_ending = true
	days.running = false
	spawner.clear_all()
	Audio.play_sfx("buzzer", 0.6)
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")


# --- Mutator API -----------------------------------------------------------

func say(text: String, color: Color = MeshKit.NIGHT) -> void:
	Juice.float_text(anna.global_position + Vector3.UP * 2.0, text, color, 40)


func progress() -> float:
	return clampf(days.elapsed / days.duration, 0.0, 1.0)


func elapsed() -> float:
	return days.elapsed


func front_customer() -> Customer:
	return spawner.front()


func force_red_serve() -> void:
	counter.force_red()


func set_sky(c: Color) -> void:
	_atmos.set_tint(c)


func set_wobble(amount: float) -> void:
	camera.rotation.z = amount


func slide_cart(hide: bool) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(_cart, "position:x", CART_HIDE_X if hide else 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.play_sfx("clunk")


func fine(fraction: float) -> void:
	var amount: int = roundi(days.stats.earned * fraction)
	days.stats.earned -= amount
	GameState.add_money(-amount)
	say("-Rs %d" % amount, MeshKit.CHILLI)


func relabel_orders() -> void:
	for c: Customer in spawner.queue:
		for m: ShiftMutator in days.mutators:
			if m.has_method("relabel"):
				m.relabel(c.order)
		c.refresh_bubble()


func scare_queue() -> void:
	var c: Customer = spawner.front()
	if c != null:
		spawner.remove(c)
		c.leave(false)


func spawn_special(ctype: String) -> void:
	spawner.spawn(ctype)


## Day 1 guided tutorial: one calm customer at a time, no timers, until 3 good serves.
func _on_tutorial_serve(zone: String) -> void:
	if not _tutorial:
		return
	if zone != "red":
		_tutorial_done += 1
	if _tutorial_done >= TUTORIAL_SERVES:
		_tutorial = false
		spawner.max_queue = Balance.QUEUE_MAX
		spawner.no_kumar = false
		SaveData.data.tutorial_done = true
		SaveData.save()
		hud.set_tutorial(0, 0)
		say("Tutorial done! The real rush begins...", MeshKit.MUSTARD)
		Juice.feedback(anna.global_position + Vector3.UP * 2.0, "large")
	else:
		hud.set_tutorial(_tutorial_done + 1, TUTORIAL_SERVES)


## Bouncing arrow over the station the player should walk to next (hidden once there).
var _guide: Label3D


func _update_guide() -> void:
	if _guide == null:
		_guide = Label3D.new()
		_guide.text = "▼"
		_guide.font_size = 120
		_guide.pixel_size = 0.006
		_guide.modulate = Color("#FFD34D")
		_guide.outline_modulate = Color("#3B2A20")
		_guide.outline_size = 22
		_guide.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_guide.no_depth_test = true
		_cart.add_child(_guide)
	var target: int = hud.next_station
	_guide.visible = target >= 0 and target != anna.station and not anna.is_pouring()
	if _guide.visible:
		var bob: float = absf(sin(Time.get_ticks_msec() * 0.006)) * 0.25
		_guide.position = Vector3(Anna.STATION_X[target], 2.05 + bob, -0.1)
