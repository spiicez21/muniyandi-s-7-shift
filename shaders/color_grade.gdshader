shader_type canvas_item;
// Filmic "evening tea time" grade over the 3D view (under the HUD):
// split-tone (cool indigo shadows, warm amber highlights), gentle contrast S-curve,
// slightly muted saturation, soft vignette and fine animated film grain.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float exposure : hint_range(0.5, 1.5) = 1.0;
uniform float contrast : hint_range(0.0, 1.0) = 0.22;     // S-curve strength
uniform float saturation : hint_range(0.0, 2.0) = 0.9;
uniform vec3 shadow_tint : source_color = vec3(0.80, 0.86, 1.08);
uniform vec3 highlight_tint : source_color = vec3(1.08, 1.0, 0.88);
uniform float vignette : hint_range(0.0, 1.0) = 0.32;
uniform float grain : hint_range(0.0, 0.1) = 0.025;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c *= mix(shadow_tint, highlight_tint, smoothstep(0.15, 0.75, l));
	vec3 s = c * c * (3.0 - 2.0 * c);
	c = mix(c, s, contrast);
	l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	vec2 d = SCREEN_UV - 0.5;
	c *= 1.0 - vignette * dot(d, d) * 2.0;
	c += (hash(SCREEN_UV * 1000.0 + fract(TIME) * 37.0) - 0.5) * grain;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
