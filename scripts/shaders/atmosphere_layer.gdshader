shader_type canvas_item;

// Atmosphere shader single-pass (blend_mix) untuk kedalaman latar, kabut lembut & harmonisasi suasana.
// Optimasi: mist time di vertex() + vertical band early culling tanpa perubahan visual.
uniform vec3 grade_color : source_color = vec3(0.06, 0.08, 0.07);
uniform float grade_alpha : hint_range(0.0, 0.55) = 0.0;
uniform float center_grade_fill : hint_range(0.0, 1.0) = 0.0;

uniform vec3 haze_color : source_color = vec3(0.68, 0.75, 0.70);
uniform float haze_strength : hint_range(0.0, 0.55) = 0.0;
uniform float haze_top : hint_range(0.0, 1.0) = 0.24;
uniform float haze_bottom : hint_range(0.0, 1.0) = 0.90;

uniform vec3 mist_color : source_color = vec3(0.80, 0.86, 0.80);
uniform float mist_strength : hint_range(0.0, 0.45) = 0.0;
uniform float mist_speed : hint_range(0.0, 1.0) = 0.14;

varying vec2 v_mist_phase;

void vertex() {
	float t = TIME * mist_speed;
	v_mist_phase = vec2(-t * 1.25, t * 0.88);
}

void fragment() {
	vec3 col_sum = vec3(0.0);
	float w_sum = 0.0;

	if (grade_alpha > 0.001) {
		float radial = mix(0.62, 1.18, smoothstep(0.16, 0.86, length(UV - vec2(0.5, 0.44))));
		float edge_focus = mix(radial, 1.0, center_grade_fill);
		float ga = min(grade_alpha * edge_focus, 0.58);
		col_sum += grade_color * ga;
		w_sum += ga;
	}

	if (haze_strength > 0.001 && UV.y > haze_top) {
		float band = smoothstep(haze_top, haze_bottom, UV.y) * smoothstep(1.06, 0.62, UV.y);
		float ha = band * haze_strength;
		col_sum += haze_color * ha;
		w_sum += ha;
	}

	if (mist_strength > 0.001 && UV.y > 0.24 && UV.y < 0.98) {
		float vband = smoothstep(0.24, 0.52, UV.y) * smoothstep(0.98, 0.56, UV.y);
		if (vband > 0.001) {
			float w1 = 0.5 + 0.5 * sin(UV.x * 5.0 + v_mist_phase.x + sin(UV.y * 5.8) * 0.75);
			float w2 = 0.5 + 0.5 * cos(UV.x * 8.2 + v_mist_phase.y + UV.y * 4.0);
			float ma = (w1 * 0.60 + w2 * 0.40) * vband * mist_strength;
			col_sum += mist_color * ma;
			w_sum += ma;
		}
	}

	float out_a = min(w_sum, 0.68);
	vec3 out_rgb = (w_sum > 0.0001) ? min(col_sum / w_sum, vec3(1.0)) : vec3(0.0);
	COLOR = vec4(out_rgb, out_a);
}
