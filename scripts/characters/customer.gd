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
var _ring_mat: ShaderMaterial


func setup(ctype: String, o: Order, patience_seconds: float) -> void:
	type = ctype
	order = o
	patience_max = patience_seconds
	patience = patience_seconds


func _ready() -> void:
	_build_body()
	_bubble = MeshKit.label(self, "", Vector3(0, 2.3, 0), 30)
	_bar_bg = MeshInstance3D.new()  # unused (kept for leave())
	add_child(_bar_bg)
	_bar = MeshInstance3D.new()      # radial patience ring (billboard)
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.34, 0.34)
	_bar.mesh = q
	_ring_mat = ShaderMaterial.new()
	_ring_mat.shader = preload("res://shaders/patience_ring.gdshader")
	_bar.material_override = _ring_mat
	_bar.position = Vector3(0, 2.68, 0)
	add_child(_bar)
	refresh_bubble()
	Juice.pop_in(self)
	Audio.play_sfx("pop")
	if type == "college":
		pending_change = Balance.COLLEGE_CHANGE_DELAY


## Per-type looks for the Tripo cast (shirt colour, check hue, build).
const TYPE_LOOKS: Dictionary = {
	"normal": {}, "auto": {"shirt": Color("#C9A45A"), "lungi_hue": 0.12},
	"auntie": {"shirt": Color("#E76F8B"), "lungi_hue": 0.4, "girth": 1.15},
	"college": {"shirt": Color("#9CC3E6"), "height": 0.93, "girth": 0.95},
	"hero": {"shirt": Color("#2A2A2E"), "lungi_hue": 0.5}, "ghost": {},
	"velu": {"shirt": Color("#F7F4EC"), "lungi_hue": 0.0, "girth": 1.2, "height": 1.06},
}
## Which cast members play which customer type (falls back to random cast if missing).
const TYPE_MODELS: Dictionary = {
	"auto": ["senthil"], "auntie": ["saro", "meena", "lakshmi"], "college": ["murugan"],
	"hero": ["senthil", "murugan"], "velu": ["senthil"], "normal": ["ravi", "paati", "meena", "lakshmi", "saro", "murugan", "guna"],
}
const HEAD_Y: float = 1.42     # head centre of the Tripo cast at height 1.0
const HEAD_SCALE: float = 0.45 # old primitive props were sized for a much bigger head
const OLD_HEAD_Y: float = 1.2
const WALK_SPEED: float = 2.2  # queue shuffles stay snappy

var cast: Node3D = null       # the animated Tripo model, or null on the primitive fallback
var _head_root: Node3D
var _body_root: Node3D


func _build_body() -> void:
	var alpha: float = 0.45 if type == "ghost" else 1.0
	body = Node3D.new()
	add_child(body)
	var look: Dictionary = ModelLib.random_look()
	look.merge(TYPE_LOOKS.get(type, {}), true)
	var picks: Array = TYPE_MODELS.get(type, []).filter(func(n: String) -> bool:
		return ResourceLoader.exists(ModelLib.CHAR_DIR + n + ".glb"))
	if not picks.is_empty():
		look["model"] = picks.pick_random()
	if has_meta("look"):
		look.merge(get_meta("look"), true)
	cast = ModelLib.cast_member(body, look, "Idle")
	if cast == null:
		body.queue_free()
		var size: float = 0.85 if type == "college" else (1.25 if type == "auntie" else 1.0)
		body = ModelLib.person(self, TYPE_COLORS.get(type, MeshKit.TEAL), size, alpha)
	elif alpha < 1.0:
		SurfaceFx.variant(cast, look, alpha)
	if type == "hero" or type == "velu":
		add_prop(MeshKit.box(Vector3(0.4, 0.08, 0.05)), Color.BLACK, Vector3(0, 1.25, 0.31))
	if type == "velu":
		add_prop(MeshKit.torus(0.3, 0.36), MeshKit.MUSTARD, Vector3(0, 0.9, 0.05), Vector3(70, 0, 0))
	if type == "auntie":
		add_prop(MeshKit.box(Vector3(0.25, 0.3, 0.12)), MeshKit.MUSTARD, Vector3(0.5, 0.35, 0))


