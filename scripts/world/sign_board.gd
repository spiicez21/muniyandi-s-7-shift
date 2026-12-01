class_name SignBoard
extends Node3D
## A painted Tamil + English shop board. Text is drawn by Godot's UI (HarfBuzz shapes
## Tamil correctly) into a SubViewport, then shown on a quad over the modelled board.

const FONT: FontFile = preload("res://assets/fonts/BalooThambi2.ttf")
const GRIME: Texture2D = preload("res://assets/models/street_enamel.png")
const PX_PER_M: float = 256.0
const STALL_ART: String = "res://assets/signs/muniyandi_board.png"
const SHOP_ART: Dictionary = {"PROVISION STORE": "provisions", "TAILORS": "haircut", "MEDICALS": "medicals", "TIFFIN CENTRE": "tiffin"}
const POSTERS: Array = [[-2.6, -3.0], [-1.2, 2.0], [1.3, -2.0], [2.7, 3.5]]  # counter-front x, tilt

## Boards that match the Blender street/stall models:
## [position, size (m), tamil, english, bg, ink, accent, on_cart]
const BOARDS: Array = [
	[Vector3(0, 3.48, 1.115), Vector2(4.1, 0.74), "முனியாண்டி டீ கடை", "MUNIYANDI TEA STALL", "#1E1E22", "#FFF3DC", "#F2B632", true],
	[Vector3(-5.2, 2.5, -3.17), Vector2(3.05, 0.56), "மளிகை கடை", "PROVISION STORE", "#C9302C", "#FFF3DC", "#F2B632", false],
	[Vector3(5.2, 2.5, -3.17), Vector2(3.05, 0.56), "தையல் கடை", "TAILORS", "#243B6B", "#FFF3DC", "#E76F8B", false],
	[Vector3(9.8, 2.5, -2.57), Vector2(2.55, 0.56), "மருந்தகம்", "MEDICALS", "#2E7D4F", "#FFFFFF", "#F2B632", false],
	[Vector3(-10.2, 2.5, -2.67), Vector2(2.7, 0.56), "டிபன் கடை", "TIFFIN CENTRE", "#E0A526", "#3B2A20", "#C9302C", false],
]


static func build_all(world: Node3D, cart: Node3D) -> void:
	for b: Array in BOARDS:
		var art: String = "res://assets/signs/shop_%s.png" % SHOP_ART.get(b[3], "")
		if not b[7] and ResourceLoader.exists(art):  # painted tin shop signs
			var sz: Vector2 = Vector2(b[1].x * 1.1, b[1].x * 1.1 / 3.0)
			world.add_child(_art_board(art, sz, b[0] + Vector3(0, 0.05, 0.03)))
			continue
		if b[7] and ResourceLoader.exists(STALL_ART):  # team-made painted tin board for the stall
			cart.add_child(_art_board(STALL_ART, Vector2(3.6, 3.6 / 3.044), b[0] + Vector3(0, 0.12, -0.03)))
			continue
		var s: SignBoard = SignBoard.new()
		s.setup(b[1], b[2], b[3], Color(b[4]), Color(b[5]), Color(b[6]))
		s.position = b[0]
		(cart if b[7] else world).add_child(s)


var _size: Vector2
var _tamil: String
var _english: String
var _bg: Color
var _ink: Color
var _accent: Color


func setup(size_m: Vector2, tamil: String, english: String, bg: Color, ink: Color, accent: Color) -> void:
	_size = size_m
	_tamil = tamil
	_english = english
	_bg = bg
	_ink = ink
	_accent = accent


func _ready() -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(_size * PX_PER_M)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	vp.add_child(_painting(Vector2(vp.size)))
	var quad: MeshInstance3D = MeshInstance3D.new()
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = _size
	quad.mesh = mesh
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = vp.get_texture()
	m.roughness = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	quad.material_override = m
	add_child(quad)


## Hand-painted look: flat enamel, inset border, Tamil line large, English below,
## and a light grime overlay so it sits in the world instead of looking printed.
func _painting(px: Vector2) -> Control:
	var root: Control = Control.new()
	root.size = px
	var bg: ColorRect = ColorRect.new()
	bg.color = _bg
	bg.size = px
	root.add_child(bg)
	var border: Panel = Panel.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = _accent
	sb.set_border_width_all(int(px.y * 0.045))
	sb.set_corner_radius_all(int(px.y * 0.08))
	border.add_theme_stylebox_override("panel", sb)
	border.position = px * 0.035
	border.size = px * 0.93
	root.add_child(border)
	var col: VBoxContainer = VBoxContainer.new()
	col.size = px
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", int(-px.y * 0.06))
	root.add_child(col)
	_text(col, _tamil, int(px.y * 0.42), _ink)
	_text(col, _english, int(px.y * 0.22), _accent)
	var grime: TextureRect = TextureRect.new()
	grime.texture = GRIME
	grime.stretch_mode = TextureRect.STRETCH_TILE
	grime.size = px
	grime.modulate = Color(0.45, 0.4, 0.35, 0.16)
	root.add_child(grime)
	return root


func _text(parent: Control, s: String, size: int, color: Color) -> void:
	var l: Label = Label.new()
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 3)
	parent.add_child(l)


## A painted image board (alpha-cut edges so the rusty silhouette shows).
static func _art_board(path: String, size_m: Vector2, pos: Vector3) -> MeshInstance3D:
	var q: MeshInstance3D = MeshInstance3D.new()
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size_m
	q.mesh = mesh
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = load(path)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.roughness = 0.75
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	q.material_override = m
	q.position = pos
	return q


## Torn film posters pasted on the counter front (cover the baked placeholder posters).
static func posters(cart: Node3D) -> void:
	for i: int in POSTERS.size():
		var path: String = "res://assets/signs/poster_%d.png" % (i + 1)
		if not ResourceLoader.exists(path):
			continue
		var q: MeshInstance3D = _art_board(path, Vector2(0.46, 0.64), Vector3(POSTERS[i][0], 0.5, 0.695))
		q.rotation_degrees.z = POSTERS[i][1]
		cart.add_child(q)
