extends Control
## Midnight transition: the street sinks into night, Paati Kettle's steam rises, the whistle
## builds to a flash and shake, then the next SHIFT is revealed on a hanging banner.

var _night: ColorRect
var _lines: VBoxContainer
var _steam: CPUParticles2D


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(Backdrop.new())
	_night = ColorRect.new()
	_night.color = Color(0.03, 0.04, 0.12, 0.0)
	_night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_night)
	_steam = CPUParticles2D.new()
	_steam.amount = 60
	_steam.lifetime = 3.0
	_steam.emitting = false
	_steam.direction = Vector2.UP
	_steam.spread = 18.0
	_steam.gravity = Vector2(0, -40)
	_steam.initial_velocity_min = 60.0
	_steam.initial_velocity_max = 120.0
	_steam.scale_amount_min = 1.2
	_steam.scale_amount_max = 3.0
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.35))
	g.set_color(1, Color(1, 1, 1, 0.0))
	_steam.color_ramp = g
	var puff: GradientTexture2D = GradientTexture2D.new()  # soft round puff instead of a square
	var pg: Gradient = Gradient.new()
	pg.set_color(0, Color(1, 1, 1, 1))
	pg.set_color(1, Color(1, 1, 1, 0))
	puff.gradient = pg
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	puff.width = 64
	puff.height = 64
	_steam.texture = puff
	add_child(_steam)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_lines = VBoxContainer.new()
	_lines.add_theme_constant_override("separation", 18)
	_lines.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(_lines)
	resized.connect(func() -> void: _steam.position = Vector2(size.x * 0.5, size.y * 0.78))
	_steam.position = Vector2(get_viewport_rect().size.x * 0.5, get_viewport_rect().size.y * 0.78)
	_play()


func _say(text: String, size: int, color: Color) -> Label:
	var l: Label = UiKit.label(_lines, text, size, color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	l.add_theme_constant_override("outline_size", 10)
	l.modulate.a = 0.0
	l.create_tween().tween_property(l, "modulate:a", 1.0, 0.6)
	return l


func _play() -> void:
	var next: int = mini(GameState.day + 1, Balance.DAYS)
	create_tween().tween_property(_night, "color:a", 0.62, 1.4)
	Audio.play_sfx("tick", 0.5)
	await get_tree().create_timer(0.8).timeout
	_say("Midnight.", 54, Color("#E8E2D2"))
	await get_tree().create_timer(1.1).timeout
	_steam.emitting = true
	_say("Paati Kettle begins to whistle...", 32, Color("#FFD9A0"))
	for k: int in 3:
		Audio.play_sfx("whistle", 0.8 + k * 0.25)
		await get_tree().create_timer(0.45).timeout
	# the SHIFT: flash + shake the whole screen
	var flash: ColorRect = ColorRect.new()
	flash.color = Color(1, 0.95, 0.8, 0.9)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	flash.create_tween().tween_property(flash, "color:a", 0.0, 0.7)
	var shake: Tween = create_tween()
	for k: int in 8:
		shake.tween_property(_lines, "position:x", _lines.position.x + (12 if k % 2 == 0 else -12), 0.03)
	shake.tween_property(_lines, "position:x", _lines.position.x, 0.03)
	Audio.play_sfx("combo", 0.7)
	for c: Node in _lines.get_children():
		c.queue_free()
	await get_tree().create_timer(0.3).timeout
	_say("...and the world SHIFTS.", 34, Color("#E8E2D2"))
	await get_tree().create_timer(0.7).timeout
	var hb: CenterContainer = CenterContainer.new()
	_lines.add_child(hb)
	var ban: Control = UiKit.banner(hb, "DAY %d  ·  %s" % [next, TextBank.DAY_TITLES[next - 1].to_upper()], 34)
	ban.pivot_offset = ban.size * 0.5
	Juice.pop_in(ban, 0.5)
	_say(TextBank.DAY_INTRO[next - 1], 24, Color("#FFD9A0"))
	await get_tree().create_timer(0.6).timeout
	var b: Button = UiKit.button(_lines, "Sleep till morning  ▶", func() -> void:
		GameState.day = next
		UiKit.go(self, "res://scenes/day_intro.tscn"))
	b.custom_minimum_size = Vector2(420, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.grab_focus()
