shader_type canvas_item;
render_mode unshaded;

uniform vec2 origin;
uniform float actor_scale = 0.52;
uniform sampler2D silhouette : filter_linear, repeat_disable;

void fragment() {
	// Project the silhouette along the road, away from the sunset at screen left.
	vec2 feet = vec2(0.645, 0.930);
	vec2 offset = (UV - origin) / actor_scale;
	float height = offset.y / 0.29;
	vec2 cel = feet + vec2(offset.x - height * 0.41, -height);
	if (height < -0.014 || height > 0.52 || cel.x < 0.515 || cel.x > 0.88) {
		discard;
	}
	float penumbra = 0.005 + max(height, 0.0) * 0.028;
	float coverage = texture(silhouette, cel).a * 0.32;
	coverage += texture(silhouette, cel + vec2(penumbra, 0.0)).a * 0.20;
	coverage += texture(silhouette, cel - vec2(penumbra, 0.0)).a * 0.20;
	coverage += texture(silhouette, cel + vec2(0.0, penumbra * 1.5)).a * 0.14;
	coverage += texture(silhouette, cel - vec2(0.0, penumbra * 1.5)).a * 0.14;
	float body = smoothstep(0.515, 0.575, cel.x);
	float fade = smoothstep(-0.014, 0.045, height) * (1.0 - smoothstep(0.10, 0.52, height));
	COLOR = vec4(0.18, 0.103, 0.13, coverage * body * fade * 0.42);
}
