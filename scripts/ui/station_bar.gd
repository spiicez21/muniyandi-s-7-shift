class_name StationBar
extends HBoxContainer
## Bottom chips for Sugar / Kettle / Snacks. The active chip is highlighted; chips show
## progress toward the front customer's order (sugar 1/2, snack needed / done) and glow
## green when that step is complete, so the player always sees what is left to do.

const DONE: Color = Color("#5BC45B")
const TODO: Color = Color("#FFB37A")

var _chips: Array[PanelContainer] = []
var _labels: Array[Label] = []
var _station: int = Anna.KETTLE
var _sugar: int = 0
var _snack: bool = false
var _need_sugar: int = 0
var _need_snack: bool = false


func _init() -> void:
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in TextBank.STATIONS.size():
		var chip: PanelContainer = PanelContainer.new()
		chip.custom_minimum_size = Vector2(170, 0)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(chip)
		var l: Label = UiKit.hud_label(chip, "", 22, MeshKit.DARK)
		l.add_theme_constant_override("outline_size", 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_chips.append(chip)
		_labels.append(l)
	_refresh()


func set_station(i: int) -> void:
	_station = i
	_refresh()
	var chip: PanelContainer = _chips[i]
	chip.pivot_offset = chip.size * 0.5
	Juice.pop_in(chip, 0.15)


func set_tray(sugar: int, snack: bool) -> void:
	_sugar = sugar
	_snack = snack
	_refresh()


## Called by the HUD when the front customer changes (0 / false = no order).
func set_order(need_sugar: int, need_snack: bool) -> void:
	if need_sugar == _need_sugar and need_snack == _need_snack:
		return
	_need_sugar = need_sugar
	_need_snack = need_snack
	_refresh()


func _refresh() -> void:
	var text: Array[String] = TextBank.STATIONS.duplicate()
	var state: Array[int] = [0, 0, 0]  # 0 neutral, 1 to-do, 2 done
	if _need_sugar > 0:
		text[0] += "  %d/%d" % [_sugar, _need_sugar]
		state[0] = 2 if _sugar == _need_sugar else 1
	if _need_snack:
		text[2] += "  ✓" if _snack else "  needed"
		state[2] = 2 if _snack else 1
	for i: int in _chips.size():
		var here: bool = i == _station
		var tint: Color = Color.WHITE if state[i] == 0 else (Color(0.75, 1.15, 0.75) if state[i] == 2 else Color(1.15, 0.95, 0.75))
		var sb: StyleBoxTexture = UiKit.sprite("button_red" if here else "button_brown", 14, 10, tint)
		_chips[i].add_theme_stylebox_override("panel", sb)
		_labels[i].text = text[i]
		var fg: Color = Color.WHITE if here else MeshKit.DARK
		_labels[i].add_theme_color_override("font_color", fg)
