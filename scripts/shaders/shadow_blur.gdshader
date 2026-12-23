shader_type canvas_item;

// Optimized 5-tap soft silhouette drop shadow (44% fewer texture fetches than 9-tap)
uniform float spread : hint_range(1.0, 14.0) = 9.0;
uniform vec4 shadow_col : source_color = vec4(0.045, 0.028, 0.018, 0.28);

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec2 s = TEXTURE_PIXEL_SIZE * spread;
	vec2 diag = s * 0.78;
	float a = texture(TEXTURE, UV).a * 0.32;
	a += texture(TEXTURE, UV + vec2(diag.x, diag.y)).a * 0.17;
	a += texture(TEXTURE, UV + vec2(-diag.x, diag.y)).a * 0.17;
	a += texture(TEXTURE, UV + vec2(diag.x, -diag.y)).a * 0.17;
	a += texture(TEXTURE, UV + vec2(-diag.x, -diag.y)).a * 0.17;
	if (a < 0.002) {
		discard;
	}
	COLOR = vec4(shadow_col.rgb * v_mod.rgb, a * shadow_col.a * v_mod.a);
}
