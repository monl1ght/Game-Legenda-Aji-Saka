shader_type canvas_item;
render_mode blend_add;

// Pencahayaan aditif sinematis (sinar matahari, pendar cakrawala senja, obor & lentera).
// Optimasi: frekuensi kedip obor dihitung di vertex() (4x/frame) alih-alih fragment() (1.003.200x/frame)
// + distance-squared culling tanpa perubahan visual sedikit pun.
uniform vec3 ray_color : source_color = vec3(1.0, 0.92, 0.72);
uniform float ray_strength : hint_range(0.0, 0.45) = 0.0;
uniform vec2 ray_origin = vec2(0.78, -0.08);
uniform float ray_fan_min = 1.08;
uniform float ray_fan_max = 3.02;
uniform float ray_y_min : hint_range(0.0, 1.0) = 0.0;

uniform vec3 horizon_color : source_color = vec3(1.0, 0.55, 0.24);
uniform float horizon_strength : hint_range(0.0, 0.55) = 0.0;
uniform vec2 horizon_center = vec2(0.52, 0.54);
uniform vec2 horizon_scale = vec2(1.15, 2.1);

uniform vec3 torch_color : source_color = vec3(1.0, 0.54, 0.20);
uniform float torch_strength : hint_range(0.0, 0.65) = 0.0;
uniform vec2 torch_pos_a = vec2(0.24, 0.44);
uniform vec2 torch_pos_b = vec2(0.76, 0.44);
uniform float torch_sec_strength : hint_range(0.0, 0.75) = 0.0;
uniform vec2 torch_pos_c = vec2(0.16, 0.43);
uniform vec2 torch_pos_d = vec2(0.84, 0.435);
uniform float torch_decay : hint_range(2.0, 9.0) = 4.2;
uniform float floor_glow_strength : hint_range(0.0, 0.45) = 0.0;

uniform vec3 arch_glow_color : source_color = vec3(0.30, 0.44, 0.78);
uniform float arch_glow_strength : hint_range(0.0, 0.35) = 0.0;
uniform vec2 arch_glow_pos = vec2(0.115, 0.34);
uniform vec2 arch_glow_scale = vec2(1.4, 1.3);

uniform vec3 sea_glint_color : source_color = vec3(1.0, 0.96, 0.80);
uniform float sea_glint_strength : hint_range(0.0, 0.25) = 0.0;
uniform vec2 sea_glint_center = vec2(0.56, 0.468);
uniform vec2 sea_glint_half = vec2(0.19, 0.036);

varying vec2 v_torch_flick;
varying vec2 v_torch_flick2;
varying vec2 v_ray_phase;

void vertex() {
	v_torch_flick = vec2(
		0.90 + 0.06 * sin(TIME * 4.3) + 0.04 * sin(TIME * 9.7),
		0.90 + 0.06 * cos(TIME * 3.9 + 1.1) + 0.04 * sin(TIME * 8.9 + 0.6)
	);
	v_torch_flick2 = vec2(
		0.90 + 0.06 * sin(TIME * 4.7 + 2.1) + 0.04 * cos(TIME * 9.1 + 0.4),
		0.90 + 0.06 * cos(TIME * 3.6 + 0.8) + 0.04 * sin(TIME * 8.4 + 1.7)
	);
	v_ray_phase = vec2(TIME * 0.16, -TIME * 0.11 + 1.4);
}

