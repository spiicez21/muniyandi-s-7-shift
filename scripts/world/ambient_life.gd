class_name AmbientLife
extends Node3D
## Background street life: traffic on the road and people strolling past.
## Purely cosmetic; nothing here touches gameplay state.

const ROAD_LANES: Array[float] = [4.55, 5.35]
const WALK_LANES: Array[float] = [6.7, -3.12]
const EDGE_X: float = 19.0
const VEHICLE_GAP: Vector2 = Vector2(9.0, 18.0)  # occasional: the near road crosses the view
const WALKER_GAP: Vector2 = Vector2(3.5, 8.0)
const HORN_CHANCE: float = 0.25
const STRIDE: float = 0.5  # leg swing (radians)
const ARM_SWING: float = 0.4
const SEAT_HIP_Y: float = 0.7   # bench seat top 0.485 + buttock/thigh thickness
const SEAT_HIP_Z: float = 0.46  # just in front of the backrest (bench centre z = 0.6)
const WALK_ANIM_SPEED: float = 1.3  # metres per second the Walk_Loop clip is authored at
## Locals who hang around: [position, facing yaw, anim]. Stools and bus stop from the street model.
const LOCALS: Array = [
	[Vector3(-4.5, 0.13, 0.84), 0.0, "Sitting_Idle_Loop"], [Vector3(4.5, 0.13, 0.84), 0.0, "Sitting_Idle_Loop"],
	[Vector3(6.1, 0, -0.9), 1.2, "Idle_Talking_Loop"], [Vector3(7.0, 0, -0.75), -1.9, "Idle_Loop"],
]
const PANTS: Array[Color] = [Color("#3B4050"), Color("#6B5A44"), Color("#2E3A55"), Color("#EDE8DA"), Color("#4A4A4A")]
const SHIRTS: Array[Color] = [
	Color("#3FA7D6"), Color("#E4472B"), Color("#3E9B5A"), Color("#F2B632"), Color("#E76F8B"), Color("#243B6B"),
]

var _vehicle_t: float = 1.0
var _walker_t: float = 0.5


func _ready() -> void:
	for l: Array in LOCALS:
		var holder: Node3D = Node3D.new()
		holder.position = l[0]
		holder.rotation.y = l[1]
		add_child(holder)
		var p: Node3D = ModelLib.ped(holder, randf() < 0.4, SHIRTS[randi() % SHIRTS.size()], PANTS[randi() % PANTS.size()], l[2])
		if p:
			p.scale = Vector3.ONE
			if String(l[2]).begins_with("Sitting"):
				_seat.call_deferred(holder, p, Vector3(l[0].x, SEAT_HIP_Y, SEAT_HIP_Z))


## Move a seated character so its pelvis (as posed by the sit clip) lands on the bench seat,
## whatever the character's size.
func _seat(holder: Node3D, p: Node3D, target: Vector3) -> void:
	await get_tree().process_frame
	var ap: AnimationPlayer = p.find_child("AnimationPlayer", true, false)
	if ap:
		ap.advance(0.0)  # force the sit pose onto the skeleton before measuring
	var sk: Skeleton3D = p.find_child("Skeleton3D", true, false)
	if sk == null:
		return
	var b: int = sk.find_bone("pelvis")
	if b < 0:
		b = sk.find_bone("Hips")
	if b < 0:
		return
	var hip: Vector3 = (sk.global_transform * sk.get_bone_global_pose(b)).origin
	holder.global_position += target - hip


func _process(delta: float) -> void:
	_vehicle_t -= delta
	_walker_t -= delta
	if _vehicle_t <= 0.0:
		_vehicle_t = randf_range(VEHICLE_GAP.x, VEHICLE_GAP.y)
		_spawn_vehicle()
	if _walker_t <= 0.0:
		_walker_t = randf_range(WALKER_GAP.x, WALKER_GAP.y)
		_spawn_walker()


func _spawn_vehicle() -> void:
	var lane: int = randi() % ROAD_LANES.size()
	var dir: float = 1.0 if lane == 0 else -1.0
	# Only scooters: the road sits between camera and queue, so taller vehicles hide play.
	var v: Node3D = _make_vehicle(2)
	v.position = Vector3(-EDGE_X * dir, 0, ROAD_LANES[lane])
	v.rotation.y = 0.0 if dir > 0 else PI
	add_child(v)
	var speed: float = randf_range(5.0, 8.0)
	var tw: Tween = v.create_tween()
	tw.tween_property(v, "position:x", EDGE_X * dir, EDGE_X * 2.0 / speed)
	tw.tween_callback(v.queue_free)
	if randf() < HORN_CHANCE:
		get_tree().create_timer(EDGE_X / speed).timeout.connect(func() -> void: Audio.play_sfx("horn", randf_range(0.9, 1.3)))


