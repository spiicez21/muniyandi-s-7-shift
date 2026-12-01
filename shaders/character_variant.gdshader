shader_type spatial;
// One Tripo character, many people: recolours the baked albedo by colour class.
//  - shirt (light, low-saturation warm beige) -> shirt_color, keeping fabric shading
//  - lungi/towel check (blue hues)             -> hue-rotated by lungi_hue
//  - skin (warm, saturated)                    -> multiplied by skin_tint
// Whites (vibhuti, plaid whites, eyes) and darks (hair, moustache, sandals) are untouched.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 base_tint : source_color = vec3(1.0);  // untextured parts (hair, beard, glasses)
uniform vec3 shirt_color : source_color = vec3(0.91, 0.84, 0.69);
uniform float lungi_hue : hint_range(0.0, 1.0) = 0.0;
uniform vec3 skin_tint : source_color = vec3(1.0);
uniform vec3 rim_color : source_color = vec3(1.0, 0.9, 0.75);
uniform float rim_strength : hint_range(0.0, 2.0) = 0.35;
uniform float alpha_flash : hint_range(0.0, 1.0) = 0.0;
uniform float recolor : hint_range(0.0, 1.0) = 1.0;  // 0 = keep the character's own colours

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * base_tint;
	vec3 hsv = rgb2hsv(c);
	// soft class masks
	float shirt = smoothstep(0.08, 0.12, hsv.y) * (1.0 - smoothstep(0.32, 0.4, hsv.y))
		* smoothstep(0.55, 0.65, hsv.z) * step(0.04, hsv.x) * step(hsv.x, 0.17);
	float blue = smoothstep(0.15, 0.25, hsv.y) * step(0.52, hsv.x) * step(hsv.x, 0.72);
	float skin = smoothstep(0.38, 0.48, hsv.y) * step(hsv.x, 0.11) * smoothstep(0.25, 0.35, hsv.z);
	vec3 shirt_rgb = shirt_color * (hsv.z / 0.85);
	vec3 lungi_rgb = hsv2rgb(vec3(fract(hsv.x + lungi_hue), hsv.y, hsv.z));
	shirt *= recolor;
	blue *= recolor;
	skin *= recolor;
	c = mix(c, shirt_rgb, shirt);
	c = mix(c, lungi_rgb, blue);
	c = mix(c, c * skin_tint, skin);
	ALBEDO = mix(c, vec3(1.0), alpha_flash);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = rim_color * rim * rim_strength;
	ROUGHNESS = 0.7;
}
