// Painted negative space is sampled in world coordinates. Use object coordinates
// only inside the outline. The shore, horizon and tree never follow the cast.
uniform sampler2D drawing : source_color, filter_linear, repeat_disable;
uniform sampler2D sea : source_color, filter_linear, repeat_disable;
uniform sampler2D ship_mask : filter_linear, repeat_disable;
uniform sampler2D grove : source_color, filter_linear, repeat_disable;
uniform sampler2D aji_mask : filter_linear, repeat_disable;
uniform sampler2D bay : source_color, filter_linear, repeat_disable;
uniform sampler2D farewell : source_color, filter_linear, repeat_disable;
uniform sampler2D friend_mask : filter_linear, repeat_disable;
uniform sampler2D village : source_color, filter_linear, repeat_disable;
uniform sampler2D resolve_mask : filter_linear, repeat_disable;
uniform sampler2D word : source_color, filter_linear, repeat_disable;

vec2 swell_coord(vec2 world, float t) {
	float depth=smoothstep(654.,930.,world.y);
	float chop=sin(world.y*.118+sin(world.x*.031-t*1.25)*1.7-4.81*t);
	float swell=sin(world.x*.018+world.y*.052-t*3.08+.39*chop);
	vec2 flow=vec2(10.*swell+4.*chop+14.*sin(1.24*t+world.y*.016),6.4*swell+2.6*chop);
	return world+flow*(.19+depth)*smoothstep(650.,685.,world.y);
}

vec3 crossing_sea(vec2 world, float t, vec2 texel) {
	vec2 q=swell_coord(world,t);
	vec3 sky=texture(sea,q*texel).rgb;
	vec2 ship=world-vec2(24.*t-98.,15.*sin(2.13*t));
	float pitch=.021*cos(2.13*t)+.005*sin(4.26*t);
	ship+=vec2(ship.y-540.,425.-ship.x)*pitch;
	// Pressure travels up the canvas, dissipating at the mast and yard.
	ship.x+=zone(ship,vec2(433.,115.),vec2(277.,240.))*7.*sin(2.8*t-.018*ship.y);
	ship.y+=zone(ship,vec2(580.,258.),vec2(47.,32.))*4.*sin(6.*t+.08*ship.x);
	float body=texture(ship_mask,ship*texel).a;
	vec3 hull=texture(drawing,ship*texel).rgb;
	// Retain open sky in the gaps between rigging and above the gunwale.
	float blue=smoothstep(.025,.27,min(hull.b,hull.g)-hull.r);
	body*=1.-blue*(1.-smoothstep(420.,485.,ship.y));
	float lace=sin(.035*q.x+t*2.2)+sin(.069*q.x-3.7*t);
	float waterline=661.+lace*6.5+42.*sin(.005*ship.x+.41*t);
	body*=1.-smoothstep(waterline-24.,waterline+36.,ship.y);
	vec3 col=mix(sky,hull,body);
	float surface_edge=smoothstep(643.,784.,world.y)*(1.-smoothstep(555.,955.,world.x));
	vec2 near_wave=q+vec2(78.+27.*sin(t*1.62),4.8*sin(t*2.46+q.x*.021));
	col=mix(col,texture(drawing,near_wave*texel).rgb,surface_edge);
	// Foam breaks apart at the bow instead of moving rigidly with the hull.
	vec2 wake=ship+(q-world)*1.4+vec2(9.*sin(.071*q.y-5.*t),8.*lace);
	vec3 froth=texture(drawing,wake*texel).rgb;
	float crest=zone(ship,vec2(539.,651.),vec2(238.,140.))*smoothstep(.47,.93,min(froth.g,froth.b));
	col=mix(col,froth,crest);
	float glitter=sin(q.x*.065+t*3.5+2.*sin(q.y*.161-t*3.1))*sin(q.y*.19-4.*t);
	col+=vec3(1.,.78,.43)*pow(max(0.,glitter),7.)*smoothstep(660.,729.,world.y)*(.09+.37*zone(q,vec2(1430.,785.),vec2(408.,232.)));
	return col;
}

