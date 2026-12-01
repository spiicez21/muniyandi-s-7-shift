class_name PuddleReflection
extends SubViewport
## Planar reflection for the street puddles: a camera mirrored below the wet ground plane
## renders the world into this viewport each frame; the puddle shader samples it at the
## screen position, wobbles it with ripples and tints it like muddy monsoon water.

const GROUND_Y: float = 0.05
const SCALE: float = 0.75  # reflection resolution relative to the screen (cheap, it gets blurred anyway)

static var texture_ref: ViewportTexture = null

var main_cam: Camera3D
var _cam: Camera3D


func setup(cam: Camera3D) -> void:
	main_cam = cam


func _ready() -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	msaa_3d = Viewport.MSAA_DISABLED
	_cam = Camera3D.new()
	_cam.cull_mask = 0xFFFFF & ~2  # skip layer 2: the merged street/ground mesh would block the mirror view
	add_child(_cam)
	texture_ref = get_texture()
	_resize()
	get_tree().root.size_changed.connect(_resize)


func _resize() -> void:
	size = Vector2i(get_tree().root.get_visible_rect().size * SCALE)


func _process(_delta: float) -> void:
	if main_cam == null or not is_instance_valid(main_cam):
		return
	_cam.fov = main_cam.fov
	_cam.near = main_cam.near
	_cam.far = main_cam.far
	# mirror the camera across y = GROUND_Y
	var t: Transform3D = main_cam.global_transform
	var p: Vector3 = t.origin
	p.y = 2.0 * GROUND_Y - p.y
	var fwd: Vector3 = -t.basis.z
	fwd.y = -fwd.y
	var up: Vector3 = t.basis.y
	up.y = -up.y
	_cam.global_transform = Transform3D(Basis.looking_at(fwd, up), p)
