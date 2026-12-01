extends Control
## Cinematic title screen: the live tea stall at dusk as a slowly drifting backdrop,
## a hanging tin title sign, tagline, pill buttons and key hints (matches the menu mockup).

const CAM_FROM: Vector3 = Vector3(-2.8, 2.0, 6.4)
const CAM_LOOK: Vector3 = Vector3(-1.6, 1.5, 0.0)   # aim left of the stall -> stall sits on the right
const YELLOW: Color = Color("#F2B632")
const PANEL: Color = Color(0.09, 0.08, 0.08, 0.72)
const VERSION: String = "v1.0.0"

var _cam: Camera3D
var _t: float = 0.0
var _buttons: Array[Button] = []


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Audio.stop_music()
	Audio.stop_ambience()
	Audio.play_track("menu")
	Audio.start_ambience()
	_build_backdrop()
	_build_ui()
	var fade: ColorRect = ColorRect.new()
	fade.color = Color.BLACK
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	fade.create_tween().tween_property(fade, "modulate:a", 0.0, 1.2)


# ------------------------------------------------------------------ 3D backdrop
func _build_backdrop() -> void:
	var world: Node3D = Node3D.new()
	add_child(world)
	Atmosphere.build(world)
	var parts: Dictionary = StageBuilder.build(world)
	var cart: Node3D = parts.cart
	SignBoard.build_all(world, cart)
	Atmosphere.stall_lights(cart)
	world.add_child(AmbientLife.new())
	var fx: WorldFx = WorldFx.new()
	fx.setup(cart)
	world.add_child(fx)
	var anna: Node3D = Node3D.new()           # Muniyandi behind the counter
	anna.position = Vector3(0.3, 0, -0.9)
	cart.add_child(anna)
	ModelLib.anna(anna)
	_cam = Camera3D.new()
	_cam.fov = 42.0
	world.add_child(_cam)
	_cam.look_at_from_position(CAM_FROM, CAM_LOOK)
	_cam.make_current()
	var grade: CanvasLayer = Atmosphere.add_grade(self)
	grade.layer = -1


func _process(delta: float) -> void:
	_t += delta
	if _cam:  # slow cinematic drift
		var off: Vector3 = Vector3(sin(_t * 0.11) * 0.35, sin(_t * 0.17) * 0.08, cos(_t * 0.09) * 0.2)
		_cam.look_at_from_position(CAM_FROM + off, CAM_LOOK + off * 0.3)


# ------------------------------------------------------------------ UI
func _build_ui() -> void:
	var shade: TextureRect = TextureRect.new()  # left-side darkening for readability
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.82))
	g.set_color(1, Color(0, 0, 0, 0.0))
	g.add_point(0.45, Color(0, 0, 0, 0.55))
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(1, 0)
	shade.texture = gt
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for s: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 36)
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)

	var top: HBoxContainer = HBoxContainer.new()
	col.add_child(top)
	var studio: Label = _label("GENESIS STUDIOS\nPRESENTS", 16, Color(1, 1, 1, 0.85))
	top.add_child(studio)
	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	var ver: PanelContainer = _pill_panel(Color(0, 0, 0, 0.35), Color(1, 1, 1, 0.5), 2, 18)
	ver.add_child(_label(VERSION, 16, Color.WHITE))
	top.add_child(ver)

	col.add_child(_title_sign())
	var tag: RichTextLabel = RichTextLabel.new()
	tag.bbcode_enabled = true
	tag.fit_content = true
	tag.scroll_active = false
	tag.custom_minimum_size = Vector2(620, 0)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.add_theme_font_size_override("normal_font_size", 20)
	tag.add_theme_color_override("default_color", Color("#F4EEE4"))
	tag.text = "Repay [color=#F2B632]Rs 10,000[/color] in [color=#F2B632]7[/color] days. [color=#F2B632]SHIFT[/color] changes everything."
	col.add_child(tag)

	var unlocked: bool = SaveData.data.endless_unlocked
	_buttons.append(_menu_button(col, "Start Run", "", true, func() -> void:
		GameState.reset_run()
		UiKit.go(self, "res://scenes/day_intro.tscn")))
	var endless: Button = _menu_button(col, "Endless Night", "" if unlocked else "Finish a run to unlock", false, func() -> void:
		GameState.start_endless()
		UiKit.go(self, "res://scenes/service.tscn"))
	endless.disabled = not unlocked
	_buttons.append(endless)
	_buttons.append(_menu_button(col, "Credits", "", false, func() -> void: UiKit.go(self, "res://scenes/credits.tscn")))
	if OS.get_name() != "Web":
		_buttons.append(_menu_button(col, "Quit", "", false, func() -> void: get_tree().quit()))
	if int(SaveData.data.high_score) > 0:
		col.add_child(_label("Endless high score  %d" % int(SaveData.data.high_score), 18, YELLOW))

	var grow: Control = Control.new()
	grow.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(grow)
	col.add_child(_key_hints())
	_buttons[0].grab_focus()
	for i: int in _buttons.size():  # stagger the buttons in
		var b: Button = _buttons[i]
		b.modulate.a = 0.0
		var tw: Tween = b.create_tween()
		tw.tween_interval(0.5 + i * 0.08)
		tw.tween_property(b, "modulate:a", 1.0, 0.3)


