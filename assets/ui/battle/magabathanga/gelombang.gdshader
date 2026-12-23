shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 point;
uniform float age;
uniform float force;
uniform float charge;
uniform float sec;
uniform sampler2D burst_map : source_color, filter_linear, repeat_disable;
uniform float blast = -1.;

void fragment(){
	vec2 extent=vec2(1280.,720.);
	vec2 d=UV*extent-point;
	float r=length(d);
	vec2 n=d/max(r,1.);
	float a=atan(d.y,d.x+.001);
	float pulse=clamp(age/.67,0.,1.);
	float radius=22.+965.*(1.-pow(1.-pulse,1.68));
	float rim=(r-radius)/49.;
	float energy=force*(1.-smoothstep(.23,.66,age));
	float wave=exp(-rim*rim)*energy;
	vec2 flow=n/extent*(wave*10.+charge*1.4*sin(.047*r-sec*19.)*exp(-r*.002));
	vec3 c=texture(scene,SCREEN_UV-flow).rgb;
	c.r=texture(scene,SCREEN_UV-flow*1.29).r;
	c.b=texture(scene,SCREEN_UV-flow*.66).b;
	vec3 tint=mix(vec3(.12,.85,1.),vec3(1.,.16,.045),.5+.5*cos(a*3.-r*.013+sec*5.));
	float hit=(1.-smoothstep(.018,.076,age))*force;
	float light=dot(c,vec3(.22,.68,.10));
	vec3 ink=mix(vec3(.016,.009,.049),tint*.71,smoothstep(.42,.48,light));
	ink=mix(ink,vec3(1.,.949,.77),smoothstep(.69,.77,light));
	c=mix(c,ink,hit*.82);
	c+=wave*(.085+.62*exp(-abs(rim)*9.))*tint;
	if(charge>0.){
		float arc=r-(138.+26.*sin(3.*a+sec*8.)+11.*sin(7.*a-sec*9.));
		float spiral=exp(-abs(arc)*.031)+.47*exp(-abs(arc-43.)*.058);
		float ray=pow(.5+.5*cos(29.*a+sec*5.+sin(14.*a+sec*12.)),13.);
		c+=charge*(tint*.48+.11)*(.12*spiral+.48*ray)*exp(-r*.0017);
	}
	c+=vec3(1.,.89,.63)*(charge+.43*energy)*exp(-r*.018);
	// The two elements braid into the same compressed core. Its radius
	// tracks the erosion of the heads, so no gap opens before ignition.
	if(blast>-.4 && blast<.18){
		float fusion=smoothstep(-.38,-.015,blast);
		float strength=smoothstep(-.40,-.22,blast)*(1.-smoothstep(.03,.18,blast));
		float radius_in=17.+130.*fusion;
		float turn=2.05*exp(-r*.011)*sin(fusion*2.9)+.11*sin(a*7.-20.*blast);
		vec2 swirl=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*d;
		vec2 uv=vec2(.482,.664)+swirl/vec2(658.,612.)*(1.20-.25*fusion);
		vec4 paint=texture(burst_map,clamp(uv,.001,.999));
		float veins=dot(paint.rgb,vec3(.23,.66,.11));
		float phase=sin(11.*a-27.*blast+.032*r+4.*veins);
		float flicker=sin(21.*a-23.*blast+sin(.071*r+5.*a));
		float edge=r-radius_in*(.92+.095*phase+.066*flicker+.17*veins);
		float cover=1.-smoothstep(-33.,48.,edge);
		float crest=1.-smoothstep(0.,.088,abs(phase));
		vec3 element=mix(vec3(.03,.62,1.),vec3(1.,.16,.018),smoothstep(-62.,62.,swirl.x));
		vec3 hot=vec3(1.,.93,.72);
		float ions=exp(-abs(swirl.x+9.*phase)*.065);
		float inner=exp(-r/(14.+46.*fusion));
		vec3 core=mix(element*.53,paint.rgb,paint.a)*1.13;
		core+=hot*(.61*ions+.22*crest+1.06*inner)+element*(.17+.18*flicker);
		float ground=smoothstep(18.,109.,d.y)*smoothstep(15.,90.,abs(d.x));
		float weight=strength*(1.-ground*.98);
		c=mix(c,core,weight*cover);
		c+=weight*(.47+element)*exp(-abs(edge)*.033)*(.27+.25*flicker);
	}
	// A pressure front erupts from the painted white-hot core, outruns the
	// heavier plumes and sheds its centre before the first glyph is born.
	if(blast>=0. && blast<.96) {
		float t=blast;
		float open=1.-pow(1.-clamp(t/.54,0.,1.),2.38);
		float body=1.-smoothstep(.35,.9,t);
		float spurt=smoothstep(.004,.115,t);
		float angle=a;
		float corrugation=sin(13.*angle+sec*15.+sin(7.*angle-9.*sec));
		float jet=cos(25.*angle-13.*t+sin(6.*angle+3.*t));
		float reach=61.+open*943.;
		float x=r+(corrugation*24.+jet*16.)*open;
		float feather=1.-smoothstep(.51*reach,reach,x);
		float gap=smoothstep(.27,.91,t)*871.;
		float clear=mix(1.,smoothstep(gap-148.,gap+103.,x),smoothstep(.29,.45,t));
		vec2 scale=vec2(165.+1660.*open,132.+918.*open);
		vec2 local=d/scale;
		vec2 tex=local+vec2(.482,.664);
		vec2 uv=clamp(tex,.001,.999);
		vec4 foam=texture(burst_map,uv);
		vec2 bounds=min(tex,1.-tex);
		float limit=smoothstep(.0,.052,min(bounds.x,bounds.y));
		float mask=limit*feather*body*clear*spurt;
		// Reserve the lower side silhouettes and their trajectories.
		float ground=smoothstep(-47.,68.,d.y)*smoothstep(21.,91.+72.*open,abs(d.x));
		mask*=1.-.98*ground;
		c=mix(c,foam.rgb,mask*foam.a);
		vec3 hue=mix(vec3(.08,.69,1.),vec3(1.,.18,.032),smoothstep(-52.,52.,d.x));
		float eject=exp(-abs(x-reach*.72)*.018)*open*body;
		float lance=pow(max(0.,jet),12.)*exp(-r*.0024)*spurt*body;
		c+=(hue+.49)*(.72*lance+.51*eject)*clear*(1.-ground);
		c+=vec3(1.,.81,.47)*exp(-r/(31.+128.*open))*(1.-smoothstep(.07,.39,t))*.85;
	}
	COLOR=vec4(c,1.);
}
