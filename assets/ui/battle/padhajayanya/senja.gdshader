shader_type canvas_item;
render_mode unshaded;

// Atlas crop and camera are separate so highlights stay registered to the painted horizon.
uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform vec4 crop = vec4(0.0,0.0,1.0,1.0);
uniform vec4 camera = vec4(0.0,0.0,1.0,1.0);
uniform vec2 sun;
uniform float sec;
uniform float sea;
uniform float light;
uniform float shade;
uniform float steel;
uniform float divide;
uniform vec2 contact;
uniform float shock;

void fragment(){
	vec2 q = camera.xy + UV * camera.zw;
	vec2 ray = (UV-contact)*vec2(1.77778,1.0);
	float radius = length(ray);
	float front = radius-shock*2.0;
	float ripple = (1.0-smoothstep(0.0,0.083,abs(front))) * (1.0-smoothstep(0.15,0.86,shock));
	q += normalize(ray+vec2(0.00001)) * ripple * 0.009 * step(0.001,shock);
	vec2 local = (q-sun)*vec2(1.77778,1.0);
	float water = sea * smoothstep(0.002,0.014,local.y)*(1.0-smoothstep(0.042,0.085,local.y))
		* (1.0-smoothstep(0.124,0.174,abs(local.x)));
	float waves = sin(q.y*342.0-sec*4.7 + sin(sec*2.1+q.x*128.0)*1.5);
	q.y += water*0.0028*waves;
	vec3 c = texture(plate,crop.xy+clamp(q,vec2(0.001),vec2(0.999))*crop.zw).rgb;
	float mask = smoothstep(0.19,0.46,c.r)*sea;
	float shaft = sin(21.0*local.x/(0.32+abs(local.y))+sec*0.74+sin(4.0*local.y+sec*0.52));
	c += vec3(1.0,0.61,0.19)*light*(0.25/(1.0+75.0*dot(local,local)) + mask*(shaft+1.0)*0.023);
	c += vec3(1.0,0.84,0.59)*water*max(0.0,waves)*0.21;
	c *= 1.0-shade*(1.0-smoothstep(0.18,0.81,UV.x));
	if(steel>0.0){
		float u = q.x + q.y*0.43-steel;
		float band = smoothstep(-0.24,0.0,u)*(1.0-smoothstep(0.0,0.12,u));
		c += vec3(0.94,0.72,0.41)*(band*0.53+0.24/(1.0+u*u*4100.0))*smoothstep(0.12,0.6,c.r);
	}
	if(divide>0.0){
		float side = dot(ray,vec2(0.415,0.91));
		float sky = 1.0-smoothstep(0.52,0.9,UV.y);
		vec3 tint = mix(vec3(0.49,0.62,1.42),vec3(1.56,1.01,0.64),smoothstep(-0.02,0.02,side));
		c *= mix(vec3(1.0),tint,divide*sky);
		c += vec3(1.0,0.47,0.09)*divide*(0.052/(0.07+abs(side))*0.72 + ripple*0.23);
	}
	vec2 edge = UV-0.5;
	c *= 1.0-0.38*dot(edge,edge);
	COLOR = vec4(c,1.0)*COLOR;
}
