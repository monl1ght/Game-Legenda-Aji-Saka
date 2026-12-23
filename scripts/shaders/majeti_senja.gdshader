shader_type canvas_item;
render_mode unshaded;

// Registration is in the same 500 x 282 guide for all cels. Camera transforms are external.
uniform sampler2D lips : source_color, filter_linear, repeat_disable;
uniform sampler2D lashes : source_color, filter_linear, repeat_disable;
uniform int shot = 0;
uniform float clock;
uniform vec2 voice;
uniform vec2 shut;
uniform vec2 breath;
uniform float rise;
uniform float light;
uniform float afterglow;
varying vec4 tint;

void vertex(){ tint = COLOR; }

float oval(vec2 p, vec2 c, vec2 size, float angle) {
	vec2 d = p-c;
	vec2 v = vec2(cos(angle),sin(angle));
	return 1.0-smoothstep(.68,1.0,length(vec2(dot(d,v),dot(d,vec2(-v.y,v.x)))/size));
}
float h(vec2 p){
	vec3 p3 = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float clouds(vec2 p){
	vec2 f = fract(p);
	p = floor(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(h(p),h(p+vec2(1,0)),f.x),mix(h(p+vec2(0,1)),h(p+1.0),f.x),f.y);
}
// Both ink drawings are registered to the corners of the mouth. Only the
// talking character's lips are exposed, so the jaw and the other face stay still.
vec3 say(vec3 base, vec2 p, vec2 c, vec2 r, float a, float level){
	float m = oval(p,c,r,a);
	if (m*level < .001) return base;
	vec2 v = vec2(cos(a),sin(a));
	vec2 n = vec2(-v.y,v.x);
	vec2 d = p-c;
	float open = smoothstep(.02,.86,level);
	vec2 q = p+n*clamp(dot(d,n),-4.,4.)*(1.-open)*.47;
	vec3 key = texture(lips,q/vec2(500,282)).rgb;
	return mix(base,key,m*smoothstep(.01,.57,level));
}
vec3 lids(vec3 base, vec2 p, float mask, float amount){
	if(mask*amount < .001) return base;
	vec3 cel = texture(lashes,p/vec2(500,282)).rgb;
	return mix(base,cel,mask*smoothstep(.44,.60,amount));
}
void fragment(){
	vec2 size = vec2(500,282);
	vec2 p = UV*size;
	float t = clock;
	float sea = 0.0;
	float sun = 0.5;
	float horizon = 0.;
	float ray = 0.;
	// Only the shoulder on the free side rises. Contact edges never change.
	if(shot==1){
		p.y += breath.x * 1.42 * oval(p,vec2(5,92),vec2(98,150),.17);
	} else if(shot==2){
		p.y += breath.y * 1.45 * oval(p,vec2(495,75),vec2(103,146),-.18);
	} else if(shot==3){
		p.y += breath.x * 1.3 * oval(p,vec2(44,131),vec2(98,66),-.25);
		p.y += breath.y * 1.3 * oval(p,vec2(476,125),vec2(85,63),-.3);
		sea = oval(p,vec2(250,108),vec2(34,10),0.);
		sun = .5; horizon = 104.;
	} else if(shot==6){
		horizon = 136.; sun = .545;
		float beach = 209.+.126*(240.-p.x)+3.5*sin(p.x*.049);
		float water = smoothstep(135.,141.,p.y)*(1.-smoothstep(beach-7.,beach+3.,p.y));
		// Leave the hull, mooring post, rocks, and the ridge entirely sharp.
		sea = water*smoothstep(0.,18.,p.x-202.+(p.y-172.)*.89)*(1.-smoothstep(458.,500.,p.x));
		sea *= 1.-oval(p,vec2(217,157),vec2(35,17),-.45);
		p.y += .91*sin(t*1.9)*oval(p,vec2(154,162),vec2(112,76),0.);
	} else if(shot>=7 && shot<=9){
		horizon = shot==9 ? 188.:137.;
		sun = shot==9?.262:.361;
		sea = smoothstep(horizon,horizon+5.,p.y)*(1.-smoothstep(horizon+34.,horizon+56.,p.y));
		if(shot!=9){
			sea *= smoothstep(139.,167.,p.x)*(1.-smoothstep(392.,416.,p.x));
			sea *= 1.-oval(p,vec2(shot==7?251.:316.,172.),vec2(87,57),0.);
			vec2 knot = shot==7?vec2(286,166):vec2(333,139);
			p.y += .86*sin(t*4.3-p.x*.08)*smoothstep(knot.x,knot.x+25.,p.x)*oval(p,knot,vec2(40,15),.3);
		}
	} else if(shot==11){
		sea = smoothstep(43.,47.,p.y)*(1.-smoothstep(60.,72.,p.y))*oval(p,vec2(258,54),vec2(28,20),0.);
		sun=.517; horizon=43.;
	}
	float glints = 0.;
	if(sea>.001){
		float y = p.y-horizon;
		float ripple = sin(y*.72-t*2.85+sin(p.x*.075+y*.22+t*1.04)*1.7);
		float wave = sin(y*.37+1.35*sin(p.x*.038-t*1.43)-t*1.86);
		float depth = smoothstep(.2,36.,y);
		p.y += sea*depth*(.76*wave+.66*ripple);
		p.x += sea*depth*.53*sin(.53*y+1.7*t);
		float lane = exp(-abs(p.x-sun*500.)*.012);
		glints = sea*(.23+.77*lane)*pow(max(0.,ripple*.55+wave*.45),6.)*clouds(p*vec2(.4,1.3)+t*.9);
	}
	vec3 col = texture(TEXTURE,p/size).rgb;
	if(shot==1){
		col = say(col,p,vec2(253,200),vec2(26,12),.47,voice.x);
		float m = max(oval(p,vec2(276,124),vec2(29,12),.62),oval(p,vec2(319,168),vec2(16,9),.62));
		col = lids(col,p,m,shut.x);
	} else if(shot==2){
		col = say(col,p,vec2(266,183),vec2(24,11),-.44,voice.y);
		float m = max(oval(p,vec2(256,112),vec2(27,12),-.57),oval(p,vec2(208,149),vec2(17,9),-.72));
		col = lids(col,p,m,shut.y);
	} else if(shot==3){
		col = say(col,p,vec2(167,187),vec2(13,7),.5,voice.x);
		col = say(col,p,vec2(353,188),vec2(13,7),-.6,voice.y);
		col = lids(col,p,max(oval(p,vec2(175,151),vec2(16,8),.78),oval(p,vec2(196,168),vec2(9,6),.7)),shut.x);
		col = lids(col,p,max(oval(p,vec2(343,149),vec2(16,8),-.75),oval(p,vec2(322,171),vec2(10,6),-.7)),shut.y);
	} else if(shot==4 || shot==5){
		// Fixed underlay, sampled at original UV only. The exposed stone,
		// resting fingers and distant horizon are independent of the skeleton.
		vec2 pt = UV*vec2(720.,406.);
		bool left = shot==5;
		float x = left ? 720.-pt.x : pt.x;
		float edge = left ? 291.-.068*(x-115.) : 284.+.064*(x-110.);
		float under = smoothstep(edge-4.,edge+4.,pt.y)*(1.-smoothstep(320.,347.,pt.y));
		under *= smoothstep(28.,56.,x)*(1.-smoothstep(left?224.:175.,left?279.:226.,x));
		col = mix(col,texture(lips,UV).rgb,under);
	}
	if(shot==12){
		// A glance passes from one to the other before they burst into laughter.
		float a = oval(p,vec2(207.,99.),vec2(39.,13.),.31);
		float b = oval(p,vec2(289.,85.),vec2(38.,14.),-.31);
		float look = a*(1.-smoothstep(36.16,36.21,t)) + b*(1.-smoothstep(36.24,36.29,t));
		col = mix(col,texture(lashes,UV).rgb,min(look,1.));
		float d = oval(p,vec2(200.,132.),vec2(27.,17.),.423);
		float s = oval(p,vec2(303.,121.),vec2(26.,17.),-.39);
		float closed = d*(1.-smoothstep(.06,.42,voice.y))+s*(1.-smoothstep(.06,.42,voice.x));
		col = mix(col,texture(lips,UV).rgb,closed);
	}
	col += vec3(1.,.81,.55)*glints*.52;
	// Moving canopy cuts the sun across the floor in both time periods.
	if(shot==7 || shot==8 || shot==9 || shot==11 || shot==12){
		vec2 g = p*vec2(.025,.049)+vec2(sin(t*.93)*.33+t*.105,sin(t*.8+p.x*.04)*.32);
		float patches = smoothstep(.22,.79,clouds(g)+.32*clouds(g*2.14+sin(t)*.25));
		float shafts = (p.x-p.y*.45)*.028+sin(t*.85)*.27;
		ray = (.42+.38*cos(shafts)+.2*cos(shafts*3.4))*exp(-.004*p.y);
		float mask = shot==11 ? .46*smoothstep(75.,200.,p.y):1.;
		col *= 1.+mask*(patches-.6)*.21;
		col += vec3(.95,.68,.27)*mask*ray*.15;
	}
	// Only light falls across the paving. Diverging shafts follow the opening
	// in the gate, leaving the two figures in the cooler shadow of the banyan.
	if(shot==11){
		float depth = max(p.y-37.,0.);
		float dx = p.x-259.;
		float beam = exp(-abs(dx)/max(3.,depth*.137));
		float shaft = .83+.17*sin(dx/(.016*depth+1.)+t*.72);
		float glow = smoothstep(80.7,83.1,t)*(1.-smoothstep(84.,87.5,t));
		col += vec3(.17,.078,.021)*shaft*beam*glow;
		col *= 1.-vec3(.12,.061,.0)*smoothstep(82.,86.7,t)*(1.-beam);
	}
	if(shot==10){
		float shine = exp(-pow(abs(p.x-340.+p.y*.35-65.*sin(t*1.45))*.065,2.));
		col += vec3(.3,.17,.06)*shine*max(0.,col.r-.32)*smoothstep(117.,165.,p.y);
	}
	// A bead of moisture leaves the painted lower lid. Refract the actual
	// cheek colour, then let the thin wet track lose its specular highlight.
	if((shot==1 && t>47.9) || (shot==2 && t>62.4)){
		bool d = shot==2;
		float start = d ? 62.68 : 48.29;
		float k = smoothstep(start,start+(d?1.55:2.57),t);
		vec2 origin = d ? vec2(270.,106.) : vec2(262.,132.);
		float travel = d ? 42.0 : 34.;
		float f = clamp((p.y-origin.y)/travel,0.,1.);
		float drift = d ? 3.*f+1.4*sin(f*3.14) : -8.*f-1.9*sin(f*3.14);
		vec2 delta = p-origin-vec2(drift,k*travel);
		float bead = length(delta/vec2(1.5,2.24));
		float wet = smoothstep(.0,.21,k)*(1.-smoothstep(.75,1.,k));
		float trail = smoothstep(0.,.13,f)*(1.-smoothstep(.48,1.,k-f))*
			(1.-smoothstep(.05,.78,abs(delta.x)))*step(0.,-delta.y)*wet;
		col += vec3(.21,.17,.12)*trail*.52;
		float a = wet*(1.-smoothstep(.75,1.2,bead));
		col *= 1.0-a*.20;
		col += vec3(.93,.77,.58)*a*(.45*smoothstep(.45,.97,bead)+.85*(1.-smoothstep(.01,.81,length(delta-vec2(.34,.96)))));
	}
	float v = dot(UV-.5,UV-.5);
	col *= 1.-v*v*.53;
	col *= vec3(1.,1.,1.) - vec3(.28,.19,.07)*afterglow;
	col += vec3(1.,.74,.36)*light*(.52+.48*ray);
	COLOR = vec4(col,1.)*tint;
}
