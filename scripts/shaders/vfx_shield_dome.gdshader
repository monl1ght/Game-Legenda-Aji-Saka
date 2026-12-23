shader_type canvas_item;
render_mode blend_add, unshaded;

// Kubah perisai energi lembut berbasis Fresnel + kisi kawung halus, bebas sudut oktagon kasar.
uniform float shield_time = 0.0;
uniform float alpha_mult : hint_range(0.0, 1.5) = 1.0;
uniform float ripple_u : hint_range(0.0, 1.5) = 0.0;
uniform vec3 primary_color = vec3(0.28, 0.78, 1.0);
uniform vec3 accent_color = vec3(1.0, 0.90, 0.52);

void fragment() {
	// Normalisasi elips kubah agar pas melingkupi proporsi karakter berdiri
	vec2 p = (UV - vec2(0.5)) * vec2(2.15, 1.88);
	float r = length(p);
	if (r > 1.02) {
		discard;
	}

	float ang = atan(p.y, p.x);
	float edge_mask = 1.0 - smoothstep(0.92, 1.01, r);

	// Fresnel energi: lembut di tengah, memancar tajam di batas kubah
	float fresnel = pow(clamp(r, 0.0, 1.0), 3.1) * edge_mask;
	float rim_line = exp(-pow((r - 0.91) * 28.0, 2.0));
	float inner_ring = exp(-pow((r - 0.77) * 34.0, 2.0)) * 0.48;

	// Pola halus kawung / hex mistis memindai ke atas saat aktif
	float wave = sin(p.x * 16.0) * sin((p.y - shield_time * 0.55) * 16.0);
	float lattice = smoothstep(0.55, 0.92, abs(wave)) * (0.14 + 0.34 * fresnel) * edge_mask;

	// Gelombang riak ekspansi ketika kubah baru terkunci
	float r_wave = exp(-pow((r - ripple_u) * 14.0, 2.0)) * (1.0 - smoothstep(0.8, 1.25, ripple_u));

	// Puncak sinar safir-emas di kutub atas & samping kubah
	float cardinal = pow(abs(cos(ang * 2.0)), 14.0) * exp(-pow((r - 0.91) * 16.0, 2.0));

	vec3 col = primary_color * (0.13 * edge_mask + fresnel * 0.72 + rim_line * 0.85 + lattice + r_wave * 0.65);
	col += accent_color * (inner_ring * 0.75 + cardinal * 0.88 + r_wave * 0.28);
	float a = clamp((0.12 * edge_mask + fresnel * 0.68 + rim_line * 0.88 + lattice * 0.6 + r_wave * 0.75 + cardinal * 0.6) * alpha_mult, 0.0, 1.0);

	COLOR = vec4(col, a);
}
