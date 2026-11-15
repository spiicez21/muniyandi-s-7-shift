shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;
// Monsoon puddle: fake reflection of the dusk sky + warm stall lamps, raindrop ripples that
// distort the reflection, fresnel, a dark wet rim and a soft feathered edge.

uniform vec3 sky_top : source_color = vec3(0.17, 0.21, 0.38);
uniform vec3 sky_horizon : source_color = vec3(0.91, 0.6, 0.43);
uniform vec3 water_deep : source_color = vec3(0.30, 0.34, 0.42);
uniform vec3 lamp : source_color = vec3(1.0, 0.76, 0.48);
uniform float ripple_density = 3.0;
uniform float drop_rate = 0.55;

varying vec3 world_pos;
varying vec2 local;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	local = VERTEX.xz;
}

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

// sum of expanding ring waves from random drops in a grid -> normal perturbation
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
	vec2 rp = ripples(world_pos.xz * ripple_density);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 n = normalize(vec3(rp.x * 0.25, 1.0, rp.y * 0.25));
	vec3 r = reflect(-v, n);
	float up = clamp(r.y, 0.0, 1.0);
	vec3 sky = mix(sky_horizon, sky_top, pow(up, 0.55));
	// warm lamp glint reflected from the stall direction (+x, -z of the puddle)
	float glint = pow(max(dot(r, normalize(vec3(0.3, 0.55, -1.0))), 0.0), 60.0);
	float fres = 0.45 + 0.55 * pow(1.0 - max(dot(n, v), 0.0), 3.0);
	vec3 col = mix(water_deep, sky, fres) + lamp * glint * 1.6;
	// radial feather + darker wet rim (local mesh space is a unit-ish disc)
	float d = 0.0;  // street mesh is merged, so no per-puddle local space: no edge feather
	float edge = smoothstep(1.0, 0.82, d);
	float rim = smoothstep(0.7, 0.95, d) * (1.0 - smoothstep(0.95, 1.0, d));
	col = mix(col, col * 0.55, rim * 0.6);
	ALBEDO = col * 0.25;
	EMISSION = col * 0.75;     // reflection reads even in shadow
	ROUGHNESS = 0.04;
	SPECULAR = 1.0;
	ALPHA = 0.82;
}
