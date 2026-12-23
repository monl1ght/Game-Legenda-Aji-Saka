shader_type canvas_item;
render_mode unshaded;

// Pass tunggal color grading, filmic highlight roll-off, dan anti-banding dither khusus Prolog 14-Shot.
// Berada di bawah subtitle & HUD sehingga tipografi dan tombol tetap 100% tajam.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

uniform float exposure : hint_range(0.55, 1.35) = 1.0;
uniform float contrast : hint_range(0.85, 1.30) = 1.04;
uniform float highlight_roll : hint_range(0.0, 1.2) = 0.32;
uniform float saturation : hint_range(0.60, 1.30) = 1.04;

uniform vec3 shadow_tint : source_color = vec3(0.95, 0.96, 1.04);
uniform vec3 mid_tint : source_color = vec3(1.02, 1.00, 0.96);
uniform vec3 high_tint : source_color = vec3(1.03, 0.99, 0.92);

uniform float vignette_amt : hint_range(0.0, 0.55) = 0.14;
uniform vec3 vignette_col : source_color = vec3(0.03, 0.022, 0.032);
uniform float dither_amt : hint_range(0.0, 0.015) = 0.004;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;

	// 1. Filmic soft highlight shoulder (menjaga warna langit & nyala api tidak clipping putih datar)
	vec3 over = max(c - vec3(0.76), vec3(0.0));
	c = c - over * (highlight_roll / (1.0 + over * 2.0));

	// 2. Smooth S-curve contrast
	vec3 s_curve = c * c * (3.0 - 2.0 * clamp(c, vec3(0.0), vec3(1.0)));
	c = mix(c, s_curve, clamp((contrast - 1.0) * 1.6, 0.0, 0.45));
	if (contrast < 1.0) {
		c = mix(vec3(0.5), c, contrast);
	}

	// 3. 3-band split toning (shadow / midtone / highlight)
	float lum = clamp(dot(c, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	float w_sh = 1.0 - smoothstep(0.05, 0.46, lum);
	float w_hi = smoothstep(0.52, 0.94, lum);
	float w_mid = max(0.0, 1.0 - w_sh - w_hi);
	vec3 bal = shadow_tint * w_sh + mid_tint * w_mid + high_tint * w_hi;
	c *= bal;

	// 4. Saturation balance
	float l2 = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l2), c, saturation);

	// 5. Subtle cinema lens vignette
	if (vignette_amt > 0.001) {
		vec2 vd = (SCREEN_UV - vec2(0.5)) * vec2(1.18, 1.0);
		float vig = smoothstep(0.32, 0.88, length(vd)) * vignette_amt;
		c = mix(c, vignette_col, clamp(vig, 0.0, 0.85));
	}

	// 6. Micro anti-banding dither (mencegah garis gradasi 8-bit pada langit malam/fajar)
	if (dither_amt > 0.0001) {
		float n = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		c += (n - 0.5) * dither_amt;
	}

	COLOR = vec4(clamp(c, vec3(0.0), vec3(1.0)), 1.0);
}
