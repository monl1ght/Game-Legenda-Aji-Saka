shader_type canvas_item;
render_mode unshaded;

// Efek layar Predator Eclipse & Chromatic Impact untuk Semburan Murka Prabu Dewata Cengkar.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec2 impact_center = vec2(0.22, 0.55);
uniform float shock_x = 0.22;
uniform float shock_strength = 0.0;
uniform float chroma_strength = 0.0;
uniform float impact_flash = 0.0;
uniform float radial_blur = 0.0;

void fragment() {
	vec2 vp = 1.0 / max(SCREEN_PIXEL_SIZE, vec2(0.00001));
	float asp = vp.x / max(vp.y, 1.0);
	vec2 d = (SCREEN_UV - impact_center) * vec2(asp, 1.0);
	float dist = length(d);
	vec2 dir = dist > 0.0005 ? d / dist : vec2(-1.0, 0.0);
	vec2 dir_uv = dir * vec2(1.0 / asp, 1.0);

	float dy = SCREEN_UV.y - impact_center.y;
	float dx_f = SCREEN_UV.x - shock_x;
	float front_env = exp(-dx_f * dx_f * 150.0) * (0.42 + 0.58 * exp(-dy * dy * 2.6));
	float impact_ring = exp(-dist * dist * 46.0) * smoothstep(0.0, 0.045, dist);
	float wave_mask = max(front_env, impact_ring * 0.65);

	vec2 base_uv = SCREEN_UV;
	if (abs(shock_strength) > 0.0002) {
		float tear_jitter = sin(SCREEN_UV.y * 58.0 + shock_x * 24.0) * 0.35 + sin(SCREEN_UV.y * 124.0) * 0.20;
		vec2 h_raw = vec2(dir.x * 1.35, dir.y * 0.65);
		float h_len = length(h_raw);
		vec2 h_dir = h_len > 0.0005 ? (h_raw / h_len) : vec2(-1.0, 0.0);
		vec2 h_dir_uv = h_dir * vec2(1.0 / asp, 1.0);
		vec2 disp = (
			h_dir_uv * impact_ring * 0.72
			+ vec2(dx_f * 4.5 + tear_jitter * 0.08, dy * 0.22) * front_env
		) * shock_strength;
		base_uv = clamp(SCREEN_UV - disp, vec2(0.002), vec2(0.998));
	}

	vec3 col;
	if (abs(chroma_strength) > 0.0002) {
		float ch = chroma_strength * (wave_mask * 1.45 + smoothstep(0.24, 0.96, dist) * 0.42);
		vec2 ch_off = mix(dir_uv, vec2(1.0 / asp, 0.0), 0.55) * ch;
		float r_c = texture(screen_tex, clamp(base_uv + ch_off, vec2(0.002), vec2(0.998))).r;
		float g_c = texture(screen_tex, base_uv).g;
		float b_c = texture(screen_tex, clamp(base_uv - ch_off, vec2(0.002), vec2(0.998))).b;
		col = vec3(r_c, g_c, b_c);
	} else {
		col = texture(screen_tex, base_uv).rgb;
	}

	if (radial_blur > 0.002) {
		vec2 blur_target = vec2(impact_center.x, mix(base_uv.y, impact_center.y, 0.35));
		vec3 blur_acc = col;
		blur_acc += texture(screen_tex, clamp(mix(base_uv, blur_target, radial_blur * 0.040), vec2(0.002), vec2(0.998))).rgb;
		blur_acc += texture(screen_tex, clamp(mix(base_uv, blur_target, radial_blur * 0.080), vec2(0.002), vec2(0.998))).rgb;
		col = mix(col, blur_acc / 3.0, clamp(radial_blur * 0.74, 0.0, 0.88));
	}

	if (impact_flash > 0.002) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		// Garis kejut Sakuga searah horisontal-radial murni (tanpa kisi sinus melengkung)
		float radial_a = atan(d.y * 1.15, d.x * 0.48);
		float s1 = pow(abs(sin(radial_a * 17.0 + 0.35)), 6.0);
		float s2 = pow(abs(sin(radial_a * 37.0 - 0.90)), 8.0);
		float s3 = pow(abs(cos(radial_a * 11.0 + 1.40)), 5.0);
		float pred_rays = clamp((s1 * 0.55 + s2 * 0.65 + s3 * 0.35) * smoothstep(0.14, 0.52, dist), 0.0, 1.0);

		float beam_corridor = exp(-dy * dy * 42.0);
		float impact_core = exp(-dist * 7.5);

		// Ambang siluet Sakuga mengikuti luminansi adegan aktual agar inti beam tetap putih-ungu tajam & latar jatuh hitam pekat
		float cutoff = clamp(0.38 + smoothstep(0.28, 0.98, dist) * 0.16 - impact_core * 0.16 - beam_corridor * 0.08, 0.14, 0.68);
		float ink_band = smoothstep(cutoff - 0.03, cutoff + 0.03, lum);

		vec3 pitch_black = vec3(0.020, 0.005, 0.012);
		vec3 dark_crimson = vec3(0.46, 0.03, 0.09);
		vec3 blood_crimson = vec3(0.94, 0.09, 0.16);
		vec3 white_violet = vec3(1.0, 0.92, 0.98);

		vec3 eclipse = mix(pitch_black, blood_crimson, ink_band);
		// Garis kejut hanya memberi aksen merah gelap di pinggir agar fokus tetap di titik benturan
		eclipse += dark_crimson * (pred_rays * 0.56 * smoothstep(0.24, 0.88, dist));
		float hot_core = smoothstep(0.44, 0.78, lum) * (0.62 + 0.38 * max(beam_corridor, impact_core));
		eclipse = mix(eclipse, white_violet, clamp(hot_core + impact_core * 0.18, 0.0, 0.96));

		col = mix(col, min(eclipse, vec3(1.0)), clamp(impact_flash, 0.0, 1.0));
	}

	COLOR = vec4(col, 1.0);
}
