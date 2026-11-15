class_name UiKit
## Chunky rounded UI helpers and a shared Theme (docs/04 UI section).

static var _theme: Theme = null


static func theme() -> Theme:
	if _theme:
		return _theme
	var t: Theme = Theme.new()
	t.default_font = preload("res://assets/fonts/BalooThambi2.ttf")
	t.default_font_size = 26
	t.set_stylebox("panel", "PanelContainer", box(MeshKit.CREAM))
	t.set_stylebox("normal", "Button", box(MeshKit.TEAL, 12))
	t.set_stylebox("hover", "Button", box(MeshKit.TEAL.lightened(0.15), 12))
	t.set_stylebox("pressed", "Button", box(MeshKit.TEAL.darkened(0.2), 12))
	t.set_stylebox("focus", "Button", box(MeshKit.MUSTARD, 12))
	t.set_stylebox("disabled", "Button", box(Color("#9A9A9A"), 12))
	for s: String in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		t.set_color(s, "Button", MeshKit.CREAM)
	t.set_color("font_focus_color", "Button", MeshKit.DARK)
	t.set_color("font_hover_pressed_color", "Button", MeshKit.CREAM)
	t.set_color("font_color", "Label", MeshKit.DARK)
	t.set_font_size("font_size", "Button", 28)
	_theme = t
	return t


static func box(color: Color, pad: int = 18) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = MeshKit.DARK
	s.set_border_width_all(5)
	s.set_corner_radius_all(22)
	s.set_content_margin_all(pad)
	s.shadow_color = Color(0, 0, 0, 0.25)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 5)
	return s


## Translucent dark HUD panel that keeps text readable over the 3D scene.
static func hud_box(color: Color = Color(0.23, 0.16, 0.12, 0.78)) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = Color(1, 0.95, 0.86, 0.35)
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


static func hud_label(parent: Control, text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	return l


## Full-screen background + centered column. Returns the VBox to fill.
static func screen(parent: Control, bg: Color = MeshKit.TEAL) -> VBoxContainer:
	parent.theme = theme()
	parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rect: ColorRect = ColorRect.new()
	rect.color = bg
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(rect)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(panel)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	panel.pivot_offset = Vector2(380, 200)
	panel.ready.connect(func() -> void:
		panel.pivot_offset = panel.size * 0.5
		Juice.pop_in(panel, 0.4))
	return v


static func label(parent: Control, text: String, size: int = 26, color: Color = MeshKit.DARK) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


static func button(parent: Control, text: String, cb: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 56)
	b.pressed.connect(func() -> void:
		Audio.play_sfx("pop")
		cb.call())
	b.focus_entered.connect(func() -> void: Audio.play_sfx("tick"))
	parent.add_child(b)
	return b


static func go(node: Node, path: String) -> void:
	node.get_tree().paused = false
	Engine.time_scale = 1.0
	node.get_tree().change_scene_to_file(path)
