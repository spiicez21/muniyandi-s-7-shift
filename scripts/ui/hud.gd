class_name Hud
extends CanvasLayer
## Container-based HUD (no absolute positions): money panel top-left, day/status
## panel top-centre, hearts + timer top-right; pour meter, station bar and hint at
## the bottom. The middle of the screen stays clear for the stall and the queue.

const MARGIN: int = 16

var meter: PourMeter
var stations: StationBar
var _money: Label
var _sub: Label
var _day: Label
var _status: Label
var _combo: Label
var _hearts: HBoxContainer
var _ring: TimerRing
var _prompt: Label
var _anna: Anna
var _counter: Counter
var _last_prompt: String = ""
var next_station: int = -1  # where the player should go next (-1 = nowhere)
var _tutorial_step: int = 0
var _tutorial_total: int = 0
var _tut_card: PanelContainer
var _tut_title: Label
var _tut_text: Label


func _init() -> void:
	layer = 1
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiKit.theme()
	add_child(root)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, MARGIN)
	root.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	_build_top(column)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(spacer)
	_build_bottom(column)
	Juice.coin_target = _money
	GameState.money_changed.connect(_on_money)
	GameState.hearts_changed.connect(_on_hearts)
	GameState.combo_changed.connect(_on_combo)


func _build_top(column: VBoxContainer) -> void:
	var top: HBoxContainer = HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)
	var left: VBoxContainer = _panel(top)
	_money = UiKit.hud_label(left, "", 34, MeshKit.MUSTARD)
	_sub = UiKit.hud_label(left, "", 16, MeshKit.CREAM)
	_expand(top)
	var mid: VBoxContainer = _panel(top)
	_day = UiKit.hud_label(mid, "", 18, MeshKit.CREAM)
	_status = UiKit.hud_label(mid, "", 18, Color("#FFE3A3"))
	_combo = UiKit.hud_label(mid, "", 26, Color("#FF8A6A"))
	_expand(top)
	var right: VBoxContainer = _panel(top)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	right.add_child(row)
	_hearts = HBoxContainer.new()
	_hearts.add_theme_constant_override("separation", 4)
	row.add_child(_hearts)
	for i: int in Balance.START_HEARTS:
		_hearts.add_child(HeartIcon.new())
	_ring = TimerRing.new()
	row.add_child(_ring)


func _build_bottom(column: VBoxContainer) -> void:
	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(center)
	meter = PourMeter.new()
	center.add_child(meter)
	var bar_row: CenterContainer = CenterContainer.new()
	bar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(bar_row)
	stations = StationBar.new()
	bar_row.add_child(stations)
	_prompt = UiKit.hud_label(column, "", 22, Color("#FFE3A3"))  # contextual next step
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint: Label = UiKit.hud_label(column, TextBank.UI.controls, 14, Color(1, 1, 1, 0.75))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _panel(parent: Control) -> VBoxContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())  # no boxes: text has outlines
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	return v


func _expand(parent: Control) -> void:
	var c: Control = Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)


func bind(anna: Anna, counter: Counter) -> void:
	_anna = anna
	_counter = counter
	anna.moved.connect(stations.set_station)
	counter.tray_changed.connect(stations.set_tray)
	stations.set_station(anna.station)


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


## Timer and mutator readouts tick every frame by nature; everything else is signal-driven.
func update_status(days: DayManager) -> void:
	var lines: PackedStringArray = []
	for m: ShiftMutator in days.mutators:
		var s: String = m.status_text()
		if s != "":
			lines.append(s)
	_status.text = "\n".join(lines)
	_ring.ratio = days.time_left() / days.duration
	_ring.seconds = ceili(days.time_left())
	_sub.text = "Today Rs %d   Debt Rs %d" % [days.stats.earned, GameState.debt_left()]
	_update_prompt()


func _on_money(v: int) -> void:
	_money.text = "Rs %d" % v


func _on_hearts(v: int) -> void:
	for i: int in _hearts.get_child_count():
		var h: HeartIcon = _hearts.get_child(i)
		var was: bool = h.full
		h.full = i < v
		if was != h.full:
			h.pivot_offset = h.size * 0.5
			Juice.pop_in(h, 0.3)


func _on_combo(v: int) -> void:
	_combo.visible = v > 0
	_combo.text = "Combo x%d  (%.2fx)" % [v, Balance.combo_mult(v)]
	_combo.pivot_offset = _combo.size * 0.5
	if v > 0:
		Juice.pop_in(_combo, 0.2)


## "What next?" line: walks the player through sugar -> snack -> pour for the front order.
func _update_prompt() -> void:
	if _counter == null or _anna == null:
		return
	var c: Customer = _counter.spawner.front()
	var msg: String = ""
	if c == null:
		stations.set_order(0, false)
		next_station = -1
		msg = "Waiting for customers..."
	else:
		var o: Order = c.order
		var auto_sugar: bool = GameState.has_upgrade("stirrer")
		stations.set_order(0 if auto_sugar else o.sweetness, o.snack != "")
		var arrow: Callable = func(target: int) -> String:
			if _anna.station == target:
				return ""
			return "◀ A  " if target < _anna.station else "D ▶  "
		next_station = -1
		if c.is_kumar():
			msg = "Suspicious customer... serve a bad cup on purpose, or press E to flag"
		elif not auto_sugar and _counter.sugar != o.sweetness:
			next_station = Anna.SUGAR
			msg = arrow.call(Anna.SUGAR) + ("Tap SPACE at Sugar  (%d/%d)" % [_counter.sugar, o.sweetness])
		elif o.snack != "" and not _counter.snack:
			next_station = Anna.SNACK
			msg = arrow.call(Anna.SNACK) + "Tap SPACE at Snacks for %s" % o.snack.capitalize()
		else:
			next_station = Anna.KETTLE
			msg = arrow.call(Anna.KETTLE) + "Hold SPACE at the Kettle, release in the GREEN"
	if _tutorial_step > 0 and _tut_text:
		_tut_text.text = msg
	if msg != _last_prompt:
		_last_prompt = msg
		_prompt.text = msg
		_prompt.pivot_offset = _prompt.size * 0.5
		Juice.pop_in(_prompt, 0.15)


## Tutorial mode: the step prompt becomes a big parchment card in the middle of the screen.
func set_tutorial(step: int, total: int) -> void:
	_tutorial_step = step
	_tutorial_total = total
	if _tut_card == null:
		_tut_card = PanelContainer.new()
		_tut_card.add_theme_stylebox_override("panel", UiKit.sprite("panel_brown", 22, 22))
		_tut_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tut_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		_tut_card.offset_left = -380
		_tut_card.offset_right = 380
		_tut_card.offset_top = -330
		_tut_card.offset_bottom = -210
		_tut_card.custom_minimum_size = Vector2(760, 0)
		var v: VBoxContainer = VBoxContainer.new()
		_tut_card.add_child(v)
		_tut_title = UiKit.label(v, "", 22, Color("#B3261E"))
		_tut_text = UiKit.label(v, "", 30, MeshKit.DARK)
		get_child(0).add_child(_tut_card)
	_tut_card.visible = step > 0
	_prompt.visible = step == 0
	if step > 0:
		_tut_title.text = "TUTORIAL  -  customer %d of %d   (no timer, take your time)" % [step, total]
		_tut_card.pivot_offset = _tut_card.size * 0.5
		Juice.pop_in(_tut_card, 0.3)
