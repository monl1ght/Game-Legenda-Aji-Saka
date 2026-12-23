shader_type canvas_item;
render_mode unshaded;
uniform float seconds;
uniform float fever;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 p=UV-vec2(.5,.315);
	vec2 v=p*vec2(1.7778,1.);
	float r=length(v);
	float cloud=(1.-smoothstep(.16,.36,r))*(1.-smoothstep(.46,.62,UV.y))*smoothstep(.01,.12,UV.y);
	float a=cloud*(.28+.43*fever)*sin(seconds*1.04-10.*r);
	vec2 q=vec2(v.x*cos(a)-v.y*sin(a),v.y*cos(a)+v.x*sin(a))/vec2(1.7778,1.)+vec2(.5,.315);
	q.y+=smoothstep(.75,.99,UV.y)*.001*sin(28.*UV.x+seconds*3.);
	vec3 color=texture(TEXTURE,q).rgb;
	color+=vec3(.67,.056,.008)*fever*(cloud*.48+smoothstep(.77,.94,UV.y)*exp(-5.*abs(p.x)));
	color*=1.-.42*smoothstep(.26,.73,length(UV-.5));
	COLOR=vec4(color,1.)*tint;
}
