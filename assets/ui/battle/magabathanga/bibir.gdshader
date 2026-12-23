shader_type canvas_item;
render_mode unshaded;

uniform sampler2D lip_atlas : source_color, filter_linear, repeat_disable;
uniform vec2 crop_origin;
uniform vec2 mouth_center;
uniform vec2 mouth_radius;
uniform vec4 map_a;
uniform vec4 map_b;
uniform vec4 bounds_a;
uniform vec4 bounds_b;
uniform vec2 tile_a;
uniform vec2 tile_b;
uniform vec3 skin_a;
uniform vec3 skin_b;
uniform float transition : hint_range(0.0, 1.0);
uniform float jaw_strength : hint_range(0.0, 1.0) = 1.0;
uniform float seconds;
uniform float wind_strength : hint_range(0.0, 1.0);

// Register the two painted visemes to a common lip contour before
// interpolating. The outer boundaries stay fixed to the original skin.
float remap_axis(float p, vec2 old_edges, vec2 new_edges, vec2 fixed_edges) {
	if (p <= new_edges.x) {
		return mix(fixed_edges.x, old_edges.x, clamp((p-fixed_edges.x)/max(new_edges.x-fixed_edges.x, 0.001), 0.0, 1.0));
	}
	if (p < new_edges.y) {
		return mix(old_edges.x, old_edges.y, (p-new_edges.x)/max(new_edges.y-new_edges.x, 0.001));
	}
	return mix(old_edges.y, fixed_edges.y, clamp((p-new_edges.y)/max(fixed_edges.y-new_edges.y, 0.001), 0.0, 1.0));
}

vec3 painted_mouth(vec2 p, vec4 registration, vec4 source_bounds, vec4 target_bounds, vec2 tile, vec3 tint) {
	vec2 first = mouth_center-mouth_radius;
	vec2 last = mouth_center+mouth_radius;
	vec2 local = vec2(
		remap_axis(p.x, source_bounds.xz, target_bounds.xz, vec2(first.x, last.x)),
		remap_axis(p.y, source_bounds.yw, target_bounds.yw, vec2(first.y, last.y)));
	vec2 tile_px = clamp(local*registration.xy+registration.zw, vec2(1.0), vec2(511.0));
	return clamp(texture(lip_atlas, (tile*512.0+tile_px)/vec2(1536.0, 1024.0)).rgb+tint, 0.0, 1.0);
}

void fragment() {
	vec2 uv = UV;
	// Preserve Sembada's existing flowing hair and reflected sea light.
	float lock = (1.0-smoothstep(0.24,0.46,uv.x))*smoothstep(0.04,0.27,uv.y)*(1.0-smoothstep(0.78,0.94,uv.y));
	float gust = 5.6*seconds+9.4*uv.x+6.8*uv.y;
	uv.y += wind_strength*lock*(0.018*sin(gust)+0.005*sin(1.87*gust-18.0*uv.y));
	uv.x += wind_strength*lock*0.005*cos(gust+1.6);
	vec4 ink = texture(TEXTURE, uv);
	vec2 local = UV*vec2(1536.0, 1024.0)-crop_origin;
	float mask = 1.0-smoothstep(0.77, 1.0, length((local-mouth_center)/mouth_radius));
	if (mask > 0.0) {
		vec4 target = mix(bounds_a, bounds_b, transition);
		target.w = target.y + (target.w-target.y)*mix(0.80, 1.0, jaw_strength);
		vec3 a = painted_mouth(local, map_a, bounds_a, target, tile_a, skin_a);
		vec3 b = painted_mouth(local, map_b, bounds_b, target, tile_b, skin_b);
		// The contour continues moving throughout the transition. The painted
		// interior switches near its midpoint to keep teeth and lip ink crisp.
		float paint_mix = smoothstep(0.44, 0.56, transition);
		ink.rgb = mix(ink.rgb, mix(a, b, paint_mix), mask);
	}
	float ray = uv.y+0.41*uv.x-0.37-0.43*seconds;
	float caustic = exp(-abs(ray)*19.0);
	ink.rgb += wind_strength*ink.rgb*vec3(0.14,0.27,0.31)*caustic;
	ink.rgb += wind_strength*vec3(0.04,0.16,0.22)*lock*max(0.0,sin(gust*0.65))*ink.r;
	COLOR = ink;
}
