shader_type canvas_item;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

uniform vec3 grade_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float grade_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 shadow_tint : source_color = vec3(0.08, 0.06, 0.05);
uniform float shadow_lift : hint_range(0.0, 0.35) = 0.0;
uniform float contrast_pow : hint_range(0.85, 1.35) = 1.0;

uniform vec3 rim_color : source_color = vec3(1.0, 0.86, 0.56);
uniform vec2 rim_dir = vec2(0.75, -0.66);
uniform float rim_strength : hint_range(0.0, 1.2) = 0.0;
uniform float rim_width : hint_range(1.0, 8.0) = 2.4;
uniform float rim_wrap : hint_range(0.0, 0.35) = 0.08;

uniform float focus_weight : hint_range(0.0, 1.0) = 1.0;
uniform float listener_dim : hint_range(0.45, 1.0) = 0.74;
uniform float sepia_amount : hint_range(0.0, 1.0) = 0.0;
uniform float bottom_fade : hint_range(0.0, 0.35) = 0.0;
uniform float ghost_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 bounce_color : source_color = vec3(0.95, 0.56, 0.24);
uniform float bounce_strength : hint_range(0.0, 0.45) = 0.0;

// Animasi idle battle 60 FPS padat & natural (kuda-kuda bernapas mantap tanpa efek bergelombang/air; 0.0 = nonaktif untuk potret/aksi)
uniform float idle_motion : hint_range(0.0, 1.5) = 0.0;
uniform float idle_phase = 0.0;
uniform float idle_speed : hint_range(0.5, 6.0) = 2.15;
uniform float idle_breath : hint_range(0.0, 2.0) = 1.0;
uniform float idle_wind : hint_range(0.0, 2.0) = 0.0;
uniform float facing_dir = -1.0;
uniform vec2 idle_face_uv = vec2(0.50, 0.36);
uniform float idle_mode : hint_range(0.0, 2.0) = 0.0; // 0 = prajurit darat padat, 1 = melayang padat, 2 = raksasa bayangan
uniform float sprite_detail : hint_range(0.0, 1.0) = 0.0;
uniform float keris_charge : hint_range(0.0, 1.0) = 0.0;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

float blade_distance(vec2 point, vec2 start, vec2 end) {
	vec2 axis = end - start;
	return length(point - start - axis * clamp(dot(point - start, axis) / dot(axis, axis), 0.0, 1.0));
}

