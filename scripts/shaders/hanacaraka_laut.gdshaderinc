// Majeti. The water, stern wake and light are evaluated in coastal coordinates.
// The boat footprint is projected back into the 1254 px artwork for contact.
uniform vec4 sailing;
uniform sampler2D jukung : source_color, filter_linear_mipmap, repeat_disable;

float keel_dist(vec2 p, vec2 a, vec2 b) {
	vec2 edge=b-a;
	return length(p-a-edge*clamp(dot(p-a,edge)/dot(edge,edge),0.,1.));
}

float swell_at(vec2 p,float t) {
	return sin(p.y*.021+p.x*.009-t*2.75)+.42*sin(p.y*.034-p.x*.005+3.94*t);
}

// The trail opens out along the course, with a much narrower line behind
// each bamboo float. Its foam breaks up in the water's moving noise field.
float wake_lane(vec2 rel,float width,float spread,float fade,float chop) {
	float d=dot(rel,vec2(-.887,.462));
	float s=dot(rel,vec2(.462,.887));
	float age=max(0.,d)/fade;
	float side=abs(s+chop*(3.+13.*age));
	float breadth=width+max(0.,d)*spread;
	float lace=bell((side-breadth)/(.58*width+age*20.));
	return smoothstep(-width,width,d)*exp(-age*age)*(.64*lace+.78*bell(side/breadth));
}

vec3 crossing(vec2 p,float t) {
	float offshore=p.y-193.-max(0.,p.x-381.)*.247;
	float water_mask=smoothstep(0.,29.,offshore)*smoothstep(194.,215.,p.y);
	water_mask*=1.-mask(p,vec2(935.,370.),vec2(87.,27.));
	water_mask*=1.-mask(p,vec2(1560.,511.),vec2(221.,64.));
	water_mask*=1.-mask(p,vec2(1570.,662.),vec2(186.,91.));
	float depth=clamp((p.y-194.)/740.,0.,1.);
	float wave=swell_at(p,t);
	float weave=noise(p*vec2(.029,.073)+vec2(-t*.88,t*1.53));
	float grain=noise(p*vec2(.135,.29)+vec2(t*1.13,-t*2.07)+weave*1.7);
	float curl=sin(.016*p.x+wave+.012*p.y-t*2.2);
	float breaker=smoothstep(0.,89.,p.y-365.-min(p.x*.79,388.));
	vec2 offset=vec2(1.9*curl+(.5-weave)*3.,-wave*4.1+(weave-.5)*3.3);
	offset+=breaker*vec2(14.*curl+7.*wave,9.*curl+10.*(weave-.5));
	offset*=water_mask*(.15+1.02*depth);
	vec3 sea=texture(resting,(p+offset)/vec2(1672.,941.)).rgb;
	float sun=bell((p.x-253.-depth*136.)/(40.+221.*depth));
	float shine=smoothstep(.80,1.12,grain*.67+weave*.43+.17*wave);
	sea+=water_mask*shine*vec3(1.,.79,.48)*(.062+.38*sun+.14*breaker);
	sea+=vec3(1.,.55,.21)*.105*bell(length((p-vec2(246.,170.))*vec2(.003,.006)));

	vec2 route=sailing.xy;
	float k=sailing.z;
	float bank=sailing.w;
	float heave=swell_at(route,t);
	vec2 foot=route-vec2(0.,(4.8+8.*k)*heave);
	mat2 inv=mat2(vec2(cos(bank),-sin(bank)),vec2(sin(bank),cos(bank)));
	vec2 local=inv*(p-foot)/k+vec2(690.,1000.);
	float fleck=noise(p*vec2(.42,.68)+vec2(-1.5*t,2.1*t)+grain*1.73);
	float chop=weave*.92+grain*.78+fleck*.3-1.;
	vec2 stern=route+k*vec2(-212.,158.);
	float trail=wake_lane(p-stern,38.*k,.227,325.,chop);
	trail+=.51*wake_lane(p-stern,63.*k,.027,196.,chop);
	trail+=.58*wake_lane(p-route-k*vec2(-557.,97.),13.*k,.054,180.,chop);
	trail+=.66*wake_lane(p-route-k*vec2(213.,198.),15.*k,.071,227.,chop);
	trail*=water_mask*(1.-breaker*.87);
	sea=mix(sea,vec3(.16,.69,.72),clamp(.38*trail,0.,1.));
	vec3 foam_color=mix(vec3(.64,.92,1.),vec3(1.,.88,.64),.5+.45*wave*.65);
	sea=mix(sea,foam_color,smoothstep(.18,1.15,trail*(.22+.48*grain+.62*chop+.45*fleck)));

	if(local.x>-100. && local.x<1380. && local.y>-15. && local.y<1720.) {
		float keel=keel_dist(local,vec2(467.,1167.),vec2(790.,1014.));
		keel=min(keel,keel_dist(local,vec2(790.,1014.),vec2(957.,824.)));
		float floats=min(keel_dist(local,vec2(143.,1111.),vec2(534.,790.)),
			keel_dist(local,vec2(927.,1211.),vec2(1175.,798.)));
		float edge=min(keel,floats);
		float shadow=bell(keel/122.)+.75*bell(floats/54.);
		sea*=1.-.56*min(1.,shadow);
		float lod=max(0.,log2(framing.z/(k*1.15))-.3);
		// Fragment the reflected sail with the same small chop as the wake.
		float base=1068.-.27*(local.x-690.);
		if(local.y>base) {
			vec2 reflected=vec2(local.x+68.*chop+22.*wave,base-(local.y-base)*1.56+chop*86.);
			vec4 mirror=textureLod(jukung,reflected/1254.,lod+1.84);
			sea=mix(sea,mirror.rgb*vec3(.81,.71,.59),mirror.a*.31*bell((local.y-base)/286.)*(.64+grain*.52)*smoothstep(0.,55.,local.y-base)*(1.-smoothstep(1490.,1690.,local.y)));
		}
		vec2 cloth=local;
		float free_end=(1.-smoothstep(96.,833.,local.x))*(1.-smoothstep(653.,708.,local.y));
		float gust=sin(.011*local.x+4.14*t)+.36*sin(7.12*t+.018*local.x);
		cloth.y+=free_end*(21.*gust+6.*sin(t*2.32));
		cloth.x+=free_end*(8.*gust+4.*curl);
		cloth.y+=mask(local,vec2(494.,724.),vec2(139.,48.))*9.*gust;
		vec4 boat=textureLod(jukung,cloth/1254.,lod);
		boat.rgb+=vec3(.073,.048,.012)*free_end*(.6+.4*gust);
		float wet=smoothstep(.44,.94,1.-edge/27.+chop*.5);
		sea=mix(sea,boat.rgb,boat.a*(1.-wet*.62));
		float lace=bell((edge+chop*29.)/(13.+13.*weave));
		float bow=bell(length((local-vec2(962.,813.))*vec2(.011,.014)));
		float froth=smoothstep(.19,1.03,lace*(.32+chop+.52*fleck)+bow*(.30+chop+.31*fleck));
		sea=mix(sea,foam_color,froth*.88);
		sea+=vec3(1.,.77,.42)*smoothstep(.72,.98,fleck)*(.29*lace+.55*bow);
	}
	return sea;
}
