shader_type canvas_item;
render_mode unshaded;
// The skull, mandible and the planted claw have independent pivots.
// Vertex positions are authored in a subdivided unit square.
uniform int part;
uniform float seconds;
uniform float closure;
uniform float reach;
uniform float heat;
uniform float shatter;
uniform float formation;
uniform vec4 bounds;
uniform vec2 spark;
varying vec2 stage_xy;
varying vec4 tint;

vec2 hinge(vec2 p, vec2 c, float a) {
	float b=cos(a), s=sin(a);
	vec2 v=(p-c)*vec2(2.,1.);
	return c + vec2(b*v.x-s*v.y,s*v.x+b*v.y)*vec2(.5,1.);
}
void vertex(){
	tint=COLOR;
	vec2 p=UV;
	float t=seconds;
	if(part==1){
		float head=1.-smoothstep(.25,.57,p.x);
		float lower=smoothstep(.49,.68,p.y)*(1.-smoothstep(.16,.32,p.x));
		float arm=smoothstep(.15,.64,p.y)*smoothstep(.26,.41,p.x)*(1.-smoothstep(.775,.96,p.x));
		p=hinge(p,vec2(.28,.55),closure*(.55*lower-.17*(1.-lower))*head);
		p=hinge(p,vec2(.44,.56),head*(.085*reach+.022*sin(t*3.9)));
		// Coil the shoulder against a planted wrist. The weight transfer
		// ends above the fingertips so the claws cannot drift off the tile.
		p.x+=arm*.023*reach;
		p.y+=arm*.042*reach;
		float ember=smoothstep(.42,.96,p.x)*(1.-arm);
		p.y+=ember*(.026*sin(13.*p.x-t*5.+6.*p.y)+.013*sin(19.*p.x-t*8.));
		p.y-=.014*sin(3.8*t)*sin(3.14159*p.y);
		float planted=smoothstep(.72,.92,UV.y)*smoothstep(.27,.355,UV.x);
		p=mix(p,UV,planted);
	}
	if(part==2){
		float lower=smoothstep(.51,.75,p.y)*(1.-smoothstep(.15,.34,p.x));
		p=hinge(p,vec2(.32,.56),closure*(.65*lower-.13*(1.-lower))*(1.-smoothstep(.16,.35,p.x)));
		float trail=smoothstep(.32,.9,p.x);
		p.y+=trail*(.048*sin(12.*p.x+6.*p.y-t*9.)+.016*sin(25.*p.x-t*13.));
		p.x+=trail*.017*sin(p.y*14.-t*8.);
	}
	if(part==3){
		p.y-=smoothstep(.63,.85,p.y)*closure*.134;
	}
	if(part==4){
		// Phase two: keep the jaw hinge behind the last tooth and the
		// weight on the ground. The claw anticipates the accented syllables.
		float head=1.-smoothstep(.28,.445,UV.x);
		float lower=smoothstep(.715,.795,UV.y);
		float arm=smoothstep(.55,.75,UV.x)*(1.-smoothstep(.78,.87,UV.y));
		p=hinge(p,vec2(.326,.754),head*mix(-.083,.248,lower)*closure);
		p=hinge(p,vec2(.42,.64),head*(.017*sin(t*2.75)+.028*reach));
		p=hinge(p,vec2(.68,.43),arm*(.066*sin(t*2.41)-.064*reach));
		p.y-=(.014*sin(t*3.)+.013*reach)*(1.-smoothstep(.45,.96,UV.y));
	}
	stage_xy=bounds.xy+p*bounds.zw;
	VERTEX=p;
}
float hash(vec2 cell){return fract(sin(dot(cell,vec2(17.71,59.37)))*1384.21);}
float ash(vec2 uv){
	vec2 i=floor(uv), f=fract(uv);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
		mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec4 c=texture(TEXTURE,UV);
	if(part==5){
		// A different contact height for each talon, mirrored into a short
		// reflection that breaks up across the stone away from the tip.
		float foot=mix(.981,.995,smoothstep(.397,.457,UV.x));
		foot=mix(foot,.986,smoothstep(.55,.61,UV.x));
		foot=mix(foot,.981,smoothstep(.69,.77,UV.x));
		float depth=UV.y+(.977-foot)/.18;
		float stone=ash(vec2(UV.x*74.,UV.y*52.));
		vec2 uv=vec2(UV.x+depth*(stone-.5)*.024,foot-.30*depth);
		c=texture(TEXTURE,uv);
		c.rgb*=vec3(.93,.61,.49);
		c.a*=(.45+.17*heat)*(1.-smoothstep(.01,.83,depth))*(.61+.39*stone);
		c.a*=smoothstep(.33,.36,UV.x)*(1.-smoothstep(.81,.83,UV.x));
	}
	if(c.a<.003) discard;
	float t=seconds;
	float seam=smoothstep(.38,.92,c.r)*smoothstep(.11,.46,c.r-c.b*.52);
	c.rgb+=vec3(.65,.104,.009)*heat*seam*(.7+.3*sin(26.*UV.x+9.*UV.y-6.*t));
	if(part==4){
		vec2 v=UV-vec2(.231,.523);
		vec2 lens=vec2(v.x-.6*v.y,v.y+1.28*v.x);
		float eye=length(lens*vec2(15.,48.));
		vec2 far=UV-vec2(.154,.592);
		eye=min(eye,length(vec2(far.x,far.y-.67*far.x)*vec2(52.,112.)));
		c.rgb+=vec3(1.75,.045,.025)*exp(-eye*eye*.82)*heat;
		c.rgb+=vec3(1.,.86,.44)*exp(-eye*eye*8.)*heat;
		float rim=1.-texture(TEXTURE,UV-vec2(.003,.004)).a;
		c.rgb+=vec3(.94,.29,.075)*rim*heat;
	}
	if(part==3){
		vec2 e=vec2(abs(UV.x-.5)-.136,UV.y-.444);
		e.y+=e.x*.23;
		float eye=length(e*vec2(12.,25.));
		c.rgb+=vec3(2.1,.052,.006)*heat*exp(-eye*eye*1.62);
		c.rgb+=vec3(1.,.64,.24)*heat*exp(-length(e*vec2(88.,42.)));
	}
	if(formation>0. && formation<1.){
		// One common front cuts through both silhouettes. The eye opens
		// first, followed by the jaw, the reaching hand and the flame tips.
		vec2 d=stage_xy-spark;
		vec2 grain=d*.017-vec2(2.7,1.3)*formation;
		float f=ash(grain)*.65+.24*ash(grain*2.65)+.11*ash(grain*6.1);
		float r=length(d*vec2(1.,1.18));
		// Reclaim the raised claw from its tips before the new hand
		// emerges at the shoulder. It must never read as an extra limb.
		if(part==4){
			float tips=smoothstep(.50,.65,UV.x)*(1.-smoothstep(.79,.92,UV.y));
			float claw=190.+length((UV-vec2(.827,.771))*vec2(770.,495.));
			r=mix(r,min(r,claw),tips);
		}
		float wave=formation*(550.+710.*formation)-48.;
		float dist=r-wave+(f-.5)*105.*smoothstep(0.,160.,r);
		float side=part==4 ? dist : -dist;
		c.a*=smoothstep(-10.,2.,side);
		float fringe=exp(-abs(dist)*.025);
		c.rgb+=vec3(1.8,.045,.005)*fringe*(.52+f);
		c.rgb+=vec3(1.55,1.08,.54)*exp(-abs(dist)*.099);
	}
	if(shatter>.0){
		vec2 tile=UV*vec2(33.,28.)+vec2(shatter*3.,shatter*4.);
		tile.y+=1.8*sin(UV.x*17.+seconds*3.);
		float d=.63*UV.x+.19*ash(tile)+.105*ash(tile*2.23)+.075*ash(tile*5.6)-shatter;
		c.a*=smoothstep(-.04,.01,d);
		c.rgb+=vec3(1.8,.47,.06)*(1.-smoothstep(.0,.114,d));
	}
	COLOR=c*tint;
}
