shader_type spatial;
render_mode cull_disabled;
// Banyan canopy: wind sway that grows with height, alpha-cut leaf cards, optional recolour of
// the leaf texture to banyan greens (luminance x two greens), soft dappled light, backlight.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 0.3) = 0.07;
uniform float base_height = 2.6;
uniform bool recolor = false;
uniform vec3 green_dark : source_color = vec3(0.12, 0.27, 0.10);
uniform vec3 green_light : source_color = vec3(0.45, 0.62, 0.22);

varying vec3 world_pos;

void vertex() {
	float h = clamp(VERTEX.y - base_height, 0.0, 3.0);
	VERTEX.x += sin(TIME * 1.3 + VERTEX.z * 0.7 + VERTEX.x * 0.4) * strength * h;
	VERTEX.z += cos(TIME * 1.1 + VERTEX.x * 0.6) * strength * 0.6 * h;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	vec3 c = t.rgb * tint.rgb;
	if (recolor) {
		float l = dot(t.rgb, vec3(0.299, 0.587, 0.114));
		c = mix(green_dark, green_light, smoothstep(0.08, 0.55, l));
	}
	float dapple = 0.92 + 0.12 * sin(TIME * 0.9 + world_pos.x * 2.3) * sin(TIME * 0.7 + world_pos.z * 1.9);
	ALBEDO = c * dapple;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;   // leaf cut-outs stay in the opaque pass (no sorting issues)
	ROUGHNESS = 0.85;
	BACKLIGHT = vec3(0.25, 0.35, 0.1);
}
