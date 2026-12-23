shader_type canvas_item;
render_mode unshaded;

uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform sampler2D abyss : source_color, filter_linear, repeat_disable;
uniform vec4 crop = vec4(0.,0.,1.,1.);
uniform vec4 camera = vec4(0.,0.,1.,1.);
uniform float sec;
uniform float ruby;
uniform float shade;
uniform float realm;
uniform float rush;
uniform float shock;
uniform float veins;
uniform vec2 contact;
uniform float split;
uniform float dawn;
uniform float bright;

vec2 turn(vec2 p, float a) {
	float c=cos(a),s=sin(a);
	return vec2(p.x*c-p.y*s,p.x*s+p.y*c);
}
float strand(float n) {
	float d=abs(fract(n)-0.5);
	return 1.0-smoothstep(0.005,0.042+fwidth(n)*0.56,d);
}

void fragment() {
	vec2 ratio=vec2(1.777778,1.0);
	vec2 uv=UV;
	vec2 ray=(uv-contact)*ratio;
	float r=length(ray);
	float d=dot(ray,vec2(0.415,0.91));
	float front=abs(r-shock*2.38);
	float wave=(1.0-smoothstep(.0,.105,front))*(1.-smoothstep(.12,.66,shock))*step(.00001,shock);
	uv-=ray*(.034*wave/(.15+r))/ratio;
	float slit=abs(d)+.006*sin(44.*ray.x+sec*4.);
	float edge=split*.93;
	float reveal=max(realm,1.-smoothstep(edge-.013,edge+.012,slit));
	if(split<=0.)reveal=realm;
	uv+=vec2(-.027,.065)*sign(d)*sin(split*3.14159);
	vec2 q=camera.xy+uv*camera.zw;
	vec2 field=(uv-vec2(.5,.47))*ratio;
	vec2 at=clamp(q,.001,.999);
	vec3 c=texture(plate,crop.xy+at*crop.zw).rgb;
	float luma=dot(c,vec3(.29,.57,.14));
	vec3 duotone=vec3(.033,.006,.038)+vec3(1.4,.22,.16)*pow(luma,1.55)+vec3(1.,.75,.56)*pow(luma,5.);
	c=mix(c,duotone,ruby);
	if(reveal>0.0){
		vec2 v=(q-vec2(.5,.30))*ratio;
		float mask=(1.-smoothstep(.29,.68,length(v)))*(1.-smoothstep(.42,.68,q.y));
		mask*=smoothstep(.0,.17,q.y);
		float phase=sec*1.28+length(v)*11.;
		vec2 drift=turn(v,mask*(.15*sin(phase)-.23)) - v;
		vec2 inside=q+drift/ratio;
		inside.y+=.0018*sin(q.y*330.+4.*sec+sin(q.x*40.))*smoothstep(.76,.93,q.y);
		vec3 other=texture(abyss,clamp(inside,.001,.999)).rgb;
		other+=vec3(.26,.036,.009)*(1.+sin(phase*2.5))*other.r*mask;
		c=mix(c,other,reveal);
	}
	float e=length(field);
	c*=1.0-.47*e*e;
	c*=1.0-shade*(1.-smoothstep(.17,.58,uv.x));
	if (veins>0.) {
		// Folded metal. Nested contours share a travelling phase with the steel.
		float flow=uv.y*11.+uv.x*3.5+1.3*sin(q.x*7.+q.y*3.1+sec*1.64)+.47*sin(q.x*23.-sec*2.6+q.y*9.);
		flow+=.22*sin(flow*4.7+q.x*6.-sec*2.);
		float f=.68*strand(flow-sec*1.3)+.92*strand(flow*2.16-sec*1.7)+.35*strand(flow*3.84+sec);
		vec3 steel=vec3(1.,.026,.016)+vec3(.27,.83,.62)*smoothstep(.55,.91,.5+.5*sin(flow+sec*2.));
		c+=veins*f*steel*(.16+smoothstep(.1,.55,luma));
	}
	if(rush>0.){
		float step_y=uv.y*179.+uv.x*(uv.y-.42)*95.;
		float h=fract(sin(floor(step_y)*43.374)*43210.);
		float lines=pow(max(0.,sin((uv.x+h*11.+sec*2.4)*6.2)),9.)*step(.76,h);
		c+=vec3(1.,.52,.27)*smoothstep(.17,.64,e)*(.12+.74*lines)*rush;
	}
	if(split>0. && split<1.){
		float glow=abs(slit-edge);
		c+=vec3(1.,.092,.02)*.011/(glow+.004)+vec3(1.,.77,.39)*(1.-smoothstep(.0,.007,glow));
	}
	c+=vec3(1.,.27,.085)*wave*.54;
	c*=bright;
	c+=vec3(1.,.45,.21)*dawn/(1.+35.*dot(field,field));
	COLOR=vec4(c,1.)*COLOR;
}
