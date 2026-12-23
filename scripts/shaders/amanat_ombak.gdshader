shader_type canvas_item;
render_mode unshaded;
uniform float clock_s;
uniform bool woods;
void fragment(){
	vec2 q=UV;
	float t=clock_s;
	float light=0.;
	if(woods){
		float sun=sin(q.x*17.+q.y*8.+.73*t+sin(q.x*8.+t*.6));
		light=(.047+.034*sin(t*1.6))*pow(max(sun,0.),3.)*(1.-q.y);
		q.x+=sin(t*2.1+q.x*17.)*.0013*(1.-smoothstep(.0,.29,q.y));
	} else {
		float w=smoothstep(.69,.8,q.y);
		float s=sin(q.y*120.+sin(q.x*41.-t*1.63)-3.05*t);
		q+=w*vec2(.0047*s,.004*s+.0014*sin(q.y*175.-5.47*t+q.x*33.));
		light=w*pow(max(0.,s),7.)*.16;
	}
	vec3 color=texture(TEXTURE,q).rgb;
	COLOR=vec4(color+vec3(1.,.79,.37)*light,1.);
}