## Props were authored for the old chubby body (head centre y=1.2). On the Tripo cast,
## head props (y > 1.0) are re-anchored onto its smaller head and body props are slimmed.
func prop_parent(y: float, holder: Node3D = null) -> Node3D:
	if cast == null:
		return holder if holder else body
	if _head_root == null:
		var h: float = cast.scale.y
		_head_root = Node3D.new()
		_head_root.position = Vector3(0, _cast_top() - 0.13, 0.03)
		_head_root.scale = Vector3.ONE * HEAD_SCALE
		body.add_child(_head_root)
		_body_root = Node3D.new()
		_body_root.scale = Vector3(0.62, 1.0, 0.62)
		body.add_child(_body_root)
	var base: Node3D = _head_root if y > 1.0 else _body_root
	if holder == null:
		return base
	var key: String = "head" if y > 1.0 else "body"
	if not holder.has_meta(key):  # a mirror of `holder` under each root so it can be toggled together
		var mirror: Node3D = Node3D.new()
		if y > 1.0:
			mirror.position = Vector3(0, -OLD_HEAD_Y, 0)
		base.add_child(mirror)
		holder.set_meta(key, mirror)
		holder.visibility_changed.connect(func() -> void: mirror.visible = holder.visible)
	return holder.get_meta(key)


func add_prop(mesh: Mesh, color: Color, pos: Vector3, rot: Vector3 = Vector3.ZERO, holder: Node3D = null) -> MeshInstance3D:
	var parent: Node3D = prop_parent(pos.y, holder)
	var p: Vector3 = pos
	if cast and holder == null and pos.y > 1.0:
		p.y -= OLD_HEAD_Y
	return MeshKit.add(parent, mesh, color, p, rot)


func set_anim(anim: String) -> void:
	if cast:
		ModelLib.play(cast, anim, 1.0, false)

func refresh_bubble() -> void:
	if _bubble:
		_bubble.text = order.text(at_front)
		_bubble.font_size = 30 if at_front else 22
		_bubble.modulate = order.color().darkened(0.3)


func _process(delta: float) -> void:
	if cast == null:  # primitive fallback bounces; the Tripo cast has real animation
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
	_ring_mat.set_shader_parameter("progress", r)


func hop_to(pos: Vector3) -> void:
	var start: Vector3 = position
	if cast:  # walk to the new queue spot, then idle
		var dur: float = clampf(start.distance_to(pos) / WALK_SPEED, 0.25, 4.0)
		set_anim("Walk")
		var d: Vector3 = pos - start
		if d.length() > 0.05:
			body.rotation.y = atan2(d.x, d.z)
		var tw: Tween = create_tween()
		tw.tween_property(self, "position", pos, dur)
		tw.tween_callback(func() -> void:
			body.rotation.y = 0.0
			if not leaving:
				set_anim("Idle"))
		return
	var hop: Tween = create_tween()
	hop.tween_method(func(t: float) -> void:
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
		tw.tween_property(self, "position:y", 0.6 if cast == null else 0.25, 0.15).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "position:y", 0.0, 0.15).set_ease(Tween.EASE_IN)
	if cast:  # turn and walk off down the street
		tw.tween_callback(func() -> void:
			body.rotation.y = PI * 0.5
			set_anim("Walk"))
		tw.tween_property(self, "position:x", position.x + 9.0, 9.0 / WALK_SPEED)
	else:
		tw.tween_property(self, "position:x", position.x + 9.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)


## Top of the animated cast model (world-independent, in body space) for placing head props.
func _cast_top() -> float:
	var top: float = 0.0
	for mi: Node in cast.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		var box: AABB = m.get_aabb()
		top = maxf(top, (box.position.y + box.size.y) * cast.scale.y)
	return top if top > 0.5 else HEAD_Y * cast.scale.y
