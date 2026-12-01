class_name Backdrop
extends Control
## Cinematic background for every menu screen: the live dusk tea-shop street, a slowly
## orbiting camera, the film grade, then a soft dark vignette so the card in front pops.

const ORBIT_CENTER: Vector3 = Vector3(0, 1.4, 0.2)

var _cam: Camera3D
var _t: float = 0.0
var _radius: float = 9.0
var _height: float = 1.6
var _phase: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vpc: SubViewportContainer = SubViewportContainer.new()
	vpc.stretch = true
	vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vpc)
	var vp: SubViewport = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	vpc.add_child(vp)
	var world: Node3D = Node3D.new()
	vp.add_child(world)
	Atmosphere.build(world)
	var parts: Dictionary = StageBuilder.build(world)
	var cart: Node3D = parts.cart
	SignBoard.build_all(world, cart)
	Atmosphere.stall_lights(cart)
	world.add_child(AmbientLife.new())
	var fx: WorldFx = WorldFx.new()
	fx.setup(cart)
	world.add_child(fx)
	var anna: Node3D = Node3D.new()
	anna.position = Vector3(0.3, 0, -0.9)
	cart.add_child(anna)
	ModelLib.anna(anna)
	_cam = Camera3D.new()
	_cam.fov = 45.0
	world.add_child(_cam)
	_phase = randf() * TAU
	_update_cam()
	# grade + vignette
	var grade: ColorRect = ColorRect.new()
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gm: ShaderMaterial = ShaderMaterial.new()
	gm.shader = preload("res://shaders/color_grade.gdshader")
	grade.material = gm
	add_child(grade)
	var vig: TextureRect = TextureRect.new()
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(0.05, 0.03, 0.02, 0.15))
	g.set_color(1, Color(0.05, 0.03, 0.02, 0.75))
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.1, 1.1)
	vig.texture = gt
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)


func _process(delta: float) -> void:
	_t += delta
	_update_cam()


func _update_cam() -> void:
	# gentle swing across the FRONT of the shop only (the street is built facing +Z)
	var a: float = sin(_phase + _t * 0.07) * 0.55
	var pos: Vector3 = ORBIT_CENTER + Vector3(sin(a) * _radius, _height + sin(_t * 0.2) * 0.25, cos(a) * _radius)
	if is_instance_valid(_cam) and _cam.is_inside_tree():
		_cam.look_at_from_position(pos, ORBIT_CENTER)
