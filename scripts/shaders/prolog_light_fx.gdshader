shader_type canvas_item;
render_mode blend_add, unshaded;

// Pencahayaan volumetrik aditif prosedural untuk Prolog 14-Shot (sinar matahari, pendar fajar/senja,
// serta halo obor/tungku api berkedip organik). Deterministik terhadap clock_s, irit ALU di GPU.

uniform float clock_s = 0.0;

uniform vec3 ray_color : source_color = vec3(1.0, 0.90, 0.66);
uniform float ray_strength : hint_range(0.0, 0.60) = 0.0;
uniform vec2 ray_origin = vec2(0.18, -0.05);
uniform float ray_fan_min = 0.25;
uniform float ray_fan_max = 1.65;
uniform float ray_falloff : hint_range(0.5, 3.0) = 1.25;

uniform vec3 horizon_color : source_color = vec3(1.0, 0.72, 0.34);
uniform float horizon_strength : hint_range(0.0, 0.75) = 0.0;
uniform vec2 horizon_center = vec2(0.50, 0.45);
uniform vec2 horizon_scale = vec2(1.2, 2.0);

uniform vec3 torch_color : source_color = vec3(1.0, 0.56, 0.18);
uniform float torch_strength : hint_range(0.0, 0.85) = 0.0;
uniform vec2 torch_pos_a = vec2(0.274, 0.622);
uniform vec2 torch_pos_b = vec2(0.727, 0.622);
uniform float torch_decay : hint_range(2.0, 10.0) = 4.6;

varying vec2 v_flick;
varying vec2 v_ray_phase;

void vertex() {
	v_flick = vec2(
		0.91 + 0.055 * sin(clock_s * 3.7) + 0.035 * sin(clock_s * 8.3),
		0.91 + 0.055 * cos(clock_s * 3.3 + 1.2) + 0.035 * sin(clock_s * 7.9 + 0.7)
	);
	v_ray_phase = vec2(clock_s * 0.15, -clock_s * 0.10 + 1.1);
}

void fragment() {
	vec3 light = vec3(0.0);

	if (ray_strength > 0.001) {
		vec2 d = UV - ray_origin;
		vec2 da = vec2(d.x * 1.7778, d.y);
		float d2 = dot(da, da);
		if (da.y > -0.15 && d2 < 2.8) {
			float dist = sqrt(d2);
			float ang = atan(da.y, da.x);
			float fan = smoothstep(ray_fan_min, ray_fan_min + 0.48, ang)
				* smoothstep(ray_fan_max, ray_fan_max - 0.52, ang);
			if (fan > 0.001) {
				float s1 = 0.5 + 0.5 * sin(ang * 7.0 + v_ray_phase.x);
				float s2 = 0.5 + 0.5 * sin(ang * 12.5 + v_ray_phase.y);
				float ray = s1 * 0.62 + s2 * 0.38;
				light += ray_color * ((ray * ray) * fan * exp(-dist * ray_falloff) * ray_strength);
			}
		}
	}

	if (horizon_strength > 0.001) {
		vec2 hd = (UV - horizon_center) * horizon_scale;
		float hd2 = dot(hd, hd);
		if (hd2 < 5.5) {
			float dist_h = sqrt(hd2);
			float core = exp(-dist_h * dist_h * 4.2) * 0.45;
			float wash = exp(-dist_h * 1.85);
			light += horizon_color * ((core + wash) * horizon_strength);
		}
	}

	if (torch_strength > 0.001) {
		vec2 pa = (UV - torch_pos_a) * vec2(1.7778, 1.0);
		vec2 pb = (UV - torch_pos_b) * vec2(1.7778, 1.0);
		float d2a = dot(pa, pa);
		float d2b = dot(pb, pb);
		float ga = (d2a < 1.35) ? (exp(-sqrt(d2a) * torch_decay) * v_flick.x) : 0.0;
		float gb = (d2b < 1.35) ? (exp(-sqrt(d2b) * torch_decay) * v_flick.y) : 0.0;
		light += torch_color * ((ga + gb) * torch_strength);
	}

	COLOR = vec4(min(light, vec3(0.95)), 1.0);
}
