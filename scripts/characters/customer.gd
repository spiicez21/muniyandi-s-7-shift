class_name Customer
extends Node3D
## A queued customer with order bubble and patience bar.

signal served(customer: Customer, quality: float)
signal left_angry(customer: Customer)
signal order_changed(customer: Customer)

const TYPE_COLORS: Dictionary = {
	"normal": MeshKit.TEAL, "auto": Color("#B5C934"), "auntie": Color("#C2408A"),
	"college": Color("#4F7FD9"), "hero": Color("#202020"), "ghost": Color("#DDE8FF"),
	"velu": Color("#F5F5F5"),
}

@export var type: String = "normal"
var order: Order
var patience_max: float = 20.0
var patience: float = 20.0
var paused: bool = false
var leaving: bool = false
var at_front: bool = false
var front_time: float = 0.0  # seconds spent at the front of the queue
var pending_change: float = -1.0  # Shape Shift / college countdown
var order_was_changed: bool = false
var body: Node3D
var _bubble: Label3D
var _bar: MeshInstance3D
var _bar_bg: MeshInstance3D


func setup(ctype: String, o: Order, patience_seconds: float) -> void:
	type = ctype
	order = o
	patience_max = patience_seconds
	patience = patience_seconds


func _ready() -> void:
	_build_body()
	_bubble = MeshKit.label(self, "", Vector3(0, 2.3, 0), 30)
	_bar_bg = MeshKit.add(self, MeshKit.box(Vector3(0.8, 0.08, 0.02)), MeshKit.DARK, Vector3(0, 2.05, 0))
	_bar = MeshKit.add(self, MeshKit.box(Vector3(0.76, 0.05, 0.03)), MeshKit.GREEN_OK, Vector3(0, 2.05, 0.01))
	refresh_bubble()
	Juice.pop_in(self)
	Audio.play_sfx("pop")
	if type == "college":
		pending_change = Balance.COLLEGE_CHANGE_DELAY


func _build_body() -> void:
	var alpha: float = 0.45 if type == "ghost" else 1.0
	var size: float = 0.85 if type == "college" else (1.25 if type == "auntie" else 1.0)
	body = ModelLib.person(self, TYPE_COLORS.get(type, MeshKit.TEAL), size, alpha)
	if type == "hero" or type == "velu":
		MeshKit.add(body, MeshKit.box(Vector3(0.4, 0.08, 0.05)), Color.BLACK, Vector3(0, 1.25, 0.31))
	if type == "velu":
		MeshKit.add(body, MeshKit.torus(0.3, 0.36), MeshKit.MUSTARD, Vector3(0, 0.9, 0.05), Vector3(70, 0, 0))
	if type == "auntie":
		MeshKit.add(body, MeshKit.box(Vector3(0.25, 0.3, 0.12)), MeshKit.MUSTARD, Vector3(0.5, 0.35, 0))


func refresh_bubble() -> void:
	if _bubble:
		_bubble.text = order.text(at_front)
		_bubble.font_size = 30 if at_front else 22
		_bubble.modulate = order.color().darkened(0.3)


func _process(delta: float) -> void:
	body.position.y = absf(sin(Time.get_ticks_msec() * 0.006 + get_instance_id())) * 0.08
	if leaving or paused:
		return
	patience -= delta
	if at_front:
		front_time += delta
	_update_bar()
	if pending_change >= 0.0:
		pending_change -= delta
		_bubble.visible = pending_change > Balance.SHAPE_WARNING or fmod(pending_change, 0.2) < 0.1
		if pending_change < 0.0:
			change_order()
	if patience <= 0.0:
		leave_angry()


func _update_bar() -> void:
	var r: float = clampf(patience / patience_max, 0.0, 1.0)
	_bar.scale.x = maxf(r, 0.01)
	_bar.position.x = -0.38 * (1.0 - r)
	_bar.material_override = MeshKit.mat(MeshKit.GREEN_OK if r > 0.5 else (MeshKit.MUSTARD if r > 0.25 else MeshKit.CHILLI))


func hop_to(pos: Vector3) -> void:
	var tw: Tween = create_tween()
	var start: Vector3 = position
	tw.tween_method(func(t: float) -> void:
		position = start.lerp(pos, t) + Vector3.UP * sin(t * PI) * 0.4, 0.0, 1.0, 0.35)


func change_order() -> void:
	pending_change = -1.0
	_bubble.visible = true
	var old: int = order.sweetness
	while order.sweetness == old:
		order.sweetness = randi_range(1, Balance.MAX_SUGAR)
	order_was_changed = true
	refresh_bubble()
	Juice.pop_in(_bubble, 0.25)
	Juice.float_text(global_position + Vector3.UP * 2.8, TextBank.pick(TextBank.CUSTOMER_LINES.get("college", [])), MeshKit.NIGHT, 40)
	order_changed.emit(self)


func is_kumar() -> bool:
	return false


func receive_serve(quality: float, _snack_ok: bool = true) -> void:
	if leaving:
		return
	served.emit(self, quality)
	Juice.squash(body, 0.3)
	leave(quality >= Balance.Q_YELLOW)


func leave_angry() -> void:
	if leaving:
		return
	Juice.float_text(global_position + Vector3.UP * 2.6, TextBank.pick(TextBank.ANGRY), MeshKit.CHILLI)
	left_angry.emit(self)
	leave(false)


func leave(happy: bool) -> void:
	leaving = true
	_bubble.visible = false
	_bar.visible = false
	_bar_bg.visible = false
	var tw: Tween = create_tween()
	if happy:
		tw.tween_property(self, "position:y", 0.6, 0.15).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "position:y", 0.0, 0.15).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "position:x", position.x + 9.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)