func _title_sign() -> Control:
	var holder: Control = Control.new()
	holder.custom_minimum_size = Vector2(540, 228)
	var sign: PanelContainer = _pill_panel(Color("#EFE2C6"), Color("#6B4A2E"), 6, 22)
	sign.position = Vector2(10, 20)
	sign.custom_minimum_size = Vector2(500, 0)
	sign.rotation_degrees = -2.5
	holder.add_child(sign)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	sign.add_child(v)
	v.add_child(_label("Muniyandi's", 50, Color("#2A1C14")))
	var t: RichTextLabel = RichTextLabel.new()
	t.bbcode_enabled = true
	t.fit_content = true
	t.scroll_active = false
	t.add_theme_font_size_override("normal_font_size", 78)
	t.add_theme_color_override("default_color", Color("#2A1C14"))
	t.text = "[color=#B3261E]7[/color] Shifts"
	v.add_child(t)
	var line: ColorRect = ColorRect.new()
	line.color = Color("#B3261E")
	line.custom_minimum_size = Vector2(0, 5)
	v.add_child(line)
	v.add_child(_label("முனியாண்டியின் 7 ஷிஃப்ட்ஸ்", 24, Color("#2A1C14")))
	for x: float in [18.0, 500.0]:  # hanging wires to the sign corners
		var wire: ColorRect = ColorRect.new()
		wire.color = Color(0.15, 0.12, 0.1, 0.9)
		wire.size = Vector2(3, 34)
		wire.position = Vector2(x, -8)
		holder.add_child(wire)
	var sway: Tween = sign.create_tween().set_loops()
	sway.tween_property(sign, "rotation_degrees", -1.5, 2.6).set_trans(Tween.TRANS_SINE)
	sway.tween_property(sign, "rotation_degrees", -3.2, 2.6).set_trans(Tween.TRANS_SINE)
	return holder


func _menu_button(parent: Control, text: String, sub: String, primary: bool, cb: Callable) -> Button:
	var b: Button = Button.new()
	b.text = "   " + text + ("   →" if primary else "")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(440, 60 if primary else 50)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_size_override("font_size", 26 if primary else 22)
	var bg: Color = YELLOW if primary else PANEL
	var fg: Color = Color("#1C140E") if primary else Color("#F4EEE4")
	b.add_theme_stylebox_override("normal", _pill(bg, Color(1, 1, 1, 0.18 if not primary else 0.0), 2))
	b.add_theme_stylebox_override("hover", _pill(bg.lightened(0.08), YELLOW, 3))
	b.add_theme_stylebox_override("pressed", _pill(bg.darkened(0.12), YELLOW, 3))
	b.add_theme_stylebox_override("focus", _pill(Color(0, 0, 0, 0), YELLOW, 4))
	b.add_theme_stylebox_override("disabled", _pill(Color(0.08, 0.07, 0.07, 0.55), Color(1, 1, 1, 0.1), 2))
	for k: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, fg)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.55))
	b.pressed.connect(func() -> void:
		Audio.play_sfx("pop")
		cb.call())
	b.focus_entered.connect(func() -> void:
		Audio.play_sfx("tick")
		b.pivot_offset = b.size * 0.5
		var tw: Tween = b.create_tween()
		tw.tween_property(b, "scale", Vector2(1.03, 1.03), 0.08)
		tw.tween_property(b, "scale", Vector2.ONE, 0.12))
	parent.add_child(b)
	if sub != "":
		var s: Label = _label(sub, 16, Color("#E8A0C0"))
		s.position = Vector2(40, 30)
		b.add_child(s)
	return b


func _key_hints() -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	for pair: Array in [["Arrows", "Navigate"], ["Space", "Select"], ["Esc", "Back"]]:
		var key: PanelContainer = _pill_panel(Color(0, 0, 0, 0.3), Color(1, 1, 1, 0.7), 2, 8)
		key.add_child(_label(pair[0], 16, Color.WHITE))
		row.add_child(key)
		row.add_child(_label(pair[1] + "     ", 16, Color(1, 1, 1, 0.8)))
	return row


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _pill(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(36)
	s.content_margin_left = 22
	s.content_margin_right = 22
	if bg == YELLOW:
		s.shadow_color = Color(0.95, 0.7, 0.2, 0.35)
		s.shadow_size = 14
	return s


func _pill_panel(bg: Color, border: Color, bw: int, radius: int) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(12)
	s.content_margin_left = 22
	s.content_margin_right = 22
	p.add_theme_stylebox_override("panel", s)
	return p
