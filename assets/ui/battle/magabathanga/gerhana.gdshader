shader_type canvas_item;
render_mode unshaded;
uniform sampler2D backdrop : source_color, filter_linear, repeat_disable;
uniform float sec;
uniform float energy;
uniform float flash;
uniform float darkness;
uniform float zoom = 1.;
uniform float eclipse_in = 1.;
uniform float ebb;
uniform vec2 drift;
const vec2 aspect = vec2(1.7777778, 1.0);
const vec2 sun = vec2(0.4965, 0.270);
const vec3 blue = vec3(.07,.83,1.);
const vec3 fire = vec3(1.,.195,.045);

void fragment(){
	vec2 uv = (UV - 0.5)/zoom + 0.5 + drift;
	vec2 d = (uv - sun)*aspect;
	float r = length(d);
	float theta = atan(d.y,d.x+.000001);
	float sea = smoothstep(.561,.615,uv.y);
	float depth = max(0.,uv.y-.56);
	float swell = sin(18.*uv.x + sec*3. + 6.*sin(19.*depth-sec*2.));
	float ripple = sin(40./(.18+depth)+sec*6.+swell*1.5);
	vec2 flow = vec2(.009*swell+.004*ripple,.012*ripple+.011*swell)*sea*sqrt(depth);
	float sky = 1.-smoothstep(.37,.555,uv.y);
	float air = sky*smoothstep(.184,.32,r);
	flow += vec2(-d.y,d.x)*air*(.038*sin(2.2*sec-9.*r)+.015*sin(sec*3.+theta*3.));
	flow += vec2(.004*sin(uv.y*34.+sec*3.),.003*cos(d.x*31.-sec*2.))*air;
	vec3 c = texture(backdrop,clamp(uv+flow,.001,.999)).rgb;
	vec3 side = mix(blue,fire,smoothstep(-.26,.26,d.x));
	float corona = r-.180;
	float flame = .5+.25*cos(43.*theta+5.*sec-61.*r)+.25*sin(24.*theta-7.*sec+28.*r);
	float ray = exp(-abs(corona)*(17.+37.*flame))*smoothstep(-.004,.008,corona);
	c+=ray*(side+.44)*(.44+.78*energy);
	c+=side*.36*sea*pow(max(0.,ripple),7.)*smoothstep(.22,.88,swell);
	c*=1.-darkness;
	c+=vec3(1.,.83,.55)*flash/(1.+4.*r*r);
	c*=1.-.45*dot(UV-.5,UV-.5);
	// The sky opens between the pillars. After the impact the advancing
	// reflection sweeps down the paving to reveal the same courtyard.
	float front = length((UV-vec2(.51,.29))*aspect);
	float entry = smoothstep(front,front+.21,1.56*eclipse_in);
	float y = UV.y+.06*sin(6.28*UV.x)+.036*swell*sea+.011*ripple*sea;
	float horizon = mix(-.26,1.32,ebb);
	float fall = smoothstep(horizon-.095,horizon+.12,y);
	c += (side+.35)*exp(-abs(y-horizon)*44.)*sin(3.14159265*ebb);
	COLOR=vec4(c,entry*fall)*COLOR;
}
