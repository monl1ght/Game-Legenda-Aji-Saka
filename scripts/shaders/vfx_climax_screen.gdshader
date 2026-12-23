shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec2 center = vec2(0.70, 0.50);
uniform float shock_radius = 0.0;
uniform float shock_strength = 0.0;
uniform float chroma_strength = 0.0;
uniform float impact_flash = 0.0;
uniform float radial_blur = 0.0;

void fragment() {
	vec2 vp = 1.0 / max(SCREEN_PIXEL_SIZE, vec2(0.00001));
	float asp = vp.x / max(vp.y, 1.0);
	vec2 d = (SCREEN_UV - center) * vec2(asp, 1.0);
	float dist = length(d);
	vec2 dir = dist > 0.0005 ? d / dist : vec2(0.0);
	vec2 dir_uv = dir * vec2(1.0 / asp, 1.0);

	float ring = exp(-pow((dist - shock_radius) * 13.5, 2.0));
	vec2 base_uv = clamp(SCREEN_UV - dir_uv * shock_strength * ring, vec2(0.002), vec2(0.998));

	vec3 col;
	if (abs(chroma_strength) > 0.0002) {
		float ch = chroma_strength * (ring * 1.45 + smoothstep(0.28, 0.96, dist) * 0.42);
		float r_c = texture(screen_tex, clamp(base_uv + dir_uv * ch, vec2(0.002), vec2(0.998))).r;
		float g_c = texture(screen_tex, base_uv).g;
		float b_c = texture(screen_tex, clamp(base_uv - dir_uv * ch, vec2(0.002), vec2(0.998))).b;
		col = vec3(r_c, g_c, b_c);
	} else {
		col = texture(screen_tex, base_uv).rgb;
	}

	if (radial_blur > 0.002) {
		vec3 blur_acc = col;
		blur_acc += texture(screen_tex, clamp(mix(base_uv, center, radial_blur * 0.032), vec2(0.002), vec2(0.998))).rgb;
		blur_acc += texture(screen_tex, clamp(mix(base_uv, center, radial_blur * 0.064), vec2(0.002), vec2(0.998))).rgb;
		col = mix(col, blur_acc / 3.0, clamp(radial_blur * 0.72, 0.0, 0.85));
	}

	if (impact_flash > 0.002) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		float ang = atan(d.y, d.x);
		float rays = pow(abs(sin(ang * 22.0 + dist * 4.5)), 4.0);
		float cutoff = clamp(0.39 + rays * 0.18 - exp(-dist * 5.2) * 0.24, 0.12, 0.78);
		float ink_band = smoothstep(cutoff - 0.06, cutoff + 0.06, lum);
		vec3 sumi = mix(vec3(0.035, 0.018, 0.03), vec3(1.0, 0.93, 0.58), ink_band);
		sumi += vec3(1.0, 0.97, 0.82) * rays * smoothstep(0.18, 0.78, dist) * 0.42;
		col = mix(col, sumi, clamp(impact_flash, 0.0, 1.0));
	}
	COLOR = vec4(col, 1.0);
}
