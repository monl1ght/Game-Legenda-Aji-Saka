shader_type canvas_item;
render_mode unshaded;
uniform sampler2D flow : repeat_enable, filter_linear_mipmap;
uniform float sec;
uniform float front;

void fragment() {
	// The tidal line travels along the sand beneath the units, in stage coordinates.
	vec2 p = UV * vec2(3.2, 1.65);
	float sweep = front * 1.30 - (1.0 - UV.x);
	float n = texture(flow, p + vec2(0.36, 0.08) * sec).r;
	float r = texture(flow, vec2(0.64, 3.9) * p + vec2(sec * 0.17, n * 0.34 - sec * 0.13)).r;
	float lip = 0.37 + sweep * 0.18 + 0.16 * (n - 0.5) + 0.075 * (r - 0.5);
	float depth = lip - UV.y;
	float wake = smoothstep(-0.12, 0.015, depth) * smoothstep(0.0, 0.27, UV.y);
	float water = smoothstep(-0.008, 0.005, depth) * smoothstep(0.0, 0.25, UV.y);
	float foam = (1.0 - smoothstep(0.004, 0.052, abs(depth))) * (0.46 + r);
	float stria = smoothstep(0.61, 0.74, r + n * 0.14);
	vec3 col = mix(vec3(0.024,0.135,0.185), vec3(0.06,0.57,0.63), water * r);
	col = mix(col, vec3(0.78,1.0,0.97), min(1.0, foam + stria * water * 0.66));
	float a = (0.34 * wake + 0.36 * water + 0.22 * foam) * smoothstep(-0.12, 0.1, sweep);
	COLOR = vec4(col, a * smoothstep(0.0, 0.15, front) * smoothstep(0.0,0.23,sec));
}
