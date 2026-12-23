shader_type canvas_item;
render_mode blend_add, unshaded;

// Pendar sinar matahari terarah di dalam ruang peta (_world):
// Memberi cahaya pagi/senja lembut ke pegunungan utara & Selat Nusantara tanpa memudarkan teks HUD.

uniform float time_sec = 0.0;
uniform vec3 sun_color : source_color = vec3(1.0, 0.87, 0.54);
uniform vec3 shaft_color : source_color = vec3(1.0, 0.84, 0.50);
uniform float glaze_strength : hint_range(0.0, 1.5) = 1.0;
uniform float shaft_strength : hint_range(0.0, 0.35) = 0.065;

varying vec4 v_phase;

void vertex() {
	v_phase = vec4(
		0.94 + 0.06 * sin(time_sec * 0.52),
		time_sec * 0.14,
		-time_sec * 0.10 + 1.2,
		0.66 + 0.06 * sin(time_sec * 0.24)
	);
}

void fragment() {
	vec2 d = UV - vec2(0.84, 0.14);
	vec2 da = vec2(d.x * 1.45, d.y);
	float d2 = dot(da, da);
	float dist = sqrt(d2);

	float warmth = exp(-dist * 1.55) * 0.088 * v_phase.x;
	float sweep = smoothstep(0.36, 0.0, abs((UV.x * 0.72 + UV.y * 0.68) - v_phase.w)) * 0.028;

	// Berkas god-rays diagonal lembut yang menyapu lembah & laut dari pojok kanan-atas
	float shafts = 0.0;
	if (shaft_strength > 0.001 && da.y > -0.10 && d2 < 2.6) {
		float ang = atan(da.y, da.x);
		float fan = smoothstep(1.85, 2.25, ang) * smoothstep(3.08, 2.65, ang);
		if (fan > 0.001) {
			float r1 = 0.5 + 0.5 * sin(ang * 8.0 + v_phase.y);
			float r2 = 0.5 + 0.5 * sin(ang * 14.0 + v_phase.z);
			float r = r1 * 0.65 + r2 * 0.35;
			shafts = (r * r) * fan * exp(-dist * 1.25) * shaft_strength;
		}
	}

	vec3 col = sun_color * ((warmth + sweep) * glaze_strength) + shaft_color * (shafts * glaze_strength);
	COLOR = vec4(col, 1.0);
}
