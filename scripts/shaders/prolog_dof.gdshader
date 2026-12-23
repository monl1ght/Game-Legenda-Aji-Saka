shader_type canvas_item;
render_mode unshaded;

// 24-tap Golden-Angle Vogel Disc Bokeh & Optical Depth Separation shader for Prolog 2.5D.
// Keeps foreground/background blur natural (no box/ring banding and zero black alpha fringes).

uniform float blur_px = 0.0;
uniform int depth_mode = 0; // 0: uniform bokeh, 1: terrain horizon DOF (road sharp), 2: radial focus zone
uniform vec2 focus_uv = vec2(0.5, 0.5);
uniform float focus_radius = 0.28;
uniform float dim_factor = 1.0;
uniform float vignette_amt = 0.0;
uniform float aerial_wash = 0.0;
uniform vec3 haze_color = vec3(0.76, 0.70, 0.60);
uniform float contrast_pow = 1.0;
uniform float shadow_lift = 0.0;
uniform vec3 shadow_color : source_color = vec3(0.10, 0.11, 0.16);
uniform int premul_alpha = 0; // 1 for RGBA foreground cutouts (prevents dark halos around leaves)

const vec2 VOGEL_DISK[24] = {
	vec2(0.1443376, 0.0000000), vec2(-0.1843422, 0.1688726), vec2(0.0282165, -0.3215128), vec2(0.2323514, 0.3030613),
	vec2(-0.4263934, -0.0754230), vec2(0.4039171, -0.2569390), vec2(-0.1351024, 0.5025741), vec2(-0.2576549, -0.4960988),
	vec2(0.5590080, 0.2041488), vec2(-0.5815547, 0.2400573), vec2(0.2803478, -0.5990869), vec2(0.2071699, 0.6604902),
	vec2(-0.6244124, -0.3618598), vec2(0.7325068, -0.1610396), vec2(-0.4470375, 0.6358649), vec2(-0.1032760, -0.7969739),
	vec2(0.6340135, 0.5343472), vec2(-0.8531834, 0.0352818), vec2(0.6223318, -0.6193032), vec2(-0.0416364, 0.9004257),
	vec2(-0.5921507, -0.7095944), vec2(0.9380321, 0.1262109), vec2(-0.7947927, 0.5529960), vec2(0.2171831, -0.9654005)
};
const int PROBE_IDX[8] = {23, 21, 19, 17, 15, 13, 11, 9};
const int REST_IDX[16] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 12, 14, 16, 18, 20, 22};

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	float depth_w = 1.0;
	float d_focus = -1.0;
	if (depth_mode == 1) {
		// Keep foreground road / actor plane crisp (~0.62..0.88 Y), soften mountain peaks & near bottom lens edge
		float sky_soft = 1.0 - smoothstep(0.22, 0.62, UV.y);
		float edge_soft = smoothstep(0.86, 1.0, UV.y) * 0.65;
		depth_w = clamp(max(sky_soft, edge_soft), 0.0, 1.0);
	} else if (depth_mode == 2) {
		// Radial focus zone around hero / doorway
		d_focus = length((UV - focus_uv) * vec2(1.0, 0.72));
		depth_w = smoothstep(focus_radius * 0.55, focus_radius * 1.45, d_focus);
	}

	float rad_px = blur_px * depth_w;
	vec4 c;

	if (rad_px <= 0.15) {
		c = texture(TEXTURE, UV);
		if (premul_alpha == 1 && c.a <= 0.0005) {
			discard;
		}
	} else {
		vec2 px_uv = TEXTURE_PIXEL_SIZE;
		vec2 uv_min = px_uv * 0.5;
		vec2 uv_max = vec2(1.0) - uv_min;
		vec2 step_uv = rad_px * px_uv;

		if (premul_alpha == 1) {
			vec4 c0 = texture(TEXTURE, UV);
			vec3 acc_rgb = vec3(0.0);
			float acc_a = 0.0;
			for (int k = 0; k < 8; k++) {
				vec2 suv = clamp(UV + VOGEL_DISK[PROBE_IDX[k]] * step_uv, uv_min, uv_max);
				vec4 s = texture(TEXTURE, suv);
				acc_rgb += s.rgb * s.a;
				acc_a += s.a;
			}
			if (c0.a + acc_a <= 0.0005) {
				discard;
			}
			for (int k = 0; k < 16; k++) {
				vec2 suv = clamp(UV + VOGEL_DISK[REST_IDX[k]] * step_uv, uv_min, uv_max);
				vec4 s = texture(TEXTURE, suv);
				acc_rgb += s.rgb * s.a;
				acc_a += s.a;
			}
			float out_a = acc_a * (1.0 / 24.0);
			c = vec4(acc_rgb / max(0.0001, acc_a), out_a);
		} else {
			vec4 acc = vec4(0.0);
			for (int i = 0; i < 24; i++) {
				vec2 suv = clamp(UV + VOGEL_DISK[i] * step_uv, uv_min, uv_max);
				acc += texture(TEXTURE, suv);
			}
			c = acc * (1.0 / 24.0);
		}
	}

	// Atmospheric depth separation (lifts distant contrast slightly so sharp characters pop forward)
	if (aerial_wash > 0.001) {
		float wash_w = aerial_wash * mix(0.45, 1.0, depth_w);
		c.rgb = mix(c.rgb, haze_color, wash_w);
	}

	if (abs(contrast_pow - 1.0) > 0.001) {
		c.rgb = pow(max(c.rgb, vec3(0.0001)), vec3(contrast_pow));
	}
	if (shadow_lift > 0.001) {
		float blum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		c.rgb = mix(c.rgb, max(c.rgb, shadow_color), smoothstep(0.26, 0.0, blum) * shadow_lift);
	}

	// Soft brightness/contrast separation + subtle lens vignette centered on focal point
	if (vignette_amt > 0.001 || abs(dim_factor - 1.0) > 0.001) {
		float spot = 1.0;
		if (vignette_amt > 0.001) {
			if (d_focus < 0.0) {
				d_focus = length((UV - focus_uv) * vec2(1.0, 0.72));
			}
			spot = 1.0 - smoothstep(focus_radius * 0.45, focus_radius * 1.65, d_focus) * vignette_amt;
		}
		float grade = mix(1.0, dim_factor, clamp(depth_w * 0.85 + 0.15, 0.0, 1.0)) * spot;
		c.rgb *= grade;
	}

	COLOR = c * tint;
}
