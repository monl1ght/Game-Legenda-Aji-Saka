shader_type canvas_item;

// Shader kain batik pusaka bercahaya untuk adegan Kain Laut Selatan.
uniform float cloth_len : hint_range(20.0, 1400.0) = 40.0;
uniform vec3 base_gold : source_color = vec3(0.84, 0.64, 0.28);
uniform vec3 ink_brown : source_color = vec3(0.32, 0.16, 0.06);
uniform vec3 shimmer_gold : source_color = vec3(1.0, 0.92, 0.62);

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	// Koordinat memanjang seragam agar motif parang/kawung tidak melar saat kain memanjang
	float px_x = UV.x * cloth_len * 0.055;
	float px_y = UV.y * 2.2;

	// Motif parang diagonal + titik cecek tradisional
	float wave = sin(px_x * 2.4 + px_y * 2.8 - TIME * 1.4);
	float motif = smoothstep(0.25, 0.75, 0.5 + 0.5 * wave);
	float dot_pat = smoothstep(0.75, 0.95, sin(px_x * 4.8) * cos(px_y * 5.2));

	vec3 col = mix(ink_brown, base_gold, 0.35 + motif * 0.55);
	col = mix(col, shimmer_gold, dot_pat * 0.45);

	// Tepi emas tenun di atas & bawah kain + kedalaman lipatan kain lembut
	float border = step(UV.y, 0.16) + step(0.84, UV.y);
	col = mix(col, shimmer_gold * 0.92, clamp(border, 0.0, 1.0) * 0.72);
	float fold = 0.86 + 0.14 * sin(UV.y * 3.14159);
	col *= fold;

	// Sapuan kilau pusaka berjalan sepanjang kain
	float sheen = smoothstep(0.18, 0.0, abs(fract(UV.x - TIME * 0.35) - 0.5));
	col += shimmer_gold * (sheen * 0.38);

	COLOR = vec4(col * v_mod.rgb, v_mod.a);
}
