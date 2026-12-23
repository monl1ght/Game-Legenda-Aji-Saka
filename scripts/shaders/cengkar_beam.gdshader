shader_type canvas_item;
render_mode blend_add, unshaded;

// Semburan Murka Prabu Dewata Cengkar: sinar destruktif horizontal kanan-ke-kiri (tanpa texture fetch).
uniform float beam_time = 0.0;
uniform float intensity : hint_range(0.0, 2.0) = 1.0;
uniform float beam_progress : hint_range(0.0, 1.0) = 1.0;
uniform vec3 core_color : source_color = vec3(0.98, 0.92, 1.0);
uniform vec3 mid_color : source_color = vec3(0.68, 0.14, 0.94);
uniform vec3 outer_color : source_color = vec3(0.90, 0.08, 0.14);

varying vec4 v_mod;
varying float v_prog;
varying float v_head_x;
varying vec4 v_time_phases;

void vertex() {
	v_mod = COLOR;
	v_prog = clamp(beam_progress, 0.0, 1.0);
	v_head_x = 1.0 - v_prog;
	v_time_phases = vec4(
		beam_time * 18.0,
		beam_time * 29.0 + 1.3,
		beam_time * 30.0,
		beam_time * 48.0
	);
}

void fragment() {
	float ady = abs(UV.y - 0.5);

	if (intensity <= 0.001 || v_prog <= 0.001 || UV.x <= v_head_x || ady >= 0.498) {
		discard;
	} else {
		float from_head = UV.x - v_head_x;
		float from_mouth = 1.0 - UV.x;

		// Taper lembut di ujung kepala (kiri), pangkal rahang (kanan), dan tepi atas/bawah ColorRect
		float tip_len = max(0.016, min(0.115, v_prog * 0.45));
		float mouth_len = max(0.016, min(0.068, v_prog * 0.35));
		float tip_fade = smoothstep(0.0, tip_len, from_head);
		float mouth_fade = smoothstep(0.0, mouth_len, from_mouth);
		float prog_fade = smoothstep(0.0, 0.055, v_prog);
		float y_edge_fade = smoothstep(0.498, 0.34, ady);
		float tip_shape = mix(0.30, 1.0, smoothstep(0.0, tip_len * 1.45, from_head));
		float mouth_pinch = mix(0.68, 1.0, smoothstep(0.0, mouth_len * 1.5, from_mouth));
		float width_scale = tip_shape * mouth_pinch;

		// Ayunan vertikal liar dari pangkal rahang ke arah Aji Saka (aliran kanan -> kiri)
		float anchor = smoothstep(0.0, 0.14, from_mouth);
		float wobble = sin(UV.x * 11.0 + v_time_phases.x) * 0.014
			+ sin(UV.x * 23.0 + v_time_phases.y) * 0.007;
		float y_off = (UV.y - 0.5) - wobble * anchor;
		float d = abs(y_off);

		// Pita plasma berkecepatan tinggi bergerak ketat kanan -> kiri (+UV.x * freq + beam_time * speed)
		float p1 = 0.5 + 0.5 * sin(UV.x * 15.0 + v_time_phases.z + d * 22.0);
		float p2 = 0.5 + 0.5 * sin(UV.x * 29.0 + v_time_phases.w - d * 34.0 + p1 * 1.4);
		float p3 = 0.5 + 0.5 * sin(UV.x * 44.0 + beam_time * 62.0 + y_off * 26.0 + 0.7);

		float plasma_mix = p1 * 0.55 + p3 * 0.45;
		float spike = plasma_mix * plasma_mix;
		float edge_jag = (p2 * 0.55 + p3 * 0.45) - 0.5;

		// 1. Selubung luar merah-darah bergerigi turbulen (menonjol di pinggiran luar nyala)
		float outer_r = (0.30 + spike * 0.13 + edge_jag * 0.06) * width_scale;
		float outer_band = smoothstep(outer_r, outer_r * 0.28, d);
		float sheath_pulse = p1 * 0.5 + p2 * 0.5;
		float sheath_tex = mix(0.38, 1.15, sheath_pulse * sheath_pulse) + spike * 0.52;

		// 2. Pita tengah ungu-elektrik menderu + filamen kejut
		float mid_r = (0.102 + p1 * 0.024 + (p2 - 0.5) * 0.018) * mix(0.45, 1.0, width_scale);
		float km = d / max(mid_r, 0.015);
		float mid_band = exp(-km * km);
		float elec_wave = 0.5 + 0.5 * sin(UV.x * 22.0 + beam_time * 42.0 + sin(d * 46.0) * 1.5);
		float elec_streak = elec_wave * elec_wave * elec_wave;
		float mid_energy = mid_band * (0.82 + 0.48 * p2 + 0.58 * elec_streak);

		// 3. Inti putih-ungu menyilaukan + jarum energi terpusat
		float core_r = (0.036 + 0.008 * p1) * mix(0.50, 1.0, width_scale);
		float kc = d / max(core_r, 0.008);
		float core_band = exp(-kc * kc);
		float needle = exp(-kc * kc * 4.5) * (0.85 + 0.25 * p2);
		float core_energy = core_band * (0.94 + 0.24 * p1) + needle * 0.65;

		// Kilatan pangkal rahang & ujung tombak tumbukan
		float d_jaw = (from_mouth - 0.075) * 14.0;
		float jaw_flare = exp(-d_jaw * d_jaw) * exp(-km * km * 0.45) * 0.36;
		float d_tip = (from_head - 0.065) * 15.0;
		float tip_flare = exp(-d_tip * d_tip) * exp(-km * km * 0.55) * 0.42;

		vec3 col = outer_color * (outer_band * sheath_tex * 0.78);
		col += mid_color * (mid_energy * 1.15);
		col += core_color * (core_energy * 1.28);
		col += mix(mid_color, core_color, 0.62) * (jaw_flare + tip_flare);

		float envelope = tip_fade * mouth_fade * prog_fade * y_edge_fade;
		col *= envelope * intensity;

		COLOR = vec4(col * v_mod.rgb, v_mod.a);
	}
}
