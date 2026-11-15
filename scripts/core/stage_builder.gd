class_name StageBuilder
## Builds the static world: ground, banyan tree, bus stop, wall and the movable cart.


## Returns {"cart": Node3D, "wall": Node3D}.
static func build(root: Node3D) -> Dictionary:
	if ResourceLoader.exists(ModelLib.DIR + "street.glb"):
		var street: Node3D = (load(ModelLib.DIR + "street.glb") as PackedScene).instantiate()
		SurfaceFx.puddle_mats.clear()
		root.add_child(street)
		SurfaceFx.street(street)
		SurfaceFx.street_layer(street)
		if ResourceLoader.exists(ModelLib.DIR + "banyan.glb"):  # CC0 Quaternius twisted tree as the banyan
			var tree: Node3D = (load(ModelLib.DIR + "banyan.glb") as PackedScene).instantiate()
			tree.position = Vector3(-6.8, 0.28, -2.4)
			tree.scale = Vector3.ONE * 0.78
			tree.rotation_degrees.y = 35.0
			root.add_child(tree)
			SurfaceFx.street(tree)
	else:
		_primitive_street(root)
	var wall: Node3D = Node3D.new()
	wall.position = Vector3(-6.5, 0, 0.2)
	root.add_child(wall)
	MeshKit.add(wall, MeshKit.box(Vector3(3.2, 2.6, 0.4)), Color("#E7CFAE"), Vector3(0, 1.3, 1.0))
	MeshKit.add(wall, MeshKit.box(Vector3(3.3, 0.15, 0.5)), MeshKit.CHILLI, Vector3(0, 2.65, 1.0))
	var cart: Node3D = Node3D.new()
	root.add_child(cart)
	ModelLib.stall(cart)
	return {"cart": cart, "wall": wall}


static func _primitive_street(root: Node3D) -> void:
	MeshKit.add(root, MeshKit.box(Vector3(30, 0.2, 16)), Color("#D9B98A"), Vector3(0, -0.1, 0))
	MeshKit.add(root, MeshKit.box(Vector3(30, 0.02, 2.2)), Color("#6B6B6B"), Vector3(0, 0.01, 4.6))
	for x: float in [-6.0, -2.0, 2.0, 6.0]:
		MeshKit.add(root, MeshKit.box(Vector3(1.2, 0.03, 0.15)), MeshKit.CREAM, Vector3(x, 0.03, 4.6))
	_tree(root, Vector3(-6.5, 0, -2.5))
	_bus_stop(root, Vector3(6.5, 0, -1.5))


static func _tree(root: Node3D, at: Vector3) -> void:
	var t: Node3D = Node3D.new()
	t.position = at
	root.add_child(t)
	MeshKit.add(t, MeshKit.cylinder(0.45, 0.6, 3.0), Color("#7A4A2A"), Vector3(0, 1.5, 0))
	for p: Vector3 in [Vector3(0, 3.4, 0), Vector3(-1.1, 3.0, 0.3), Vector3(1.1, 3.1, -0.2), Vector3(0.2, 3.0, 1.0)]:
		MeshKit.add(t, MeshKit.sphere(1.2), Color("#3E8E41"), p)
	for x: float in [-0.8, 0.9]:
		MeshKit.add(t, MeshKit.cylinder(0.04, 0.04, 2.0), Color("#5A3A1A"), Vector3(x, 2.0, 0.4))


static func _bus_stop(root: Node3D, at: Vector3) -> void:
	var b: Node3D = Node3D.new()
	b.position = at
	root.add_child(b)
	MeshKit.add(b, MeshKit.cylinder(0.08, 0.08, 2.6), MeshKit.DARK, Vector3(0, 1.3, 0))
	MeshKit.add(b, MeshKit.box(Vector3(0.9, 0.6, 0.08)), MeshKit.NIGHT, Vector3(0, 2.4, 0))
	MeshKit.label(b, "BUS", Vector3(0, 2.4, 0.06), 48, MeshKit.CREAM)
	MeshKit.add(b, MeshKit.box(Vector3(2.0, 0.12, 0.6)), MeshKit.TEAL, Vector3(1.4, 0.5, 0))
