shader_type canvas_item;
render_mode unshaded;

// Subtle, organic 60 FPS anime motion shader for Prolog 2.5D sprites (zero jitter, zero rubber limbs).
// Modes:
//   0: passive
//   1: aji_portrait (calm chest breath, slow udeng tail drift, crisp eye blink)
//   2: arrival_group (calm out-of-phase breathing, slow udeng & Sembada loose hair tips)
//   3: keris_before (natural standing poise, slow udeng tail drift, zero limb smear)
//   4: dora_reaction (calm chest breath, gentle headband tail sway, crisp eye blink)
//   5: dora_vigil (locked boots, calm breath, subtle waist-sash tail breeze)
//   6: prabu_reveal (calm chest breath, gentle lower cloak-hair drift, warm brazier rim accent)
//   7: walker_cel (steady non-vibrating wind ONLY on hanging udeng/hair tips)
//   8: single_step (gentle 60 FPS forward step on desa_aji_rest with clean leg separation)

uniform int motion = 0;
uniform float time_in_shot = 0.0;
uniform float travel = 0.0;
uniform float blink = 0.0;
uniform float flicker = 1.0;
uniform vec2 steps = vec2(0.0);
uniform sampler2D aux_pose : source_color, filter_linear, repeat_disable;

uniform vec3 grade_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float grade_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 shadow_tint : source_color = vec3(0.08, 0.07, 0.11);
uniform float shadow_lift : hint_range(0.0, 0.35) = 0.0;
uniform float contrast_pow : hint_range(0.80, 1.45) = 1.0;

uniform vec3 rim_color : source_color = vec3(1.0, 0.86, 0.56);
uniform vec2 rim_dir = vec2(-0.85, -0.52);
uniform float rim_strength : hint_range(0.0, 1.6) = 0.0;
uniform float rim_width : hint_range(1.0, 10.0) = 2.6;
uniform float rim_wrap : hint_range(0.0, 0.45) = 0.0;
uniform float dual_rim : hint_range(0.0, 1.0) = 0.0;

uniform vec3 bounce_col : source_color = vec3(0.45, 0.42, 0.30);
uniform float bounce_strength : hint_range(0.0, 0.45) = 0.0;

varying vec4 tint;
varying vec4 v_time_vals;

void vertex() {
	tint = COLOR;
	v_time_vals = vec4(0.0);
	if (motion == 1) {
		v_time_vals = vec4(sin(time_in_shot * 1.15), time_in_shot * 1.65, time_in_shot * 1.40, 0.0);
	} else if (motion == 2) {
		v_time_vals = vec4(
			sin(time_in_shot * 1.15) * 0.0016,
			sin(time_in_shot * 1.05 + 1.4) * 0.0016,
			sin(time_in_shot * 1.22 + 2.7) * 0.0016,
			time_in_shot
		);
	} else if (motion == 3) {
		v_time_vals = vec4(
			sin(time_in_shot * 1.10) * 0.0016,
			sin(time_in_shot * 1.20 + 1.2) * 0.0016,
			time_in_shot * 1.60,
			0.0
		);
	} else if (motion == 4) {
		v_time_vals = vec4(sin(time_in_shot * 1.08), time_in_shot * 1.75, time_in_shot * 1.45, 0.0);
	} else if (motion == 5) {
		v_time_vals = vec4(
			sin(time_in_shot * 1.05) * 0.0015,
			mix(0.0024, 0.0044, clamp(travel, 0.0, 1.0)),
			time_in_shot * 1.50,
			0.0
		);
	} else if (motion == 6) {
		v_time_vals = vec4(
			sin(time_in_shot * 1.05) * 0.0020,
			0.85 + clamp(flicker - 0.92, 0.0, 0.16) * 2.5,
			clamp(flicker - 0.96, 0.0, 0.08) * 5.0,
			time_in_shot * 1.50
		);
	} else if (motion == 7) {
		v_time_vals = vec4(
			sin(time_in_shot * 1.15) * 0.0014 * (1.0 - clamp(travel, 0.0, 1.0)),
			time_in_shot * 1.65,
			0.0,
			0.0
		);
	} else if (motion == 8) {
		v_time_vals = vec4(
			sin(clamp(steps.x, 0.0, 1.0) * 3.14159265),
			sin(clamp(steps.y, 0.0, 1.0) * 3.14159265),
			sin(time_in_shot * 1.15) * 0.0014,
			time_in_shot * 1.60
		);
	}
}