void fragment() {
	vec2 uv = UV;
	if (idle_motion > 0.001) {
		float m = idle_motion;
		float t = TIME * idle_speed + idle_phase;
		// Ritme napas ksatria alami (tarikan tenang, tumpuan mantap — bukan gelombang air!)
		float br = pow(0.5 + 0.5 * sin(t), 1.35) * 2.0 - 1.0;
		float sway = sin(t * 0.5 + 0.35);

		if (idle_mode < 0.5) {
			// Mode 0 (Prajurit darat): Telapak kaki terkunci 100% di tanah (uv.y >= 0.94),
			// lutut lentur halus (0.68..0.94), dan SELURUH tubuh atas + kepala + senjata (uv.y <= 0.68)
			// bergerak padat sebagai SATU KESATUAN (bend = 1.0 konstan -> NOL distorsi, NOL efek air/jeli!).
			float bend = smoothstep(0.94, 0.68, uv.y);
			uv.y += br * 0.0062 * idle_breath * bend * m;
			uv.x -= sway * 0.0018 * idle_breath * bend * m;
		} else if (idle_mode < 1.5) {
			// Mode 1 (Melayang — Prabu Fase I s2): Seluruh tubuh mengambang padat & berwibawa tanpa gelombang
			uv.y += sin(t) * 0.0115 * idle_breath * m;
			uv.x -= sway * 0.0022 * idle_breath * m;
		} else {
			// Mode 2 (Raksasa bayangan — Prabu Fase II s6): Napas monster berat dengan dasar menempel lantai
			float root_lock = smoothstep(0.96, 0.62, uv.y);
			uv.y += br * 0.0090 * idle_breath * root_lock * m;
			uv.x -= (uv.x - 0.45) * (br * 0.0080 * idle_breath * root_lock) * m;
			// Riak halus tipis khusus pada duri/api bayangan bagian atas punggung (bukan seluruh tubuh)
			float crest = smoothstep(0.46, 0.24, uv.y) * root_lock;
			uv.x += sin(TIME * 2.4 + uv.y * 5.0 + idle_phase) * 0.0026 * idle_wind * crest * m;
		}

		if (uv.x < 0.001 || uv.x > 0.999 || uv.y < 0.001 || uv.y > 0.999) {
			discard;
		}
	}
	vec4 c = texture(TEXTURE, uv);
	if (c.a < 0.01) {
		discard;
	}
	// Recover small line details inside the sprite without sharpening the
	// transparent silhouette or creating a bright outline against the arena.
	if (sprite_detail > 0.0 && c.a > 0.94) {
		vec2 d = TEXTURE_PIXEL_SIZE * max(1.0, 0.0016 / TEXTURE_PIXEL_SIZE.y);
		vec4 l = texture(TEXTURE, clamp(uv - vec2(d.x, 0.0), vec2(0.0), vec2(1.0)));
		vec4 r = texture(TEXTURE, clamp(uv + vec2(d.x, 0.0), vec2(0.0), vec2(1.0)));
		vec4 t = texture(TEXTURE, clamp(uv - vec2(0.0, d.y), vec2(0.0), vec2(1.0)));
		vec4 b = texture(TEXTURE, clamp(uv + vec2(0.0, d.y), vec2(0.0), vec2(1.0)));
		float inside = smoothstep(0.88, 0.98, min(min(l.a, r.a), min(t.a, b.a)));
		float detail = dot(c.rgb - (l.rgb + r.rgb + t.rgb + b.rgb) * 0.25, LUMA);
		c.rgb = clamp(c.rgb + clamp(detail, -0.09, 0.09) * sprite_detail * inside, vec3(0.0), vec3(1.0));
	}

	// 1. Tone & color grading lembut yang menjaga kecerahan wajah dan kejelasan garis
	float lum = dot(c.rgb, LUMA);
	vec3 col = (abs(contrast_pow - 1.0) > 0.001) ? pow(max(c.rgb, vec3(0.0001)), vec3(contrast_pow)) : c.rgb;
	if (shadow_lift > 0.001) {
		col = mix(col, max(col, shadow_tint), smoothstep(0.24, 0.0, lum) * shadow_lift);
	}
	if (grade_strength > 0.001) {
		float mid_w = mix(1.0, 0.42, smoothstep(0.45, 0.92, lum));
		col = mix(col, col * grade_tint, grade_strength * mid_w);
	}

	// 2. Redup halus untuk karakter pendengar
	if (focus_weight < 0.999) {
		float l_lum = dot(col, LUMA);
		vec3 desaturated = mix(col, vec3(l_lum) * grade_tint, 0.20);
		col = mix(desaturated * listener_dim, col, focus_weight);
	}

	// 3. Filmic sepia (kilas balik Pulau Majeti)
	if (sepia_amount > 0.001) {
		float s_lum = dot(col, LUMA);
		vec3 s_dark = vec3(0.14, 0.09, 0.055);
		vec3 s_mid = vec3(0.76, 0.56, 0.34);
		vec3 s_hi = vec3(1.0, 0.94, 0.80);
		vec3 sepia_col = (s_lum < 0.5)
			? mix(s_dark, s_mid, s_lum * 2.0)
			: mix(s_mid, s_hi, (s_lum - 0.5) * 2.0);
		col = mix(col, sepia_col, sepia_amount);
	}

	// 4. Directional Rim-Light & Light-Wrap tipis (lewati texture fetch bila UV di luar batas)
	if (rim_strength > 0.001 && uv.y < 0.92) {
		vec2 px = TEXTURE_PIXEL_SIZE * rim_width;
		float upper_mask = smoothstep(0.92, 0.08, uv.y);
		vec2 step_uv = rim_dir * px;
		vec2 u1 = uv + step_uv;
		vec2 u2 = u1 + step_uv;
		float a1 = (u1.x >= 0.0 && u1.x <= 1.0 && u1.y >= 0.0 && u1.y <= 1.0) ? texture(TEXTURE, u1).a : 0.0;
		float a2 = (u2.x >= 0.0 && u2.x <= 1.0 && u2.y >= 0.0 && u2.y <= 1.0) ? texture(TEXTURE, u2).a : 0.0;
		float edge = smoothstep(0.10, 0.92, 1.0 - min(a1, a2));
		float rim_mult = mix(0.68, 1.0, focus_weight) * upper_mask;
		col += rim_color * (edge * rim_strength * rim_mult);

		if (rim_wrap > 0.001) {
			float side_bias = clamp(0.5 + dot(uv - vec2(0.5), rim_dir) * 1.15, 0.0, 1.0);
			col = mix(col, rim_color, side_bias * rim_wrap * rim_mult);
		}
	}

	// 4b. Pantulan lantai obor hangat opsional di bagian bawah karakter/unit
	if (bounce_strength > 0.001 && uv.y > 0.42) {
		float b_w = smoothstep(0.42, 0.96, uv.y) * smoothstep(0.75, 0.08, lum);
		col = mix(col, max(col, col * bounce_color * 1.45 + bounce_color * 0.10), bounce_strength * b_w);
	}

	// 5. Mode bayangan ingatan (epilog_grief echo_ghosts)
	if (ghost_amount > 0.001) {
		float g_lum = dot(col, LUMA);
		vec3 ghost_col = vec3(0.96, 0.88, 0.66) * (0.42 + g_lum * 0.72);
		col = mix(col, ghost_col, ghost_amount);
	}

	// Repaint only the metal in Dora's phase-two idle texture. The moving
	// highlight uses the same UVs as the sprite, so it follows the idle pose.
	if (keris_charge > 0.001 && idle_motion > 0.001 &&
			uv.x > 0.48 && uv.x < 0.681 && uv.y > 0.36 && uv.y < 0.58) {
		vec2 heel = vec2(0.504, 0.550);
		vec2 bend = vec2(0.544, 0.497);
		vec2 middle = vec2(0.592, 0.451);
		vec2 crest = vec2(0.625, 0.409);
		vec2 tip = vec2(0.669, 0.373);
		float dist = min(min(blade_distance(uv, heel, bend), blade_distance(uv, bend, middle)),
			min(blade_distance(uv, middle, crest), blade_distance(uv, crest, tip)));
		vec2 axis = tip - heel;
		float along = clamp(dot(uv - heel, axis) / dot(axis, axis), 0.0, 1.0);
		float bevel = 1.0 - smoothstep(0.004, mix(0.026, 0.012, along), dist);
		float metal = smoothstep(0.16, 0.43, c.r - c.b) * smoothstep(0.06, 0.20, c.g - c.b);
		float sweep = fract(TIME * 0.82);
		float crest_light = exp(-pow((along - sweep) / 0.16, 2.0)) * sin(sweep * 3.14159);
		col += (vec3(0.34, 0.15, 0.024) + vec3(0.58, 0.48, 0.26) * crest_light)
			* bevel * metal * keris_charge * min(idle_motion, 1.0);
	}

	float alpha = c.a * v_mod.a;
	if (bottom_fade > 0.001) {
		alpha *= smoothstep(1.0, 1.0 - bottom_fade, uv.y);
	}

	COLOR = vec4(col * v_mod.rgb, alpha);
}
