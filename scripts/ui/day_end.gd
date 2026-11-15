extends Control
## Day results as a reward sequence: banner, money counting up with coin ticks, a target
## bar that fills, stars that slam in one by one, then a big PASS / FAIL stamp + confetti.

const STAR_ON: Color = Color("#F2B632")
const STAR_OFF: Color = Color(0.35, 0.27, 0.2, 0.5)

var _money: Label
var _bar: ProgressBar
var _stars: Array[Label] = []
var _stamp: Label
var _btn: Button


func _ready() -> void:
	Audio.stop_music()
	var s: Dictionary = GameState.last_stats
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT)
	v.get_parent().custom_minimum_size = Vector2(820, 0)
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	UiKit.banner(head, "DAY %d  COMPLETE" % GameState.day, 30)
	UiKit.label(v, "Today's earnings", 22, MeshKit.DARK)
	_money = UiKit.label(v, "Rs 0", 64, Color("#2E7D4F"))
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 26)
	_bar.show_percentage = false
	_bar.max_value = s.target
	_bar.add_theme_stylebox_override("background", UiKit.sprite("progress_transparent", 10, 0))
	_bar.add_theme_stylebox_override("fill", UiKit.sprite("progress_green", 10, 0))
	v.add_child(_bar)
	UiKit.label(v, "Target Rs %d   ·   Tips Rs %d" % [s.target, s.tips], 20, MeshKit.DARK)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	v.add_child(row)
	UiKit.label(row, "Serves  %d" % s.serves, 22, MeshKit.DARK)
	UiKit.label(row, "Accuracy  %d%%" % roundi(s.accuracy * 100.0), 22, MeshKit.DARK)
	UiKit.label(row, "Kumar caught  %d / %d" % [s.kumar_caught, s.kumar_seen], 22, MeshKit.DARK)
	var star_row: HBoxContainer = HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 18)
	v.add_child(star_row)
	for i: int in 3:
		var st: Label = UiKit.label(star_row, "★", 84, STAR_OFF)
		st.add_theme_color_override("font_outline_color", Color("#3B2A20"))
		st.add_theme_constant_override("outline_size", 10)
		_stars.append(st)
	var hints: Label = UiKit.label(v, "★ target   ★ 80% accuracy   ★ no free tea for Kumar", 16, Color(0.3, 0.22, 0.16))
	hints.modulate.a = 0.8
	_stamp = UiKit.label(v, "", 40, MeshKit.TEAL)
	_stamp.add_theme_color_override("font_outline_color", Color.WHITE)
	_stamp.add_theme_constant_override("outline_size", 10)
	_btn = UiKit.button(v, TextBank.UI.continue + "  ▶", func() -> void:
		if s.passed:
			UiKit.go(self, "res://scenes/upgrade_shop.tscn")
		else:
			GameState.loss_reason = "velu" if s.get("velu_failed", false) else "target"
			UiKit.go(self, "res://scenes/game_over.tscn"))
	_btn.disabled = true
	_play(s)


func _play(s: Dictionary) -> void:
	await get_tree().create_timer(0.9).timeout
	# money counts up with rising coin ticks, bar fills alongside
	var earned: int = s.earned
	var steps: int = 30
	for k: int in steps + 1:
		var val: int = roundi(earned * float(k) / steps)
		_money.text = "Rs %d" % val
		_bar.value = mini(val, s.target)
		if k % 3 == 0:
			Audio.play_sfx("coin", 0.9 + float(k) / steps * 0.6)
		await get_tree().create_timer(0.035).timeout
	_money.pivot_offset = _money.size * 0.5
	Juice.pop_in(_money, 0.3)
	# stars slam in one at a time
	for i: int in s.stars:
		await get_tree().create_timer(0.35).timeout
		var st: Label = _stars[i]
		st.add_theme_color_override("font_color", STAR_ON)
		st.pivot_offset = st.size * 0.5
		st.scale = Vector2(2.2, 2.2)
		var tw: Tween = st.create_tween()
		tw.tween_property(st, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Audio.play_sfx("combo", 1.0 + i * 0.15)
		_burst(st.global_position + st.size * 0.5, 14)
	await get_tree().create_timer(0.45).timeout
	_stamp.text = ("STALL STAYS OPEN!" if s.passed else "NOT ENOUGH TODAY...")
	_stamp.add_theme_color_override("font_color", Color("#2E7D4F") if s.passed else Color("#B3261E"))
	_stamp.pivot_offset = _stamp.size * 0.5
	_stamp.scale = Vector2(2.5, 2.5)
	_stamp.rotation_degrees = -6.0
	var t2: Tween = _stamp.create_tween()
	t2.tween_property(_stamp, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.play_sfx("whistle" if s.passed else "buzzer", 1.2 if s.passed else 0.7)
	if s.passed:
		for j: int in 3:
			_burst(Vector2(get_viewport_rect().size.x * (0.25 + j * 0.25), get_viewport_rect().size.y * 0.15), 40)
	_btn.disabled = false
	_btn.grab_focus()


## 2D confetti burst at a screen position.
func _burst(at: Vector2, n: int) -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = at
	p.amount = n
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 1.4
	p.direction = Vector2.UP
	p.spread = 70.0
	p.initial_velocity_min = 260.0
	p.initial_velocity_max = 520.0
	p.gravity = Vector2(0, 900)
	p.angular_velocity_min = -720.0
	p.angular_velocity_max = 720.0
	p.scale_amount_min = 6.0
	p.scale_amount_max = 11.0
	var g: Gradient = Gradient.new()
	g.colors = PackedColorArray([MeshKit.MUSTARD, MeshKit.CHILLI, MeshKit.TEAL, Color("#E76F8B")])
	g.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	p.color_initial_ramp = g
	add_child(p)
	p.emitting = true
	get_tree().create_timer(2.0).timeout.connect(p.queue_free)
