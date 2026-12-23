// Silent performances in drawing space. The RGB masks isolate the body,
// the loose batik and the second tail or the hand-held tool respectively.
// Never send a displaced point to the scenery sampler.
uniform bool staged;
uniform float tear_release;
const vec2 ART = vec2(1672.,941.);

vec2 turn_back(vec2 d,float a) {
	float c=cos(a),s=sin(a);
	return vec2(c*d.x+s*d.y,c*d.y-s*d.x);
}
vec2 hinge(vec2 w,vec2 pin,vec4 joint_pose) {
	return pin+turn_back(w-pin-joint_pose.xy,joint_pose.z);
}
float breath_of_wind(float x,float phase) {
	float time=clock-.39*x;
	float gust=.77+.19*sin(1.75*time+.19)+.13*sin(time*2.84+phase);
	return gust*(sin(4.53*time-3.55*x+phase)+.38*sin(6.81*time-4.71*x+.3*phase)+.21*sin(2.63*time-phase));
}
// The cloth is tethered at the knot. Delayed curves bend away from it,
// with different masses, projected widths and lift on each free end.
vec2 silk_coord(vec2 pos,vec2 root,float length_px,float size,float phase) {
	float u=clamp((pos.x-root.x)/length_px,0.,1.1);
	float a=breath_of_wind(u,phase);
	float slope=breath_of_wind(u+.04,phase)-a;
	float weight=u*(1.27-.27*u);
	pos.y-=size*weight*a;
	pos.x+=weight*(size*.14*sin(clock*3.44-u*5.+phase)+slope*clamp(pos.y-root.y,-62.,62.)*.14);
	return pos;
}
vec2 locks(vec2 p,vec2 c,vec2 radius,float amount) {
	vec2 v=(p-c)/radius;
	float outside=smoothstep(.48,.99,length(v));
	float f=sin(4.5*clock+4.7*v.x+1.36*v.y)+.47*sin(6.5*clock+3.*v.y);
	float flutter=amount*outside*(.55+.45*smoothstep(-.4,.9,-v.y));
	return p+vec2(.75*f,sin(3.89*clock+v.x*3.9)+.36*f)*flutter;
}
vec3 still_land(vec2 world) {
	vec2 q=perform(world,clock);
	vec2 uv=q/ART;
	float sea=window(water.x,water.y,uv.x,.03)*window(water.z,water.w,uv.y,.022);
	if(scene==11) sea*=1.-mask(q,vec2(1305.,637.),vec2(84.,120.));
	if(scene==21 || scene==20) sea*=1.-mask(q,vec2(1222.,412.),vec2(62.,51.));
	float wave=0.;
	float light_band=0.;
	if(sea>.001) {
		float h=uv.y-water.z;
		float phase=2.45*clock;
		float flow=sin(h*184.+sin(uv.x*22.+clock)*2.3-phase);
		float second=sin(h*311.+cos(uv.x*41.-phase)*1.6-phase*1.53);
		wave=sea*(flow+.48*second);
		uv+=vec2(.00086*second*sea,.00226*wave);
		light_band=sea*pow(max(.0,.68*flow+.32*second),6.);
	}
	vec3 c=texture(plate,uv).rgb;
	c+=vec3(.18,.20,.22)*light_band*(.21+c.b);
	if(scene==11 || scene==15 || scene==17) {
		vec2 fire=scene==15?vec2(226.,553.):(scene==17?vec2(180.,568.):vec2(125.,627.));
		float heat=.81+.12*sin(clock*9.1)+.07*sin(clock*16.76);
		c+=vec3(1.,.41,.094)*heat*exp(-length((world-fire)*.012))*.5;
	}
	return c;
}

vec3 dressing(vec3 land,vec2 source,vec2 upper,vec2 lower) {
	float a=texture(outline,upper/ART).g;
	float b=texture(outline,lower/ART).b;
	vec3 c=mix(land,texture(resting,upper/ART).rgb,a);
	c=mix(c,texture(resting,lower/ART).rgb,b);
	return mix(c,texture(resting,source/ART).rgb,texture(outline,source/ART).r);
}

