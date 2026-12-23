shader_type canvas_item;
render_mode unshaded;

uniform float time_sec = 0.0;
uniform vec3 sea_mood_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float mood_strength : hint_range(0.0, 0.6) = 0.0;
uniform vec3 sun_glint_col : source_color = vec3(1.0, 0.90, 0.64);
uniform float glint_intensity : hint_range(0.5, 1.8) = 1.0;

varying vec4 v_mod;
varying vec4 v_phase;

void vertex() {
	v_mod = COLOR;
	v_phase = vec4(
		time_sec * 1.08,
		time_sec * 0.78,
		time_sec * 0.62,
		time_sec * 0.44
	);
}

void fragment() {
	vec2 uv = UV;
	// Distorsi sangat halus agar serat perkamen laut tetap tajam (bebas goyang karet)
	float w1 = sin(uv.y * 52.0 + v_phase.x + uv.x * 14.0) * 0.00022;
	float w2 = cos(uv.x * 38.0 - v_phase.y + uv.y * 20.0) * 0.00018;
	vec4 c = texture(TEXTURE, clamp(uv + vec2(w1, w2), vec2(0.001), vec2(0.999)));

	// Kedalaman air teal-zamrud halus di perairan terbuka Selat Nusantara
	float d_strait_x = (uv.x - 0.42) * 2.2;
	float d_strait_y = (uv.y - 0.56) * 1.9;
	float strait_mask = exp(-(d_strait_x * d_strait_x + d_strait_y * d_strait_y));

	vec3 col = mix(c.rgb, c.rgb * vec3(0.94, 0.99, 1.01), strait_mask * 0.35);
	if (mood_strength > 0.001) {
		col = mix(col, col * sea_mood_tint, mood_strength);
	}

	// Kilau air dua skala: gelombang panjang lembut + percikan mikro di jalur laut
	float wave_long = sin(uv.x * 24.0 + uv.y * 16.0 - v_phase.z)
		* sin(uv.x * 15.0 - uv.y * 26.0 + v_phase.w);
	float sparkle_fine = sin(uv.x * 68.0 - uv.y * 42.0 + v_phase.x * 0.9)
		* cos(uv.x * 54.0 + uv.y * 58.0 - v_phase.y * 0.8);

	float shimmer_soft = smoothstep(0.32, 0.94, wave_long) * (0.042 + 0.062 * strait_mask);
	float shimmer_crisp = smoothstep(0.62, 0.98, sparkle_fine) * (0.032 + 0.058 * strait_mask);
	col += sun_glint_col * ((shimmer_soft + shimmer_crisp) * glint_intensity);

	COLOR = vec4(col * v_mod.rgb, c.a * v_mod.a);
}
