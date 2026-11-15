shader_type canvas_item;
// Full-screen grade over the 3D view (under the HUD): exposure, contrast,
// saturation, warm/cool tint and a soft vignette. Mutators can change `tint`.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float exposure : hint_range(0.5, 1.5) = 0.95;
uniform float contrast : hint_range(0.5, 1.5) = 1.0;
uniform float saturation : hint_range(0.0, 2.0) = 0.88;
uniform vec3 tint : source_color = vec3(0.98, 1.0, 1.02);  // slightly cool = fresh morning air
uniform float lift : hint_range(0.0, 0.2) = 0.05;           // raise shadows for a soft, airy look
uniform float vignette : hint_range(0.0, 1.0) = 0.15;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;
	c = (c - 0.5) * contrast + 0.5;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation) * tint;
	c = c * (1.0 - lift) + lift;
	vec2 d = SCREEN_UV - 0.5;
	c *= 1.0 - vignette * dot(d, d) * 1.8;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
