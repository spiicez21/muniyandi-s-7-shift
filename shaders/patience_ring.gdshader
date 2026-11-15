shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, blend_mix;
// Billboard radial patience timer: a ring that empties clockwise and shifts green -> amber -> red.

uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform vec3 good : source_color = vec3(0.36, 0.77, 0.36);
uniform vec3 mid : source_color = vec3(0.95, 0.71, 0.2);
uniform vec3 bad : source_color = vec3(0.89, 0.28, 0.17);

void vertex() {
	// face the camera
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(0.62, 0.66, r) * (1.0 - smoothstep(0.94, 0.98, r));
	float disc = 1.0 - smoothstep(0.98, 1.0, r);
	float ang = fract(atan(p.x, -p.y) / 6.2831853 + 1.0);   // 0 at top, clockwise
	float filled = step(ang, progress);
	vec3 col = progress > 0.5 ? mix(mid, good, (progress - 0.5) * 2.0) : mix(bad, mid, progress * 2.0);
	vec3 track = vec3(0.12, 0.09, 0.07);
	ALBEDO = mix(track, col, filled * ring);
	ALPHA = max(disc * 0.55, ring) * disc;
}
