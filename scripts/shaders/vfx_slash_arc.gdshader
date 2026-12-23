shader_type canvas_item;
render_mode blend_add, unshaded;

// Tebasan sabit SDF analitik bebas sudut poligon, menyapu halus dan tajam dari pangkal ke ujung.
uniform float arc_span : hint_range(0.4, 5.2) = 2.45;
uniform float thickness_norm : hint_range(0.01, 0.25) = 0.055;
uniform float sweep_u : hint_range(0.0, 1.0) = 1.0;
uniform float tail_fade : hint_range(0.0, 1.0) = 0.0;
uniform float bloom_boost : hint_range(0.5, 2.0) = 1.0;
uniform vec3 outer_color = vec3(1.0, 0.42, 0.16);
uniform vec3 core_color = vec3(1.0, 0.96, 0.82);
uniform float alpha_mult : hint_range(0.0, 1.5) = 1.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float ang = atan(p.y, p.x);
	float half_a = max(0.25, arc_span * 0.5);

	float arc_n = ang / half_a;
	float arc_u = (arc_n + 1.0) * 0.5;

	float in_arc = smoothstep(-0.02, 0.10, arc_u) * (1.0 - smoothstep(0.90, 1.02, arc_u));
	float sweep_head = 1.0 - smoothstep(max(0.04, sweep_u - 0.12), sweep_u + 0.02, arc_u);
	float sweep_tail = smoothstep(tail_fade - 0.08, tail_fade + 0.24, arc_u);
	float arc_env = in_arc * sweep_head * sweep_tail;
	if (arc_env <= 0.0005) {
		discard;
	}
	float r = length(p);

	// Meruncing tajam alami di pangkal/ujung dan melaju penuh di depan sapuan
	float taper = sin(clamp(arc_u, 0.0, 1.0) * 3.14159265);
	taper = pow(max(taper, 0.0), 0.72) * (0.72 + 0.48 * smoothstep(0.35, 0.90, arc_u));

	float rib = noise(vec2(arc_u * 9.0 - sweep_u * 2.4, r * 14.0));
	float r_curve = 0.68 + 0.018 * (1.0 - arc_u * arc_u) + (rib - 0.5) * thickness_norm * 0.16;

	float dr = r - r_curve;
	float half_w = max(0.002, thickness_norm * taper);
	float d_out = dr > 0.0 ? dr / (half_w * 0.62) : (-dr) / (half_w * 1.18);

	float outer_band = exp(-d_out * d_out * 2.1) * arc_env;
	float blade_band = smoothstep(1.15, 0.22, d_out) * arc_env;
	float core_band = smoothstep(0.46, 0.04, d_out) * pow(max(taper, 0.0), 0.5) * arc_env;
	float head_glow = exp(-pow((arc_u - sweep_u * 0.92) * 5.2, 2.0)) * outer_band * 0.55;

	vec3 col = outer_color * (outer_band * 0.68 + blade_band * 0.55 + head_glow) * bloom_boost;
	col = mix(col, core_color * bloom_boost, clamp(core_band * 0.94 + head_glow * 0.45, 0.0, 1.0));
	float a = clamp((outer_band * 0.62 + blade_band * 0.68 + core_band * 0.45) * alpha_mult, 0.0, 1.0);

	COLOR = vec4(col, a);
}
