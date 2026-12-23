shader_type canvas_item;
render_mode unshaded;

uniform vec2 panel_size = vec2(310.0, 38.0);

float rounded_rect(vec2 point, vec2 half_size, float radius) {
	vec2 q = abs(point) - half_size + vec2(radius);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 p = UV * panel_size;
	vec2 half_size = (panel_size - vec2(4.0, 5.0)) * 0.5;
	vec2 center = vec2(panel_size.x * 0.5, half_size.y + 0.8);
	float r = min(half_size.y, 18.0);
	float edge = rounded_rect(p - center, half_size, r);
	float shadow_edge = rounded_rect(p - center - vec2(0.0, 2.1), half_size + vec2(0.6), r + 0.6);
	float aa = clamp(fwidth(edge) * 0.5, 0.28, 0.95);
	float solid = 1.0 - smoothstep(-aa, aa, edge);
	float shadow = 0.56 * (1.0 - smoothstep(-1.0, 2.0, shadow_edge));
	float v = clamp((p.y - 0.8) / (2.0 * half_size.y), 0.0, 1.0);

	// A subdued varnish across the face and a brighter bevel on the lower edge.
	vec3 face = mix(vec3(0.31, 0.16, 0.062), vec3(0.19, 0.094, 0.035), smoothstep(0.05, 0.67, v));
	face += vec3(0.083, 0.041, 0.012) * smoothstep(0.58, 0.91, v);
	face += vec3(0.019, 0.011, 0.003) * (1.0 - smoothstep(0.02, 0.12, abs(v - 0.62)));
	float outer_gold = smoothstep(-2.35 - aa, -2.35 + aa, edge);
	vec3 gold = mix(vec3(0.82, 0.51, 0.19), vec3(0.99, 0.81, 0.42), max(1.0 - v, smoothstep(0.74, 1.0, v)));
	float inset_gold = 1.0 - smoothstep(0.2, 1.1, abs(edge + 3.3));
	vec3 col = mix(face, vec3(0.56, 0.30, 0.086), inset_gold * 0.68);
	col = mix(col, gold, outer_gold);
	float opacity = solid + shadow * (1.0 - solid);
	vec3 rgb = mix(vec3(0.14, 0.073, 0.022), col, solid / max(opacity, 0.001));
	COLOR = vec4(rgb, opacity) * COLOR;
}
