shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, unshaded;
// Monsoon puddle with a real planar reflection (PuddleReflection SubViewport):
// people, stall and sky are mirrored, wobbled by slow surface waves + raindrop ripples,
// tinted murky teal-green, with fresnel, wave crests, a warm lamp glint and floating specks.

uniform sampler2D reflection_tex : source_color, filter_linear, hint_default_black;
uniform bool has_reflection = false;
uniform vec3 water_tint : source_color = vec3(0.32, 0.52, 0.50);
uniform vec3 water_deep : source_color = vec3(0.12, 0.22, 0.22);
uniform vec3 sky_fallback : source_color = vec3(0.55, 0.45, 0.48);
uniform vec3 lamp : source_color = vec3(1.0, 0.78, 0.5);
uniform float wobble = 0.012;
uniform float ripple_density = 3.0;
uniform float drop_rate = 0.5;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash2(i).x, b = hash2(i + vec2(1, 0)).x, c = hash2(i + vec2(0, 1)).x, d = hash2(i + vec2(1, 1)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec2 ripples(vec2 p) {
	vec2 n = vec2(0.0);
	vec2 cell = floor(p);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = cell + vec2(float(x), float(y));
			vec2 h = hash2(c);
			float t = fract(TIME * drop_rate + h.x);
			vec2 d = p - (c + h);
			float r = length(d);
			float ring = sin((r - t * 0.9) * 40.0) * smoothstep(0.0, 0.05, t * 0.9 - r + 0.05)
				* (1.0 - smoothstep(0.0, 0.9, t)) * smoothstep(0.35, 0.0, r);
			n += normalize(d + 1e-4) * ring;
		}
	}
	return n;
}

void fragment() {
	vec2 wp = world_pos.xz;
	vec2 waves = vec2(noise(wp * 1.6 + vec2(TIME * 0.25, 0.0)), noise(wp * 1.6 + vec2(0.0, TIME * 0.21))) - 0.5;
	vec2 rp = ripples(wp * ripple_density);
	vec2 disp = waves * 2.0 + rp * 0.6;
	vec3 refl = sky_fallback;
	if (has_reflection) {
		refl = texture(reflection_tex, SCREEN_UV + disp * wobble).rgb;
	}
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 n = normalize(vec3(disp.x * 0.3, 1.0, disp.y * 0.3));
	float fres = 0.55 + 0.45 * pow(1.0 - max(dot(n, v), 0.0), 3.0);
	vec3 col = mix(water_deep, refl * water_tint * 1.9, fres);
	float crest = smoothstep(0.62, 0.8, noise(wp * 4.0 + disp * 3.0 + TIME * 0.15));
	col += vec3(0.85, 0.92, 0.9) * crest * 0.18;
	vec3 r = reflect(-v, n);
	col += lamp * pow(max(dot(r, normalize(vec3(0.3, 0.55, -1.0))), 0.0), 60.0) * 1.4;
	float speck = step(0.985, hash2(floor(wp * 22.0 + vec2(TIME * 0.05, 0.0))).x);
	col = mix(col, vec3(0.9, 0.55, 0.3), speck * 0.6);
	ALBEDO = col;
	ALPHA = 0.9;
}
