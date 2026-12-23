shader_type canvas_item;
render_mode unshaded;

// Only the lower face changes drawing. Keep a single ink line and alpha
// silhouette around the hair, headband, eyes and costume across syllables.
uniform sampler2D anchor : source_color, filter_linear, repeat_disable;
uniform bool sembada;

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float jaw;
	if (sembada) {
		jaw = smoothstep(385.0, 413.0, p.y) * smoothstep(1140.0, 1300.0, p.x)
			* (1.0 - smoothstep(633.0, 680.0, p.y));
	} else {
		jaw = smoothstep(388.0, 433.0, p.y) * smoothstep(384.0, 459.0, p.x)
			* (1.0 - smoothstep(715.0, 881.0, p.x))
			* (1.0 - smoothstep(782.0, 837.0, p.y));
	}
	vec4 cell = mix(texture(anchor, UV), COLOR, jaw);
	// Discard residual near-zero matte noise without clipping fine outlines.
	cell.a = clamp((cell.a - 0.015) / 0.965, 0.0, 1.0);
	COLOR = cell;
}
