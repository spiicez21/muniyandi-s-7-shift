class_name PourMeter
extends Control
## Hold-to-sweep bar. release() returns quality 0..1 by distance to the green centre.

signal poured(quality: float)

const BAR_SIZE: Vector2 = Vector2(420, 34)

var speed: float = 1.0
var green_width: float = Balance.GREEN_WIDTH
var _pos: float = 0.0
var _dir: float = 1.0
var _active: bool = false


func _ready() -> void:
	custom_minimum_size = BAR_SIZE + Vector2(0, 20)
	size = custom_minimum_size
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func start(marker_speed: float, green_w: float) -> void:
	speed = marker_speed
	green_width = clampf(green_w, 0.04, 0.9)
	_pos = 0.0
	_dir = 1.0
	_active = true
	modulate.a = 1.0
	Juice.pop_in(self, 0.2)


func is_active() -> bool:
	return _active


func cancel() -> void:
	_active = false
	modulate.a = 0.0


func release() -> float:
	if not _active:
		return 0.0
	_active = false
	var q: float = quality_at(_pos)
	var tw: Tween = create_tween()
	tw.tween_interval(0.25)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	poured.emit(q)
	return q


## Green spans [0.5 - g/2, 0.5 + g/2] -> 0.8..1.0; yellow band either side -> 0.3..0.8.
func quality_at(p: float) -> float:
	var d: float = absf(p - 0.5)
	var g: float = green_width * 0.5
	var y: float = g + Balance.YELLOW_WIDTH * 0.5 * (green_width / Balance.GREEN_WIDTH)
	if d <= g:
		return lerpf(1.0, Balance.Q_GREEN, d / g)
	if d <= y:
		return lerpf(Balance.Q_GREEN - 0.001, Balance.Q_YELLOW, (d - g) / (y - g))
	return lerpf(Balance.Q_YELLOW - 0.001, 0.0, clampf((d - y) / maxf(0.5 - y, 0.01), 0.0, 1.0))


func _process(delta: float) -> void:
	if not _active:
		return
	_pos += _dir * speed * delta
	if _pos >= 1.0:
		_pos = 1.0
		_dir = -1.0
	elif _pos <= 0.0:
		_pos = 0.0
		_dir = 1.0
	queue_redraw()


func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, BAR_SIZE)
	draw_rect(r.grow(5), MeshKit.DARK)
	draw_rect(r, MeshKit.CHILLI)
	var g: float = green_width * 0.5
	var y: float = g + Balance.YELLOW_WIDTH * 0.5 * (green_width / Balance.GREEN_WIDTH)
	y = minf(y, 0.5)
	draw_rect(Rect2(BAR_SIZE.x * (0.5 - y), 0, BAR_SIZE.x * y * 2.0, BAR_SIZE.y), MeshKit.MUSTARD)
	draw_rect(Rect2(BAR_SIZE.x * (0.5 - g), 0, BAR_SIZE.x * g * 2.0, BAR_SIZE.y), MeshKit.GREEN_OK)
	var mx: float = BAR_SIZE.x * _pos
	var bob: float = sin(Time.get_ticks_msec() * 0.02) * 3.0
	draw_rect(Rect2(mx - 5, -10 + bob, 10, BAR_SIZE.y + 20), MeshKit.CREAM)
	draw_rect(Rect2(mx - 5, -10 + bob, 10, BAR_SIZE.y + 20), MeshKit.DARK, false, 3.0)
	# helper: when the marker sits in the green, the bar glows and says RELEASE!
	if _active and quality_at(_pos) >= Balance.Q_GREEN:
		var pulse: float = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.03)
		draw_rect(Rect2(Vector2(-8, -8), BAR_SIZE + Vector2(16, 16)), Color(0.5, 1.0, 0.45, 0.85 * pulse), false, 6.0)
		var f: Font = ThemeDB.fallback_font
		var t: String = "RELEASE!"
		var ts: Vector2 = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
		draw_string_outline(f, Vector2(BAR_SIZE.x * 0.5 - ts.x * 0.5, -18), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 8, MeshKit.DARK)
		draw_string(f, Vector2(BAR_SIZE.x * 0.5 - ts.x * 0.5, -18), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#B8FF8A"))