vec3 farewell(vec2 w,vec3 land) {
	float t=clock;
	float stand=smoothstep(272.47,274.03,t);
	vec2 ear=pivot+bone.xy;
	vec2 skull=hinge(w,pivot,bone);
	// The headband knot is attached to the skull, not the scenery.
	vec2 knot=ear+turn_back(vec2(124.,-1.),-bone.z)+vec2(4.,24.)*(1.-stand);
	vec2 delta=w-knot;
	float u=clamp(delta.x/326.,0.,1.);
	float lag=1.-smoothstep(272.57,274.21,t-.4*u);
	vec2 cloth=vec2(1351.,311.)+delta;
	cloth.x-=u*(62.*lag+24.);
	cloth.y-=lag*(122.*u+20.*sin(u*3.14));
	float ribbon2=smoothstep(305.,348.,cloth.y+.10*(cloth.x-1350.));
	cloth=silk_coord(cloth,vec2(1350.,310.),316.,26.,.5+.52*ribbon2);
	float fabric=texture(outline,cloth/ART).b;
	vec3 c=mix(land,texture(resting,cloth/ART).rgb,fabric);
	// Coat about the elbow. The collar rises separately before the neck.
	float hinge_w=smoothstep(878.,1186.,w.x)*(1.-smoothstep(482.,740.,w.y));
	vec2 body=w-vec2(-29.*(1.-stand),bone.w)*hinge_w;
	float coat=texture(outline,body/ART).r;
	// The throat connects the underside of the jaw to the inside of the
	// collar. Keep the lit edge oblique even at the bottom of the nod.
	vec2 base=vec2(1240.-29.*(1.-stand),447.+bone.w);
	float v=clamp((w.y-ear.y)/max(48.,base.y-ear.y),0.,1.);
	float fore=mix(ear.x-mix(52.,109.,stand),base.x-78.,smoothstep(base.y-49.,base.y+37.,w.y));
	fore-=11.*sin(stand*3.14159)*(1.-smoothstep(base.y+2.,base.y+30.,w.y));
	float rear=mix(ear.x+83.,base.x+72.,v);
	float neck=window(fore,rear,w.x,1.25)*window(ear.y-31.,base.y+57.,w.y,2.);
	vec2 skin=vec2(mix(1160.,1293.,clamp((w.x-fore)/(rear-fore),0.,1.)),363.+v*61.);
	skin.y=clamp(min(skin.y,432.-(skin.x-1207.)*.474),357.,428.);
	vec3 neck_base=texture(resting,skin/ART).rgb;
	neck_base*=mix(.66,1.,smoothstep(0.,58.,w.y-ear.y-61.));
	neck_base=mix(vec3(1.,.55,.32),neck_base,smoothstep(.2,3.1,w.x-fore));
	c=mix(c,neck_base,neck);
	c=mix(c,texture(resting,body/ART).rgb,coat);
	// One profile for the entire turn. The separate closed-eye cel
	// opens after the shoulders settle, never dissolving between faces.
	skull=locks(skull,vec2(1219.,189.),vec2(201.,159.),5.1);
	skull=expression(skull);
	float high=texture(outline,skull/ART).g;
	vec3 lifted=texture(resting,skull/ART).rgb;
	lifted=mix(lifted,texture(lids,skull/ART).rgb,eyelids(skull)*smoothstep(.14,.85,blink));
	lifted=talk(lifted,skull,viseme);
	c=mix(c,lifted,high);
	return mix(c,texture(resting,w/ART).rgb,smoothstep(661.,707.,w.y));
}