## 0 auto-rickshaw, 1 town bus, 2 scooter.
func _make_vehicle(kind: int) -> Node3D:
	var v: Node3D = Node3D.new()
	var body: Node3D = Node3D.new()
	v.add_child(body)
	match kind:
		0:
			MeshKit.add(body, MeshKit.box(Vector3(1.6, 0.75, 1.1)), Color("#3E8E4A"), Vector3(-0.2, 0.7, 0))
			MeshKit.add(body, MeshKit.box(Vector3(0.8, 0.55, 1.0)), Color("#F2C230"), Vector3(0.75, 0.6, 0))
			MeshKit.add(body, MeshKit.box(Vector3(2.0, 0.08, 1.25)), Color("#2A2A2E"), Vector3(0, 1.6, 0))
			_wheels(body, [Vector3(1.0, 0.25, 0), Vector3(-0.7, 0.25, -0.55), Vector3(-0.7, 0.25, 0.55)], 0.25)
		1:
			MeshKit.add(body, MeshKit.box(Vector3(5.5, 2.0, 1.9)), Color("#2BB3A3"), Vector3(0, 1.4, 0))
			MeshKit.add(body, MeshKit.box(Vector3(5.52, 0.5, 1.92)), Color("#F2B632"), Vector3(0, 0.6, 0))
			for i: int in 6:
				MeshKit.add(body, MeshKit.box(Vector3(0.6, 0.55, 1.94)), Color("#BFDDE5"), Vector3(-2.2 + i * 0.85, 1.75, 0))
			_wheels(body, [Vector3(1.8, 0.4, 0.9), Vector3(1.8, 0.4, -0.9), Vector3(-1.8, 0.4, 0.9), Vector3(-1.8, 0.4, -0.9)], 0.4)
		_:
			MeshKit.add(body, MeshKit.box(Vector3(1.3, 0.35, 0.35)), Color("#E4472B"), Vector3(0, 0.5, 0))
			_wheels(body, [Vector3(0.55, 0.22, 0), Vector3(-0.55, 0.22, 0)], 0.22)
			var seat: Node3D = Node3D.new()  # Tripo cast rider, sitting pose
			seat.position = Vector3(-0.2, 0.02, 0)
			seat.rotation.y = PI * 0.5
			body.add_child(seat)
			ModelLib.cast_member(seat, ModelLib.random_look(), "Sitting_Idle")
	var bob: Tween = body.create_tween().set_loops()
	bob.tween_property(body, "position:y", 0.04, 0.12)
	bob.tween_property(body, "position:y", 0.0, 0.12)
	return v


func _wheels(parent: Node3D, spots: Array[Vector3], r: float) -> void:
	for p: Vector3 in spots:
		MeshKit.add(parent, MeshKit.cylinder(r, r, 0.18), Color("#222224"), p, Vector3(90, 0, 0))


func _spawn_walker() -> void:
	var lane: float = WALK_LANES[randi() % WALK_LANES.size()]
	var dir: float = 1.0 if randf() < 0.5 else -1.0
	var holder: Node3D = Node3D.new()
	holder.position = Vector3(-EDGE_X * dir, 0, lane)
	holder.rotation.y = PI * 0.5 * dir
	add_child(holder)
	var speed: float = randf_range(1.1, 1.5)
	var shirt: Color = SHIRTS[randi() % SHIRTS.size()]
	var lower: Color = PANTS[randi() % PANTS.size()]
	var ped: Node3D = ModelLib.ped(holder, randf() < 0.4, shirt, lower, "Walk_Loop", speed / WALK_ANIM_SPEED)
	var w: Node3D = null if ped else ModelLib.walker(holder, shirt, lower)
	if ped:
		ped.scale = Vector3.ONE * randf_range(0.88, 0.97)
	elif w:
		w.scale = Vector3.ONE * randf_range(0.92, 1.06)
		_walk_cycle(w, speed)
	else:
		var p: Node3D = ModelLib.person(holder, shirt, randf_range(0.85, 1.1))
		var waddle: Tween = p.create_tween().set_loops()
		waddle.tween_property(p, "rotation:z", 0.08, 0.28).set_trans(Tween.TRANS_SINE)
		waddle.tween_property(p, "rotation:z", -0.08, 0.28).set_trans(Tween.TRANS_SINE)
	var tw: Tween = holder.create_tween()
	tw.tween_property(holder, "position:x", EDGE_X * dir, EDGE_X * 2.0 / speed)
	tw.tween_callback(holder.queue_free)


## Swing legs and arms in opposite phase and bob the body; cadence follows speed.
func _walk_cycle(w: Node3D, speed: float) -> void:
	var legs: Array[Node3D] = [w.find_child("LegL", true, false), w.find_child("LegR", true, false)]
	var arms: Array[Node3D] = [w.find_child("ArmL", true, false), w.find_child("ArmR", true, false)]
	var torso: Node3D = w.find_child("Torso", true, false)
	var phase: float = randf() * TAU
	var cadence: float = speed * 4.2
	var tw: Tween = w.create_tween().set_loops()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(w):
			return
		var s: float = sin(t * cadence + phase)
		for i: int in 2:
			var sgn: float = 1.0 if i == 0 else -1.0
			if legs[i]:
				legs[i].rotation.x = s * STRIDE * sgn
			if arms[i]:
				arms[i].rotation.x = -s * ARM_SWING * sgn
		if torso:
			torso.rotation.y = s * 0.06
		w.position.y = absf(cos(t * cadence + phase)) * 0.035, 0.0, TAU / cadence, TAU / cadence)
