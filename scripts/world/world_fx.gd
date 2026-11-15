class_name WorldFx
extends Node3D
## Small living details: urn steam, falling banyan leaves, a flickering bulb,
## the street dog, hopping crows and birds crossing the sky.

const TREE_POS: Vector3 = Vector3(-6.6, 4.2, -1.9)
const BULB_POS: Vector3 = Vector3(-1.6, 2.2, 0.6)
const URN_TOP: Vector3 = Vector3(-0.95, 2.2, -0.15)
const BIRD_GAP: Vector2 = Vector2(8.0, 16.0)
## Clear ground only: behind the stall (between back wall and shops) and the empty
## right-hand sidewalk, so the dog never walks through the stall, wall or queue.
const DOG_PATH: Array[Vector3] = [Vector3(-4.0, 0, -2.5), Vector3(4.6, 0, -2.5), Vector3(9.4, 0, -2.4), Vector3(9.6, 0, 2.6)]
const CROW_SPOTS: Array[Vector3] = [Vector3(-3.9, 0, -2.45), Vector3(5.6, 0, -2.6), Vector3(-3.2, 0, 3.4)]

var cart: Node3D
var _bulb: OmniLight3D
var _bird_t: float = 3.0
var _bark_t: float = 12.0


func setup(p_cart: Node3D) -> void:
	cart = p_cart


## Banyan canopy blobs from the street model (Blender centre/radius -> Godot space).
const CANOPY: Array = [
	[Vector3(-6.6, 4.3, -1.9), 1.7], [Vector3(-8.2, 3.8, -2.3), 1.3], [Vector3(-5.0, 3.9, -1.7), 1.35],
	[Vector3(-6.2, 3.6, -0.9), 1.1], [Vector3(-7.4, 3.7, -2.9), 1.2], [Vector3(-5.7, 4.6, -2.8), 1.1],
	[Vector3(-7.8, 4.4, -1.1), 1.0],
]
const LEAVES: int = 1800
const LEAF_SHADER: Shader = preload("res://shaders/leaf_cards.gdshader")


func _ready() -> void:
	_steam()
	_leaves()
	_evening_motes()
	_bulb_light()
	_dog()
	for i: int in 3:
		_crow(CROW_SPOTS[i])


func _process(delta: float) -> void:
	if _bulb:
		_bulb.light_energy = 1.2 + sin(Time.get_ticks_msec() * 0.03) * 0.05 + (randf() * 0.4 if randf() < 0.01 else 0.0)
	_bird_t -= delta
	_bark_t -= delta
	if _bark_t <= 0.0:
		_bark_t = randf_range(18.0, 35.0)
		Audio.play_sfx("bark", randf_range(0.9, 1.1))
	if _bird_t <= 0.0:
		_bird_t = randf_range(BIRD_GAP.x, BIRD_GAP.y)
		_birds()


func _particles(at: Vector3, color: Color, size: float) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	var mesh: SphereMesh = MeshKit.sphere(size)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	mesh.material = m
	p.mesh = mesh
	p.position = at
	return p


func _steam() -> void:
	var p: CPUParticles3D = _particles(URN_TOP, Color(1, 1, 1, 0.5), 0.08)
	p.amount = 14
	p.lifetime = 2.2
	p.direction = Vector3.UP
	p.spread = 12.0
	p.initial_velocity_min = 0.35
	p.initial_velocity_max = 0.6
	p.gravity = Vector3(0.12, 0.15, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.6
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.55))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	var curve: Curve = Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = curve
	(cart if cart else self).add_child(p)


func _leaves() -> void:
	var p: CPUParticles3D = _particles(TREE_POS, Color("#6E9E3E"), 0.06)
	p.mesh = MeshKit.box(Vector3(0.12, 0.02, 0.07))
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color("#7FA34A")
	p.mesh.surface_set_material(0, m)
	p.amount = 10
	p.lifetime = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(2.2, 0.4, 1.6)
	p.gravity = Vector3(0.25, -0.5, 0.1)
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	p.particle_flag_rotate_y = true
	add_child(p)


func _bulb_light() -> void:
	_bulb = OmniLight3D.new()
	_bulb.light_color = Color("#FFD27A")
	_bulb.omni_range = 4.0
	_bulb.light_energy = 1.2
	_bulb.position = BULB_POS
	(cart if cart else self).add_child(_bulb)


## The street dog wanders between the tree and the bus stop, pausing to sit.
func _dog() -> void:
	var dog: Node3D = Node3D.new()
	MeshKit.add(dog, MeshKit.capsule(0.18, 0.7), Color("#C68642"), Vector3(0, 0.32, 0), Vector3(0, 0, 90))
	MeshKit.add(dog, MeshKit.sphere(0.16), Color("#C68642"), Vector3(0.38, 0.5, 0))
	MeshKit.add(dog, MeshKit.sphere(0.07), Color("#3B2A20"), Vector3(0.53, 0.48, 0))
	for z: float in [-0.08, 0.08]:
		MeshKit.add(dog, MeshKit.box(Vector3(0.06, 0.14, 0.05)), Color("#7A4A2A"), Vector3(0.36, 0.66, z), Vector3(0, 0, -20))
		MeshKit.add(dog, MeshKit.capsule(0.04, 0.25), Color("#B5773A"), Vector3(0.2, 0.12, z))
		MeshKit.add(dog, MeshKit.capsule(0.04, 0.25), Color("#B5773A"), Vector3(-0.2, 0.12, z))
	var tail: MeshInstance3D = MeshKit.add(dog, MeshKit.capsule(0.03, 0.3), Color("#B5773A"), Vector3(-0.42, 0.48, 0), Vector3(0, 0, 40))
	var wag: Tween = tail.create_tween().set_loops()
	wag.tween_property(tail, "rotation:x", 0.5, 0.15)
	wag.tween_property(tail, "rotation:x", -0.5, 0.15)
	dog.position = DOG_PATH[0]
	add_child(dog)
	# Walk the path out and back (ping-pong) so every leg stays on clear ground.
	var route: Array[Vector3] = DOG_PATH.duplicate()
	for i: int in range(DOG_PATH.size() - 2, -1, -1):
		route.append(DOG_PATH[i])
	var walk: Tween = dog.create_tween().set_loops()
	var prev: Vector3 = DOG_PATH[0]
	for spot: Vector3 in route.slice(1):
		var dir: Vector3 = spot - prev
		var yaw: float = atan2(-dir.z, dir.x)  # the dog model faces +X
		walk.tween_property(dog, "rotation:y", yaw, 0.25)
		walk.tween_property(dog, "position", spot, dir.length() / 1.6)
		walk.tween_interval(randf_range(1.5, 4.0))
		prev = spot
	Juice.pop_in(dog)


