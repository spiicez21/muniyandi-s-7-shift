class_name Hud
extends CanvasLayer
## Money top-left, hearts top-right, combo centre-top, timer ring, mutator status.

var meter: PourMeter
var _money: Label
var _debt: Label
var _hearts: Label
var _combo: Label
var _status: Label
var _help: Label
var _ring: TimerRing
var _day: Label


func _init() -> void:
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiKit.theme()
	add_child(root)
	_money = _corner(root, Vector2(20, 16), MeshKit.MUSTARD, 34)
	_debt = _corner(root, Vector2(20, 82), MeshKit.CREAM, 20)
	_hearts = _corner(root, Vector2(0, 16), MeshKit.CREAM, 34)
	_hearts.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_hearts.position = Vector2(-220, 16)
	_combo = UiKit.label(root, "", 40, MeshKit.CHILLI)
	_combo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_combo.position = Vector2(-150, 14)
	_combo.custom_minimum_size = Vector2(300, 0)
	_day = UiKit.label(root, "", 22, MeshKit.DARK)
	_day.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_day.position = Vector2(-250, 66)
	_day.custom_minimum_size = Vector2(500, 0)
	_ring = TimerRing.new()
	_ring.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_ring.position = Vector2(-310, 18)
	root.add_child(_ring)
	_status = UiKit.label(root, "", 24, MeshKit.CREAM)
	_status.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_status.position = Vector2(-450, -150)
	_status.custom_minimum_size = Vector2(900, 0)
	_status.add_theme_color_override("font_outline_color", MeshKit.DARK)
	_status.add_theme_constant_override("outline_size", 10)
	_help = UiKit.label(root, TextBank.UI.controls, 18, MeshKit.CREAM)
	_help.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_help.position = Vector2(-500, -36)
	_help.custom_minimum_size = Vector2(1000, 0)
	_help.add_theme_color_override("font_outline_color", MeshKit.DARK)
	_help.add_theme_constant_override("outline_size", 8)
	meter = PourMeter.new()
	meter.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	meter.position = Vector2(-PourMeter.BAR_SIZE.x * 0.5, -230)
	root.add_child(meter)
	Juice.coin_target = _money
	GameState.money_changed.connect(_on_money)
	GameState.hearts_changed.connect(_on_hearts)
	GameState.combo_changed.connect(_on_combo)


func _corner(parent: Control, pos: Vector2, color: Color, size: int) -> Label:
	var l: Label = Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", MeshKit.DARK)
	l.add_theme_constant_override("outline_size", 12)
	parent.add_child(l)
	return l


func setup_day(days: DayManager) -> void:
	_on_money(GameState.wallet)
	_on_hearts(GameState.hearts)
	_on_combo(GameState.combo)
	var titles: PackedStringArray = []
	for m: ShiftMutator in days.mutators:
		titles.append(m.day_title)
	if GameState.endless_mode:
		_day.text = "Endless Night - Wave %d: %s" % [GameState.endless_wave + 1, " + ".join(titles)]
	else:
		_day.text = "Day %d: %s   Target Rs %d" % [GameState.day, " + ".join(titles), days.stats.target]


func update_status(days: DayManager) -> void:
	var lines: PackedStringArray = []
	for m: ShiftMutator in days.mutators:
		var s: String = m.status_text()
		if s != "":
			lines.append(s)
	_status.text = "\n".join(lines)
	_ring.ratio = days.time_left() / days.duration
	_ring.seconds = ceili(days.time_left())
	_debt.text = "Today Rs %d   Debt left Rs %d" % [days.stats.earned, GameState.debt_left()]


func _on_money(v: int) -> void:
	_money.text = "Rs %d" % v


func _on_hearts(v: int) -> void:
	_hearts.text = "<3 ".repeat(maxi(v, 0)) + "x ".repeat(maxi(Balance.START_HEARTS - v, 0))
	_hearts.pivot_offset = _hearts.size * 0.5
	Juice.pop_in(_hearts, 0.3)


func _on_combo(v: int) -> void:
	_combo.text = "Combo x%d  (%.2fx)" % [v, Balance.combo_mult(v)] if v > 0 else ""
	_combo.pivot_offset = _combo.size * 0.5
	if v > 0:
		Juice.pop_in(_combo, 0.2)
