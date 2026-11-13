shader_type canvas_item;
// Full-screen grade over the 3D view (under the HUD): exposure, contrast,
// saturation, warm/cool tint and a soft vignette. Mutators can change `tint`.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float exposure : hint_range(0.5, 1.5) = 0.82;
uniform float contrast : hint_range(0.5, 1.5) = 1.14;
uniform float saturation : hint_range(0.0, 2.0) = 1.02;
uniform vec3 tint : source_color = vec3(1.0, 0.99, 0.97);
uniform float vignette : hint_range(0.0, 1.0) = 0.38;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;
	c = (c - 0.5) * contrast + 0.5;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation) * tint;
	vec2 d = SCREEN_UV - 0.5;
	c *= 1.0 - vignette * dot(d, d) * 1.8;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
