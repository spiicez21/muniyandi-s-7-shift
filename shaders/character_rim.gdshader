shader_type spatial;
// Textured character surface with a warm rim light so chubby shapes pop off the street.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 rim_color : source_color = vec3(1.0, 0.9, 0.75);
uniform float rim_strength : hint_range(0.0, 2.0) = 0.45;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint.rgb;
	ALBEDO = mix(c, vec3(1.0), flash);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	EMISSION = rim_color * rim * rim_strength;
	ROUGHNESS = 0.7;
}
