shader_type canvas_item;
render_mode blend_add,unshaded;
uniform float seconds;
uniform float burst;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 p=(UV-.5)*2.;
	float t=seconds;
	float r=length(p), a=atan(p.y,p.x+.00001);
	float th=a*6.+r*8.-t*5.;
	float spiral=sin(th+1.2*sin(3.*a+t*4.)+.58*sin(13.*r-t*9.));
	float s=sin(a*9.+r*14.+t*5.+spiral*2.);
	float radius=.30+.045*s+.026*spiral;
	float edge=abs(r-radius);
	float ring=.013/(edge+.009);
	float flame=pow(max(0.,.55*spiral+.45*s),3.)*(1.-smoothstep(.31,1.,r));
	float core=1.-smoothstep(.06,.255+burst*.49,r);
	float spoke=pow(.5+.5*cos(a*32.+spiral*.5),9.)*.14;
	vec3 c=vec3(1.,.036,.024)*(.38/(.145+r*r*7.)+ring+flame+spoke)+vec3(.97,.33,.064)*ring*ring+vec3(.85,.88,1.)*core;
	c+=vec3(.48,.01,.53)*max(0.,s)*smoothstep(.1,.4,r);
	COLOR=vec4(c,1.-smoothstep(.48,1.,r))*tint;
}
