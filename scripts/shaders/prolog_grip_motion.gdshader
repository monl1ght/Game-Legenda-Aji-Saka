shader_type canvas_item;
render_mode unshaded;

// Natural 60 FPS subtle living motion for Shots 4 & 5 handoff close-ups.
// Shot 4 uses handoff_contact.png (grip > 0, release_t = 0);
// Shot 5 cuts cleanly to handoff_release.png (release_t > 0) so Aji's hand NEVER crossfades or ghosts.

uniform float time_in_shot = 0.0;
uniform float grip = 0.0;
uniform float release_t = 0.0;

uniform vec3 grade_tint : source_color = vec3(1.0, 0.97, 0.91);
uniform float grade_strength : hint_range(0.0, 1.0) = 0.25;
uniform float contrast_pow : hint_range(0.85, 1.35) = 1.04;
uniform float glint_strength : hint_range(0.0, 1.0) = 0.35;

varying vec4 tint;
varying vec4 v_motion_vals;
varying float v_glint_center;

void vertex() {
	tint = COLOR;
	float rel = clamp(release_t, 0.0, 1.0);
	v_motion_vals = vec4(
		sin(time_in_shot * 1.10) * 0.0018,
		sin(time_in_shot * 1.18 + 1.4) * 0.0018,
		sin(clamp(rel * 1.5, 0.0, 1.0) * 3.14159265) * exp(-rel * 2.5) * 0.0032,
		smoothstep(0.0, 0.75, rel)
	);
	v_glint_center = 0.18 + fract(time_in_shot * 0.24) * 0.64;
}

void fragment() {
	vec2 uv = UV;

	float aji_body = 1.0 - smoothstep(0.16, 0.24, uv.x);
	float dora_body = smoothstep(0.84, 0.92, uv.x);

	float dora_arm = smoothstep(0.68, 0.76, uv.x) * (1.0 - smoothstep(0.92, 0.99, uv.x))
		* smoothstep(0.35, 0.45, uv.y) * (1.0 - smoothstep(0.66, 0.78, uv.y));

	float keris_span = smoothstep(0.12, 0.18, uv.x) * (1.0 - smoothstep(0.82, 0.88, uv.x))
		* smoothstep(0.32, 0.42, uv.y) * (1.0 - smoothstep(0.54, 0.62, uv.y));

	// Aji's already-open lower forearm & palm in handoff_release.png subtly settling
	float aji_open_arm = smoothstep(0.18, 0.44, uv.x) * (1.0 - smoothstep(0.55, 0.61, uv.x))
		* smoothstep(0.60, 0.65, uv.y) * (1.0 - smoothstep(0.86, 0.94, uv.y));

	// Calm 60 FPS chest breathing (~1.1 rad/s) — never static like a statue
	float breath_a = v_motion_vals.x * aji_body;
	float breath_d = v_motion_vals.y * dora_body;

	// Shot 4: Dora's fist subtly settles inward onto the hilt
	float squeeze = clamp(grip, 0.0, 1.0);
	vec2 grip_shift = vec2(-0.0030 * squeeze, 0.0015 * squeeze) * dora_arm;

	// Shot 5: keris takes slight solo weight and settles softly; Aji's open hand relaxes gently
	vec2 open_relax = vec2(-0.005, 0.007) * v_motion_vals.w * aji_open_arm;

	vec2 final_uv = uv - vec2(grip_shift.x + open_relax.x,
		breath_a + breath_d + grip_shift.y + open_relax.y + keris_span * v_motion_vals.z);

	float bounds = step(0.0, final_uv.x) * step(final_uv.x, 1.0) * step(0.0, final_uv.y) * step(final_uv.y, 1.0);
	vec4 px = texture(TEXTURE, clamp(final_uv, vec2(0.0), vec2(1.0)));
	px.a *= bounds;
	if (px.a <= 0.001) {
		discard;
	}

	vec3 col = px.rgb;
	if (abs(contrast_pow - 1.0) > 0.001) {
		col = pow(max(col, vec3(0.0001)), vec3(contrast_pow));
	}
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (grade_strength > 0.001) {
		col = mix(col, col * grade_tint, grade_strength * mix(1.0, 0.5, smoothstep(0.6, 0.95, lum)));
	}
	if (glint_strength > 0.001) {
		float gold_mask = smoothstep(0.14, 0.34, px.r - px.b) * smoothstep(0.30, 0.65, lum);
		float band = exp(-pow((final_uv.x - v_glint_center) * 7.5, 2.0));
		col += vec3(1.0, 0.88, 0.48) * (keris_span * gold_mask * band * glint_strength);
	}
	// Warm canopy dappled bounce & light-wrap on underside of wrists/hands
	float rim_warm = smoothstep(0.70, 0.32, final_uv.y) * 0.06;
	col += vec3(0.95, 0.78, 0.45) * rim_warm * smoothstep(0.25, 0.85, lum);

	COLOR = vec4(col * tint.rgb, px.a * tint.a);
}
