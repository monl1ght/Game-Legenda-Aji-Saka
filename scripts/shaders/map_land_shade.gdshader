shader_type canvas_item;
render_mode unshaded;

// Shader relief kartografi untuk daratan Medang Kamulan & Pulau Majeti:
// - Bayangan jatuh garis pantai ke laut + aksen bibir pantai agar pulau terasa timbul
// - Pencahayaan hangat terarah dari kanan-atas + shading lembah perkamen halus
// - Harmoni warna lintas babak cerita tanpa mengurangi keterbacaan label peta

uniform vec3 land_mood_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float mood_strength : hint_range(0.0, 0.6) = 0.0;
uniform vec3 relief_warm : source_color = vec3(1.04, 1.00, 0.92);
uniform vec3 relief_cool : source_color = vec3(0.94, 0.91, 0.88);
uniform float shore_shadow_strength : hint_range(0.0, 0.65) = 0.34;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;

	if (c.a < 0.55) {
		// Area laut tepat di luar bibir pantai: bayangan jatuh daratan searah cahaya kanan-atas -> kiri-bawah
		vec2 sh_uv = clamp(UV + vec2(px.x * 7.5, -px.y * 9.5), vec2(0.001), vec2(0.999));
		vec2 sh_uv2 = clamp(UV + vec2(px.x * 3.5, -px.y * 4.5), vec2(0.001), vec2(0.999));
		float cast_a = max(texture(TEXTURE, sh_uv).a, texture(TEXTURE, sh_uv2).a);

		// AO garis pantai dekat
		float near_a = max(
			max(texture(TEXTURE, clamp(UV + vec2(px.x * 4.0, 0.0), vec2(0.001), vec2(0.999))).a,
				texture(TEXTURE, clamp(UV - vec2(px.x * 4.0, 0.0), vec2(0.001), vec2(0.999))).a),
			max(texture(TEXTURE, clamp(UV + vec2(0.0, px.y * 4.0), vec2(0.001), vec2(0.999))).a,
				texture(TEXTURE, clamp(UV - vec2(0.0, px.y * 4.0), vec2(0.001), vec2(0.999))).a)
		);

		float drop_w = clamp((cast_a * 0.72 + near_a * 0.48) * (1.0 - c.a), 0.0, 1.0);
		if (drop_w < 0.01 && c.a < 0.01) {
			discard;
		}
		vec3 shore_col = mix(vec3(0.16, 0.14, 0.11), c.rgb, c.a);
		float out_a = max(c.a, drop_w * shore_shadow_strength);
		COLOR = vec4(shore_col * v_mod.rgb, out_a * v_mod.a);
	} else {
		// Relief hangat kanan-atas vs teduh kiri-bawah di permukaan daratan
		float sun_grad = clamp(dot(UV - vec2(0.46, 0.50), vec2(0.76, -0.65)) * 0.65 + 0.50, 0.0, 1.0);
		vec3 col = c.rgb * mix(relief_cool, relief_warm, sun_grad);

		// Tebal tinta halus di tepi daratan yang menghadap bayangan agar garis pantai tajam berkelas
		float edge_probe = texture(TEXTURE, clamp(UV + vec2(-px.x * 2.5, px.y * 2.5), vec2(0.001), vec2(0.999))).a;
		float rim_dark = (1.0 - edge_probe) * 0.14;
		col *= (1.0 - rim_dark);

		// Aksen sinar tipis di sisi menghadap matahari (puncak pulau menghadap kanan-atas)
		float sun_edge_probe = texture(TEXTURE, clamp(UV + vec2(px.x * 2.5, -px.y * 2.5), vec2(0.001), vec2(0.999))).a;
		float sun_bevel = (1.0 - sun_edge_probe) * 0.09;
		col += vec3(1.0, 0.92, 0.72) * sun_bevel;

		if (mood_strength > 0.001) {
			float lum = dot(col, vec3(0.299, 0.587, 0.114));
			float w = mix(1.0, 0.62, smoothstep(0.62, 0.95, lum));
			col = mix(col, col * land_mood_tint, mood_strength * w);
		}

		COLOR = vec4(col * v_mod.rgb, c.a * v_mod.a);
	}
}