// Neck and arm rotations use anatomical pivots. The three character drawing
// keeps both hands on the same scabbard. The spear stays on the ground.
vec2 staging(vec2 p,float t) {
	if(shot==14) {
		float inhale=smoothstep(4.19,5.33,t);
		float bank=.012*cos(2.13*t);
		p.y-=9.*sin(t*2.13)+5.*inhale;
		p.x+=(p.y-1040.)*bank;
		float head=(1.-smoothstep(617.,871.,p.y))*smoothstep(-4.,195.,p.y);
		vec2 j=p-vec2(735.,741.);
		p+=head*vec2(-j.y,j.x)*(-.066+.091*inhale);
		float cloth=zone(p,vec2(60.,513.),vec2(503.,345.));
		p.y+=cloth*(29.*sin(.018*p.x+5.2*t)+9.*sin(.031*p.x+7.3*t+.014*p.y));
		p.x+=cloth*9.*sin(4.*t+.009*p.y);
		p.x+=zone(p,vec2(645.,127.),vec2(489.,185.))*6.*sin(.02*p.x+4.7*t);
	} else if(shot==15) {
		float notice=smoothstep(8.68,9.54,t)-.44*smoothstep(9.62,10.27,t);
		float resolve=smoothstep(9.74,10.82,t);
		p=turn(p,vec2(294.,477.),.055*notice,vec2(263.,260.),vec2(219.,274.));
		p=turn(p,vec2(801.,367.),.048*resolve,vec2(789.,240.),vec2(300.,238.));
		p=turn(p,vec2(1350.,421.),.031*notice,vec2(1335.,249.),vec2(219.,246.));
		p.y+=sin(2.3*t+p.x*.006)*4.*band(p.y,108.,480.,108.)*band(p.x,67.,1475.,65.);
		p.y+=zone(p,vec2(853.,803.),vec2(510.,211.))*(14.*resolve-5.*notice);
		p.y+=zone(p,vec2(524.,338.),vec2(107.,190.))*mix(wind_hair.y,wind_hair.w,smoothstep(411.,608.,p.x))*14.;
		p.y+=zone(p,vec2(1062.,301.),vec2(165.,136.))*mix(silk_b.y,silk_b.w,smoothstep(917.,1181.,p.x))*17.;
	} else {
		float take=smoothstep(13.24,15.18,t);
		float present=smoothstep(13.1,14.52,t);
		p=turn(p,vec2(837.,162.),.088*take,vec2(891.,99.),vec2(175.,158.));
		p=turn(p,vec2(215.,166.),-.036*present,vec2(206.,83.),vec2(145.,151.));
		// The open palm reaches up under the handle, without stretching the hilt.
		float hand=zone(p,vec2(640.,482.),vec2(190.,193.))*smoothstep(545.,574.,p.x);
		p+=vec2(8.,23.)*hand*take;
		float offer=band(p.x,105.,539.,30.)*band(p.y,346.,499.,82.);
		p+=vec2(-5.,-9.)*offer*present;
		p.y+=zone(p,vec2(54.,211.),vec2(104.,140.))*11.*silk_a.w;
	}
	return p;
}

// Register the speaking cel by both corners, then adjust its inner timing to the
// vowel. Feather through skin beyond the ink, never through the lip seam.
vec3 speak_cel(vec3 base,vec2 p,vec2 texel) {
	if(shot==3){
		vec2 local=p-vec2(725.,378.);
		if(abs(local.x)>42. || abs(local.y)>42. || jaw<.002) return base;
		float h=.12+.73*jaw;
		float x=(local.x+1.3)/(.94-.20*diction.z);
		float y=local.y-.205*local.x-5.*jaw;
		float sy=y+clamp(y/h,-15.,15.)*(1.-h);
		vec2 sample_point=vec2(727.+x,386.+.205*x+sy);
		float weight=band(local.x,-31.,29.,4.)*band(y,-16.*h-3.,17.*h+3.,4.);
		sample_point.x=min(sample_point.x, min(762.,762.-.45*(sample_point.y-382.)));
		weight*=1.-smoothstep(28.,32.,local.x+.39*local.y);
		return mix(base,texture(farewell,sample_point*texel).rgb,weight*smoothstep(.002,.16,jaw));
	}
	vec2 dist=p-vec2(602.,467.);
	if(abs(dist.x)>60. || abs(dist.y)>60. || jaw<.002) return base;
	float scale_y=.135+.79*jaw;
	float scale_x=mix(1.04,.73,diction.z);
	float center=dist.y-6.2*jaw-.025*dist.x;
	float sample_y=center+clamp(center/scale_y,-16.,16.)*(1.-scale_y);
	vec2 sample_p=vec2(603.+dist.x/scale_x,476.+sample_y-.082*dist.x);
	float mask=band(dist.x,-44.,44.,10.)*band(center,-18.*scale_y-3.,19.*scale_y+4.,5.);
	// Leave the resting corner covered even on a narrow O. Keep samples
	// on the lit side of the jaw instead of bringing the outline into the cheek.
	sample_p.x=min(sample_p.x,min(640.,646.-.5*(sample_p.y-470.)));
	mask*=1.-smoothstep(39.,45.,dist.x+.48*dist.y);
	return mix(base,texture(word,sample_p*texel).rgb,mask*smoothstep(.002,.15,jaw));
}
