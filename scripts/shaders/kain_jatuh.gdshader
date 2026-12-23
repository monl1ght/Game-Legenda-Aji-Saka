shader_type canvas_item;
render_mode unshaded;
uniform float age;
vec2 bend(vec2 p, vec2 joint, float a) {
	vec2 q=p-joint;
	return joint+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*q;
}
void vertex() {
	vec2 p=VERTEX;
	float air=max(0.,age-.48);
	float reach=smoothstep(0.,.41,age)-smoothstep(.43,.93,age);
	float tuck=smoothstep(.01,.73,air);
	// Front leg kicks for balance, back knee folds only once the toe lets go.
	float boot=(1.-smoothstep(155.,235.,p.x))*smoothstep(305.,400.,p.y);
	float calf=smoothstep(220.,273.,p.x)*(1.-smoothstep(342.,410.,p.x))*smoothstep(412.,520.,p.y);
	float arms=(1.-smoothstep(234.,386.,p.x))*(1.-smoothstep(226.,300.,p.y));
	float coat=smoothstep(395.,555.,p.x)*smoothstep(275.,370.,p.y);
	float hair=smoothstep(465.,600.,p.x)*(1.-smoothstep(248.,330.,p.y));
	p=bend(p,vec2(203.,351.),boot*(.26*reach-.34*tuck));
	p=bend(p,vec2(269.,440.),calf*(-.46*tuck+.12*sin(air*7.)));
	p=bend(p,vec2(400.,190.),arms*(.19*reach-.32*tuck));
	p=bend(p,vec2(375.,321.),coat*(-.34*tuck+.074*sin(age*8.-p.x*.009)));
	p=bend(p,vec2(440.,145.),hair*(-.31*tuck+.086*sin(age*9.-p.x*.011)));
	VERTEX=p;
}
void fragment() {
	COLOR=texture(TEXTURE,clamp(UV,vec2(.501,.001),vec2(.999,.499)))*vec4(.94,.94,1.,1.);
}