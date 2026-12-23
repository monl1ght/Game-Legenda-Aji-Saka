shader_type canvas_item;
render_mode unshaded;

uniform sampler2D reach_pose : source_color, filter_linear, repeat_disable;
uniform sampler2D pinch_pose : source_color, filter_linear, repeat_disable;
uniform vec2 aji_pin = vec2(0.337, 0.642);
uniform vec2 prabu_pin = vec2(0.604, 0.642);
uniform float closure : hint_range(0.0, 1.0) = 0.0;
uniform float pull : hint_range(-0.3, 1.2) = 0.0;
uniform float idle_phase = 0.0;
uniform float snap = 0.0;

vec4 mask_outside(vec4 c, vec2 p) {
	float mask = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	c.a *= mask;
	return c;
}

vec4 blend_cutout(vec4 first, vec4 second, float weight) {
	// Each pose is a straight-alpha PNG. Mix premultiplied values at the silhouette.
	float opacity = mix(first.a, second.a, weight);
	vec3 color = mix(first.rgb * first.a, second.rgb * second.a, weight);
	return vec4(color / max(0.0001, opacity), opacity);
}

varying vec4 v_cloth_vals;
varying vec2 v_recoil_vals;

void vertex() {
	float span = max(0.10, prabu_pin.x - aji_pin.x);
	float pw = smoothstep(0.20, 0.57, closure);
	float gw = smoothstep(0.58, 0.98, closure);
	float sag = mix(mix(0.811, 0.830, pw), 0.765, gw);
	v_cloth_vals = vec4(1.0 / span, pw, gw, sag);
	v_recoil_vals = vec2((1.0 - snap) * 17.0, snap * snap * 0.018);
}

void fragment() {
	vec2 uv = UV;
	float along = clamp((uv.x - aji_pin.x) * v_cloth_vals.x, 0.0, 1.0);
	float height = mix(aji_pin.y, prabu_pin.y, along);
	float cloth_band = smoothstep(height - 0.09, height - 0.012, uv.y)
		* (1.0 - smoothstep(height + 0.24, height + 0.32, uv.y));
	float pinned = smoothstep(aji_pin.x - 0.005, prabu_pin.x + 0.012, uv.x);
	float torso = smoothstep(prabu_pin.x - 0.026, prabu_pin.x + 0.14, uv.x);
	float fist = 1.0 - smoothstep(0.042, 0.145, length((uv - prabu_pin) * vec2(1.0, 0.69)));
	float motion_mask = max(torso, max(pinned * cloth_band, fist));
	// One mesh displacement holds the maroon sleeve, fist and textile contact together.
	// The sag can change in the middle while the teal-side anchoring hand stays steady.
	float displacement_x = motion_mask * pull * 0.055;
	float arch_sin = sin(along * 3.14159265);
	float cloth_center = arch_sin * cloth_band;
	float displacement_y = pull * (fist * 0.006 + torso * 0.012 - cloth_center * 0.068);
	float recoil = sin(along * 10.0 + v_recoil_vals.x) * v_recoil_vals.y;
	displacement_y += cloth_center * (sin(idle_phase * 3.4 - along * 5.0) * 0.003 + recoil);
	vec2 posed_uv = uv - vec2(displacement_x, displacement_y);
	// The weave opens at the centre only after the hard tug. Endpoints stay clamped.
	float unfurl = smoothstep(0.27, 0.80, pull) * cloth_center;
	float hanging_middle = 0.695 + 0.072 * arch_sin;
	posed_uv.y = mix(posed_uv.y, hanging_middle + (posed_uv.y - hanging_middle) / 2.25, unfurl);
	vec4 held = mask_outside(texture(TEXTURE, posed_uv), posed_uv);
	if (closure >= 1.0) {
		if (held.a <= 0.001) {
			discard;
		}
		COLOR = held;
	} else {
		float distance_to_grip = length((uv - prabu_pin) * vec2(1.0, 0.72));
		float contour = 1.0 - smoothstep(0.06, 0.18, distance_to_grip);
		float strip_area = smoothstep(0.32, 0.37, uv.x) * (1.0 - smoothstep(0.58, 0.65, uv.x))
			* smoothstep(0.55, 0.66, uv.y);
		float edit_area = max(strip_area, 1.0 - smoothstep(0.145, 0.22, distance_to_grip));
		vec2 reach_uv = posed_uv + vec2(0.024, -0.013) * contour * closure;
		vec2 grip_uv = posed_uv + vec2(-0.016, 0.009) * contour * (1.0 - closure);
		float pinch_weight = v_cloth_vals.y;
		float grip_weight = v_cloth_vals.z;
		float sag = v_cloth_vals.w;
		// Register the lowest part of the narrow ribbon between poses before blending.
		float ribbon_middle = sin(clamp((uv.x - 0.365) / 0.202, 0.0, 1.0) * 3.14159265)
			* smoothstep(0.64, 0.73, uv.y);
		reach_uv.y += (0.811 - sag) * ribbon_middle;
		vec2 pinch_uv = posed_uv + vec2(0.0, (0.830 - sag) * ribbon_middle);
		grip_uv.y += (0.765 - sag) * ribbon_middle;
		vec4 reaching = mask_outside(texture(reach_pose, reach_uv), reach_uv);
		vec4 pinching = mask_outside(texture(pinch_pose, pinch_uv), pinch_uv);
		vec4 half_closed = blend_cutout(reaching, pinching, pinch_weight);
		vec4 contact = blend_cutout(half_closed, mask_outside(texture(TEXTURE, grip_uv), grip_uv), grip_weight);
		COLOR = blend_cutout(held, contact, edit_area);
	}
	COLOR.a *= smoothstep(0.10, 0.72, COLOR.a);
}
