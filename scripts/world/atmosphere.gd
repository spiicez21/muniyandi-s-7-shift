class_name Atmosphere
## Tamil Nadu "evening tea time" mood, shared by gameplay and the menu backdrop:
## dusk sky (indigo top, warm temple-orange horizon), low golden sun, cool sky fill,
## soft haze, bloom on warm lamps, and a filmic split-tone grade with fine grain.

const SKY_TOP: Color = Color("#2B3561")
const SKY_HORIZON: Color = Color("#E79A6E")
const GROUND: Color = Color("#3A2E2A")
const SUN: Color = Color("#FFB37A")
const FILL: Color = Color("#6E7FA8")
const HAZE: Color = Color("#8E7F86")
const LAMP: Color = Color("#FFC27A")

var env: Environment
var sky_mat: ProceduralSkyMaterial
var sun: DirectionalLight3D


static func build(root: Node3D) -> Atmosphere:
	var a: Atmosphere = Atmosphere.new()
	a.sky_mat = ProceduralSkyMaterial.new()
	a.sky_mat.sky_top_color = SKY_TOP
	a.sky_mat.sky_horizon_color = SKY_HORIZON
	a.sky_mat.ground_horizon_color = SKY_HORIZON.darkened(0.3)
	a.sky_mat.ground_bottom_color = GROUND
	a.sky_mat.sun_angle_max = 8.0
	var sky: Sky = Sky.new()
	sky.sky_material = a.sky_mat
	a.env = Environment.new()
	a.env.background_mode = Environment.BG_SKY
	a.env.sky = sky
	a.env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.env.ambient_light_color = FILL           # cool twilight fill in the shadows
	a.env.ambient_light_energy = 0.75
	a.env.tonemap_mode = Environment.TONE_MAPPER_AGX
	a.env.tonemap_exposure = 1.05
	a.env.glow_enabled = true                  # warm bulbs and steam bloom softly
	a.env.glow_intensity = 0.6
	a.env.glow_bloom = 0.08
	a.env.glow_hdr_threshold = 1.0
	a.env.fog_enabled = true                   # dusty evening haze toward the back
	a.env.fog_light_color = HAZE
	a.env.fog_density = 0.012
	a.env.fog_sky_affect = 0.15
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = a.env
	root.add_child(we)
	a.sun = DirectionalLight3D.new()
	a.sun.rotation_degrees = Vector3(-22, -55, 0)  # low golden-hour sun = long shadows
	a.sun.light_color = SUN
	a.sun.light_energy = 1.25
	a.sun.shadow_enabled = true
	a.sun.directional_shadow_max_distance = 30.0
	root.add_child(a.sun)
	return a


## Warm practical lights so the stall glows against the dusk (bulb, lamp under the roof).
static func stall_lights(cart: Node3D) -> void:
	for spec: Array in [[Vector3(-1.6, 2.2, 0.6), 1.6, 4.5], [Vector3(1.5, 2.4, 0.2), 1.1, 4.0], [Vector3(0, 2.6, -0.6), 0.9, 5.0]]:
		var l: OmniLight3D = OmniLight3D.new()
		l.position = spec[0]
		l.light_color = LAMP
		l.light_energy = spec[1]
		l.omni_range = spec[2]
		l.omni_attenuation = 1.4
		cart.add_child(l)
		var bulb: MeshInstance3D = MeshInstance3D.new()
		bulb.mesh = MeshKit.sphere(0.06)
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = LAMP
		m.emission_enabled = true
		m.emission = LAMP
		m.emission_energy_multiplier = 4.0  # > glow threshold -> soft bloom
		bulb.material_override = m
		bulb.position = spec[0] + Vector3(0, 0.05, 0)
		cart.add_child(bulb)


## Day-specific sky tints (mutators) keep the dusk structure but shift its colour.
func set_tint(c: Color) -> void:
	sky_mat.sky_horizon_color = SKY_HORIZON.lerp(c, 0.6)
	sky_mat.sky_top_color = SKY_TOP.lerp(c.darkened(0.5), 0.5)


static func add_grade(root: Node) -> CanvasLayer:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 0
	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/color_grade.gdshader")
	rect.material = m
	layer.add_child(rect)
	root.add_child(layer)
	return layer
