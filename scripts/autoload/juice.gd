extends Node
## Pop-up feel helpers (docs/04). Shake uses decaying trauma on the camera only;
## hit-stop uses a real-time timer so it always resumes.

const SHAKE_DECAY: float = 1.6
const SHAKE_MAX_OFFSET: float = 0.35
const SHAKE_FREQ: float = 30.0

var camera: Camera3D = null
var coin_target: Control = null  # money label, set by HUD
var _cam_base: Vector3 = Vector3.ZERO
var _trauma: float = 0.0
var _t: float = 0.0
var _hit_stop_id: int = 0


func set_camera(cam: Camera3D) -> void:
	camera = cam
	_cam_base = cam.position
	_trauma = 0.0


func _process(delta: float) -> void:
	if camera == null or not is_instance_valid(camera):
		return
	if _trauma <= 0.0:
		camera.position = _cam_base
		return
	_trauma = maxf(_trauma - SHAKE_DECAY * delta, 0.0)
	_t += delta * SHAKE_FREQ
	var s: float = _trauma * _trauma
	camera.position = _cam_base + Vector3(sin(_t * 1.7), sin(_t * 2.3), 0.0) * SHAKE_MAX_OFFSET * s


## strength ~ doc units (0.05 small, 0.15 big); converted to trauma that adds up.
func shake_camera(strength: float, _time: float = 0.15) -> void:
	_trauma = clampf(_trauma + strength * 4.0, 0.0, 1.0)


func hit_stop(time: float = 0.05) -> void:
	_hit_stop_id += 1
	var my_id: int = _hit_stop_id
	Engine.time_scale = 0.05
	await get_tree().create_timer(time, true, false, true).timeout
	if my_id == _hit_stop_id:
		Engine.time_scale = 1.0


func pop_in(node: Node, duration: float = 0.35) -> void:
	if not is_instance_valid(node):
		return
	if not node.has_meta("base_scale"):
		node.set_meta("base_scale", node.get("scale"))
	var target: Variant = node.get_meta("base_scale")
	if target == null:
		return
	node.set("scale", target * 0.01)
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "scale", target, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func pop_out(node: Node, duration: float = 0.2) -> void:
	if not is_instance_valid(node):
		return
	var start: Variant = node.get("scale")
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "scale", start * 0.01, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)


func squash(node: Node3D, amount: float = 0.25) -> void:
	if not is_instance_valid(node):
		return
	var base: Vector3 = Vector3.ONE
	node.scale = Vector3(1.0 + amount, 1.0 - amount, 1.0 + amount)
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "scale", base, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func jelly(node: Node3D) -> void:
	if not is_instance_valid(node):
		return
	var tw: Tween = node.create_tween()
	for i: int in 4:
		var a: float = 0.18 / float(i + 1)
		var sgn: float = 1.0 if i % 2 == 0 else -1.0
		tw.tween_property(node, "scale", Vector3(1.0 - a * sgn, 1.0 + a * sgn, 1.0 - a * sgn), 0.07)
	tw.tween_property(node, "scale", Vector3.ONE, 0.07)


## Rising, fading 3D text.
func float_text(pos: Vector3, text: String, color: Color = Color.WHITE, size: int = 64) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or not scene is Node3D:
		return
	var label: Label3D = Label3D.new()
	label.text = text
	label.modulate = color
	label.outline_modulate = MeshKit.DARK
	label.outline_size = 14
	label.font_size = size
	label.pixel_size = 0.006
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	scene.add_child(label)
	label.global_position = pos
	pop_in(label, 0.25)
	var tw: Tween = label.create_tween().set_parallel(true)
	tw.tween_property(label, "global_position", pos + Vector3.UP * 1.2, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.5)
	tw.chain().tween_callback(label.queue_free)


