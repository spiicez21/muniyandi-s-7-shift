class_name SurfaceFx
## Swaps imported glTF materials for the stylized shaders, matched by Blender material name.

const RIM: Shader = preload("res://shaders/character_rim.gdshader")
const GHOST: Shader = preload("res://shaders/character_ghost.gdshader")
const FOLIAGE: Shader = preload("res://shaders/foliage_sway.gdshader")
const PUDDLE: Shader = preload("res://shaders/puddle.gdshader")


## Rim-lit characters. The "Body" fabric takes `body` as its tint; alpha < 1 makes a ghost.
static func character(node: Node, body: Color, alpha: float = 1.0, pants: Color = Color.WHITE) -> void:
	_each_surface(node, func(src: BaseMaterial3D) -> Material:
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = GHOST if alpha < 1.0 else RIM
		m.set_shader_parameter("albedo_tex", src.albedo_texture)
		var tint: Color = src.albedo_color
		if src.resource_name == "Body":
			tint = body
		elif src.resource_name == "Pants":
			tint = pants
		m.set_shader_parameter("tint", tint)
		if alpha < 1.0:
			m.set_shader_parameter("alpha", alpha)
		return m)


const VARIANT: Shader = preload("res://shaders/character_variant.gdshader")


## Tripo cast recolour: one shared texture, per-person shirt / check / skin colours.
## alpha < 1 (ghosts) falls back to the ghost shader.
static func variant(node: Node, look: Dictionary, alpha: float = 1.0) -> void:
	_each_surface(node, func(src: BaseMaterial3D) -> Material:
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = GHOST if alpha < 1.0 else VARIANT
		m.set_shader_parameter("albedo_tex", src.albedo_texture)
		if alpha < 1.0:
			m.set_shader_parameter("alpha", alpha)
			return m
		m.set_shader_parameter("base_tint", Color.WHITE if src.albedo_texture else src.albedo_color)
		m.set_shader_parameter("shirt_color", look.get("shirt", Color("#E8D6B0")))
		m.set_shader_parameter("lungi_hue", look.get("lungi_hue", 0.0))
		m.set_shader_parameter("skin_tint", look.get("skin", Color.WHITE))
		m.set_shader_parameter("recolor", 1.0 if look.get("recolor", true) else 0.0)
		return m)


static var puddle_mats: Array[ShaderMaterial] = []


## Hand the planar reflection texture to every puddle material.
static func set_reflection(tex: Texture2D) -> void:
	for m: ShaderMaterial in puddle_mats:
		m.set_shader_parameter("reflection_tex", tex)
		m.set_shader_parameter("has_reflection", true)


## Every mesh of the merged street goes on render layer 2 (hidden from the mirror camera).
static func street_layer(node: Node) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = 2
	for c: Node in node.get_children():
		street_layer(c)


## Street: swaying banyan leaves and rippling puddles.
static func street(node: Node) -> void:
	_each_surface(node, func(src: BaseMaterial3D) -> Material:
		match src.resource_name:
			"Leaf", "LeafDark":
				var m: ShaderMaterial = ShaderMaterial.new()
				m.shader = FOLIAGE
				m.set_shader_parameter("albedo_tex", src.albedo_texture)
				m.set_shader_parameter("tint", src.albedo_color)
				if src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:  # downloaded tree: red alpha leaf cards
					m.set_shader_parameter("recolor", true)
					m.set_shader_parameter("base_height", 2.0)
				return m
			"Puddle":
				var p: ShaderMaterial = ShaderMaterial.new()
				p.shader = PUDDLE
				puddle_mats.append(p)
				return p
		return null)


static func _each_surface(node: Node, make: Callable) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node
		for s: int in mi.mesh.get_surface_count():
			var src: Material = mi.mesh.surface_get_material(s)
			if src is BaseMaterial3D:
				var m: Material = make.call(src)
				if m != null:
					mi.set_surface_override_material(s, m)
	for child: Node in node.get_children():
		_each_surface(child, make)
