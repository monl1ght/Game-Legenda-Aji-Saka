shader_type canvas_item;
render_mode unshaded;

uniform bool overhead = false;
uniform float film_clock = -1.0;
uniform float impact_age = -1.0;
uniform vec2 impact_center = vec2(0.417, 0.596);

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 t = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), t.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), t.x), t.y
	);
}

float impact_foam(vec2 pixels, float age) {
	vec2 npos = pixels * 0.089 + vec2(-2.1, 0.75) * age;
	float n = noise2(npos) * 0.58 + noise2(npos * 2.62) * 0.29 + noise2(npos * 5.2) * 0.13;
	vec2 surface = vec2(pixels.x + pixels.y * 0.53, pixels.y * 1.68);
	float r = length(surface) + (n - 0.49) * 15.0;
	float fade = 1.0 - smoothstep(0.3, 1.95, age);
	float progress = 1.0 - exp(-age * 1.6);
	float wave = exp(-abs(r - (9.0 + 153.0 * progress)) * 0.085);
	float inner = exp(-abs(r - (4.0 + 83.0 * progress)) * 0.12) * 0.57;
	float froth = (wave + inner) * smoothstep(0.39, 0.71, n) * fade;
	// A brief plume lifts above the irregular foam left on the surface.
	float height = min(85.0, age * 280.0);
	vec2 plume = pixels + vec2(height * 0.14, height * 0.36);
	float plume_d = length(plume / vec2(20.0 + age * 40.0, 10.0 + height * 0.49));
	float burst = (1.0 - smoothstep(0.2, 1.0, plume_d))
		* smoothstep(0.31, 0.68, n) * (1.0 - smoothstep(0.17, 0.75, age));
	return clamp(froth * 0.74 + burst * 1.25, 0.0, 0.92);
}

void fragment() {
	float seconds = film_clock < 0.0 ? TIME : film_clock;
	vec2 p = UV;
	// Restrict distortion to open water, clear of the cliff's diagonal edge.
	float ocean = smoothstep(0.48, 0.58, p.y)
		* (1.0 - smoothstep(0.60 - p.y * 0.17, 0.67 - p.y * 0.17, p.x));
	if (overhead) {
		ocean = 1.0 - smoothstep(0.59, 0.71, p.x);
	}
	vec2 swell = vec2(
		sin(p.y * 47.0 + p.x * 17.0 - seconds * 1.54) * 0.0030,
		sin(p.x * 23.0 - p.y * 42.0 + seconds * 1.35) * 0.0022
	);
	vec4 art = texture(TEXTURE, clamp(p + swell * ocean, vec2(0.0), vec2(1.0)));
	float foam = smoothstep(0.35, 0.76, dot(art.rgb, vec3(0.299, 0.587, 0.114)));
	float wave = sin(p.y * 91.0 + p.x * 13.0 - seconds * 1.8);
	art.rgb += vec3(0.031, 0.042, 0.051) * wave * foam * ocean;
	if (overhead && impact_age >= 0.0 && impact_age < 2.0) {
		vec2 pixels = (p - impact_center) * vec2(1280.0, 720.0);
		if (abs(pixels.x) < 230.0 && abs(pixels.y) < 160.0) {
			art.rgb = mix(art.rgb, vec3(0.76, 0.89, 0.92), impact_foam(pixels, impact_age));
		}
	}
	COLOR = art;
}