func _crow(at: Vector3) -> void:
	var crow: Node3D = Node3D.new()
	MeshKit.add(crow, MeshKit.sphere(0.12), Color("#1E1E22"), Vector3(0, 0.14, 0))
	MeshKit.add(crow, MeshKit.sphere(0.08), Color("#2E2E34"), Vector3(0.1, 0.27, 0))
	MeshKit.add(crow, MeshKit.cylinder(0.0, 0.03, 0.1), Color("#4A4A50"), Vector3(0.2, 0.27, 0), Vector3(0, 0, -90))
	crow.position = at
	add_child(crow)
	var hop: Tween = crow.create_tween().set_loops()
	hop.tween_interval(randf_range(1.0, 3.0))
	hop.tween_property(crow, "position:y", at.y + 0.18, 0.1).set_ease(Tween.EASE_OUT)
	hop.tween_property(crow, "position:y", at.y, 0.1).set_ease(Tween.EASE_IN)
	hop.tween_callback(func() -> void: crow.rotate_y(randf_range(-1.5, 1.5)))


func _birds() -> void:
	var flock: Node3D = Node3D.new()
	for i: int in randi_range(3, 5):
		var b: Node3D = Node3D.new()
		for s: float in [-1.0, 1.0]:
			var wing: MeshInstance3D = MeshKit.add(b, MeshKit.box(Vector3(0.05, 0.02, 0.3)), Color("#2A2A2E"), Vector3(0, 0, 0.15 * s))
			var flap: Tween = wing.create_tween().set_loops()
			flap.tween_property(wing, "rotation:x", 0.6 * s, 0.18)
			flap.tween_property(wing, "rotation:x", -0.3 * s, 0.18)
		b.position = Vector3(-i * 0.6, i * 0.15, (i % 2) * 0.5)
		flock.add_child(b)
	flock.position = Vector3(-20, randf_range(7.0, 9.0), randf_range(-6.0, -2.0))
	add_child(flock)
	var tw: Tween = flock.create_tween()
	tw.tween_property(flock, "position:x", 22.0, 9.0)
	tw.tween_callback(flock.queue_free)


## Thousands of swaying leaf cards scattered over the canopy blobs (one MultiMesh draw call).
func _canopy_leaves() -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.22, 0.32)
	quad.center_offset = Vector3(0, 0.16, 0)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = LEAVES
	var total_area: float = 0.0
	for c: Array in CANOPY:
		total_area += c[1] * c[1]
	var i: int = 0
	for c: Array in CANOPY:
		var n: int = int(LEAVES * c[1] * c[1] / total_area)
		for k: int in n:
			if i >= LEAVES:
				break
			var dir: Vector3 = Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized()
			var pos: Vector3 = c[0] + Vector3(dir.x, dir.y * 0.72, dir.z) * c[1] * randf_range(0.92, 1.08)
			var basis: Basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.FORWARD)
			basis = basis.rotated(dir, randf() * TAU).scaled(Vector3.ONE * randf_range(0.7, 1.3))
			mm.set_instance_transform(i, Transform3D(basis, pos))
			mm.set_instance_custom_data(i, Color(randf(), 0, 0, 0))
			i += 1
	mm.visible_instance_count = i
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = LEAF_SHADER
	mi.material_override = mat
	add_child(mi)


## Evening air: warm fireflies drifting under the banyan and dust motes in the stall light.
func _evening_motes() -> void:
	for spec: Array in [[Vector3(-6.0, 1.8, -1.2), Vector3(2.6, 1.2, 2.2), 26, Color(1.0, 0.85, 0.45), 0.035, 4.0],
			[Vector3(0, 1.8, 0.2), Vector3(3.0, 0.8, 0.8), 40, Color(1.0, 0.9, 0.75), 0.012, 3.0]]:
		var p: CPUParticles3D = CPUParticles3D.new()
		var mesh: SphereMesh = MeshKit.sphere(spec[4])
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = spec[3]
		m.emission_enabled = true
		m.emission = spec[3]
		m.emission_energy_multiplier = spec[5]  # above the glow threshold -> soft bloom
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		mesh.material = m
		p.mesh = mesh
		p.position = spec[0]
		p.amount = spec[2]
		p.lifetime = 6.0
		p.preprocess = 6.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = spec[1]
		p.gravity = Vector3(0, 0.03, 0)
		p.initial_velocity_min = 0.02
		p.initial_velocity_max = 0.12
		p.spread = 180.0
		var fade: Gradient = Gradient.new()
		fade.set_color(0, Color(1, 1, 1, 0))
		fade.add_point(0.25, Color(1, 1, 1, 1))
		fade.add_point(0.75, Color(1, 1, 1, 0.8))
		fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
		p.color_ramp = fade
		(cart if cart and spec[2] == 40 else self).add_child(p)
