// Integrate the projected lengths of four linked segments. A fixed root,
// delayed rotations and a slight shortening on lift keep tips from stretching.
uniform vec4 silk_a;
uniform vec4 silk_b;
uniform vec4 wind_hair;
vec2 bend(float distance_from_knot, vec4 joints, float span, float angle){
	float u=clamp(distance_from_knot,0.,1.);
	vec4 extent=clamp(vec4(u*4.)-vec4(0.,1.,2.,3.),vec4(0.),vec4(1.));
	vec4 pitch=joints*vec4(.34,.76,1.12,1.46)*angle;
	float lift=dot(extent,pitch);
	float pull=dot(extent,pitch*pitch)*.5;
	return span*.25*vec2(pull,lift)*smoothstep(0.,.16,u);
}
