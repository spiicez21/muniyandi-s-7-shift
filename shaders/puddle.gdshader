shader_type spatial;
render_mode blend_mix, cull_back;
// Rain puddles: glossy, fresnel sky reflection and expanding ripple rings.

uniform vec4 water : source_color = vec4(0.36, 0.48, 0.58, 0.85);
uniform vec3 sky : source_color = vec3(0.95, 0.85, 0.7);
uniform float ripple_scale = 0.9;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = world_pos.xz * ripple_scale;
	vec2 id = floor(cell);
	float phase = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
	float d = length(fract(cell) - 0.5);
	float t = fract(TIME * 0.45 + phase);
	float ring = smoothstep(0.03, 0.0, abs(d - t * 0.5)) * (1.0 - t);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(water.rgb, sky, fres * 0.6) + ring * 0.25;
	ROUGHNESS = 0.05;
	METALLIC = 0.2;
	SPECULAR = 0.9;
	ALPHA = water.a;
}
