shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 contact;
uniform float age;
uniform bool guarded;

// Quench the image into ink and gilt at contact, then refract only the
// moving rim. All distances are measured in the battle's design space.
void fragment() {
	vec2 size = vec2(1280.,720.);
	vec2 p = UV * size - contact;
	float r = length(p);
	vec2 dir = p / max(r,1.);
	float u = clamp((age-.046)/.64,0.,1.);
	float radius = 36. + 1050.*(1.-pow(1.-u,1.65));
	float reach = smoothstep(.035,.092,age)*(1.-smoothstep(.31,.68,age));
	float rim = (r-radius)/48.;
	float wave = reach * exp(-rim*rim);
	vec2 d = dir*wave/size;
	vec3 col = texture(scene,SCREEN_UV-d*9.).rgb;
	col.r = texture(scene,SCREEN_UV-d*12.).r;
	col.b = texture(scene,SCREEN_UV-d*6.).b;
	vec3 gold = guarded ? vec3(.41,.86,1.) : vec3(1.,.51,.09);
	vec3 ember = guarded ? vec3(.11,.34,.59) : vec3(.92,.055,.11);
	float strike = 1.-smoothstep(.022,.086,age);
	float value = dot(col,vec3(.26,.59,.15));
	vec3 print_ink = mix(vec3(.036,.012,.066),ember*.53,smoothstep(.41,.48,value));
	print_ink = mix(print_ink, gold,smoothstep(.63,.70,value));
	print_ink = mix(print_ink,vec3(1.,.98,.81),smoothstep(.80,.86,value));
	col = mix(col,print_ink,strike*.91);
	float across = abs(dot(p,vec2(.315,.949)));
	float edge = 1.-smoothstep(.045,.244,age);
	float beam = 1.-smoothstep(1.,3.+strike*4.,across);
	col += edge*(beam*vec3(1.,1.,.83)+gold*.6*exp(-across*.045));
	col += wave * (.07+exp(-abs(rim)*9.)*.44)*gold;
	COLOR = vec4(col,1.);
}
