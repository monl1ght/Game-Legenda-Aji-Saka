shader_type canvas_item;
render_mode unshaded;

// Only the marlin and the naga use this material. Their leading edges are
// consumed by one advancing front in arena coordinates. No reverse flight.
uniform float side;
uniform float age = -2.;
uniform vec2 hub;
varying vec2 stage;

void vertex(){
	stage = (MODEL_MATRIX * vec4(VERTEX,0.,1.)).xy;
}

float hash_at(vec2 p){
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float foam(vec2 p){
	vec2 cell=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash_at(cell),hash_at(cell+vec2(1.,0.)),f.x),
		mix(hash_at(cell+vec2(0.,1.)),hash_at(cell+vec2(1.)),f.x),f.y);
}

void fragment(){
	vec4 c=COLOR;
	if(age>-.49 && c.a>.001){
		vec2 d=stage-hub;
		float r=length(d*vec2(1.,1.09));
		float join=smoothstep(-.49,-.16,age);
		float pressure=smoothstep(-.32,0.,age);
		float shatter=clamp(age/.255,0.,1.);
		float front=join*29.+pressure*142.+(1.-pow(1.-shatter,1.55))*885.;
		float shift=age*side;
		vec2 coord=d*vec2(.023,.034)+vec2(shift*8.,age*2.);
		float n=foam(coord)*.63+foam(coord*2.9-vec2(age*2.,0.))*.37;
		float seam=d.x*side+sin(d.y*.058+age*19.)*17.*join;
		float mass=min(r-front,seam+103.-join*67.);
		float edge=mass+(n-.5)*(65.+172.*pressure);
		float melt=1.-smoothstep(-6.,59.+91.*pressure,edge);
		float seam_light=exp(-abs(edge)*.047);
		float ink=dot(c.rgb,vec3(.23,.68,.09));
		vec3 cool=mix(vec3(.005,.18,.58),vec3(.11,1.,1.),n);
		vec3 hot=mix(vec3(.73,.012,.021),vec3(1.,.61,.034),n);
		vec3 hue=side<0.?cool:hot;
		vec3 light=side<0.?vec3(.79,1.,1.):vec3(1.,.86,.49);
		float crack=1.-smoothstep(.018,.056,abs(n-.5));
		float heat=smoothstep(-.46,-.045,age);
		c.rgb=mix(c.rgb,hue*(.62+ink),melt*.86);
		c.rgb+=light*(seam_light*1.53+heat*crack*(.13+.65*melt));
		c.rgb+=(.36+ink)*hue*heat*(.2+.75*shatter);
		c.a*=smoothstep(-15.,-1.,edge);
	}
	COLOR=c;
}
