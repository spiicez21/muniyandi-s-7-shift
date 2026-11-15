class_name ModelLib
## Uses the Blender-made .glb models in res://assets/models when present,
## otherwise falls back to MeshKit primitives so the game always runs.
## Recolourable parts use a material named "Body" in Blender.

const DIR: String = "res://assets/models/"
## Tripo-made, cleaned and rigged cast lives in assets/models/characters (models/src/process_tripo.sh).
## The folder is scanned at runtime, so new characters need no code changes. Variants made
## from the uncle template are only used until real cast members exist.
const CHAR_DIR: String = DIR + "characters/"
const TEMPLATE_VARIANTS: Array[String] = ["uncle", "young", "curly", "crop", "elder", "towel", "specs"]
const RESERVED: Array[String] = ["muniyandi"]  # Anna only
static var _cast_cache: Array[String] = []


static func characters() -> Array[String]:
	if not _cast_cache.is_empty():
		return _cast_cache
	var all: Array[String] = []
	var d: DirAccess = DirAccess.open(CHAR_DIR)
	if d:
		for f: String in d.get_files():
			f = f.trim_suffix(".remap").trim_suffix(".import")  # exported builds list .import files
			if f.ends_with(".glb"):
				var n: String = f.get_basename()
				if not RESERVED.has(n) and not all.has(n):
					all.append(n)
	var real: Array[String] = all.filter(func(n: String) -> bool: return not TEMPLATE_VARIANTS.has(n))
	_cast_cache = real if not real.is_empty() else all
	if _cast_cache.is_empty():
		_cast_cache = TEMPLATE_VARIANTS.duplicate()
	return _cast_cache
const HERO_CHANCE: float = 0.5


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
	SurfaceFx.character(m, body, alpha)
	return root


## Rigged, animated pedestrian (Quaternius CC0 base + animation library, dressed in Blender).
## Plays `anim` (Walk_Loop, Idle_Loop, Idle_Talking_Loop, Sitting_Idle_Loop) on loop.
## Returns null when the model is missing.
static func ped(parent: Node3D, female: bool, shirt: Color, lower: Color, anim: String, speed: float = 1.0) -> Node3D:
	var look: Dictionary = random_look()
	look.shirt = shirt
	var m: Node3D = cast_member(parent, look, anim, speed)
	if m:
		return m
	m = _load("ped_female" if female else ["ped_male", "ped_male2"][randi() % 2])  # low-poly fallback
	if m == null:
		return null
	parent.add_child(m)
	SurfaceFx.character(m, shirt, 1.0, lower)
	play(m, anim, speed)
	return m


# --- Tripo cast (same art style everywhere) ---------------------------------

const SHIRTS: Array[Color] = [
	Color("#E8D6B0"), Color("#F7F4EC"), Color("#9CC3E6"), Color("#E3A6A0"), Color("#B9D7A8"),
	Color("#F2D48A"), Color("#C9B8E0"), Color("#D9D2C4"), Color("#8FB3C9"),
]
## Hue shifts from the original blue check that stay natural (blue, maroon, purple, brown).
## Avoid 0.6-0.85: those rotate blue into green and read as glitches.
const LUNGI_HUES: Array[float] = [0.0, 0.0, 0.4, 0.12, 0.5]
const SKIN_TINTS: Array[Color] = [Color(1, 1, 1), Color(0.9, 0.86, 0.84), Color(0.8, 0.74, 0.7), Color(1.06, 1.02, 0.98)]


static func random_look() -> Dictionary:
	return {
		"shirt": SHIRTS[randi() % SHIRTS.size()], "lungi_hue": LUNGI_HUES[randi() % LUNGI_HUES.size()],
		"skin": SKIN_TINTS[randi() % SKIN_TINTS.size()], "height": randf_range(0.94, 1.05), "girth": randf_range(0.94, 1.1),
	}


## A Tripo-style character recoloured by `look` {shirt, lungi_hue, skin, height, girth}.
## Returns null if no Tripo character is installed.
static func cast_member(parent: Node3D, look: Dictionary, anim: String = "Idle", speed: float = 1.0) -> Node3D:
	var model: String = look.get("model", characters().pick_random())
	if not TEMPLATE_VARIANTS.has(model) and model != "muniyandi":  # real cast: own colours and build
		look = {"model": model, "recolor": false, "height": randf_range(0.97, 1.03)}
	var m: Node3D = _load("characters/" + model)
	if m == null:
		return null
	parent.add_child(m)
	m.scale = Vector3(look.get("girth", 1.0), look.get("height", 1.0), look.get("girth", 1.0))
	SurfaceFx.variant(m, look)
	play(m, anim, speed)
	return m


## Loop an animation clip ("Walk", "Idle", "Idle_Talking", "Sitting_Idle"; "_Loop" suffix optional).
static func play(m: Node3D, anim: String, speed: float = 1.0, random_start: bool = true) -> void:
	var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
	anim = anim.trim_suffix("_Loop")
	if ap == null or not ap.has_animation(anim):
		return
	ap.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
	if ap.current_animation != anim:
		ap.play(anim, 0.25)
		if random_start:
			ap.seek(randf() * ap.current_animation_length, true)
	ap.speed_scale = speed


## Human-proportioned pedestrian with separate Torso/LegL/LegR/ArmL/ArmR nodes
## (pivoted at hips/shoulders). Returns null when the model is missing.
static func walker(parent: Node3D, shirt: Color, pants: Color) -> Node3D:
	var m: Node3D = _load("walker")
	if m == null:
		return null
	parent.add_child(m)
	SurfaceFx.character(m, shirt, 1.0, pants)
	return m


## Muniyandi Anna: the Tripo cast in a white shirt with a maroon check lungi and towel.
const ANNA_LOOK: Dictionary = {"model": "muniyandi", "shirt": Color("#F7F4EC"), "lungi_hue": 0.4, "skin": Color(1, 1, 1), "height": 1.04, "girth": 1.12}


static func anna(parent: Node3D) -> Node3D:
	var holder: Node3D = Node3D.new()
	parent.add_child(holder)
	if cast_member(holder, ANNA_LOOK, "Idle"):
		return holder
	holder.queue_free()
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
	SurfaceFx.character(m, Color.WHITE)
	return root


static func stall(parent: Node3D) -> void:
	var m: Node3D = _load("stall")
	if m:
		parent.add_child(m)
		var k: Node3D = _load("kettle")
		if k:
			k.position = Vector3(-0.95, 1.1, -0.15)  # off-centre: never hides Anna
			parent.add_child(k)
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


