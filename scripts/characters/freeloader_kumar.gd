class_name FreeloaderKumar
extends Customer
## FOC Kumar: a new costume each visit with one tell shown briefly on arrival.

signal chased(kumar: FreeloaderKumar)
signal drank_free(kumar: FreeloaderKumar)
signal stole_cup(kumar: FreeloaderKumar)

# [name, body colour] in unlock order; ghost is Day 4 only.
const COSTUMES: Array = [
	["Traffic cop", Color("#E8E2C8")], ["Wedding groom", Color("#F4E1B0")],
	["Postman", Color("#B08A55")], ["Hero in sunglasses", Color("#202020")],
	["School-uniform uncle", Color("#5C7FC4")], ["Cricket fan", Color("#2E6BD1")],
]
const GHOST: Array = ["Ghost", Color("#DDE8FF")]

var costume: String = ""
var flagged: bool = false
var tell_time: float = Balance.KUMAR_TELL_TIME
var _tell: Node3D


static func pick_costume(day: int, fog: bool) -> Array:
	if fog:
		return GHOST
	var unlocked: int = clampi(day, 1, COSTUMES.size())
	return COSTUMES[randi() % unlocked]


func setup_costume(c: Array, tell_seconds: float) -> void:
	costume = c[0]
	tell_time = tell_seconds
	set_meta("color", c[1])


func is_kumar() -> bool:
	return true


func _build_body() -> void:
	var col: Color = get_meta("color", MeshKit.TEAL)
	var alpha: float = 0.5 if costume == "Ghost" else 1.0
	body = ModelLib.person(self, col, 1.0, alpha)
	_tell = Node3D.new()
	body.add_child(_tell)
	match costume:
		"Traffic cop":
			MeshKit.add(body, MeshKit.cylinder(0.32, 0.28, 0.12), Color.WHITE, Vector3(0, 1.48, 0))
			_feet(Color.RED, Color.BLUE)
		"Wedding groom":
			MeshKit.add(_tell, MeshKit.torus(0.3, 0.4), Color("#FF8C1A"), Vector3(0.1, 0.75, 0.05), Vector3(60, 0, 25))
		"Postman":
			MeshKit.add(body, MeshKit.box(Vector3(0.3, 0.25, 0.1)), MeshKit.CHILLI, Vector3(-0.45, 0.4, 0))
			MeshKit.label(_tell, "ehem!", Vector3(0.4, 1.6, 0.2), 36, MeshKit.DARK)
		"Hero in sunglasses":
			MeshKit.add(body, MeshKit.box(Vector3(0.4, 0.08, 0.05)), Color.BLACK, Vector3(0, 1.25, 0.31))
			for x: float in [-0.18, 0.18]:
				MeshKit.add(_tell, MeshKit.box(Vector3(0.3, 0.14, 0.7)), Color("#7A4A2A"), Vector3(x, 0.05, 0.15))
		"School-uniform uncle":
			MeshKit.add(body, MeshKit.box(Vector3(0.2, 0.2, 0.08)), MeshKit.CHILLI, Vector3(0, 0.75, -0.38))
			MeshKit.add(_tell, MeshKit.box(Vector3(0.6, 0.12, 0.08)), MeshKit.DARK, Vector3(0, 1.1, 0.3))
		"Cricket fan":
			MeshKit.add(body, MeshKit.box(Vector3(0.12, 0.25, 0.04)), Color("#FF8C1A"), Vector3(-0.15, 1.18, 0.27))
			MeshKit.add(_tell, MeshKit.box(Vector3(0.14, 0.12, 0.04)), Color("#7FBF7F"), Vector3(0.16, 1.05, 0.27), Vector3(0, 0, 30))
		"Ghost":
			_feet(Color("#7A4A2A"), Color("#7A4A2A"))


func _feet(left: Color, right: Color) -> void:
	MeshKit.add(_tell, MeshKit.box(Vector3(0.18, 0.06, 0.32)), left, Vector3(-0.16, 0.0, 0.1))
	MeshKit.add(_tell, MeshKit.box(Vector3(0.18, 0.06, 0.32)), right, Vector3(0.16, 0.0, 0.1))


func _ready() -> void:
	super._ready()
	pending_change = -1.0
	Juice.float_text(global_position + Vector3.UP * 2.9, TextBank.pick(TextBank.KUMAR_ARRIVE), MeshKit.NIGHT, 40)
	Juice.jelly(_tell)
	var tw: Tween = create_tween()
	tw.tween_interval(tell_time)
	tw.tween_callback(func() -> void: _tell.visible = false)


func _process(delta: float) -> void:
	super._process(delta)
	if costume == "Ghost":
		body.position.y += 0.25
	if not leaving and at_front and front_time >= Balance.KUMAR_STEAL_TIME:
		steal()


func receive_serve(quality: float, _snack_ok: bool = true) -> void:
	if leaving:
		return
	if quality < Balance.Q_YELLOW:
		chase_off()
	else:
		Juice.float_text(global_position + Vector3.UP * 2.6, TextBank.KUMAR_FREE, MeshKit.TEAL)
		drank_free.emit(self)
		leave(true)


func chase_off() -> void:
	if leaving:
		return
	_tell.visible = true
	Juice.squash(body, 0.35)
	Juice.float_text(global_position + Vector3.UP * 2.6, TextBank.pick(TextBank.KUMAR_CHASED), MeshKit.CHILLI)
	chased.emit(self)
	leave(false)


func steal() -> void:
	Juice.float_text(global_position + Vector3.UP * 2.6, TextBank.KUMAR_STEAL, MeshKit.CHILLI)
	stole_cup.emit(self)
	leave(true)


## Kumar has no patience penalty; when he runs out he just wanders off.
func leave_angry() -> void:
	leave(false)