vec4 blend_cutout(vec4 base_px, vec4 overlay_px, float weight) {
	float a = mix(base_px.a, overlay_px.a, weight);
	vec3 rgb = mix(base_px.rgb * base_px.a, overlay_px.rgb * overlay_px.a, weight);
	return vec4(rgb / max(0.0001, a), a);
}

void fragment() {
	vec2 p = UV;
	float eye_mask = 0.0;
	float rim_mask = 0.0;

	if (motion == 1) {
		// aji_portrait.png (905x1178): slow chest breath + gentle udeng ribbon breeze ONLY
		float breath = v_time_vals.x;
		float chest = smoothstep(0.38, 0.72, p.y) * (1.0 - smoothstep(0.86, 0.99, p.y));
		float udeng_tail = (1.0 - smoothstep(0.22, 0.34, p.x))
			* smoothstep(0.25, 0.33, p.y) * (1.0 - smoothstep(0.52, 0.60, p.y));
		p.y += breath * chest * 0.0018;
		p.x += udeng_tail * sin(v_time_vals.y - p.y * 5.2) * 0.0042;
		p.y += udeng_tail * cos(v_time_vals.z - p.x * 5.0) * 0.0018;
		// Calibrated eye sockets (left: 0.552,0.236 | right: 0.663,0.240)
		vec2 e_l = (p - vec2(0.552, 0.236)) / vec2(0.052, 0.018);
		vec2 e_r = (p - vec2(0.663, 0.240)) / vec2(0.028, 0.015);
		eye_mask = max(1.0 - smoothstep(0.75, 1.15, length(e_l)), 1.0 - smoothstep(0.75, 1.15, length(e_r)));
	} else if (motion == 2) {
		// arrival_group.png: calm independent breaths + slow coastal drift ONLY on dangling tails
		float foot_lock = 1.0 - smoothstep(0.82, 0.95, p.y);
		float dora = 1.0 - smoothstep(0.31, 0.36, p.x);
		float aji = smoothstep(0.31, 0.36, p.x) * (1.0 - smoothstep(0.61, 0.65, p.x));
		float sembada = smoothstep(0.61, 0.65, p.x);
		float torso = smoothstep(0.28, 0.50, p.y) * (1.0 - smoothstep(0.68, 0.86, p.y));
		float b_d = v_time_vals.x * dora * torso;
		float b_a = v_time_vals.y * aji * torso;
		float b_s = v_time_vals.z * sembada * torso;
		float udeng_tail = smoothstep(0.30, 0.34, p.x) * (1.0 - smoothstep(0.38, 0.43, p.x))
			* smoothstep(0.12, 0.18, p.y) * (1.0 - smoothstep(0.25, 0.31, p.y));
		float sembada_hair = smoothstep(0.60, 0.65, p.x) * (1.0 - smoothstep(0.73, 0.78, p.x))
			* smoothstep(0.16, 0.24, p.y) * (1.0 - smoothstep(0.34, 0.41, p.y));
		p.y += (b_d + b_a + b_s) * foot_lock;
		p.x += udeng_tail * sin(v_time_vals.w * 1.70 - p.y * 5.0) * 0.0038;
		p.x += sembada_hair * sin(v_time_vals.w * 1.55 - p.y * 4.8) * 0.0040;
	} else if (motion == 3) {
		// keris_before.png: crisp silhouette, calm breath & gentle udeng ribbon (zero limb smear)
		float foot_lock = 1.0 - smoothstep(0.82, 0.95, p.y);
		float aji_side = 1.0 - smoothstep(0.43, 0.50, p.x);
		float dora_side = smoothstep(0.50, 0.57, p.x);
		float torso = smoothstep(0.25, 0.52, p.y) * (1.0 - smoothstep(0.68, 0.86, p.y));
		float udeng_tail = (1.0 - smoothstep(0.10, 0.16, p.x))
			* smoothstep(0.12, 0.19, p.y) * (1.0 - smoothstep(0.29, 0.35, p.y));
		p.y += v_time_vals.x * aji_side * torso * foot_lock;
		p.y += v_time_vals.y * dora_side * torso * foot_lock;
		p.x += udeng_tail * sin(v_time_vals.z - p.y * 5.0) * 0.0036;
	} else if (motion == 4) {
		// dora_reaction.png (1101x1402): calm breath, gentle headband tail sway, crisp blink (zero jaw warp)
		float breath = v_time_vals.x;
		float chest = smoothstep(0.38, 0.72, p.y) * (1.0 - smoothstep(0.86, 0.99, p.y));
		float band_tails = smoothstep(0.66, 0.74, p.x)
			* smoothstep(0.21, 0.28, p.y) * (1.0 - smoothstep(0.39, 0.45, p.y));
		p.y += breath * chest * 0.0018;
		p.x += band_tails * sin(v_time_vals.y - p.y * 5.2) * 0.0048;
		p.y += band_tails * cos(v_time_vals.z - p.x * 5.0) * 0.0020;
		vec2 e_l = (p - vec2(0.346, 0.219)) / vec2(0.026, 0.015);
		vec2 e_r = (p - vec2(0.438, 0.212)) / vec2(0.043, 0.019);
		eye_mask = max(1.0 - smoothstep(0.75, 1.15, length(e_l)), 1.0 - smoothstep(0.75, 1.15, length(e_r)));
	} else if (motion == 5) {
		// dora_vigil.png: boots locked, subtle breath & loose sash tip breeze
		float foot_lock = 1.0 - smoothstep(0.82, 0.95, p.y);
		float torso = smoothstep(0.24, 0.48, p.y) * (1.0 - smoothstep(0.68, 0.85, p.y));
		float sash_tip = smoothstep(0.60, 0.86, p.x) * smoothstep(0.44, 0.56, p.y) * (1.0 - smoothstep(0.60, 0.68, p.y));
		p.y += v_time_vals.x * torso * foot_lock;
		p.x += sash_tip * sin(v_time_vals.z - p.y * 4.5) * v_time_vals.y;
	} else if (motion == 6) {
		// prabu_1 & prabu_2: calm steady breath + gentle lower hair flow + subtle warm brazier accent
		float foot_lock = 1.0 - smoothstep(0.84, 0.97, p.y);
		float chest = smoothstep(0.40, 0.78, p.y) * (1.0 - smoothstep(0.88, 0.99, p.y));
		float hair_locks = smoothstep(0.28, 0.58, p.y) * (1.0 - smoothstep(0.64, 0.78, p.y))
			* max(1.0 - smoothstep(0.14, 0.30, p.x), smoothstep(0.70, 0.86, p.x));
		p.y += v_time_vals.x * chest * foot_lock;
		p.x += hair_locks * sin(v_time_vals.w - p.y * 4.2) * 0.0038;
		rim_mask = (1.0 - smoothstep(0.15, 0.65, abs(p.x - 0.50))) * (1.0 - smoothstep(0.10, 0.55, p.y));
	} else if (motion == 7) {
		// walker_cel: NO torso shaking or bounce fighting drawn frames; ONLY calm breath when resting
		float chest = smoothstep(0.28, 0.52, p.y) * (1.0 - smoothstep(0.66, 0.84, p.y));
		float tail_tip = smoothstep(0.20, 0.30, p.y) * (1.0 - smoothstep(0.32, 0.39, p.y))
			* (1.0 - smoothstep(0.36, 0.52, p.x));
		p.y += v_time_vals.x * chest;
		p.x += tail_tip * sin(v_time_vals.y - p.y * 5.0) * 0.0028;
	} else if (motion == 8) {
		// single_step: clean 60 FPS subtle final forward step on desa_aji_rest.png (leg gap ~u=0.50)
		float split = mix(0.514, 0.495, smoothstep(0.69, 0.90, p.y));
		float right_leg = smoothstep(split - 0.022, split + 0.022, p.x);
		float lift = mix(v_time_vals.x, v_time_vals.y, right_leg);
		float leg_band = smoothstep(0.68, 0.74, p.y);
		float chest = smoothstep(0.28, 0.52, p.y) * (1.0 - smoothstep(0.66, 0.84, p.y));
		float udeng_tail = smoothstep(0.18, 0.28, p.y) * (1.0 - smoothstep(0.32, 0.39, p.y))
			* (1.0 - smoothstep(0.34, 0.48, p.x));
		p.y += leg_band * lift * 0.022;
		p.y += chest * v_time_vals.z;
		p.x += udeng_tail * sin(v_time_vals.w - p.y * 5.0) * 0.0032;
	}

	float bounds = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	vec4 c = texture(TEXTURE, clamp(p, vec2(0.0), vec2(1.0)));

	if (eye_mask > 0.0 && blink > 0.005) {
		vec4 blinked = texture(aux_pose, clamp(p, vec2(0.0), vec2(1.0)));
		c = blend_cutout(c, blinked, clamp(eye_mask * blink, 0.0, 1.0));
	}

	c.a *= bounds;
	if (c.a < 0.005) {
		COLOR = vec4(0.0);
	} else {
		vec3 col = c.rgb;
		float lum = dot(col, vec3(0.299, 0.587, 0.114));

		if (abs(contrast_pow - 1.0) > 0.001) {
			col = pow(max(col, vec3(0.0001)), vec3(contrast_pow));
		}
		if (shadow_lift > 0.001) {
			col = mix(col, max(col, shadow_tint), smoothstep(0.28, 0.0, lum) * shadow_lift);
		}
		if (grade_strength > 0.001) {
			float lum_w = mix(1.0, 0.62, smoothstep(0.55, 0.96, lum));
			col = mix(col, col * grade_tint, grade_strength * lum_w);
		}
		if (bounce_strength > 0.001) {
			float ground_w = smoothstep(0.52, 0.98, p.y) * smoothstep(0.45, 0.05, lum * 0.7);
			col = mix(col, col * mix(vec3(1.0), bounce_col * 1.65, 0.55) + bounce_col * 0.18, bounce_strength * ground_w);
		}
		if (rim_strength > 0.001 && p.y < 0.94) {
			vec2 px = TEXTURE_PIXEL_SIZE * rim_width;
			float upper_mask = smoothstep(0.95, 0.10, p.y);
			vec2 step_a = rim_dir * px;
			vec2 ua1 = p + step_a;
			vec2 ua2 = ua1 + step_a;
			float aa1 = (ua1.y > 1.0) ? 1.0 : ((ua1.x >= 0.0 && ua1.x <= 1.0 && ua1.y >= 0.0) ? texture(TEXTURE, ua1).a : 0.0);
			float aa2 = (ua2.y > 1.0) ? 1.0 : ((ua2.x >= 0.0 && ua2.x <= 1.0 && ua2.y >= 0.0) ? texture(TEXTURE, ua2).a : 0.0);
			float edge_a = smoothstep(0.12, 0.90, 1.0 - min(aa1, aa2));
			float edge = edge_a;
			if (dual_rim > 0.01) {
				vec2 step_b = vec2(-rim_dir.x, rim_dir.y) * px;
				vec2 ub1 = p + step_b;
				vec2 ub2 = ub1 + step_b;
				float ab1 = (ub1.y > 1.0) ? 1.0 : ((ub1.x >= 0.0 && ub1.x <= 1.0 && ub1.y >= 0.0) ? texture(TEXTURE, ub1).a : 0.0);
				float ab2 = (ub2.y > 1.0) ? 1.0 : ((ub2.x >= 0.0 && ub2.x <= 1.0 && ub2.y >= 0.0) ? texture(TEXTURE, ub2).a : 0.0);
				float edge_b = smoothstep(0.12, 0.90, 1.0 - min(ab1, ab2));
				edge = max(edge_a, edge_b * dual_rim);
			}
			float flick_mul = (motion == 6) ? v_time_vals.y : 1.0;
			col += rim_color * (edge * rim_strength * upper_mask * flick_mul);

			if (rim_wrap > 0.001) {
				float side_bias = (dual_rim > 0.5)
					? smoothstep(0.15, 0.48, abs(p.x - 0.5)) * upper_mask
					: clamp(0.42 + dot(p - vec2(0.5), rim_dir) * 1.15, 0.0, 1.0) * upper_mask;
				col = mix(col, max(col, rim_color * 0.92), side_bias * rim_wrap * flick_mul);
			}
		}
		if (rim_mask > 0.0 && motion == 6) {
			col += vec3(0.06, 0.03, 0.008) * rim_mask * v_time_vals.z;
		}

		COLOR = vec4(col * tint.rgb, c.a * tint.a);
	}
}
