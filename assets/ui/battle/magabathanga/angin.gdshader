shader_type canvas_item;
render_mode unshaded;
uniform float seconds;

void fragment() {
	vec2 uv = UV;
	// Free locks stream left. The root, brow, eyes and jaw remain anchored.
	float lock = (1.0-smoothstep(0.24,0.46,uv.x))*smoothstep(0.04,0.27,uv.y)*(1.0-smoothstep(0.78,0.94,uv.y));
	float gust = 5.6*seconds+9.4*uv.x+6.8*uv.y;
	uv.y += lock*(0.018*sin(gust)+0.005*sin(1.87*gust-18.0*uv.y));
	uv.x += lock*0.005*cos(gust+1.6);
	vec4 ink = texture(TEXTURE,uv);
	float ray = uv.y + 0.41*uv.x - 0.37 - 0.43*seconds;
	float caustic = exp(-abs(ray)*19.0);
	ink.rgb += ink.rgb*vec3(0.14,0.27,0.31)*caustic;
	ink.rgb += vec3(0.04,0.16,0.22)*lock*max(0.,sin(gust*0.65))*ink.r;
	COLOR = ink;
}