vec3 silent_scene(vec2 w) {
	float t=clock;
	vec3 land=still_land(w);
	if(scene==32) return farewell(w,land);
	vec2 head=hinge(w,pivot,bone);
	vec2 body=w;
	vec2 p=w;
	vec3 col=land;
	if(scene==39) {
		float arm=(1.-smoothstep(64.,170.,abs(w.x-845.)))*(1.-smoothstep(429.,502.,w.y));
		body.y-=bone.w*arm;
		p=mix(body,head,mask(w,vec2(845.,381.)+bone.xy,vec2(64.,89.)));
		p=locks(p,vec2(844.,404.),vec2(39.,44.),2.1);
		p=mix(w,p,(1.-smoothstep(459.,502.,w.y)));
		vec2 r=vec2(820.,379.);
		col=dressing(land,p,silk_coord(head,r,-72.,9.,.4),silk_coord(head,r,-106.,12.,1.29));
		return mix(col,texture(resting,w/ART).rgb,smoothstep(499.,512.,w.y));
	}
	if(scene==11 || scene==20 || scene==21) {
		// In the memory, nothing marks the two places yet. They appear
		// together with the graves in the reverse dissolve at dawn.
		if(scene==21) {
			float edge=max(1.-smoothstep(434.,453.,w.x),smoothstep(1220.,1239.,w.x));
			// The few pixels exposed behind the loose locks see tree roots.
			vec2 bank=w;
			bank.x-=63.*window(385.,467.,w.x,19.)*(1.-smoothstep(578.,620.,w.y));
			land=mix(land,texture(resting,bank/ART).rgb,edge*smoothstep(490.,536.,w.y));
		}
		bool night=scene==11;
		float y0=night?451.:498.;
		float shoulder=1.-smoothstep(y0+26.,y0+192.,w.y);
		body-=vec2(bone.x*.28,bone.w)*shoulder;
		vec2 hair=locks(head,vec2(838.,y0-90.),vec2(84.,88.),3.7);
		p=mix(hair,body,smoothstep(y0-9.,y0+64.,w.y));
		float l=night?-234.:-163.;
		vec2 root=night?vec2(825.,405.):vec2(823.,457.);
		col=dressing(land,p,silk_coord(head,root,l,night?24.:17.,.7),silk_coord(head,root,l*.89,night?27.:18.,1.62));
		if(scene==21) {
			bool left=w.x<834.;
			vec2 pin=left?vec2(566.,434.):vec2(1101.,433.);
			float invite=smoothstep(305.87,307.51,t);
			float side=left?1.:-1.;
			float sigh=sin(t*2.31+side);
			vec2 q=hinge(w,pin,vec4(side*5.*invite,3.*sigh,.051*side*invite,0.));
			q=mix(q,w,smoothstep(473.,657.,w.y));
			if(left) {
				q.y-=breath_of_wind((570.-q.x)*.006,.47)*12.*(1.-smoothstep(396.,576.,q.x))*window(402.,642.,q.y,54.);
			} else {
				q=silk_coord(q,vec2(1135.,438.),104.,10.,1.46);
			}
			vec3 person=texture(anchor,q/ART).rgb;
			col=mix(col,texture(resting,q/ART).rgb,max(person.r,person.g));
		}
		return mix(col,texture(resting,w/ART).rgb,smoothstep(651.,684.,w.y));
	}
	if(scene==40) {
		bool left=w.x<858.;
		if(!left) head=hinge(w,vec2(1327.,371.),companion);
		body.y-=(left?bone.w:companion.w)*(1.-smoothstep(583.,878.,w.y));
		p=mix(body,head,1.-smoothstep(487.,727.,w.y));
		if(left) {
			float tip=(1.-smoothstep(0.,414.,p.x))*window(182.,751.,p.y,79.);
			p.y+=tip*24.*breath_of_wind(1.-p.x/410.,p.y*.005);
		} else {
			p=silk_coord(p,vec2(1424.,301.),242.,22.,1.11);
		}
		vec3 ink=texture(outline,p/ART).rgb;
		col=mix(land,texture(resting,p/ART).rgb,max(ink.r,ink.g));
		return col;
	}
	if(scene==17) {
		vec2 stone=hinge(w,vec2(1040.,643.),companion);
		// Plant the lower edge. The palms follow the solid stone, then the
		// wrists, elbows and shoulder share progressively less of its travel.
		stone.y=mix(stone.y,w.y,smoothstep(559.,648.,w.y));
		float hip=1.-smoothstep(429.,623.,w.y);
		body-=vec2(bone.x*.43,bone.w)*hip;
		float face=1.-smoothstep(383.,482.,w.y);
		p=mix(body,head,face);
		p+=locks(head,vec2(1173.,309.),vec2(102.,93.),4.)*face-head*face;
		p=mix(p,stone,(1.-smoothstep(1115.,1231.,w.x))*smoothstep(329.,419.,w.y));
		vec2 pin=vec2(1256.,321.);
		col=dressing(land,p,silk_coord(head,pin,210.,20.,.15),silk_coord(head,pin,303.,24.,1.22));
		float ground=max(smoothstep(640.,663.,w.y),smoothstep(588.,623.,w.y)*smoothstep(1223.,1329.,w.x));
		return mix(col,texture(resting,w/ART).rgb,ground);
	}
	// Keris and the entire gripping hand are a single rigid body. The
	// forearm bends only between cuff and elbow. Keep the glitter on the edge.
	bool cut=scene==15;
	vec2 pin=cut?vec2(661.,825.):vec2(958.,771.);
	vec2 tool=hinge(w,pin,companion);
	float top=smoothstep(0.,120.,w.y);
	head.y=mix(w.y,head.y,top);
	float head_w=1.-smoothstep(cut?353.:427.,cut?551.:700.,w.y);
	body.y-=bone.w*(1.-smoothstep(440.,846.,w.y));
	body.x-=bone.x*.25*(1.-smoothstep(587.,890.,w.y));
	p=mix(body,head,head_w);
	if(cut) {
		float fringe=mask(p,vec2(848.,164.),vec2(190.,186.));
		p.xy+=fringe*vec2(4.*sin(t*4.38+p.y*.024),6.*breath_of_wind((964.-p.x)*.004,.3));
		float reach=(1.-smoothstep(1155.,1380.,w.x))*smoothstep(426.,549.,w.y)*(1.-smoothstep(780.,881.,w.y));
		p=mix(p,tool,reach);
	} else {
		float hair=mask(p,vec2(394.,187.),vec2(196.,228.))+mask(p,vec2(1098.,189.),vec2(120.,235.));
		p+=vec2(4.*sin(t*4.38+p.y*.01),8.*breath_of_wind((567.-p.x)*.002,.3))*hair;
		p.x+=4.*mask(p,vec2(766.,266.),vec2(37.,18.))*(1.-smoothstep(121.7,122.33,t));
		tool.y=mix(w.y,tool.y,smoothstep(0.,271.,w.y));
		// The cuff and the forearm share the palm's travel at the wrist.
		p=mix(p,tool,smoothstep(515.,681.,w.y)*smoothstep(428.,644.,w.x));
	}
	vec2 tail=cut?silk_coord(head,vec2(1290.,160.),380.,25.,.75):silk_coord(head,vec2(426.,336.),-426.,29.,.61);
	tail.y=mix(w.y,tail.y,top);
	if(!cut) tail.y=mix(tail.y,body.y,smoothstep(414.,510.,w.y));
	if(cut) tail.y=mix(tail.y,body.y,smoothstep(151.,232.,w.y)*smoothstep(1330.,1500.,w.x));
	vec3 region=texture(outline,p/ART).rgb;
	float cloth=texture(outline,tail/ART).g;
	col=mix(land,texture(resting,tail/ART).rgb,cloth);
	vec3 ink=texture(resting,p/ART).rgb;
	if(cut && t>tear_release) {
		// The detached bead continues in the action layer under gravity.
		float drained=window(1111.,1131.,p.x,3.)*window(476.,495.,p.y,3.);
		ink=mix(ink,texture(resting,(p+vec2(17.,5.))/ART).rgb,drained*smoothstep(0.,.055,t-tear_release));
	}
	if(blink>.001) {
		float lid;
		if(cut) lid=max(mask(p,vec2(1066.,331.),vec2(55.,34.)),mask(p,vec2(970.,357.),vec2(19.,16.)));
		else lid=max(mask(p,vec2(756.,262.),vec2(83.,42.)),mask(p,vec2(923.,345.),vec2(58.,46.)));
		ink=mix(ink,texture(lids,p/ART).rgb,lid*smoothstep(.10,.9,blink));
	}
	float grip=texture(outline,tool/ART).b;
	col=mix(col,ink,region.r);
	col=mix(col,texture(resting,tool/ART).rgb,grip);
	if(cut) {
		float pressure=bell((t-158.27)*6.5)+bell((t-166.71)*5.)+bell((t-245.24)*7.);
		float scrape=window(166.58,168.73,t,.39)*(.53+.16*sin(31.*t)+.12*sin(43.*t));
		float sparkle=companion.w*min(1.,.093+pressure+scrape);
		float hot=bell(length((tool-pin)*vec2(.037,.065)));
		col+=hot*sparkle*vec3(.93,.62,.22);
		col+=vec3(1.,.53,.15)*sparkle*bell(length((w-pin-companion.xy)*vec2(.009,.033)))*.32;
	} else {
		float k=smoothstep(121.71,124.28,t);
		float spec=bell((tool.y-571.+k*578.)*.026);
		col+=vec3(1.,.88,.47)*grip*spec*.81*sin(k*3.14159);
	}
	return col;
}
