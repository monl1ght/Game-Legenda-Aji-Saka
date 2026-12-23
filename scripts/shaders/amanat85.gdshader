shader_type canvas_item;
render_mode unshaded;
// Coordinates are in the unscaled drawing, independent of the camera and viewport.
uniform int shot;
uniform bool lock_set=false;
uniform float clock_s;
uniform float jaw;
uniform vec3 diction; // horizontal span, incisor exposure, rounding
uniform float blink;
uniform float glance;
uniform vec4 lip; // center, half-width, y slope
uniform vec2 arc; // curvature of ink line and maximum jaw travel
varying vec4 tint;
void vertex(){ tint = COLOR; }

float zone(vec2 p, vec2 center, vec2 radii) {
	return 1.0-smoothstep(0.15,1.0,length((p-center)/radii));
}
float band(float y,float low,float high,float feather){
	return smoothstep(low-feather,low+feather,y)*(1.0-smoothstep(high-feather,high+feather,y));
}
float spline(vec4 a, float u) {
	float v = 1.0-u;
	return dot(a,vec4(v*v*v,3.0*v*v*u,3.0*v*u*u,u*u*u));
}
// Trace the painted lash and lower lid independently of the brow.
vec3 lid(vec3 c,vec2 p,vec2 span,vec4 upper,vec4 lower,vec3 skin, float k) {
	float u = (p.x-span.x)/(span.y-span.x);
	if (u<0. || u>1.) { return c; }
	float a = spline(upper,u);
	float b = max(a,spline(lower,u));
	float edge = mix(a,b,k);
	float cover = band(p.y,a-3.0,edge+1.0,2.)*smoothstep(0.,.17,k);
	float fade = band(u,.035,.965,.04);
	float lash = 1.-smoothstep(1.3,3.1,abs(p.y-edge));
	vec3 shade = skin * (0.83+0.17*smoothstep(a-3.,edge+0.1,p.y));
	return mix(c,mix(shade,vec3(.098,.032,.025),lash),fade*cover);
}
// Small, timed head changes pivot at the base of the neck. Eyes, mouth and
// expression are all sampled in the same face coordinates after this step.
vec2 turn(vec2 p, vec2 pivot, float radians, vec2 center, vec2 radius) {
	vec2 q = p - pivot;
	return p + vec2(-q.y,q.x) * radians * zone(p,center,radius);
}
#include "res://scripts/shaders/majeti_wind.gdshaderinc"
#include "res://scripts/shaders/amanat_layar.gdshaderinc"

vec2 staging_aji(vec2 p,float t,float nod){
	p=turn(p,vec2(756.,704.),.054*nod-.01*sin(t*2.6),vec2(772.,398.),vec2(527.,546.));
	p.y+=5.*sin(2.3*t)*zone(p,vec2(805.,648.),vec2(532.,596.));
	float cloth=band(p.y,228.,716.,76.);
	p+=vec2(-1.,1.)*bend((503.-p.x)/493.,mix(silk_a,silk_b,smoothstep(402.,526.,p.y)),493.,.12)*cloth;
	p.x+=zone(p,vec2(645.,127.),vec2(489.,185.))*mix(wind_hair.y,wind_hair.w,smoothstep(350.,940.,p.x))*9.;
	return p;
}
// Follow the asymmetry of the original ink line all the way to the
// profile rim. The far corner must not slide through the cheek on U vowels.
float contour(float u){
	float c=arc.x*u*u;
	if(shot==17) c+=4.7*(u*u*u-u);
	
	if(shot==20) c+=2.1*smoothstep(.19,.81,abs(u));
	return c;
}
// Dusk is a single painted plate. Recover the warm cloth and dark hair from
// the violet sky in source space. The revealed sky stays in world space.
float dusk_matte(vec3 rgb){
	float shade=1.-smoothstep(.29,.391,rgb.b);
	float warm=smoothstep(.045,.174,rgb.r-rgb.b);
	return max(shade,warm);
}
vec2 dusk_drift(vec2 q,float t){
	float ties=band(q.x,106.,332.,6.)*band(q.y,193.,329.,7.);
	float hair=band(q.x,281.,451.,6.)*band(q.y,79.,198.,7.);
	if(ties+hair<.001) return vec2(0.);
	float front=smoothstep(217.,254.,q.y+.32*(q.x-175.));
	vec2 drift=vec2(-1.,1.)*bend((334.-q.x)/222.,mix(silk_a,silk_b,front),222.,.126)*ties;
	float lock=hair*(1.-smoothstep(107.,186.,q.y));
	drift+=lock*vec2(7.8*mix(wind_hair.z,wind_hair.w,smoothstep(320.,400.,q.x)),4.5*wind_hair.y);
	return drift;
}

