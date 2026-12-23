shader_type canvas_item;
render_mode unshaded;

// The crest spreads from the opening between the two pillars. Project the
// ripples onto the paving, so their wavelength grows nearer the camera.
uniform sampler2D coast : source_color, filter_linear, repeat_disable;
uniform float sec;
uniform float zoom = 1.;
uniform vec2 pan;
uniform vec2 ember;
uniform float heat;
uniform float reach;
uniform float wet;
uniform float dusk;

void fragment(){
	vec2 uv = (UV - .5 - pan) / zoom + .5;
	float x = (uv.x-.516)*1.778;
	float z = max(uv.y-.422,0.);
	float depth = .13+z;
	float v = log(1.+7.8*z);
	float u = x/depth;
	float h = sin(21.*v+u*3.-6.2*sec+.54*sin(6.*u+sec));
	float a = sin(44.*v-5.*u-8.*sec+h);
	float b = cos(62.*v+7.*u-10.*sec+1.4*a);
	float c = sin(130.*v+5.*u+2.8*h-13.*sec);
	float slope = .56*h+.34*a+.16*b+.09*c;
	vec2 flow = vec2(.016*(b+a),.045*slope)*depth;
	vec2 reflected = vec2(uv.x,.421-z*.81)+flow;
	vec3 sky = texture(coast,reflected).rgb;
	vec3 paving = texture(coast,uv+.116*flow).rgb;
	float radial = length(vec2(x*.57,z))+h*.011+b*.004;
	float front = radial-reach;
	float pool = (1.-smoothstep(-.026,.004,front))*smoothstep(0.,.034,z);
	float lip = exp(-abs(front)*128.)*(.51+.29*a+.2*c);
	float glint = smoothstep(.67,1.05,slope)*(.27+.58*max(0.,c));
	vec3 foam = vec3(.57,1.,.99);
	vec3 water = mix(paving*vec3(.45,.73,.79),sky*vec3(.54,.94,1.26),.47+.16*h);
	water += mix(vec3(.01,.13,.24),vec3(.03,.36,.41),.5+.46*h);
	water += foam*(lip*1.6+glint*.69);
	float stripe = abs(UV.x-ember.x+flow.x+flow.y*.6);
	float fire = exp(-stripe*13.)*(.65+.31*a+.23*c);
	water = mix(water,water*vec3(.82,.31,.41),dusk);
	water += heat*vec3(1.,.34,.055)*fire*(.72+glint)*smoothstep(.59,.79,UV.y);
	COLOR = vec4(water,wet*pool);
}

