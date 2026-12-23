shader_type canvas_item;
render_mode unshaded;

uniform float light_amount;
uniform float sweep;

void fragment() {
	// Light travels from the raised sleeve down to the robe, inside the silhouette.
	vec2 local = fract(UV * vec2(3.0, 1.0));
	float stripe = 1.0 - smoothstep(0.01, 0.29, abs(local.y + local.x * 0.32 - sweep * 1.27));
	float edge = 1.0 - texture(TEXTURE, UV - vec2(6.0, 4.0) * TEXTURE_PIXEL_SIZE).a;
	float incidence = pow(1.0 - local.y, 2.0) * (1.0 - 0.6 * local.x);
	vec3 gold = vec3(1.0, 0.64, 0.19);
	COLOR.rgb += gold * (edge * 0.75 + incidence * 0.22 + stripe * 0.38) * light_amount;
}
