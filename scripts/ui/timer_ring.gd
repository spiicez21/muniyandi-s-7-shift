class_name TimerRing
extends Control
## Day timer drawn as a shrinking ring.

const RADIUS: float = 34.0

var ratio: float = 1.0:
	set(v):
		ratio = clampf(v, 0.0, 1.0)
		queue_redraw()
var seconds: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0 + 12.0, RADIUS * 2.0 + 12.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c: Vector2 = size * 0.5
	draw_circle(c, RADIUS + 6.0, MeshKit.DARK)
	draw_circle(c, RADIUS, MeshKit.CREAM)
	var col: Color = MeshKit.TEAL if ratio > 0.25 else MeshKit.CHILLI
	if ratio > 0.0:
		draw_arc(c, RADIUS - 7.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 48, col, 12.0)
	var font: Font = ThemeDB.fallback_font
	var text: String = str(seconds)
	var ts: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 22)
	draw_string(font, c + Vector2(-ts.x * 0.5, 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, MeshKit.DARK)
