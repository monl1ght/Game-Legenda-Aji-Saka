shader_type canvas_item;
render_mode blend_add, unshaded;

uniform float flow_time = 0.0;
uniform float flow_intensity = 0.85;
uniform float radial_mode = 0.0;
uniform vec3 tint_gold : source_color = vec3(1.0, 0.72, 0.24);
uniform vec3 tint_hot : source_color = vec3(1.0, 0.96, 0.78);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 dc = UV - vec2(0.5);
	float dist = length(dc) * 2.0;
	float ang = atan(dc.y, dc.x);
	float wave_up = pow(0.5 + 0.5 * sin((1.0 - UV.y) * 14.0 - flow_time * 4.4 + sin(UV.x * 9.0) * 1.4), 3.0);
	float wave_rad = pow(0.5 + 0.5 * sin(dist * 12.0 - flow_time * 5.2 + cos(ang * 4.0) * 0.8), 3.0);
	float vein = mix(wave_up, wave_rad, radial_mode);
	float secondary = pow(0.5 + 0.5 * sin((UV.x + UV.y) * 18.0 - flow_time * 2.8), 4.0);
	float spark = clamp(vein * 0.82 + secondary * 0.38, 0.0, 1.35) * flow_intensity;
	vec3 col = mix(tex.rgb * COLOR.rgb, tint_gold, clamp(spark * 0.55, 0.0, 0.85));
	col += mix(tint_gold, tint_hot, smoothstep(0.45, 1.1, spark)) * spark * 0.95;
	COLOR = vec4(col, tex.a * COLOR.a);
}
