shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float cry=0.;
uniform float water = 1.1;
uniform int scene = 0;

void fragment() {
	vec2 p = UV;
	float t = clock;
	float sea = smoothstep(water, water + 0.09, p.y);
	// Keep the stone edge, the king, and the animal's eye clear of the swell.
	if (scene == 1) sea *= smoothstep(0.47, 0.50, p.x);
	if (scene == 2) sea *= smoothstep(.80,.90,p.x)*(1.-smoothstep(.64,.72,p.y)) + smoothstep(.92,.96,p.x)*smoothstep(.72,.81,p.y);
	if(scene==7){
		// Only the inner jaw and lip line move on the shout. Keep the sky, teeth roots and crown fixed.
		vec2 q=(p-vec2(.432,.59))/vec2(.155,.215);
		float mouth=1.-smoothstep(.43,1.,length(q));
		p.y+=mouth*(1.-cry)*.054*(q.y+.33);
		p.x+=mouth*(1.-cry)*.012*q.x;
	}
	if(scene==8)sea*=smoothstep(.61,.77,p.y);
	if(scene==0)sea*=smoothstep(.32,.47,p.x);
	if(scene==3)sea*=smoothstep(.59,.7,p.y);
	if (scene == 3) sea *= smoothstep(0.56, 0.67, p.x);
	float wave = sin(p.y*66.0 + p.x*18.0 - t*2.75) + 0.48*sin(51.0*p.x - 123.0*p.y + t*3.4);
	p += sea * vec2(0.0027 * wave, sin(27.0*p.x + 37.0*p.y - t*2.14)*0.004 + 0.0016*wave);
	if (scene == 4) {
		float flow = smoothstep(0.12, 0.34, length((p-vec2(0.52,0.49))*vec2(0.84,1.1)));
		p += flow*vec2(sin(t*1.8+p.y*31.0),sin(t*1.5+p.x*24.0))*0.003;
	}
	vec4 art = texture(TEXTURE, clamp(p, vec2(0.001),vec2(0.999)));
	// Mild source-resolution reconstruction, before moving glints and caustics.
	vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.);
	vec2 dy=vec2(0.,TEXTURE_PIXEL_SIZE.y);
	vec3 detail=art.rgb-.25*(texture(TEXTURE,p+dx).rgb+texture(TEXTURE,p-dx).rgb+texture(TEXTURE,p+dy).rgb+texture(TEXTURE,p-dy).rgb);
	art.rgb+=clamp(.38*detail,vec3(-.028),vec3(.028));
	float shine = smoothstep(0.30,0.92,art.g);
	art.rgb += vec3(0.055,0.085,0.09)*shine*wave*sea;
	if(sea>.001){
		float crest=sin(p.y*158.-t*4.1+wave*2.+p.x*17.);
		float glint=pow(max(0.,crest),6.)*smoothstep(.17,.59,art.g);
		art.rgb+=sea*glint*vec3(.12,.16,.19);
	}
	if (scene == 4 || scene == 5) {
		float a = sin(33.0*p.x + 20.0*p.y + sin(p.y*18.0 + t*1.4)*2.4 + t*1.6);
		float b = cos(47.0*p.y - 23.0*p.x + sin(22.0*p.x - t)*2.0 - t*2.0);
		float net = 1.0 - smoothstep(0.01,0.19,abs(a+b));
		float ray = pow(0.5+0.5*sin(66.0*(p.x+p.y*0.28)+t*1.5+sin(26.0*p.x+t)),5.0);
		art.rgb += vec3(0.085,0.178,0.19)*(net*shine*0.70 + ray*0.29*(1.0-p.y));
	}
	if (scene == 6) {
		float flicker=.55*sin(t*8.44+p.x*11.)+.28*sin(t*14.79-p.x*21.)+.17*sin(t*5.3);
		float fire=smoothstep(.35,.86,art.r)*smoothstep(.16,.44,art.r-art.b);
		art.rgb+=vec3(.095,.061,.022)*fire*flicker;
	}
	float edge=smoothstep(.31,.74,length((UV-.5)*vec2(.94,1.)));
	art.rgb*=1.-.105*edge;
	COLOR = art;
}