shader_type canvas_item;
render_mode unshaded;

uniform bool headband_only;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 p = UV;
	// Masks leave faces, fingers and foot contact points steady in both cels.
	float loose_fabric = (1.0 - smoothstep(0.27, 0.53, p.x))
		* smoothstep(0.19, 0.35, p.y) * (1.0 - smoothstep(0.79, 0.90, p.y));
	if (headband_only) {
		loose_fabric = smoothstep(0.61, 0.79, p.x)
			* smoothstep(0.091, 0.105, p.y) * (1.0 - smoothstep(0.143, 0.16, p.y));
	}
	float gust = sin(p.x * 10.0 + p.y * 13.0 - TIME * 4.1);
	p.y += (gust + sin(p.y * 25.0 - TIME * 2.1) * 0.32) * loose_fabric * 0.015;
	COLOR = texture(TEXTURE, p) * tint;
}
