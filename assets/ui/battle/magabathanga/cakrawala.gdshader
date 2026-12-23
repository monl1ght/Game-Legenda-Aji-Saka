shader_type canvas_item;
render_mode unshaded;
uniform sampler2D world : source_color, filter_linear, repeat_disable;
uniform vec4 camera = vec4(0.,0.,1.,1.);
uniform float seconds;
uniform bool submerged;
uniform float flare;
void fragment(){
	vec2 p=camera.xy+UV*camera.zw;
	float t=seconds;
	vec2 uv=p;
	vec3 light=vec3(0.);
	if(submerged){
		// Two wave trains across the ceiling. Light beams widen with depth.
		float above=1.-smoothstep(.11,.63,p.y);
		float a=p.x*19.+p.y*17.-t*2.8;
		float b=p.x*34.-p.y*11.+t*3.6;
		uv+=vec2(.004*cos(a)+.006*sin(b),.009*sin(a)+.004*cos(b))*above;
		float ray=(p.x-.84)/(p.y+.32)+.08*sin(t*.73);
		float caustic=.51+.22*sin(9.*ray+t)+.16*sin(27.*ray-1.6*t)+.11*sin(63.*ray+.87*t);
		light=vec3(.12,.68,.64)*caustic*caustic*(1.-smoothstep(.0,1.19,p.y))*exp(-.77*abs(ray));
		light+=vec3(.06,.51,.78)*flare/(1.+12.*distance(p,vec2(.83,.11)));
	}else{
		// The vortex is confined between the carved gateposts.
		vec2 d=(p-vec2(.50,.35))*vec2(1.78,1.);
		float r=length(d);
		float swirl=(1.-smoothstep(.17,.51,r))*smoothstep(.0,.11,p.y);
		float angle=swirl*(.68*sin(.92*t-r*5.)-.26);
		vec2 moved=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*d;
		uv+=(moved-d)/vec2(1.78,1.);
		float water=smoothstep(.794,.995,p.y);
		float ripple=sin(195.*p.y+sin(p.x*52.+t*4.)+t*3.4)+.5*sin(281.*p.y-6.2*t-23.*p.x);
		uv+=vec2(.007*sin(91.*p.y+t*4.2),ripple*.008)*water;
		light+=vec3(1.,.19,.024)*(.13+.19*sin(28.*r-4.*t)+flare)*swirl;
		light+=vec3(1.,.37,.075)*water*.33*pow(max(0.,.64*ripple),6.);
	}
	vec3 col=texture(world,clamp(uv,.001,.999)).rgb;
	COLOR=vec4((col+light)*(1.-.59*dot(UV-.5,UV-.5)),1.);
}
