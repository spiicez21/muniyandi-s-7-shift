class_name DebugPanel
extends CanvasLayer
## F1 testing hooks (debug builds only): set day, add money, force Kumar, skip timer.

var _box: VBoxContainer


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var panel: PanelContainer = PanelContainer.new()
	panel.theme = UiKit.theme()
	panel.position = Vector2(20, 130)
	add_child(panel)
	_box = VBoxContainer.new()
	panel.add_child(_box)
	UiKit.label(_box, "DEBUG (F1)", 20)
	_btn("+Rs 500", func() -> void: GameState.add_money(500))
	_btn("Force Kumar", func() -> void: _service().spawn_special("kumar"))
	_btn("Skip timer", func() -> void: _service().days.elapsed = _service().days.duration)
	_btn("Next day (restart scene)", func() -> void:
		GameState.day = mini(GameState.day + 1, Balance.DAYS)
		UiKit.go(self, "res://scenes/service.tscn"))
	_btn("Prev day (restart scene)", func() -> void:
		GameState.day = maxi(GameState.day - 1, 1)
		UiKit.go(self, "res://scenes/service.tscn"))
	panel.visible = false


func _btn(text: String, cb: Callable) -> void:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(cb)
	_box.add_child(b)


func _service() -> Service:
	return get_parent() as Service


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_toggle"):
		var panel: Control = get_child(0)
		panel.visible = not panel.visible
