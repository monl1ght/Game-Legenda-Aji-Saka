shader_type canvas_item;
render_mode blend_add;

uniform vec2 sun_uv = vec2(0.864, 0.358);
uniform float time_sec = 0.0;
uniform float intensity : hint_range(0.0, 0.5) = 0.145;

void fragment() {
	if (intensity <= 0.0005) {
		COLOR = vec4(0.0);
	} else {
		vec2 d = UV - sun_uv;
		vec2 d_aspect = vec2(d.x * 1.7778, d.y);
		float dist = length(d_aspect);

		float core_glow = exp(-dist * 3.5) * 0.56;
		float wide_haze = exp(-dist * 1.50) * 0.22;

		float rays = 0.0;
		// Skip trig/atan in lower-right quadrant or outside visible fan to save GPU ALU
		if (d_aspect.y > 0.0 && dist > 0.04 && dist < 1.38) {
			float ang = atan(d_aspect.y, d_aspect.x);
			float fan_mask = smoothstep(1.12, 1.92, ang) * smoothstep(3.14, 2.36, ang);
			if (fan_mask > 0.001) {
				float wave1 = 0.5 + 0.5 * sin(ang * 7.0 + time_sec * 0.18);
				float wave2 = 0.5 + 0.5 * sin(ang * 13.0 - time_sec * 0.14 + 1.2);
				float w = wave1 * 0.62 + wave2 * 0.38;
				rays = (w * w) * fan_mask * exp(-dist * 1.32) * smoothstep(0.04, 0.24, dist);
			}
		}

		float total = (core_glow + wide_haze + rays * 0.52) * intensity;
		vec3 col = mix(vec3(1.0, 0.72, 0.34), vec3(1.0, 0.92, 0.64), clamp(core_glow * 1.85, 0.0, 1.0));
		COLOR = vec4(col * total, 1.0);
	}
}
