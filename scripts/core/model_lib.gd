class_name ModelLib
## Uses the Blender-made .glb models in res://assets/models when present,
## otherwise falls back to MeshKit primitives so the game always runs.
## Recolourable parts use a material named "Body" in Blender.

const DIR: String = "res://assets/models/"


static func _load(model: String) -> Node3D:
	var path: String = DIR + model + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var scene: PackedScene = load(path)
	return scene.instantiate() as Node3D if scene else null


static func person(parent: Node3D, body: Color, size: float = 1.0, alpha: float = 1.0) -> Node3D:
	var m: Node3D = _load("person")
	if m == null:
		return MeshKit.person(parent, body, size, alpha)
	var root: Node3D = Node3D.new()
	root.scale = Vector3.ONE * size
	parent.add_child(root)
	root.add_child(m)
	_recolor(m, body, alpha)
	return root


static func anna(parent: Node3D) -> Node3D:
	var m: Node3D = _load("anna")
	var root: Node3D
	if m == null:
		root = MeshKit.person(parent, MeshKit.CREAM, 1.15)
		MeshKit.add(root, MeshKit.box(Vector3(0.36, 0.07, 0.08)), MeshKit.DARK, Vector3(0, 1.1, 0.28))
		MeshKit.add(root, MeshKit.box(Vector3(0.18, 0.05, 0.5)), MeshKit.CHILLI, Vector3(0.28, 0.95, 0), Vector3(0, 0, -30))
		return root
	root = Node3D.new()
	root.scale = Vector3.ONE * 1.15
	parent.add_child(root)
	root.add_child(m)
	return root


static func stall(parent: Node3D) -> void:
	var m: Node3D = _load("stall")
	if m:
		parent.add_child(m)
		var k: Node3D = _load("kettle")
		if k:
			k.position = Vector3(0, 1.1, 0.05)
			parent.add_child(k)
		_station_labels(parent)
		return
	MeshKit.add(parent, MeshKit.box(Vector3(6.4, 1.0, 1.0)), MeshKit.TEAL, Vector3(0, 0.5, 0.2))
	MeshKit.add(parent, MeshKit.box(Vector3(6.6, 0.12, 1.2)), MeshKit.CREAM, Vector3(0, 1.06, 0.2))
	for x: float in [-3.1, 3.1]:
		MeshKit.add(parent, MeshKit.cylinder(0.09, 0.09, 3.0), MeshKit.DARK, Vector3(x, 1.5, -1.4))
		MeshKit.add(parent, MeshKit.cylinder(0.09, 0.09, 2.6), MeshKit.DARK, Vector3(x, 1.3, 0.6))
	MeshKit.add(parent, MeshKit.box(Vector3(7.0, 0.14, 2.6)), MeshKit.CHILLI, Vector3(0, 2.95, -0.4), Vector3(-12, 0, 0))
	MeshKit.add(parent, MeshKit.box(Vector3(3.6, 0.5, 0.06)), MeshKit.MUSTARD, Vector3(0, 2.55, 0.85))
	MeshKit.label(parent, "MUNIYANDI TEA STALL", Vector3(0, 2.55, 0.9), 40, MeshKit.DARK).billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_stations(parent)


## Kettle, sugar jar and snack tray on the counter (also used beside the glb stall).
static func _stations(parent: Node3D) -> void:
	var k: Node3D = _load("kettle")
	if k:
		k.position = Vector3(0, 1.12, 0.1)
		parent.add_child(k)
	else:
		MeshKit.add(parent, MeshKit.sphere(0.32), MeshKit.BRASS, Vector3(0, 1.4, 0.1))
		MeshKit.add(parent, MeshKit.cylinder(0.04, 0.07, 0.4), MeshKit.BRASS, Vector3(0.36, 1.5, 0.1), Vector3(0, 0, -55))
		MeshKit.add(parent, MeshKit.torus(0.18, 0.24), MeshKit.BRASS, Vector3(0, 1.72, 0.1), Vector3(90, 0, 0))
	MeshKit.add(parent, MeshKit.cylinder(0.22, 0.22, 0.4), Color.WHITE, Vector3(-2.2, 1.32, 0.1), Vector3.ZERO, 0.8)
	MeshKit.add(parent, MeshKit.cylinder(0.18, 0.18, 0.2), MeshKit.CREAM, Vector3(-2.2, 1.2, 0.1))
	MeshKit.add(parent, MeshKit.box(Vector3(1.0, 0.08, 0.6)), MeshKit.BRASS, Vector3(2.2, 1.15, 0.1))
	for i: int in 4:
		MeshKit.add(parent, MeshKit.torus(0.05, 0.13), Color("#C77A2C"), Vector3(1.9 + i * 0.2, 1.22, 0.1), Vector3(90, 0, 0))
	_station_labels(parent)


static func _station_labels(parent: Node3D) -> void:
	var labels: Array[String] = TextBank.STATIONS
	for i: int in labels.size():
		var l: Label3D = MeshKit.label(parent, labels[i], Vector3(Anna.STATION_X[i], 0.55, 0.75), 44, MeshKit.CREAM)
		l.outline_modulate = MeshKit.DARK


static func cup(parent: Node3D, tea: Color) -> Node3D:
	var root: Node3D = Node3D.new()
	parent.add_child(root)
	var m: Node3D = _load("cup")
	if m:
		root.add_child(m)
	else:
		MeshKit.add(root, MeshKit.cylinder(0.16, 0.11, 0.34), Color.WHITE, Vector3.ZERO, Vector3.ZERO, 0.85)
	MeshKit.add(root, MeshKit.cylinder(0.14, 0.14, 0.04), tea, Vector3(0, 0.12, 0))
	return root


static func _recolor(node: Node, body: Color, alpha: float) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node
		for s: int in mi.mesh.get_surface_count():
			var src: Material = mi.mesh.surface_get_material(s)
			if not src is BaseMaterial3D:
				continue
			var is_body: bool = src.resource_name == "Body"
			if not is_body and alpha >= 1.0:
				continue
			# Keep the baked texture; tint the Body fabric and fade ghosts.
			var m: BaseMaterial3D = src.duplicate()
			if is_body:
				m.albedo_color = body
			if alpha < 1.0:
				m.albedo_color.a = alpha
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mi.set_surface_override_material(s, m)
	for child: Node in node.get_children():
		_recolor(child, body, alpha)
