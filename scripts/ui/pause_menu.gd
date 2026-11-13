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
	UiKit.label(v, TextBank.UI.paused, 48)
	_resume = UiKit.button(v, TextBank.UI.resume, toggle)
	UiKit.label(v, TextBank.UI.volume, 22)
	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SaveData.data.volume)
	slider.value_changed.connect(func(val: float) -> void:
		SaveData.set_volume(val)
		Audio.apply_volume())
	v.add_child(slider)
	UiKit.button(v, TextBank.UI.menu, func() -> void:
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
