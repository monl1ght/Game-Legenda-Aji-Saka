shader_type canvas_item;

// Precomputed normalized backlight rim directions & luma weights (avoids per-pixel normalize)
const vec2 DIR_R = vec2(0.782834, -0.622230);
const vec2 DIR_L = vec2(-0.727012, -0.686624);
const vec2 DIR_T = vec2(0.0, -1.0);
const vec3 LUMA = vec3(0.299, 0.587, 0.114);

uniform vec3 rim_gold : source_color = vec3(1.0, 0.86, 0.48);
uniform vec3 rim_peach : source_color = vec3(1.0, 0.70, 0.38);
uniform float rim_strength : hint_range(0.0, 1.5) = 0.66;
uniform float rim_width : hint_range(1.0, 8.0) = 2.6;
uniform vec3 warm_tint : source_color = vec3(0.97, 0.89, 0.79);
uniform vec3 shadow_ink : source_color = vec3(0.115, 0.075, 0.055);
uniform float sun_pulse : hint_range(0.5, 1.3) = 1.0;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.01) {
		discard;
	}

	// 1. Lembutkan outline hitam murni ke cokelat-senja hangat sambil menjaga kejelasan wajah
	float lum = dot(c.rgb, LUMA);
	vec3 graded = pow(max(c.rgb, vec3(0.0001)), vec3(1.13));
	vec3 col = mix(graded, max(graded, shadow_ink), smoothstep(0.19, 0.0, lum) * 0.60);

	// 2. Harmonisasi suhu warna senja emas-aprikot + kedalaman lembut ke tepi bawah
	float v_shade = mix(1.03, 0.80, smoothstep(0.54, 1.0, UV.y));
	float bottom_ground = mix(1.0, 0.60, smoothstep(0.84, 1.0, UV.y));
	col *= warm_tint * v_shade * bottom_ground;

	// 3. Dual-edge backlit rim-light halus (anti-aliased) dari matahari senja di belakang bahu/kepala
	vec2 px = TEXTURE_PIXEL_SIZE * rim_width;
	float upper_mask = smoothstep(0.88, 0.06, UV.y);

	if (upper_mask > 0.001) {
		vec2 u_r1 = UV + DIR_R * px;
		vec2 u_r2 = UV + DIR_R * (px * 2.1);
		vec2 u_l1 = UV + DIR_L * px;
		vec2 u_l2 = UV + DIR_L * (px * 1.9);
		vec2 u_t1 = UV + DIR_T * (px * 1.6);

		float ib_r1 = step(0.0, u_r1.x) * step(u_r1.x, 1.0) * step(0.0, u_r1.y) * step(u_r1.y, 1.0);
		float ib_r2 = step(0.0, u_r2.x) * step(u_r2.x, 1.0) * step(0.0, u_r2.y) * step(u_r2.y, 1.0);
		float ib_l1 = step(0.0, u_l1.x) * step(u_l1.x, 1.0) * step(0.0, u_l1.y) * step(u_l1.y, 1.0);
		float ib_l2 = step(0.0, u_l2.x) * step(u_l2.x, 1.0) * step(0.0, u_l2.y) * step(u_l2.y, 1.0);
		float ib_t1 = step(0.0, u_t1.x) * step(u_t1.x, 1.0) * step(0.0, u_t1.y) * step(u_t1.y, 1.0);

		float a_r = min(texture(TEXTURE, clamp(u_r1, vec2(0.0), vec2(1.0))).a * ib_r1, texture(TEXTURE, clamp(u_r2, vec2(0.0), vec2(1.0))).a * ib_r2);
		float a_l = min(texture(TEXTURE, clamp(u_l1, vec2(0.0), vec2(1.0))).a * ib_l1, texture(TEXTURE, clamp(u_l2, vec2(0.0), vec2(1.0))).a * ib_l2);
		float a_t = texture(TEXTURE, clamp(u_t1, vec2(0.0), vec2(1.0))).a * ib_t1;

		float edge_r = smoothstep(0.08, 0.92, 1.0 - a_r);
		float edge_l = smoothstep(0.10, 0.92, 1.0 - a_l);
		float edge_t = smoothstep(0.12, 0.92, 1.0 - a_t);

		vec3 rim_add = rim_gold * (edge_r * 0.95 + edge_t * 0.56) * upper_mask;
		rim_add += rim_peach * edge_l * (upper_mask * 0.58);
		col += rim_add * rim_strength * sun_pulse;
	}

	// 4. Atmospheric light-wrap tipis di bahu & pantulan hangat danau di sisi kiri bawah beskap
	float shoulder_band = smoothstep(0.02, 0.36, UV.y) * smoothstep(0.82, 0.28, UV.y);
	float wrap_r = smoothstep(0.42, 1.0, UV.x) * (upper_mask * 0.5 + shoulder_band * 0.5) * 0.12;
	float wrap_l = smoothstep(0.55, 0.0, UV.x) * upper_mask * 0.055;
	float lake_bounce = smoothstep(0.46, 0.0, UV.x) * smoothstep(0.42, 0.72, UV.y) * smoothstep(0.96, 0.72, UV.y) * 0.075;
	col = mix(col, rim_gold, clamp((wrap_r + wrap_l) * sun_pulse, 0.0, 0.20));
	col += rim_peach * lake_bounce * sun_pulse;

	COLOR = vec4(col * v_mod.rgb, c.a * v_mod.a);
}
