extends Control
## Ending: title banner, a big emblem for the ending, the scene + reveal line, the run's
## grade stamped in, then credits. Win endings get confetti; the debt ending gets a retry.

const EMBLEM: Dictionary = {
	"strict": ["S", "#2E5E8C"], "kind": ["♥", "#B3261E"], "fooled": ["?!", "#C99245"], "failed": ["X", "#5A4A40"],
}


func _ready() -> void:
	var e: String = GameState.ending if TextBank.ENDING_TITLES.has(GameState.ending) else "kind"
	var won: bool = e != "failed"
	if won:
		SaveData.record_ending(e, GameState.total_stars())
	var v: VBoxContainer = UiKit.screen(self, MeshKit.TEAL if won else MeshKit.CHILLI.darkened(0.3))
	v.get_parent().custom_minimum_size = Vector2(820, 0)
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	UiKit.banner(head, ("THE END  ·  " if won else "") + TextBank.ENDING_TITLES[e].to_upper(), 30)
	var em: CenterContainer = CenterContainer.new()
	v.add_child(em)
	var b: PanelContainer = UiKit.badge(em, EMBLEM[e][0], Color(EMBLEM[e][1]), 54)
	b.custom_minimum_size = Vector2(120, 120)
	UiKit.label(v, TextBank.ENDING_SCENES[e], 22, MeshKit.DARK)
	var quote: PanelContainer = PanelContainer.new()
	quote.add_theme_stylebox_override("panel", UiKit.sprite("panel_brown_dark", 22, 16))
	UiKit.label(quote, TextBank.REVEAL[e], 22, MeshKit.CREAM)
	v.add_child(quote)
	var bar: ProgressBar = UiKit.progress(v, Balance.DEBT_TOTAL, "progress_green" if won else "progress_red", 24)
	bar.value = mini(GameState.debt_repaid, Balance.DEBT_TOTAL)
	UiKit.label(v, "Repaid Rs %d / %d   ·   Free teas given  %d" % [GameState.debt_repaid, Balance.DEBT_TOTAL, GameState.free_teas_given], 20, MeshKit.DARK)
	var grade: Label = null
	if won:
		var row: HBoxContainer = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 30)
		v.add_child(row)
		UiKit.label(row, "Stars  %d" % GameState.total_stars(), 24, MeshKit.DARK)
		grade = UiKit.label(row, "GRADE %s" % GameState.grade(), 44, Color("#B3261E"))
		UiKit.label(row, "Peak combo  x%d" % GameState.peak_combo, 24, MeshKit.DARK)
		UiKit.label(v, TextBank.SEQUEL_HOOK, 17, Color(0.3, 0.22, 0.16))
		UiKit.label(v, "Endless Night unlocked!", 22, Color("#2E7D4F"))
		var c: Button = UiKit.button(v, "Roll credits  ▶", func() -> void: UiKit.go(self, "res://scenes/credits.tscn"))
		c.grab_focus()
	else:
		var r: Button = UiKit.button(v, "Try the week again  ▶", func() -> void:
			GameState.reset_run()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
		r.grab_focus()
	UiKit.button(v, TextBank.UI.menu, func() -> void: UiKit.go(self, "res://scenes/main_menu.tscn"))
	Audio.play_sfx("whistle", 1.2 if won else 0.6)
	if won:
		_celebrate(grade)


func _celebrate(grade: Label) -> void:
	await get_tree().create_timer(1.2).timeout
	if grade:
		grade.pivot_offset = grade.size * 0.5
		grade.scale = Vector2(2.4, 2.4)
		grade.create_tween().tween_property(grade, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
		Audio.play_sfx("combo")
	for k: int in 4:
		var p: CPUParticles2D = CPUParticles2D.new()
		p.position = Vector2(get_viewport_rect().size.x * (0.15 + k * 0.23), get_viewport_rect().size.y * 0.1)
		p.amount = 50
		p.one_shot = true
		p.explosiveness = 0.9
		p.lifetime = 2.0
		p.direction = Vector2.DOWN
		p.spread = 60.0
		p.initial_velocity_min = 120.0
		p.initial_velocity_max = 380.0
		p.gravity = Vector2(0, 500)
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
		await get_tree().create_timer(0.25).timeout
