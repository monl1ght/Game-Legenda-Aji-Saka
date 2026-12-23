shader_type canvas_item;
render_mode blend_add, unshaded;

// Berkas pilar / tusukan energi tebal megah dengan aliran cahaya surgawi super halus.
uniform float beam_time = 0.0;
uniform float intensity : hint_range(0.0, 2.0) = 0.95;
uniform vec3 outer_color = vec3(0.32, 0.95, 0.56);
uniform vec3 core_color = vec3(0.95, 1.0, 0.90);
uniform float bottom_fade : hint_range(0.01, 0.45) = 0.16;
uniform float top_fade : hint_range(0.01, 0.45) = 0.12;
uniform float taper_tip : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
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
	float raw_cx = abs(UV.x - 0.5) * 2.0;
	// Bila taper_tip > 0 (khusus tusukan tombak): ramping di pangkal, melebar di bahu mata tombak (0.30), lalu meruncing tajam ke ujung (1.0)
	float lance_w = mix(0.30, 1.0, smoothstep(0.0, 0.30, UV.y)) * mix(1.0, 0.05, smoothstep(0.30, 1.0, UV.y));
	float cx = raw_cx / mix(1.0, max(lance_w, 0.05), taper_tip);
	if (cx >= 1.0) {
		discard;
	}

	float end_mask = smoothstep(1.0, 1.0 - bottom_fade, UV.y) * smoothstep(0.0, top_fade, UV.y);

	float n1 = vnoise(vec2(UV.x * 7.0, UV.y * 5.0 + beam_time * 3.8));
	float n2 = vnoise(vec2(UV.x * 14.0 + 3.1, UV.y * 9.0 + beam_time * 5.6));
	float stream = 0.86 + 0.14 * (n1 * 0.65 + n2 * 0.35);

	// Profil aura lebar megah + gradasi plasma berwarna + inti cahaya terfokus (tidak memutih datar!)
	float inv_x = 1.0 - cx;
	float outer_env = (0.18 * inv_x + 0.56 * inv_x * inv_x) * stream * end_mask;
	float mid_env = pow(inv_x, 2.8) * (0.90 + 0.14 * n1) * end_mask;
	float core_env = pow(inv_x, 5.2) * end_mask;

	float ribbon = smoothstep(0.56, 0.90, n2) * pow(inv_x, 2.1) * end_mask * 0.44;

	vec3 col = outer_color * (outer_env * 0.88 + ribbon * 0.90);
	col += mix(outer_color, core_color, 0.52) * mid_env * 0.78;
	col += core_color * core_env * 0.96;

	float a = clamp((outer_env * 0.72 + mid_env * 0.66 + core_env * 0.88 + ribbon * 0.46) * intensity, 0.0, 1.0);
	COLOR = vec4(col, a);
}
