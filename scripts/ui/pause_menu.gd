class_name PauseMenu
extends CanvasLayer
## Esc pauses: resume, volume, back to menu.

var _root: Control
var _resume: Button


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	add_child(_root)
	var v: VBoxContainer = UiKit.screen(_root, Color(0, 0, 0, 0.55))
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	UiKit.banner(head, "TEA BREAK", 30)
	UiKit.label(v, "The stall waits for you. Nothing moves while you rest.", 18, Color(0.3, 0.22, 0.16))
	_resume = UiKit.button(v, "Back to the stall  ▶", toggle)
	var keys: GridContainer = GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override("h_separation", 30)
	v.add_child(keys)
	for k: Array in [["A / D", "move between stations"], ["SPACE", "tap: sugar / snack"], ["HOLD SPACE", "pour, release in green"], ["SHIFT", "today's power"], ["E", "flag FOC Kumar"], ["ESC", "tea break"]]:
		UiKit.key_hint(keys, k[0], k[1])
	UiKit.label(v, "Volume", 20, MeshKit.DARK)
	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SaveData.data.volume)
	slider.custom_minimum_size = Vector2(0, 32)
	slider.add_theme_icon_override("grabber", load("res://assets/ui/kenney/checkbox_beige_checked.png"))
	slider.add_theme_icon_override("grabber_highlight", load("res://assets/ui/kenney/checkbox_beige_checked.png"))
	slider.add_theme_stylebox_override("slider", UiKit.sprite("progress_transparent", 10, 4))
	slider.add_theme_stylebox_override("grabber_area", UiKit.sprite("progress_green", 10, 4))
	slider.add_theme_stylebox_override("grabber_area_highlight", UiKit.sprite("progress_green", 10, 4))
	slider.value_changed.connect(func(val: float) -> void:
		SaveData.set_volume(val)
		Audio.apply_volume())
	v.add_child(slider)
	UiKit.button(v, "Quit to main menu", func() -> void:
		Audio.stop_music()
		UiKit.go(self, "res://scenes/main_menu.tscn"))
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	var p: bool = not get_tree().paused
	get_tree().paused = p
	_root.visible = p
	if p:
		_resume.grab_focus()
