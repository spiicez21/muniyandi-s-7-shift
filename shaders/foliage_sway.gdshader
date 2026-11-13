shader_type spatial;
// Banyan canopy: wind sway that grows with height, plus soft dappled light.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 0.3) = 0.07;
uniform float base_height = 2.6;

varying vec3 world_pos;

void vertex() {
	float h = clamp(VERTEX.y - base_height, 0.0, 3.0);
	VERTEX.x += sin(TIME * 1.3 + VERTEX.z * 0.7 + VERTEX.x * 0.4) * strength * h;
	VERTEX.z += cos(TIME * 1.1 + VERTEX.x * 0.6) * strength * 0.6 * h;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint.rgb;
	float dapple = 0.92 + 0.12 * sin(TIME * 0.9 + world_pos.x * 2.3) * sin(TIME * 0.7 + world_pos.z * 1.9);
	ALBEDO = c * dapple;
	ROUGHNESS = 0.85;
	BACKLIGHT = vec3(0.25, 0.35, 0.1);
}
