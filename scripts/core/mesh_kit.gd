class_name MeshKit
## Primitive mesh + flat material helpers (docs/04 palette and recipes).

const TEAL: Color = Color("#2BB3A3")
const MUSTARD: Color = Color("#F2B632")
const CHILLI: Color = Color("#E4472B")
const CREAM: Color = Color("#FFF3DC")
const DARK: Color = Color("#3B2A20")
const NIGHT: Color = Color("#243B6B")
const SKIN: Color = Color("#B9774E")
const BRASS: Color = Color("#C9A13B")
const GREEN_OK: Color = Color("#5BC45B")

static var _mats: Dictionary = {}


static func mat(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var key: String = color.to_html() + str(alpha)
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(color, alpha)
	m.roughness = 0.85
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m
	return m


static func add(parent: Node3D, mesh: Mesh, color: Color, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, alpha: float = 1.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(color, alpha)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func box(size: Vector3) -> BoxMesh:
	var m: BoxMesh = BoxMesh.new()
	m.size = size
	return m


static func sphere(r: float) -> SphereMesh:
	var m: SphereMesh = SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	return m


static func capsule(r: float, h: float) -> CapsuleMesh:
	var m: CapsuleMesh = CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 16
	m.rings = 4
	return m


static func cylinder(top: float, bottom: float, h: float) -> CylinderMesh:
	var m: CylinderMesh = CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = 16
	return m


static func torus(inner: float, outer: float) -> TorusMesh:
	var m: TorusMesh = TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = 16
	m.ring_segments = 8
	return m


## Chubby person: capsule body, sphere head, googly eyes, stubby arms.
## Returns the body root so callers can add props. Height ~1.6 * size.
static func person(parent: Node3D, body: Color, size: float = 1.0, alpha: float = 1.0) -> Node3D:
	var root: Node3D = Node3D.new()
	root.scale = Vector3.ONE * size
	parent.add_child(root)
	add(root, capsule(0.38, 1.0), body, Vector3(0, 0.5, 0), Vector3.ZERO, alpha)
	add(root, sphere(0.3), SKIN, Vector3(0, 1.2, 0), Vector3.ZERO, alpha)
	for x: float in [-0.11, 0.11]:
		add(root, sphere(0.08), Color.WHITE, Vector3(x, 1.25, 0.25), Vector3.ZERO, alpha)
		add(root, sphere(0.04), DARK, Vector3(x, 1.25, 0.32), Vector3.ZERO, alpha)
	for x: float in [-0.42, 0.42]:
		add(root, capsule(0.08, 0.4), body.darkened(0.15), Vector3(x, 0.55, 0), Vector3(0, 0, -20.0 * signf(x)), alpha)
	return root


static func label(parent: Node3D, text: String, pos: Vector3, size: int = 48, color: Color = DARK) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.006
	l.modulate = color
	l.outline_modulate = CREAM
	l.outline_size = 10
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = pos
	parent.add_child(l)
	return l
