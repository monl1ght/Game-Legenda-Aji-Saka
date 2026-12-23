shader_type canvas_item;
render_mode unshaded;

#include "res://scripts/shaders/majeti_wind.gdshaderinc"
uniform bool coastal_air=false;
// All framing, masks and light sources use plate space, before the camera move.
uniform vec4 framing;
uniform float clock;
uniform int scene;
uniform vec4 viseme;
uniform vec4 painted;
uniform float depth_px;
uniform vec4 bone;
uniform vec2 pivot;
uniform sampler2D lids : source_color, filter_linear, repeat_disable;
uniform sampler2D outline : filter_linear, repeat_disable;
uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform sampler2D anchor : source_color, filter_linear, repeat_disable;
uniform float blink;
uniform bool separated;
uniform vec4 companion;
uniform float second_blink;
uniform vec4 water;
uniform vec4 mouth;
uniform float light;
uniform float shade;
uniform float opacity;
uniform vec2 pen;
uniform float writing;
uniform float awareness;
uniform sampler2D resting : source_color, filter_linear, repeat_disable;
uniform sampler2D acting : source_color, filter_linear, repeat_disable;
uniform sampler2D field : filter_linear, repeat_disable;
uniform sampler2D smile : source_color, filter_linear, repeat_disable;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p) {
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
float mask(vec2 p, vec2 center, vec2 halfsize) {
	return 1.-smoothstep(.65,1.,length((p-center)/halfsize));
}
float bell(float d) { return exp(-d*d); }
float window(float a,float b,float x,float f) {
	return smoothstep(a,a+f,x)*(1.-smoothstep(b-f,b,x));
}

// R holds the antialiased typeface, G the blade's arrival time at each point.
vec3 inscription(vec3 rock,vec2 pos) {
	vec2 cell=round((pos-vec2(272,180))/vec2(184,116));
	vec2 offset=pos-vec2(272,180)-cell*vec2(184,116);
	vec2 coord=(cell*240.+120.+offset/.814)/vec2(1200.,960.);
	float number=cell.y*5.+cell.x;
	float progress=writing-number;
	vec2 data=texture(field,coord).rg;
	float revealed=smoothstep(-.015,.015,progress-data.g)*step(.0001,progress);
	float cut=data.r*revealed;
	float edge=(texture(field,coord+vec2(.00075,.0013)).r-texture(field,coord-vec2(.00075,.0013)).r)*revealed;
	float grain=noise(pos*.48);
	float awake=smoothstep(257.7,259.7,clock)*(1.-smoothstep(264.,270.,clock));
	float sweep=bell((pos.x-172.*(clock-282.))*.012);
	float hot=bell(max(progress-data.g,0.)*2.4)*smoothstep(.0,.06,awareness);
	vec3 gold=mix(vec3(.62,.36,.137),vec3(1.,.846,.47),.36+grain*.58);
	vec3 groove=gold*(.83+.23*sweep)+vec3(.32,.33,.31)*awake;
	vec3 burn=vec3(1.,.58,.16);
	if(number>=5. && number<10.) burn=vec3(.27,.84,1.);
	if(number>=10. && number<15.) burn=vec3(1.,.28,.095);
	vec3 col=mix(rock,groove+burn*hot*.82,cut);
	col+=edge*vec3(.56,.41,.23);
	float d=distance(pos,pen);
	col+=burn*awareness*(.59*exp(-d*.042)+.68*exp(-d*.185));
	col+=vec3(1.,.83,.37)*awake*cut*.44;
	return col;
}

// Source-space deformation is deliberately confined to the inside of the face.
// For the two body performances the upper body is composited separately.
vec2 perform(vec2 p, float t) {
	vec2 q=p;
	if(scene==3) {
		float startle=bell((t-20.72)*3.5)+bell((t-26.39)*5.5);
		float lower=smoothstep(21.33,23.91,t);
		float eyes=mask(p,vec2(852.,409.),vec2(43.,25.))+mask(p,vec2(1069.,360.),vec2(43.,24.));
		q.x+=eyes*(5.*smoothstep(22.02,22.12,t)-3.*smoothstep(22.35,22.45,t));
		q.y-=eyes*(3.*lower-2.*startle);
	}
	if(scene==5) q.y-=mask(p,vec2(867.,357.),vec2(117.,51.))*3.*smoothstep(108.24,110.,t);
	if(scene==23 || scene==24) {
		vec2 eye=scene==23?vec2(1050.,242.):vec2(1005.,342.);
		q.y-=mask(p,eye,vec2(68.,26.))*2.5*smoothstep(56.24,58.,t);
	}
	if(scene==15 || scene==16 || scene==11 || scene==17) {
		vec2 root=scene==15?vec2(225.,588.):(scene==16?vec2(222.,211.):(scene==17?vec2(176.,593.):vec2(128.,644.)));
		float size=scene==16?1.59:(scene==11?.55:1.);
		vec2 pt=(p-root)/size;
		float flame=mask(pt,vec2(0.,-45.),vec2(38.,77.))*smoothstep(0.,68.,-pt.y);
		q.x+=flame*size*(6.5*sin(11.6*t+pt.y*.027)+3.8*sin(7.25*t));
		q.y+=flame*size*(5.*sin(8.1*t)+4.*sin(15.8*t+.1));
	}
	return q;
}

// Use one map for the jaw ink and its outer silhouette. Continue the
// motion through the underside of the chin, tapering only into the neck.
vec2 shout_coord(vec2 p,float f) {
	float bridge=1.-smoothstep(5.74,5.845,clock)+smoothstep(6.515,6.632,clock);
	float release=max(bridge,1.-smoothstep(.48,.98,f));
	float band=smoothstep(617.,784.,p.x)*(1.-smoothstep(873.,917.,p.x));
	float chin=band*window(325.,697.,p.y,82.);
	float cavity=window(737.,886.,p.x,48.)*window(335.,503.,p.y,41.);
	p.x+=cavity*(release*.20+bridge*.29)*(p.x-856.);
	p.y+=chin*release*clamp((p.y-422.)*(.43+.31*bridge),-24.,37.);
	return p;
}

vec3 call_out(vec3 base,vec2 p,float f) {
	float edge=window(615.,932.,p.x,34.)*window(318.,675.,p.y,32.);
	if(edge<=0.) return base;
	return mix(base,texture(lids,shout_coord(p,f)/vec2(1672.,941.)).rgb,edge);
}

// Map the open drawing to its own lip line. The two corners stay attached to
// the resting cel, even for rounded vowels. The lower lip carries the shadow.
vec3 talk(vec3 col, vec2 p, vec4 v) {
	vec2 px=vec2(1672.,941.);
	vec2 d=p-mouth.xy;
	float w=mouth.z;
	float u=d.x/w;
	float y=d.y-mouth.w*d.x;
	if(scene==2) {
		if(blink>.52) return call_out(col,p,v.x);
		if(v.x<.01) return col;
		float jaw=window(681.,922.,p.x,28.)*window(363.,576.,p.y,29.);
		float press=mask(p,vec2(849.,438.),vec2(47.,58.));
		float h=max(.26,1.58*v.x);
		float shift=clamp((p.y-437.)/h,-29.,29.)*(1.-h);
		vec2 sample_point=p+vec2(0.,shift*press);
		return mix(col,texture(acting,sample_point/px).rgb,jaw*smoothstep(.01,.16,v.x));
	}
	if(abs(u)>1.65 || abs(y)>w*2.6) return col;
	float voice=v.x;
	if(scene==23 || scene==24) {
		// These two cels already include the full performance inside the teeth.
		float span=scene==23?12.:9.;
		float half_h=max(1.,span*clamp(.07+1.31*voice,0.,1.));
		float dist=y+(scene==23?1.:-2.)*(1.-u*u);
		float slip=clamp(dist/half_h,-1.,1.)*(span-half_h);
		float edge=(1.-smoothstep(.77,1.19,abs(u)))*(1.-smoothstep(half_h,half_h+span*1.42,abs(dist)));
		return texture(resting,(p+vec2(0.,slip*edge))/px).rgb;
	}
	if(voice<.002) return col;
	float height=depth_px;
	float weight=clamp(voice*1.13,.0,1.);
	float gain=.13+.87*weight;
	float breadth=mix(1.,v.y,.48);
	vec2 center=mouth.xy;
	center+=vec2(0.,height*.29*weight);
	if(scene==28) {
		// Dora's profile is very oblique. Keep his left cheek and jaw on
		// the original cel, including the tiny reflected edge below his lip.
		float x=p.x-1011.;
		float y0=468.-.298*x+weight*12.;
		float size=.22+.84*weight;
		float rel=p.y-y0;
		float sy=rel+clamp(rel/size,-21.,21.)*(1.-size);
		vec2 dest=vec2(1011.+x*(1.+.24*v.w),486.-.28*x+sy);
		float zone=window(936.,1089.,p.x,14.)*window(-35.,49.,rel,16.);
		zone*=smoothstep(925.,948.,p.x-.43*(p.y-484.));
		dest.x=max(952.+max(0.,dest.y-493.)*.51,dest.x);
		return mix(col,texture(acting,dest/px).rgb,zone*smoothstep(.01,.15,voice));
	}
	float x=(p.x-center.x)/(w*breadth);
	float dist=p.y-center.y-(p.x-center.x)*mouth.w;
	// Vowel width attenuates towards the cheeks. The aperture samples actual
	// ink, teeth, tongue and skin from the alternate drawing, never a fill.
	float width_falloff=1.-smoothstep(1.03,1.34,abs(x));
	float dy=dist/max(.09,gain);
	float limit=height*1.05;
	float rise=clamp(dy,-limit,limit);
	float lip_y=dist+rise*(1.-gain);
	float side=painted.z*x;
	vec2 src=painted.xy+vec2(side,painted.w*side+lip_y);
	float edge=width_falloff*(1.-smoothstep(height*.83+1.5,height*1.29+3.,abs(lip_y)));

	if(scene==25) edge*=1.-smoothstep(680.,685.,src.x+(src.y-432.)*.97);
	if(scene==4) edge*=1.-smoothstep(686.,694.,p.x+(p.y-432.)*.97);
	if(scene==5) edge*=1.-smoothstep(957.,965.,p.x+.92*(p.y-638.));
	if(scene==32) edge*=smoothstep(1043.,1049.,p.x);
	// The original cel remains visible beyond the corner and throughout silence.
	vec3 cel=texture(acting,src/px).rgb;
	return mix(col,cel,edge*smoothstep(.0,.135,voice));
}

float eyelids(vec2 p) {
	if(scene==2) return max(mask(p,vec2(791,289),vec2(104,60)),mask(p,vec2(891,316),vec2(30,47)));
	if(scene==4) return max(mask(p,vec2(661.,324.),vec2(65.,39.)),mask(p,vec2(742.,343.),vec2(31.,25.)));
	if(scene==28) return max(mask(p,vec2(1026.,301.),vec2(94.,39.)),mask(p,vec2(894.,360.),vec2(47.,37.)));
	if(scene==5) return max(mask(p,vec2(866,340),vec2(191,109)),mask(p,vec2(1112,399),vec2(103,82)));
	if(scene==29) return max(mask(p,vec2(947,339),vec2(56,33)),mask(p,vec2(1076,305),vec2(61,32)));
	if(scene==22) {
		if(p.x<836.) return max(mask(p,vec2(484,284),vec2(35,20)),mask(p,vec2(544,307),vec2(24,19)));
		return max(mask(p,vec2(1262,302),vec2(37,21)),mask(p,vec2(1205,332),vec2(25,18)));
	}
	if(scene==32) return mask(p,vec2(1103.,274.),vec2(43.,20.));
	return 0.;
}

// Inverse of the head rotation, with falloff over the collar and upper arm.
// The matte is evaluated in the original drawing's coordinate space.
vec2 joint(vec2 p) {
	vec2 d=p-pivot-bone.xy;
	float a=-bone.z;
	vec2 local=vec2(d.x*cos(a)-d.y*sin(a),d.x*sin(a)+d.y*cos(a))+pivot;
	if(scene==25) {
		// One profile through the whole bow. The skull, ear and chin use the
		// same rigid transform. Falloff is confined to the collar and sleeve.
		float neck=smoothstep(202.,565.,local.x)*(1.-smoothstep(605.,740.,local.y));
		float support=1.-smoothstep(354.,690.,p.y);
		vec2 back=p-vec2(.48*bone.x*smoothstep(0.,290.,p.x),bone.w)*support;
		vec2 ink=mix(back,local,neck);
		float ribbon=(1.-smoothstep(28.,577.,ink.x))*window(130.,400.,ink.y+.32*ink.x-111.,82.);
		ink.y+=ribbon*(6.*sin(3.76*clock+ink.x*.015)+2.4*sin(6.48*clock+ink.x*.02));
		return ink;
	}
	float w=smoothstep(-20.,450.,p.x)*(1.-smoothstep(425.+bone.y*.75,698.,p.y));
	vec2 q=mix(p,local,w);
	float shoulder=(1.-smoothstep(320.,586.,p.x))*window(123.,621.,p.y,168.);
	q.y-=bone.w*shoulder;
	float edge=max(0.,p.y-q.y);
	q.y+=edge*(1.-smoothstep(0.,max(185.,edge*1.75),p.y));
	float silk=(1.-smoothstep(0.,390.,q.x))*window(107.,341.,q.y,70.);
	q.y+=silk*(5.*sin(3.76*clock+q.x*.015)+2.*sin(6.48*clock+q.x*.02));
	return q;
}

// Register existing eye and phoneme ink in the bowed profile's local axes.
// The cheek, jaw contour, brow and tear stay on the same drawing throughout.
vec3 farewell(vec3 col,vec2 p) {
	vec2 eye=p-vec2(788.,495.);
	vec2 e=vec2(.799*eye.x+.601*eye.y,-.601*eye.x+.799*eye.y);
	float open_eye=1.-smoothstep(.12,.88,blink);
	float lid=mask(e,vec2(0.),vec2(34.,16.));
	if(lid*open_eye>.001) {
		vec2 source=vec2(660.,325.)+e*vec2(1.46,1.07);
		vec3 ink=texture(anchor,source/vec2(1672.,941.)).rgb;
		col=mix(col,ink,lid*open_eye);
	}
	vec2 lip=p-vec2(720.,569.);
	vec2 axes=vec2(.94*lip.x+.342*lip.y,-.342*lip.x+.94*lip.y);
	return talk(col,mouth.xy+axes*vec2(1.55,1.38),viseme);
}

// Rigid head transform, linked collar and shoulder. A second performance
// to the right of the empty seat has its own rotation, phase and eyelids.
vec2 actor_coord(vec2 world) {
	bool right=scene==22 && world.x>836.;
	vec4 b=right?companion:bone;
	vec2 ear=right?vec2(1350.,324.):pivot;
	vec2 d=world-ear-b.xy;
	float s=sin(-b.z);
	float c=cos(-b.z);
	vec2 head=ear+vec2(c*d.x-s*d.y,s*d.x+c*d.y);
	vec2 body=world;
	float weight=1.;
	float y=world.y;
	float x=world.x;
	float edge=1.-smoothstep(630.,937.,y);
	float top=1.;
	vec2 chest=vec2(.26*b.x,b.w);
	float t=clock;
	if(scene==2) {
		// His palm stays cupped at his cheek as his elbow follows the call.
		float palm=smoothstep(830.,963.,x);
		weight=1.-smoothstep(519.+palm*81.,768.+palm*112.,y);
		float fabric=(1.-smoothstep(8.,458.,head.x))*window(184.,605.,head.y,60.);
		head.y+=fabric*(19.*sin(4.52*t+.014*head.x)+7.*sin(7.01*t+head.x*.02));
		top=smoothstep(0.,115.,y);
	} else if(scene==3) {
		weight=1.-smoothstep(650.,924.,y);
		top=smoothstep(0.,121.,y);
		head.y+=smoothstep(1435.,1672.,head.x)*sin(4.3*t-.015*head.x)*10.;
	} else if(scene==5) {
		weight=1.-smoothstep(475.+.53*clamp(x-280.,0.,540.),750.+.31*clamp(x-280.,0.,540.),y);
		float fabric=(1.-smoothstep(0.,259.,head.x))*window(202.,657.,head.y,60.);
		head.y+=fabric*(12.*sin(t*3.32+.017*head.x)+5.*sin(t*6.02+.02*head.x));
		top=smoothstep(0.,150.,y);
	} else if(scene==26) {
		// Lock the knuckles against the nose. The shoulder absorbs the sob first.
		weight=1.-smoothstep(413.+221.*smoothstep(280.,700.,x),875.,y);
		head.y+=13.*(1.-smoothstep(0.,447.,head.x))*sin(3.84*t+.015*head.x);
		head.y+=5.*mask(head,vec2(833.,667.),vec2(123.,128.))*sin(t*3.5);
		top=smoothstep(0.,158.,y);
	} else if(scene==23 || scene==24) {
		float support=smoothstep(602.,930.,x)*(1.-smoothstep(1335.,1520.,x));
		weight=(1.-smoothstep(scene==23?285.:375.,scene==23?482.:573.,y))*support;
		edge=(1.-smoothstep(356.,605.,y))*support;
		if(scene==24) {
			float arm=smoothstep(495.,932.,x);
			edge=max(edge,arm*(1.-smoothstep(341.,442.,y))*.65);
		}
		float fabric=smoothstep(1160.,1380.,head.x)*(1.-smoothstep(160.,236.,head.y));
		head.y+=sin(t*4.31-.025*head.x)*8.*fabric;
		top=smoothstep(0.,69.,y);
	} else if(scene==28) {
		weight=1.-smoothstep(576.,824.,y);
		top=smoothstep(0.,139.,y);
		float fabric=smoothstep(1419.,1651.,head.x)*smoothstep(244.,362.,head.y)*(1.-smoothstep(615.,717.,head.y));
		if(coastal_air){
			float split=smoothstep(446.,528.,head.y);
			head+=bend((head.x-1405.)/256.,mix(silk_a,silk_b,split),256.,.132)*smoothstep(235.,334.,head.y)*(1.-smoothstep(604.,723.,head.y));
			head.x+=wind_hair.w*7.*mask(head,vec2(1161.,114.),vec2(253.,119.));
		} else {
			head.y+=fabric*(18.*sin(4.32*t-head.x*.014)+5.*sin(7.8*t-head.x*.021));
		}
	} else if(scene==29) {
		float down=smoothstep(86.47,87.68,t);
		weight=1.-smoothstep(413.+86.*down,668.+68.*down,y);
		weight*=1.-smoothstep(1257.,1424.,x)*smoothstep(320.,481.,y);
		float fabric=smoothstep(1236.,1569.,head.x)*window(184.,507.,head.y,88.);
		head.y+=fabric*(12.*sin(4.16*t-.013*head.x)+5.*sin(6.08*t-.021*head.x));
		chest.x-=12.*down;
	} else if(scene==22) {
		weight=1.-smoothstep(373.,568.,y);
		edge=1.-smoothstep(553.,755.,y);
		if(right) {
			head.y+=sin(4.11*t-head.x*.02)*10.*smoothstep(1370.,1486.,head.x);
		} else {
			float hair=(1.-smoothstep(118.,411.,head.x))*window(230.,706.,head.y,111.);
			head.y+=hair*(11.*sin(3.92*t+.017*head.x)+5.*sin(5.16*t+.023*head.x));
			weight=max(weight,hair*.87);
		}
	}
	body-=chest*edge;
	vec2 q=mix(body,head,weight);
	// Ease out the movement only where the original drawing meets the canvas.
	q.y=mix(y,q.y,top);
	q.x=mix(x,q.x,window(-.5,1672.5,x,110.));
	return q;
}

// Follow the lower jaw through the chin while keeping the eyes independent.
// Only ink inside the articulated matte is ever used for the foreground.
vec2 expression(vec2 p) {
	vec2 q=p;
	if(mouth.z>.0 && scene!=2) {
		vec2 a=p-mouth.xy;
		float w=mouth.z;
		float gain=(scene==23 || scene==24)? .10:.158;
		float jaw=(1.-smoothstep(w*1.4,w*2.7,abs(a.x)))*window(-.34*w,3.55*w,a.y,.88*w);
		q.y-=jaw*gain*w*viseme.x;
		q.x+=jaw*mouth.w*w*.06*viseme.w;
	}
	float t=clock;
	if(scene==3) {
		float worried=smoothstep(20.73,21.54,t)+.57*smoothstep(22.31,23.1,t);
		q.y+=worried*4.*mask(p,vec2(921.,328.),vec2(127.,41.));
	} else if(scene==5) {
		q.y+=5.*smoothstep(106.52,109.99,t)*mask(p,vec2(1016.,317.),vec2(139.,41.));
	} else if(scene==28) {
		q.y-=4.*smoothstep(77.09,78.17,t)*mask(p,vec2(992.,273.),vec2(86.,24.));
	} else if(scene==29) {
		q.y-=2.6*smoothstep(85.79,86.5,t)*mask(p,vec2(994.,297.),vec2(57.,38.));
	}
	return q;
}

vec3 composite_actor(vec3 foreground,vec2 local,vec2 coord,vec2 size) {
	float alpha=texture(outline,local/size).a;
	if(scene==2 && blink>.52) {
		alpha=texture(anchor,shout_coord(local,viseme.x)/size).a;
	} else if(scene==2) {
		float chin=window(745.,888.,local.x,32.)*window(490.,582.,local.y,26.);
		alpha=texture(outline,(local-vec2(0.,9.*chin*smoothstep(.01,.16,viseme.x)))/size).a;
	}
	// The horizon and every stone are sampled in camera space. Only open
	// water and distant reflection bands receive the independent swell.
	float sea=window(water.x,water.y,coord.x,.026)*window(water.z,water.w,coord.y,.014);
	if(scene==22) sea*=window(.379,.65,coord.x,.046);
	float ripple=sin(coord.y*162.+3.*sin(coord.x*13.-clock*.91)-clock*2.1);
	vec2 sea_coord=coord+vec2(0.,sea*(.0018*ripple+.0011*sin(coord.y*351.+4.*clock+coord.x*15.)));
	vec3 land=texture(plate,sea_coord).rgb;
	land+=vec3(.085,.074,.048)*sea*pow(.5+.5*ripple,7.);
	return mix(land,foreground,alpha);
}


#include "res://scripts/shaders/hanacaraka_laku.gdshaderinc"

#include "res://scripts/shaders/hanacaraka_laut.gdshaderinc"

void fragment() {
	vec2 uv=framing.xy+UV*framing.zw;
	float t=clock;
	vec2 px=vec2(1672.,941.);
	vec2 world=uv*px;
	bool bend=scene==4 || scene==25;
	vec3 col;
	if(staged) {
		col=silent_scene(world);
	} else if(scene==6) {
		col=crossing(world,t);
	} else {
	vec2 actor=world;
	if(separated) actor=actor_coord(world);
	vec2 p=perform(actor,t);
	if(bend) p=joint(world);
	if(scene==25) {
		float jaw=mask(p,vec2(706.,585.),vec2(54.,34.));
		p-=vec2(-1.,2.4)*jaw*viseme.x;
	} else if(mouth.z>0.) p=expression(p);
	uv=clamp(p/px,vec2(.0002),vec2(.9998));
	float tide=window(water.x,water.y,uv.x,.028)*window(water.z,water.w,uv.y,.012);
	if(separated) tide=0.;
	if(scene==1) {
		tide*=smoothstep(.40,.56,uv.x+(uv.y-.54)*.47);
	}
	if(scene==20 || scene==21) {
		tide*=smoothstep(scene==20?.12:.245,scene==20?.16:.29,abs(uv.x-.50));
		tide*=1.-mask(uv,vec2(.729,.442),vec2(.042,.027));
	}
	if(scene==22) tide*=window(.381,.651,uv.x,.052);
	if(scene==11) tide*=1.-mask(uv,vec2(.779,.638),vec2(.058,.13));
	vec2 sample_uv=uv;
	float glimmer=0.;
	if(tide>.001) {
		float depth=max(.0,uv.y-water.z);
		float swell=sin(126.*depth+3.3*sin(uv.x*8.+t*.54)-t*1.76);
		float grain=noise(uv*vec2(71.,266.)+vec2(-t*.86,t*1.68));
		sample_uv.y+=tide*(swell*.0015+(grain-.5)*.0033);
		glimmer=tide*pow(max(0.,swell*.34+grain*.91-.14),5.);
	}
	// Near ripples advance faster and catch separate bands of moonlight.
	// The coast and the horizon stay in the sky plate.
	float foam=0.;
	if((scene==38 || scene==13) && tide>.001) {
		float row=max(0.,(uv.y-water.z)/(1.-water.z));
		float z=log(1.+4.2*row);
		float a=uv.x*14.+t*.75;
		float wind=noise(vec2(uv.x*33.+2.*sin(9.*z-t),z*56.-3.2*t));
		float train=sin(z*37.-t*3.4+1.3*sin(a*.67+z*5.)+wind*2.5);
		float side=cos(z*76.-5.1*t+uv.x*19.+wind*3.);
		float swell=.64*train+.36*side;
		float k=tide*smoothstep(.01,.29,row);
		sample_uv+=k*vec2(.004*side,.0065*swell+.007*(wind-.5))*(.45+row);
		sample_uv.y=clamp(sample_uv.y,water.z,.999);
		float highlight=pow(max(0.,.62*train+.24*side+.56*wind),5.);
		foam=k*highlight*(.29+.17*cos(a+z*4.));
		glimmer*=.43;
	}
	col=texture(TEXTURE,sample_uv).rgb;
	// A small limit on local contrast keeps the ink clear at fractional scale.
	vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.);
	vec2 dy=vec2(0.,TEXTURE_PIXEL_SIZE.y);
	vec3 around=.25*(texture(TEXTURE,sample_uv+dx).rgb+texture(TEXTURE,sample_uv-dx).rgb+texture(TEXTURE,sample_uv+dy).rgb+texture(TEXTURE,sample_uv-dy).rgb);
	col+=clamp((col-around)*.28,vec3(-.033),vec3(.033));
	col+=vec3(.34,.28,.16)*glimmer*(.14+col.r)+vec3(.31,.74,1.)*foam;
	float lid=(scene==22 && p.x>836.)?second_blink:blink;
	if(lid>.0) {
		float closed=eyelids(p)*smoothstep(.14,.85,lid);
		if(closed>.001) col=mix(col,texture(lids,p/px).rgb,closed);
	}
	if(scene==25) col=farewell(col,p);
	else if(mouth.z>0.) col=talk(col,p,viseme);
	if(bend) {
		vec2 coord=world/px;
		float m=texture(outline,p/px).a;
		// Anti-aliased rim sampled independently from the clean background.
		m=.6*m+.1*(texture(outline,p/px+dx).a+texture(outline,p/px-dx).a+
			texture(outline,p/px+dy).a+texture(outline,p/px-dy).a);
		vec3 base=texture(plate,coord).rgb;
		col=mix(base,col,m);
		// Keep the hand on Dora in world space.
		float floor_lock=smoothstep(645.,710.,world.y);
		floor_lock=max(floor_lock,smoothstep(981.,1049.,world.x)*smoothstep(516.,590.,world.y));
		vec3 planted=scene==25?texture(resting,coord).rgb:texture(anchor,coord).rgb;
		col=mix(col,planted,floor_lock);
	}
	if(scene==5) {
		float progress=smoothstep(105.65,108.17,t);
		float u=clamp((p.y-357.)/127.,0.,1.);
		float x=p.x-vec2(894.-57.*u+6.*sin(3.9*u),0.).x;
		float bead=length(vec2(x*.77,p.y-357.-127.*progress));
		float track=bell(x*.64)*window(357.,359.+127.*progress,p.y,2.);
		col+=vec3(1.,.86,.7)*(.72*bell(bead*.24)+.27*track)*window(105.54,108.39,t,.27);
	}
	if(scene==26) {
		// Light running down the painted track to the back of his fist.
		float slide=smoothstep(111.13,113.94,t);
		vec2 tear=mix(vec2(764.,444.),vec2(687.,594.),slide);
		float glint=bell(length((p-tear)*vec2(.41,.21)));
		col+=vec3(1.,.81,.52)*glint*.64*window(110.92,114.26,t,.36);
	}
	if(scene==12) {
		col=inscription(col,uv*vec2(1280.,720.));
		// The drop hits Nga. The two friends appear briefly in its reflection.
		float age=t-257.72;
		vec2 delta=(uv*vec2(1280.,720.)-vec2(1007.,532.))*vec2(1.,1.28);
		float r=length(delta);
		if(age>0. && age<6.) {
			float wave=bell((r-140.*age)/5.)+.55*bell((r-104.*age)/3.);
			col+=vec3(1.,.84,.52)*wave*exp(-age*1.42);
			float lens=1.-smoothstep(.76,1.,r/(6.+smoothstep(0.,1.4,age)*118.));
			vec3 face=texture(smile,delta/vec2(350.,204.)+vec2(.48,.4)).rgb;
			col=mix(col,face,lens*window(.02,4.4,age,.95)*.82);
		}
	}
	if(scene==13) {
		float flow=.5+.5*sin(uv.y*22.+t*2.2+abs(uv.x-.5)*-18.);
		float lit=smoothstep(.28,.86,col.r)*max(col.r-col.b,.0);
		col+=lit*(.14+.78*flow)*vec3(.64,.64,.24);
		float wave=length((uv-vec2(.5,.74))*vec2(1.15,.84));
		float growth=smoothstep(231.45,237.5,t);
		col=mix(texture(acting,uv).rgb,col,1.-smoothstep(-.22,.10,wave-growth*1.26));
	}
	if(scene==14) {
		float streak=pow(.5+.5*sin(uv.x*19.-uv.y*6.-t*5.7),4.);
		col+=streak*.4*col*vec3(.94,.88,.72);
		// Two comets shed their tails. The last sparks fall into the same sea
		// that will become the illuminated roots, without another battle.
		float tail=uv.x-.14*(1.-uv.y)+noise(uv*vec2(28.,73.))*.134;
		float release=smoothstep(230.36,232.1,t)*1.52-.23;
		float glow=bell((tail-release)*22.);
		col=mix(texture(acting,uv).rgb,col,smoothstep(release-.085,release+.08,tail));
		col+=mix(vec3(1.,.50,.12),vec3(.21,.8,1.),smoothstep(.29,.60,uv.y))*glow*.48;

	}
	if(scene==15 || scene==16 || scene==11 || scene==17) {
		vec2 fire=scene==15?vec2(.135,.571):(scene==16?vec2(.133,.142):(scene==17?vec2(.104,.592):vec2(.075,.677)));
		float flicker=.80+.11*sin(t*9.1)+.08*sin(t*16.76);
		col+=vec3(1.,.41,.094)*flicker*exp(-length((uv-fire)*vec2(1.8,1.))*12.)*.48;
	}
	if(scene==18) {
		float radiant=exp(-length((uv-vec2(.662,.846))*vec2(1.8,1.))*56.);
		float loss=smoothstep(257.27,257.405,t);
		float bead=mask(p,vec2(1106.,781.),vec2(38.,50.))*smoothstep(743.,753.,p.y);
		col=mix(col,texture(TEXTURE,uv+vec2(.045,0.)).rgb,loss*bead);
		col+=vec3(1.,.73,.34)*radiant*(.58+.4*sin(t*4.));
	}
	if(separated) col=composite_actor(col,p,world/px,px);
	}
	if(scene==19 || scene==20 || scene==21 || scene==40 || scene==7) {
		vec2 b=vec2(uv.x*11.-uv.y*4.1,uv.y*14.)+vec2(sin(t*.44)*.7,sin(t*.83)*.19);
		float filtered=noise(b)+.3*noise(b*2.4);
		col*=1.+(filtered-.63)*.165;
		float ray=sin((uv.x+uv.y*.31)*41.+t*.61)*.5+.5;
		col+=vec3(1.,.821,.42)*ray*ray*.062*exp(-uv.y*3.);
	}
	if(scene==20 && t<286.) {
		float east=smoothstep(276.96,282.34,t)*exp(-length((uv-vec2(.58,.49))*vec2(1.14,2.8))*3.4);
		col*=mix(vec3(.51,.52,.79),vec3(.88,.76,.85),smoothstep(277.,282.95,t));
		col+=vec3(.31,.11,.025)*east;
	}
	float rim=dot(UV-.5,UV-.5);
	col*=1.-.71*rim*rim;
	col*=1.-vec3(.44,.37,.20)*shade;
	col+=vec3(1.,.74,.43)*light*(.6+col*.6);
	float coverage=opacity;
	// Short, feathered light wipe. The boat clears before the eye line resolves.
	if(scene==2 && opacity<1.) {
		float seam=opacity*1.43-.21-UV.x*.83-(1.-UV.y)*.17;
		coverage=smoothstep(-.21,.21,seam);
		col+=vec3(.41,.235,.086)*bell((seam-.06)*6.9);
	}
	COLOR=vec4(col,coverage);
}

