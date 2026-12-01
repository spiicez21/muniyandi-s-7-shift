class_name HeartIcon
extends Control
## Drawn heart (no image file needed): full = red with highlight, empty = dark outline.

const RED: Color = Color("#E4472B")
const EMPTY: Color = Color(0.1, 0.07, 0.05, 0.55)
const OUTLINE: Color = Color("#2A1C14")

var full: bool = true:
	set(v):
		full = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(34, 32)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _heart(s: Vector2, scale_: float) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	for i: int in 48:
		var t: float = TAU * i / 48.0
		var x: float = 16.0 * pow(sin(t), 3)
		var y: float = 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		pts.append(s * 0.5 + Vector2(x, -y) * scale_)
	return pts


func _draw() -> void:
	var k: float = size.x / 36.0
	draw_colored_polygon(_heart(size + Vector2(0, 2), k * 1.12), OUTLINE)
	draw_colored_polygon(_heart(size + Vector2(0, 2), k * 0.98), RED if full else EMPTY)
	if full:
		draw_circle(size * 0.5 + Vector2(-6, -6) * k, 3.2 * k, Color(1, 1, 1, 0.5))
