shader_type canvas_item;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

uniform float sheen_pos : hint_range(-0.6, 1.8) = -0.5;
uniform float sheen_width : hint_range(0.05, 0.4) = 0.16;
uniform float sheen_strength : hint_range(0.0, 1.0) = 0.48;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.01) {
		discard;
	}
	float diag = UV.x - UV.y * 0.30;
	float dist = abs(diag - sheen_pos);
	vec3 col = c.rgb;
	if (dist < sheen_width) {
		float band = smoothstep(sheen_width, 0.0, dist);
		float lum = dot(c.rgb, LUMA);
		float gold_mask = smoothstep(0.26, 0.62, lum);
		col += vec3(1.0, 0.96, 0.80) * (band * band * gold_mask * sheen_strength);
	}
	COLOR = vec4(col * v_mod.rgb, c.a * v_mod.a);
}
