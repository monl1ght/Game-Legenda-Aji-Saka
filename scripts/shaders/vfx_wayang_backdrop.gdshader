shader_type canvas_item;
render_mode unshaded;

// Latar atmosfer wayang halus untuk Sabda Spesial & Pusaka non-Hanacaraka.
uniform float sky_time = 0.0;
uniform float alpha_mult : hint_range(0.0, 1.0) = 1.0;
uniform float horizon_y : hint_range(0.35, 0.85) = 0.56;
uniform vec3 night_color = vec3(0.032, 0.018, 0.042);
uniform vec3 horizon_color = vec3(0.34, 0.11, 0.075);
uniform vec3 floor_color = vec3(0.048, 0.022, 0.030);
uniform vec3 sun_color = vec3(1.0, 0.68, 0.28);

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
	vec2 uv = UV;
	float asp = 1.7777;
	vec2 sun_p = vec2(0.50, horizon_y - 0.15);
	vec2 d = (uv - sun_p) * vec2(asp, 1.0);
	float dist = length(d);

	// Gradien langit dan cakrawala lembut dengan kabut bergerak
	float h_band = exp(-pow((uv.y - horizon_y) * 5.2, 2.0));
	float sky_t = clamp(uv.y / max(0.01, horizon_y), 0.0, 1.0);
	vec3 col = uv.y < horizon_y
		? mix(night_color, horizon_color, pow(sky_t, 1.45))
		: mix(horizon_color * 0.56, floor_color, clamp((uv.y - horizon_y) / (1.0 - horizon_y), 0.0, 1.0));

	// Korona cahaya halus tanpa lingkaran cincin poligonal kaku
	float mist = noise(vec2(uv.x * 5.0 + sky_time * 0.12, uv.y * 6.0));
	float corona = exp(-dist * 3.8) * (0.28 + 0.10 * mist);
	float halo_rim = exp(-pow((dist - 0.24) * 28.0, 2.0)) * 0.34;
	float above_h = 1.0 - smoothstep(horizon_y - 0.03, horizon_y + 0.02, uv.y);

	col += sun_color * (corona * (0.45 + 0.55 * above_h) + halo_rim * above_h);
	col += sun_color * (h_band * 0.16 * (0.7 + 0.3 * mist));

	// Pantulan lembut jalur perspektif di lantai batu gelap (bukan garis vektor kasar)
	if (uv.y >= horizon_y) {
		float dy = max(0.002, uv.y - horizon_y);
		float floor_glow = exp(-abs(uv.x - 0.5) / (0.16 + dy * 1.4)) * exp(-dy * 4.5);
		float h_line = exp(-dy * 180.0);
		col += sun_color * (floor_glow * 0.14 + h_line * 0.28);
	}

	COLOR = vec4(col, alpha_mult);
}
