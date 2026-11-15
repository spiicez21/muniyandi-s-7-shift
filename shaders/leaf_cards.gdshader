shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Banyan leaf card: procedural leaf silhouette (alpha scissor), per-instance colour
// variation, wind sway that grows toward the outside of the canopy, warm backlight.

uniform vec3 leaf_dark : source_color = vec3(0.17, 0.30, 0.13);
uniform vec3 leaf_light : source_color = vec3(0.42, 0.58, 0.22);
uniform float sway = 0.06;

varying float v_tint;

void vertex() {
	v_tint = INSTANCE_CUSTOM.r;
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float t = TIME * (1.2 + v_tint * 0.6) + wp.x * 0.8 + wp.z * 0.6;
	VERTEX.x += sin(t) * sway * (UV.y + 0.3);
	VERTEX.z += cos(t * 0.8) * sway * 0.6 * (UV.y + 0.3);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	// pointed oval leaf with a midrib
	float leaf = 1.0 - smoothstep(0.85, 1.0, length(vec2(p.x * (1.6 + p.y * 0.6), p.y)));
	if (leaf < 0.5) {
		discard;
	}
	float rib = 1.0 - smoothstep(0.0, 0.06, abs(p.x)) * 0.0 - smoothstep(0.03, 0.0, abs(p.x)) * 0.25;
	vec3 c = mix(leaf_dark, leaf_light, v_tint) * rib;
	ALBEDO = c;
	ROUGHNESS = 0.7;
	BACKLIGHT = vec3(0.35, 0.4, 0.12);
	SPECULAR = 0.3;
}
