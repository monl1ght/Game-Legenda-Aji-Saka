shader_type canvas_item;
render_mode unshaded;

// Pass tunggal color grading, filmic tone mapping, dan vintage vignette kartografi Peta Perjalanan.
// Berada di z=12 (di atas dunia peta & debu emas, di bawah seluruh HUD & Kartu Detail z>=16).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

uniform float exposure : hint_range(0.75, 1.25) = 1.01;
uniform float contrast : hint_range(0.90, 1.25) = 1.05;
uniform float highlight_roll : hint_range(0.0, 1.0) = 0.28;
uniform float saturation : hint_range(0.75, 1.25) = 1.05;

uniform vec3 shadow_tint : source_color = vec3(0.98, 0.94, 0.90);
uniform vec3 mid_tint : source_color = vec3(1.02, 1.00, 0.95);
uniform vec3 high_tint : source_color = vec3(1.03, 0.99, 0.92);

uniform float vignette_amt : hint_range(0.0, 0.50) = 0.24;
uniform vec3 vignette_col : source_color = vec3(0.075, 0.042, 0.018);
uniform float dither_amt : hint_range(0.0, 0.012) = 0.0035;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;

	// 1. Filmic soft highlight roll-off (menjaga kilau pantai/emas tetap lembut tidak clipped datar)
	vec3 over = max(c - vec3(0.78), vec3(0.0));
	c = c - over * (highlight_roll / (1.0 + over * 2.0));

	// 2. Smooth S-curve contrast
	vec3 s_curve = c * c * (3.0 - 2.0 * clamp(c, vec3(0.0), vec3(1.0)));
	c = mix(c, s_curve, clamp((contrast - 1.0) * 1.5, 0.0, 0.40));

	// 3. 3-band vintage cartography split toning
	float lum = clamp(dot(c, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	float w_sh = 1.0 - smoothstep(0.06, 0.44, lum);
	float w_hi = smoothstep(0.56, 0.94, lum);
	float w_mid = max(0.0, 1.0 - w_sh - w_hi);
	c *= (shadow_tint * w_sh + mid_tint * w_mid + high_tint * w_hi);

	// 4. Saturation balance
	float l2 = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l2), c, saturation);

	// 5. Pixel-perfect warm vignette yang melindungi sudut kompas (kiri-bawah) & gunungan (kanan-bawah)
	if (vignette_amt > 0.001) {
		vec2 vd = (SCREEN_UV - vec2(0.50, 0.49)) * vec2(1.08, 1.02);
		float vig = smoothstep(0.36, 0.88, length(vd)) * vignette_amt;
		float comp_safe = exp(-length((SCREEN_UV - vec2(0.10, 0.84)) * vec2(5.2, 4.2)) * 2.0);
		float gun_safe = exp(-length((SCREEN_UV - vec2(0.925, 0.88)) * vec2(5.5, 4.4)) * 2.0);
		vig *= (1.0 - max(comp_safe, gun_safe) * 0.52);
		c = mix(c, vignette_col, clamp(vig, 0.0, 0.72));
	}

	// 6. Micro dither anti-banding di tepi perkamen & laut
	if (dither_amt > 0.0001) {
		float n = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		c += (n - 0.5) * dither_amt;
	}

	COLOR = vec4(clamp(c, vec3(0.0), vec3(1.0)), 1.0);
}
