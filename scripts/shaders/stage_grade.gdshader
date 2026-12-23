shader_type canvas_item;
render_mode unshaded;

// Pass tunggal filmic tone mapping, twilight dual-tone grading, dan vignette sinematis
// untuk panggung Dialog & Battle Chapter 2 (selalu berada di bawah kotak dialog, kartu & HUD).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

uniform float exposure : hint_range(0.75, 1.25) = 1.0;
uniform float contrast : hint_range(0.90, 1.25) = 1.06;
uniform float highlight_roll : hint_range(0.0, 1.0) = 0.30;
uniform float saturation : hint_range(0.75, 1.25) = 1.05;

uniform vec3 shadow_tint : source_color = vec3(0.92, 0.94, 1.04);
uniform vec3 mid_tint : source_color = vec3(1.03, 0.99, 0.94);
uniform vec3 high_tint : source_color = vec3(1.05, 0.96, 0.84);

uniform float vignette_amt : hint_range(0.0, 0.65) = 0.34;
uniform vec3 vignette_col : source_color = vec3(0.035, 0.024, 0.030);
uniform float dither_amt : hint_range(0.0, 0.012) = 0.0035;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * exposure;

	// 1. Filmic highlight shoulder (api tungku & VFX tetap bercahaya lembut tanpa white-clipping)
	vec3 over = max(c - vec3(0.76), vec3(0.0));
	c = c - over * (highlight_roll / (1.0 + over * 2.0));

	// 2. Smooth S-curve contrast
	vec3 s_curve = c * c * (3.0 - 2.0 * clamp(c, vec3(0.0), vec3(1.0)));
	c = mix(c, s_curve, clamp((contrast - 1.0) * 1.5, 0.0, 0.40));

	// 3. 3-band twilight dual-tone split toning (cool slate stone shadow vs warm amber firelight)
	float lum = clamp(dot(c, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	float w_sh = 1.0 - smoothstep(0.06, 0.45, lum);
	float w_hi = smoothstep(0.54, 0.94, lum);
	float w_mid = max(0.0, 1.0 - w_sh - w_hi);
	c *= (shadow_tint * w_sh + mid_tint * w_mid + high_tint * w_hi);

	// 4. Saturation balance
	float l2 = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l2), c, saturation);

	// 5. Resolution-clean smooth vignette
	if (vignette_amt > 0.001) {
		vec2 vd = (SCREEN_UV - vec2(0.50, 0.48)) * vec2(1.12, 1.04);
		float vig = smoothstep(0.34, 0.88, length(vd)) * vignette_amt;
		c = mix(c, vignette_col, clamp(vig, 0.0, 0.78));
	}

	// 6. Micro dither anti-banding
	if (dither_amt > 0.0001) {
		float n = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		c += (n - 0.5) * dither_amt;
	}

	COLOR = vec4(clamp(c, vec3(0.0), vec3(1.0)), 1.0);
}
