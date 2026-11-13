class_name StationBar
extends HBoxContainer
## Bottom chips for Sugar / Kettle / Snacks. Highlights where Anna stands and
## shows what's on the tray, replacing the old floating 3D labels.

var _chips: Array[PanelContainer] = []
var _labels: Array[Label] = []
var _station: int = Anna.KETTLE
var _sugar: int = 0
var _snack: bool = false


func _init() -> void:
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in TextBank.STATIONS.size():
		var chip: PanelContainer = PanelContainer.new()
		chip.custom_minimum_size = Vector2(150, 0)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(chip)
		var l: Label = UiKit.hud_label(chip, "", 20, MeshKit.CREAM)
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


func _refresh() -> void:
	var extra: Array[String] = ["  x%d" % _sugar if _sugar > 0 else "", "", "  +" if _snack else ""]
	for i: int in _chips.size():
		var here: bool = i == _station
		_chips[i].add_theme_stylebox_override("panel", UiKit.hud_box(MeshKit.MUSTARD if here else Color(0.23, 0.16, 0.12, 0.78)))
		_labels[i].text = TextBank.STATIONS[i] + extra[i]
		_labels[i].add_theme_color_override("font_color", MeshKit.DARK if here else MeshKit.CREAM)