## Coins arc from a 3D point into the money counter.
func coin_fly(from: Vector3, count: int = 3) -> void:
	if camera == null or not is_instance_valid(camera) or coin_target == null or not is_instance_valid(coin_target):
		return
	var start: Vector2 = camera.unproject_position(from)
	var end: Vector2 = coin_target.global_position + coin_target.size * 0.5
	var layer: Node = coin_target.get_parent()
	for i: int in count:
		var c: ColorRect = ColorRect.new()
		c.color = MeshKit.MUSTARD
		c.size = Vector2(16, 16)
		c.pivot_offset = c.size * 0.5
		c.position = start + Vector2(randf_range(-20, 20), randf_range(-20, 20))
		layer.add_child(c)
		var p0: Vector2 = c.position
		var mid: Vector2 = (p0 + end) * 0.5 + Vector2(0, -120)
		var tw: Tween = c.create_tween()
		tw.tween_interval(i * 0.06)
		tw.tween_method(func(t: float) -> void:
			c.position = p0.lerp(mid, t).lerp(mid.lerp(end, t), t), 0.0, 1.0, 0.5).set_ease(Tween.EASE_IN)
		tw.tween_callback(c.queue_free)
	var pulse: Tween = coin_target.create_tween()
	coin_target.pivot_offset = coin_target.size * 0.5
	pulse.tween_interval(0.45)
	pulse.tween_property(coin_target, "scale", Vector2(1.25, 1.25), 0.06)
	pulse.tween_property(coin_target, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


## Importance tiers keep juice proportional (small / medium / large).
func feedback(pos: Vector3, tier: String) -> void:
	match tier:
		"small":
			pass
		"medium":
			shake_camera(Balance.SHAKE_GREEN, Balance.SHAKE_GREEN_TIME)
		"large":
			shake_camera(Balance.SHAKE_MILESTONE, Balance.SHAKE_MILESTONE_TIME)
			hit_stop(Balance.HIT_STOP)
			float_text(pos + Vector3.UP * 0.6, "*", MeshKit.MUSTARD, 96)


## Dopamine burst for a good serve: confetti + gold sparkles + a warm screen flash.
## power 1 = good, 2 = perfect / combo milestone.
func celebrate(pos: Vector3, power: int = 1) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or not scene is Node3D:
		return
	var colors: Array[Color] = [MeshKit.MUSTARD, MeshKit.CHILLI, MeshKit.TEAL, Color("#E76F8B"), MeshKit.CREAM]
	var conf: CPUParticles3D = CPUParticles3D.new()
	conf.mesh = MeshKit.box(Vector3(0.06, 0.006, 0.035))
	var cm: StandardMaterial3D = StandardMaterial3D.new()
	cm.vertex_color_use_as_albedo = true
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	conf.mesh.surface_set_material(0, cm)
	conf.amount = 26 * power
	conf.lifetime = 1.4
	conf.one_shot = true
	conf.explosiveness = 0.95
	conf.direction = Vector3.UP
	conf.spread = 55.0
	conf.initial_velocity_min = 2.5
	conf.initial_velocity_max = 4.5 + power
	conf.gravity = Vector3(0, -6.0, 0)
	conf.angular_velocity_min = -540.0
	conf.angular_velocity_max = 540.0
	conf.particle_flag_rotate_y = true
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray(colors)
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	conf.color_initial_ramp = grad
	scene.add_child(conf)
	conf.global_position = pos
	conf.emitting = true
	# gold sparkles that bloom (emission above the glow threshold)
	var sp: CPUParticles3D = CPUParticles3D.new()
	sp.mesh = MeshKit.sphere(0.03)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color(1.0, 0.85, 0.4)
	sm.emission_enabled = true
	sm.emission = Color(1.0, 0.8, 0.35)
	sm.emission_energy_multiplier = 6.0
	sp.mesh.surface_set_material(0, sm)
	sp.amount = 14 * power
	sp.lifetime = 0.8
	sp.one_shot = true
	sp.explosiveness = 1.0
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sp.emission_sphere_radius = 0.3
	sp.direction = Vector3.UP
	sp.spread = 180.0
	sp.initial_velocity_min = 1.0
	sp.initial_velocity_max = 2.2
	sp.gravity = Vector3(0, 0.5, 0)
	sp.scale_amount_min = 0.6
	sp.scale_amount_max = 1.4
	scene.add_child(sp)
	sp.global_position = pos
	sp.emitting = true
	get_tree().create_timer(2.0).timeout.connect(func() -> void:
		conf.queue_free()
		sp.queue_free())
	if power >= 2:
		_flash(Color(1.0, 0.85, 0.5, 0.22))


func _flash(c: Color) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 5
	var r: ColorRect = ColorRect.new()
	r.color = c
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r)
	get_tree().root.add_child(layer)
	var tw: Tween = r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.35)
	tw.tween_callback(layer.queue_free)
