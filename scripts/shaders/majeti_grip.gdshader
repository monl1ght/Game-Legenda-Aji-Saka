shader_type canvas_item;
render_mode unshaded;
// Both passes of the receiving palm share the same joint positions.
// The far fingers move behind the sheath while the thumb closes in front.
uniform float finger_angle;
uniform float thumb_angle;
varying float palm;
void vertex(){
	palm=1.-step(.5,COLOR.r);
}
vec2 hinge(vec2 at,vec2 pivot,float angle){
	vec2 r=at-pivot;
	float sn=sin(angle);
	float cs=cos(angle);
	return pivot+vec2(r.x*cs+r.y*sn,-r.x*sn+r.y*cs);
}
void fragment(){
	if(palm>.5){
		vec2 p=UV/TEXTURE_PIXEL_SIZE;
		float far_side=(1.-smoothstep(320.,504.,p.x))*smoothstep(390.,487.,p.y);
		float digits=1.-smoothstep(180.,333.,p.x);
		p=hinge(p,vec2(414.,618.),finger_angle*far_side);
		p=hinge(p,vec2(251.,607.),.42*finger_angle*far_side*digits);
		float inside=(1.-smoothstep(380.,452.,p.y))*(1.-smoothstep(595.,779.,p.x));
		p=hinge(p,vec2(693.,391.),thumb_angle*inside);
		p=hinge(p,vec2(541.,355.),.45*thumb_angle*inside*(1.-smoothstep(490.,579.,p.x)));
		COLOR=texture(TEXTURE,p*TEXTURE_PIXEL_SIZE);
	}
}
