shader_type spatial;
render_mode blend_mix, depth_draw_always;
// Day 4 ghosts: translucent, cool rim and a slow shimmer.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.85, 0.9, 1.0, 1.0);
uniform float alpha : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint.rgb;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = c;
	EMISSION = vec3(0.6, 0.75, 1.0) * rim;
	ALPHA = alpha * (0.75 + 0.25 * sin(TIME * 3.0 + UV.y * 10.0)) + rim * 0.3;
}