void fragment() {
	vec3 light = vec3(0.0);

	if (ray_strength > 0.001) {
		vec2 d = UV - ray_origin;
		vec2 da = vec2(d.x * 1.7778, d.y);
		float d2 = dot(da, da);
		if (da.y > 0.0 && d2 < 2.4025 && (ray_y_min <= 0.001 || UV.y > ray_y_min)) {
			float dist = sqrt(d2);
			float ang = atan(da.y, da.x);
			float fan = smoothstep(ray_fan_min, ray_fan_min + 0.65, ang) * smoothstep(ray_fan_max, ray_fan_max - 0.70, ang);
			if (fan > 0.001) {
				float y_mask = (ray_y_min > 0.001) ? smoothstep(ray_y_min, ray_y_min + 0.055, UV.y) : 1.0;
				float s1 = 0.5 + 0.5 * sin(ang * 7.5 + v_ray_phase.x);
				float s2 = 0.5 + 0.5 * sin(ang * 13.0 + v_ray_phase.y);
				float ray = s1 * 0.65 + s2 * 0.35;
				light += ray_color * ((ray * ray) * fan * y_mask * exp(-dist * 1.32) * ray_strength);
			}
		}
	}

	if (horizon_strength > 0.001) {
		vec2 hd = (UV - horizon_center) * horizon_scale;
		float hd2 = dot(hd, hd);
		if (hd2 < 5.76) {
			float hglow = exp(-sqrt(hd2) * 2.15) * horizon_strength;
			light += horizon_color * hglow;
		}
	}

	if (torch_strength > 0.001) {
		vec2 da = (UV - torch_pos_a) * vec2(1.7778, 1.0);
		vec2 db = (UV - torch_pos_b) * vec2(1.7778, 1.0);
		float d2a = dot(da, da);
		float d2b = dot(db, db);
		float ga = (d2a < 1.69) ? (exp(-sqrt(d2a) * torch_decay) * v_torch_flick.x) : 0.0;
		float gb = (d2b < 1.69) ? (exp(-sqrt(d2b) * torch_decay) * v_torch_flick.y) : 0.0;
		light += torch_color * ((ga + gb) * torch_strength);
	}

	if (torch_sec_strength > 0.001) {
		vec2 dc = (UV - torch_pos_c) * vec2(1.7778, 1.0);
		vec2 dd = (UV - torch_pos_d) * vec2(1.7778, 1.0);
		float d2c = dot(dc, dc);
		float d2d = dot(dd, dd);
		float dec2 = torch_decay * 0.85;
		float gc = (d2c < 1.85) ? (exp(-sqrt(d2c) * dec2) * v_torch_flick2.x) : 0.0;
		float gd = (d2d < 1.85) ? (exp(-sqrt(d2d) * dec2) * v_torch_flick2.y) : 0.0;
		light += torch_color * ((gc + gd) * torch_sec_strength);
	}

	if (floor_glow_strength > 0.001 && UV.y > 0.44) {
		float vy = smoothstep(0.44, 0.62, UV.y) * smoothstep(1.04, 0.56, UV.y);
		float fa = exp(-abs(UV.x - torch_pos_a.x) * 14.0) * v_torch_flick.x;
		float fb = exp(-abs(UV.x - torch_pos_b.x) * 14.0) * v_torch_flick.y;
		float fc = (torch_sec_strength > 0.001) ? (exp(-abs(UV.x - torch_pos_c.x) * 11.5) * v_torch_flick2.x) : 0.0;
		float fd = (torch_sec_strength > 0.001) ? (exp(-abs(UV.x - torch_pos_d.x) * 11.5) * v_torch_flick2.y) : 0.0;
		light += torch_color * ((fa + fb + fc + fd) * vy * floor_glow_strength);
	}

	if (arch_glow_strength > 0.001 && UV.y < 0.72) {
		float ax_off = abs(0.5 - arch_glow_pos.x);
		vec2 ad = vec2((abs(UV.x - 0.5) - ax_off) * 1.7778, UV.y - arch_glow_pos.y) * arch_glow_scale;
		float ad2 = dot(ad, ad);
		if (ad2 < 2.25) {
			float ag = exp(-sqrt(ad2) * 2.35) * arch_glow_strength;
			light += arch_glow_color * ag;
		}
	}

	if (sea_glint_strength > 0.001) {
		vec2 sd = abs(UV - sea_glint_center);
		if (sd.x < sea_glint_half.x && sd.y < sea_glint_half.y) {
			float mx = 1.0 - smoothstep(0.30, 1.0, sd.x / sea_glint_half.x);
			float my = 1.0 - smoothstep(0.18, 1.0, sd.y / sea_glint_half.y);
			float w1 = 0.5 + 0.5 * sin(UV.x * 84.0 + v_ray_phase.x * 7.5 + sin(UV.y * 190.0) * 1.4);
			float w2 = 0.5 + 0.5 * cos(UV.x * 138.0 + v_ray_phase.y * 9.0 - UV.y * 260.0);
			float glint = pow(w1 * 0.58 + w2 * 0.42, 3.0);
			light += sea_glint_color * (glint * mx * my * sea_glint_strength);
		}
	}

	COLOR = vec4(min(light, vec3(1.0)), 1.0);
}