void fragment() {
	vec2 p = UV/TEXTURE_PIXEL_SIZE;
	float t = clock_s;
	float water = 0.0;
	float fire = 0.0;
	float wind = sin(t*3.3 + p.x*0.012) + 0.45*sin(t*4.9-p.x*0.021);
	vec2 world=p;
	if(shot == 2){
		float incline = .032*glance + .015*band(t,24.63,25.81,.35)-.018*smoothstep(26.12,27.62,t);
		p = turn(p,vec2(454,598),-incline,vec2(460,328),vec2(521,552));
		p.y += (4.2*sin(2.3*t)-3.8*smoothstep(20.2,21.2,t))*zone(p,vec2(424,480),vec2(578,836));
		p+=vec2(-1.,1.)*bend((325.-p.x)/318.,mix(silk_a,silk_b,smoothstep(417.,495.,p.y)),318.,.099)*band(p.y,350.,592.,58.);
		p.y-=jaw*5.*zone(p,vec2(595.,559.),vec2(118.,87.));
	} else if(shot == 3){
		float nod=band(t,34.1,34.67,.32)-.44*smoothstep(35.55,36.39,t);
		p=turn(p,vec2(550.,463.),-.039*nod,vec2(575.,277.),vec2(428.,396.));
		p.y+=(3.6*sin(t*2.6)-jaw*3.)*zone(p,vec2(590.,403.),vec2(350.,472.));
		p+=vec2(-1.,1.)*bend((395.-p.x)/345.,mix(silk_a,silk_b,smoothstep(326.,419.,p.y)),345.,.105)*band(p.y,216.,512.,65.);
		p.x+=9.*wind_hair.w*zone(p,vec2(196.,717.),vec2(221.,300.));
	} else if(shot == 5){
		if(!lock_set) p.y += 8.0*wind*zone(p,vec2(1165,272),vec2(214,142));
		// The distant sail recedes inside the reflection, below a locked horizon.
		float trip = smoothstep(43.66,49.36,t);
		vec2 boat = vec2(374.0-13.0*trip,620.0-1.6*trip+0.65*sin(t*3.4));
		float sail = band(p.x,boat.x-16.,boat.x+23.,17.)*band(p.y,614.,628.,4.);
		p = mix(p,vec2(374.,620.)+(p-boat)*(1.+trip*0.32),sail);
		water = band(p.y,638.,755.,20.)*(1.-smoothstep(756.,990.,p.x));
	} else if(shot == 6){
		fire = zone(vec2(abs(p.x-837.),p.y), vec2(696,146),vec2(101,160));
		p.x += fire*(sin(p.y*0.062+9.3*t)*7.+sin(p.y*.119+14.*t)*3.);
		p.y += fire*(sin(13.*t)*11.+sin(t*21.)*6.);
		float surge = smoothstep(68.27,70.1,t)-smoothstep(71.1,72.85,t);
		float laugh = jaw*7.+4.*sin(t*4.)+5.*surge;
		float mantle = zone(vec2(abs(p.x-844.),p.y),vec2(712.,516.),vec2(397.,148.));
		if(!lock_set) p.y+=mantle*(8.+8.*surge)*sin(4.8*t-abs(p.x-844.)*.017);
		p.y += laugh*zone(p,vec2(854,250),vec2(370,417));
		vec2 q = p-vec2(851,282);
		p.y += q.y * (.42-.50*jaw)*zone(q,vec2(0),vec2(84,68));
		p.y -= jaw*3.8 * zone(p,vec2(847,354),vec2(119,90));
	} else if(shot == 7){
		p = turn(p,vec2(1274,520),-.027*band(t,73.83,75.13,.44),vec2(1326,263),vec2(417,524));
		float silk = zone(p,vec2(589,264),vec2(302,163));
		p+=vec2(-1.,1.)*bend((903.-p.x)/496.,mix(silk_a,silk_b,smoothstep(201.,294.,p.y)),496.,.099)*silk;
	} else if(shot == 8){
		p+=bend((p.x-779.)/226.,mix(silk_a,silk_b,smoothstep(438.,512.,p.y)),226.,.136)*zone(p,vec2(945,456),vec2(220,197));
		p.x+=wind_hair.w*5.*zone(p,vec2(571.,132.),vec2(186.,98.));
	} else if(shot == 9){
		if(!lock_set) p.y += 7.0*wind*zone(p,vec2(210,451),vec2(538,361));
	}
	if(shot == 10){
		if(!lock_set) p = turn(p,vec2(1099.,846.),.026*glance,vec2(897,442),vec2(872,850));
		p.y -= 3.2*glance*(zone(p,vec2(792,444),vec2(56,18))+zone(p,vec2(602,486),vec2(37,15)));
		if(!lock_set) p.y += 8.0*wind*zone(p,vec2(1667,342),vec2(258,266));
	} else if(shot == 11){
		p.x += 3.2*wind*zone(p,vec2(1014,44),vec2(860,226));
	} else if(shot == 12){
		if(!lock_set) p.y += 5.1*wind*zone(p,vec2(472,606),vec2(60,140));
		p.x += 6.1*wind*zone(p,vec2(102,639),vec2(206,300));
		if(!lock_set) p.y += 2.6*sin(t*2.9)*zone(p,vec2(698,550),vec2(260,641));
		fire = zone(p,vec2(1551,446),vec2(34,239));
	} else if(shot == 13){
		float focus = smoothstep(79.18,79.38,t)-.12*smoothstep(79.40,79.63,t);
		float iris = zone(p,vec2(1037,446),vec2(335,161));
		p += vec2(21.,-4.)*(1.-focus)*iris;
		p.y += 5.0*wind*zone(p,vec2(134,144),vec2(402,220));
	} else if(shot==17){
		// Sembada points his gaze ahead before he calls across the deck.
		float body=1.-smoothstep(1200.,1380.,p.x);
		p.y+=body*(4.*sin(2.56*t)+4.*glance)*smoothstep(0.,132.,p.y);
		p=turn(p,vec2(967.,447.),-.058*glance+.009*sin(t*2.7),vec2(977.,277.),vec2(430.,410.));
		// The heavier hair trails under the light fabric. The knot is stationary.
		float lower=smoothstep(260.,333.,p.y+.14*(p.x-351.));
		vec2 ribbon=bend((639.-p.x)/550.,mix(silk_a,silk_b,lower),550.,.127);
		vec2 mane=bend((732.-p.x)/698.,mix(wind_hair,.62*wind_hair+.38*silk_b,smoothstep(467.,722.,p.y)),698.,.077);
		float falling=smoothstep(376.,452.,p.y+.22*(p.x-263.));
		p+=vec2(-1.,1.)*mix(ribbon,mane,falling)*band(p.y,153.,741.,107.)*(1.-smoothstep(700.,878.,p.y+.39*p.x));
		p.x+=wind_hair.z*7.*zone(p,vec2(800.,55.),vec2(211.,128.));
	} else if(shot==18){
		p=staging_aji(p,t,glance);
	} else if(shot==19){
		p=turn(p,vec2(928.,502.),-.054*glance+.009*sin(t*2.),vec2(875.,280.),vec2(455.,398.));
		p.y+=4.*sin(2.8*t)*zone(p,vec2(965.,535.),vec2(496.,463.));
		float lower=smoothstep(329.,399.,p.y-.10*(p.x-1126.));
		p+=bend((p.x-1037.)/296.,mix(silk_a,silk_b,lower),296.,.159)*band(p.y,198.,496.,46.);
		p.x+=mix(wind_hair.w,wind_hair.y,smoothstep(730.,985.,p.x))*10.*zone(p,vec2(851.,81.),vec2(249.,147.));
		p.x+=wind_hair.z*5.*zone(p,vec2(1016.,395.),vec2(59.,90.));
	} else if(shot==20){
		// Only inside the king's face and braziers. The throne stays on register.
		vec2 mirrored=vec2(abs(p.x-836.),p.y);
		fire=zone(mirrored,vec2(813.,353.),vec2(127.,179.));
		p.x+=fire*6.*sin(10.*t+p.y*.055);
		p.y+=fire*9.*sin(17.*t+p.x*.079);
		float laughing=smoothstep(90.87,91.37,t)*(1.-smoothstep(95.31,95.88,t));
		float breath=band(t,93.79,94.28,.26);
		float lift=glance*5.+2.*sin(t*2.6)+laughing*(8.+6.*jaw-14.*breath);
		p.y+=laughing*(3.5*jaw+3.*sin(3.7*t)-4.*breath)*zone(mirrored,vec2(279.,713.),vec2(250.,99.));
		p.y+=lift*zone(p,vec2(836.,342.),vec2(172.,244.));
		p.y+=laughing*(12.+4.*breath)*zone(mirrored,vec2(68.,347.),vec2(51.,62.));
		p.y+=laughing*(p.y-246.)*(.46+.42*breath)*zone(mirrored,vec2(75.,247.),vec2(64.,32.));
		p.y-=glance*4.*zone(mirrored,vec2(75.,244.),vec2(63.,29.));
	} else if(shot >= 14){
		p=staging(p,t);
	}
	float sparkle = 0.;
	if(water>0.) {
		float x = p.x*0.032;
		float y = p.y*0.122;
		float swell = sin(y + 0.7*sin(0.53*x+t) - 2.64*t);
		float wave = sin(y*2.2+sin(x*0.81+1.7*t)-t*4.45);
		p += water * vec2(2.5*swell + 1.5*wave, 1.9*swell + wave*0.84);
		sparkle = pow(max(0.,0.62*wave+0.38*swell),9.)*water;
	}
	// Use the painted corners as anchors. Narrow the whole lip for O/U, keep the
	// natural upper-lip contour and expose the lower lip as the mandible descends.
	float opening = 0.;
	float inside = 0.;
	float u = 0.;
	bool drawn = shot==17 || shot==19 || shot==20;
	if(shot==19 && jaw>.001){
		// Dora in profile. Keep the bright outline and nostril pinned.
		// Trace the closed drawing, then gather the vowel inside the lip.
		float line=spline(vec4(377.,365.,371.,364.),clamp((p.x-694.)/66.,0.,1.));
		u=(p.x-727.+7.*diction.z)/(31.8*(1.-.29*diction.z));
		float a=max(0.,1.-u*u);
		float height=jaw*(18.+4.*diction.z);
		opening=height*pow(a,.77)*(1.-.23*u);
		float upper=-.12*opening;
		inside=p.y-line-upper;
		float chin=height*.42*zone(p,vec2(721.,434.),vec2(108.,106.));
		float lower=mix(upper+opening,chin,smoothstep(0.,38.,max(0.,inside-opening)));
		p.y-=(inside<0.?upper*(1.-smoothstep(0.,24.,-inside)):lower)*smoothstep(686.,696.,p.x);
	} else if(drawn && jaw>.001){
		vec2 q=p-lip.xy;
		float x=clamp(q.x/lip.z,-1.,1.);
		float d=q.y-lip.w*q.x-contour(x);
		float roundness=diction.z;
		// On the three-quarter profile the back corner stays planted,
		// while O/U gather the aperture towards the front.
		float center=shot==17 ? .33*roundness : 0.;
		float span=mix(.99,.66,roundness);
		u=(q.x/lip.z-center)/span;
		float a=max(0.,1.-u*u);
		float height=arc.y*jaw;
		// Let a rounded vowel gather the lip corners, easing into the
		// original cheek outside the mouth and preserving the lit profile.
		if(shot==17 && roundness>.001){
			// The rear corner comes forward for the U in "Tuanku".
			// Pin the front corner and keep the nose and rim out of this mask.
			float falloff=band(q.x,-54.,-5.,22.)*(1.-smoothstep(5.,21.,abs(d)));
			float shift=-.46*lip.z*roundness*falloff;
			p.x+=shift;
			p.y+=shift*lip.w+contour(clamp((q.x+shift)/lip.z,-1.,1.))-contour(x);
		}
		if(shot==20 && roundness>.001){
			float weight=(1.-smoothstep(.59,1.62,abs(q.x/lip.z)))*(1.-smoothstep(4.,31.,abs(d)));
			float shift=q.x*.41*roundness*weight;
			p.x+=shift;
			p.y+=contour(clamp((q.x+shift)/lip.z,-1.,1.))-contour(x);
		}
		float full=pow(a,mix(.79,.56,roundness));
		float profile=shot==17 ? 1.+.31*u : 1.;
		opening=height*full*profile;
		float upper=-height*(.13+.055*roundness)*a;
		if(shot==17) upper-=height*.14*u*a;
		inside=d-upper;
		// Translate the ink with the lower lip. Keep the chin coherent
		// across the whole jaw instead of inflating the outline of the mouth.
		float chin=height*.41*zone(q,vec2(0.,1.42*lip.z),vec2(2.08,2.19)*lip.z);
		float below=max(0.,inside-opening);
		float lower=mix(upper+opening,chin,smoothstep(0.,lip.z*.97,below));
		p.y-=inside<0. ? upper*(1.-smoothstep(0.,lip.z,-inside)) : lower;
	} else if(shot!=2 && shot!=3 && lip.z > 0. && jaw > 0.001){
		vec2 q = p-lip.xy;
		float x = q.x/lip.z;
		float d = q.y - (lip.w*q.x + contour(x));
		float width = max(.45,diction.x);
		float moving = 1.-smoothstep(width*.86,1.65,abs(x));
		float lipmask = (1.-smoothstep(.34,1.05,abs(d)/lip.z))*moving;
		u = x/width;
		float delta = clamp(u-x,-.55,.55)*lipmask;
		p.x += delta*lip.z;
		p.y += delta*lip.w*lip.z+contour(x+delta)-contour(x);
		float a = max(0.,1.-u*u);
		float h = arc.y*jaw;
		float line = mix(.72,.54,diction.z);
		opening = h*pow(a,line)*(1.+u*.075);
		float upper = -.20*opening-.055*h*a*diction.z;
		inside = d-upper;
		float chin = .46*h*zone(q,vec2(0,lip.z*1.5),vec2(2.4,2.7)*lip.z);
		float lower = mix(upper+opening,chin,smoothstep(0.,lip.z*1.12,d-upper-opening));
		p.y -= inside<0. ? upper*(1.-smoothstep(0.,lip.z,-inside)) : lower;
	}
	vec4 c = texture(TEXTURE,p*TEXTURE_PIXEL_SIZE);
	if(shot==5 && lock_set){
		vec2 st=world;
		vec2 px=TEXTURE_PIXEL_SIZE;
		vec3 base=c.rgb;
		vec2 q=st-vec2(900.,60.);
		vec2 drift=dusk_drift(q,t);
		if(dot(drift,drift)>.00001){
			vec3 moving=texture(TEXTURE,(st+drift)*px).rgb;
			// Replace the whole swept footprint with one continuous sky plate.
			// Its feather is outside both extrema, avoiding a second static outline.
			float cover=dusk_matte(moving);
			float field=band(q.x,111.,309.,14.)*band(q.y,196.,320.,20.);
			float crown=band(q.x,282.,448.,11.)*band(q.y,82.,192.,12.);
			// A neighbouring patch of open sky between the vine and the head
			// is projected onto the hidden area. Keep both sample axes varying.
			vec2 patch=vec2(1126.+.49*(q.x-214.),210.+.41*(q.y-220.));
			patch.x-=max(0.,q.x-280.)*.71;
			patch.y+=max(0.,176.-q.y)*.24;
			vec3 sky=texture(TEXTURE,patch*px).rgb;
			sky+=vec3(.049,.000,-.012)*smoothstep(225.,335.,q.y);
			float footprint=max(field,crown);
			float erase=max(footprint,dusk_matte(base));
			c.rgb=mix(mix(base,sky,erase),moving,cover);
		}
	} else if(shot==13){
		float gold = smoothstep(79.05,80.47,t);
		float light = zone(p,vec2(1129.,454.),vec2(152.,146.));
		c.rgb *= mix(vec3(.69,.77,.93),vec3(1.),gold);
		c.rgb += vec3(1.,.69,.22)*light*(.04+.54*pow(gold,4.));
		c.rgb += vec3(1.,.74,.22)*zone(p,vec2(931.,364.),vec2(85,98))*(.09+.05*sin(t*14.));
	} else if(shot==17 && blink>0.){
		c.rgb=lid(c.rgb,p,vec2(1032,1109),vec4(213,199,203,235),vec4(213,234,247,255),vec3(.90,.57,.32),blink);
		c.rgb=lid(c.rgb,p,vec2(1147,1176),vec4(257,244,247,254),vec4(257,272,276,276),vec3(.72,.39,.19),blink);
	} else if(shot==19 && blink>0.){
		c.rgb=lid(c.rgb,p,vec2(739,803),vec4(272,245,246,253),vec4(276,269,278,253),vec3(.83,.47,.28),blink);
		c.rgb=lid(c.rgb,p,vec2(664,693),vec4(277,271,268,283),vec4(297,300,290,283),vec3(.82,.43,.20),blink);
	} else if(shot==20){
		float eyes=zone(vec2(abs(p.x-836.),p.y),vec2(75.,247.),vec2(25.,18.));
		// As he lowers his brow, the corona falls away and the eyes catch the fire.
		float hush=band(t,93.73,94.28,.34);
		float night=smoothstep(90.52,92.26,t);
		float rise=smoothstep(94.25,94.79,t);
		float edge=length((world-vec2(836.,302.))/vec2(808.,603.));
		float shade=smoothstep(.09,1.04,edge);
		c.rgb*=mix(vec3(1.),vec3(.53,.28,.34),shade*night);
		float brow=zone(p,vec2(836.,230.),vec2(218.,159.))*(1.-smoothstep(249.,299.,p.y));
		c.rgb*=mix(vec3(1.),vec3(.43,.26,.29),brow*night*(.80+.2*hush));
		vec2 eye=vec2(abs(p.x-836.)-75.,p.y-246.);
		float iris=zone(eye,vec2(0.),vec2(15.,8.));
		float glint=zone(eye,vec2(-2.,-2.),vec2(4.,3.));
		c.rgb+=vec3(.37,.032,.009)*eyes*glance+night*(.66+.34*hush+.29*rise)*
			(vec3(.68,.042,.009)*iris+vec3(1.,.69,.26)*glint);
		c.rgb+=vec3(.115,.023,.003)*rise*zone(p,vec2(836.,423.),vec2(163.,83.));
	} else if((shot==14 || shot==18) && blink>0.){
		c.rgb=lid(c.rgb,p,vec2(786,903),vec4(381,374,358,387),vec4(381,406,410,413),vec3(.89,.59,.39),blink);
		c.rgb=lid(c.rgb,p,vec2(959,1011),vec4(418,395,396,408),vec4(418,431,439,439),vec3(.78,.47,.30),blink);
	} else if(shot==2 && (blink+glance)>0.){
		float k=max(blink,glance*.23);
		c.rgb=lid(c.rgb,p,vec2(485,582),vec4(320,316,303,339),vec4(320,353,355,353),vec3(.86,.55,.36),k);
		c.rgb=lid(c.rgb,p,vec2(638,694),vec4(356,330,332,339),vec4(356,368,380,339),vec3(.73,.43,.27),k);
	}
	if(opening>.01 && inside>-1.4 && inside<opening+1.4) {
		float v = inside/max(.4,opening);
		float edge = min(inside,opening-inside);
		vec3 ink = vec3(.15,.053,.037);
		vec3 flesh = mix(vec3(.24,.066,.059),vec3(.49,.16,.124),
			smoothstep(.46,.72,v-.28*u*u));
		float tooth = (1.-smoothstep(diction.y-.028,diction.y+.065,v+.15*u*u))*smoothstep(1.,3.8,opening);
		flesh = mix(flesh,vec3(.89,.735,.595),tooth);
		if(drawn){
			// The incisors follow the upper jaw and the tongue follows the
			// lower one. Neither is a scaled copy of the opening.
			float side=shot==17 ? u*.052 : 0.;
			float teeth=clamp(diction.y*1.22+.045-.12*u*u+side,0.,.76);
			float enamel=min(teeth*arc.y*jaw,opening*.66)*(1.-.39*pow(abs(u),3.));
			if(shot==20){
				float bite=smoothstep(90.98,91.48,t)*smoothstep(8.,31.,opening);
				enamel+=8.5*bite*max(0.,1.-abs(abs(u)-.674)*11.);
				enamel-=.74*bite*pow(abs(sin(15.7*u)),12.);
			}
			float white=(1.-smoothstep(enamel-.6,enamel+.6,inside))*smoothstep(2.3,5.,opening)*(1.-diction.z);
			vec3 ivory=mix(vec3(.70,.43,.30),vec3(1.,.925,.80),smoothstep(.5,3.5,inside));
			ivory*=1.-.32*abs(u)-.11*smoothstep(.10,.77,v);
			float tongue=smoothstep(.56,.64,v+.075*u-.31*u*u);
			flesh=mix(vec3(.176,.037,.043),vec3(.36,.091,.075),v);
			flesh=mix(flesh,mix(vec3(.53,.134,.105),vec3(.78,.29,.21),v),tongue);
			if(shot==20){
				ivory*=vec3(.98,.94,.92)-.20*smoothstep(.29,.86,abs(u));
				flesh*=vec3(.75,.65,.76);
			}
			flesh=mix(flesh,ivory,white);
			ink=vec3(.12,.039,.03);
		}
		if(shot==19){
			ink=vec3(.205,.077,.045);
			flesh=mix(flesh,vec3(.30,.087,.064),.17);
		}
		float rim = shot==19?.73:clamp(lip.z*.031,.45,1.55);
		c.rgb = mix(c.rgb,mix(ink,flesh,smoothstep(.04,rim,edge)),
			smoothstep(-rim,.02,edge)*smoothstep(0.,1.4,opening));
	}
	c.rgb += vec3(1.,0.83,0.51)*sparkle*0.47;
	c.rgb *= 1. + fire*(0.15*sin(13.*t)+0.12*sin(19.*t));
	if(shot==1) {
		c=vec4(crossing_sea(world,t,TEXTURE_PIXEL_SIZE),1.);
	} else if(shot==7) {
		vec3 bg=texture(village,UV).rgb;
		float gleam=zone(world,vec2(1597.,258.),vec2(133.,96.));
		bg+=vec3(1.,.68,.31)*gleam*(.17+.08*sin(t*3.1));
		c.rgb=mix(bg,c.rgb,texture(resolve_mask,p*TEXTURE_PIXEL_SIZE).a);
	} else if(shot==3) {
		c.rgb=speak_cel(c.rgb,p,TEXTURE_PIXEL_SIZE);
		c.rgb=lid(c.rgb,p,vec2(660,731),vec4(234,231,241,261),vec4(234,260,270,276),vec3(.79,.46,.24),blink);
		c.rgb=lid(c.rgb,p,vec2(766,788),vec4(284,274,278,282),vec4(284,308,309,287),vec3(.68,.34,.19),blink);
		float surf=band(world.y,545.,689.,14.)*band(world.x,125.,1097.,23.);
		float wave=sin(world.y*.175+1.63*sin(world.x*.023+t)-t*3.5);
		vec3 bg=texture(bay,(world+vec2(2.8,2.5)*wave*surf)*TEXTURE_PIXEL_SIZE).rgb;
		bg+=vec3(.18,.15,.08)*surf*pow(max(0.,wave),8.);
		c.rgb=mix(bg,c.rgb,texture(friend_mask,p*TEXTURE_PIXEL_SIZE).a);
	} else if(shot==2) {
		c.rgb=speak_cel(c.rgb,p,TEXTURE_PIXEL_SIZE);
		float surf=band(world.y,550.,658.,14.)*band(world.x,922.,1360.,25.);
		float wave=sin(world.y*.183+1.82*sin(world.x*.028+t)-t*3.25);
		vec3 bg=texture(grove,(world+vec2(1.4,1.9)*wave*surf)*TEXTURE_PIXEL_SIZE).rgb;
		bg+=vec3(.17,.14,.07)*surf*pow(max(0.,wave),8.);
		c.rgb=mix(bg,c.rgb,texture(aji_mask,p*TEXTURE_PIXEL_SIZE).a);
	} else if(shot==6) {
		// Heat travels around the chased gold in two waves from the crown.
		vec2 ray=vec2(abs(world.x-837.),world.y-278.);
		float pulse=band(length(ray),250.,411.,49.)*smoothstep(.21,.84,c.r-c.b);
		float shine=pow(max(0.,cos(atan(ray.y,ray.x+.01)*4.-(t-68.)*4.7)),8.);
		c.rgb+=pulse*shine*vec3(.31,.205,.045);
		c.rgb+=fire*vec3(.17,.068,.01)*(1.+.4*sin(15.*t));
	} else if(shot>=14 && shot<20) {
		float ray=sin(p.x*.008+p.y*.004+t*1.8+.54*sin(t*.74+p.x*.012));
		c.rgb+=vec3(.073,.047,.019)*pow(max(0.,ray),4.)*smoothstep(.19,.64,c.r);
		if(shot==15) {
			float gleam=zone(p,vec2(647.+421.*smoothstep(9.4,10.76,t),793.),vec2(53.,61.));
			c.rgb+=vec3(.41,.28,.084)*gleam*band(t,9.5,10.62,.21);
		}
	}
	COLOR = c*tint;
}
