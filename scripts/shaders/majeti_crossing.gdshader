shader_type canvas_item;
render_mode unshaded;
#include "res://scripts/shaders/majeti_wind.gdshaderinc"
// Each surface has independent local UVs. Sky and landmarks never sample deck space.
uniform int layer;
uniform float seconds;
uniform float sun;
uniform float bow_x;
varying vec4 tint;
void vertex(){ tint=COLOR; }

float peak(float x) { return pow(clamp(x,0.,1.),7.); }
float swell(float x,float t) {
	return .009*sin(18.*x-2.2*t+.4*sin(9.*x))+.004*sin(49.*x-3.8*t)+.0018*sin(112.*x+4.*t);
}
void fragment(){
	vec2 uv=UV;
	float t=seconds;
	float foam=0.;
	float coverage=1.;
	float light=0.;
	float sea=0.;
	if(layer==1 || layer==2 || layer==3 || layer==6){
		float edge=.695;
		if(layer==2) edge=.628;
		if(layer==6) edge=.548;
		if(layer==3){
			// Even the tallest crest starts below UV.y .76. Skip the clear
			// part before sampling noise and taking five texture samples.
			if(uv.y<.75) discard;
			float near_bow=exp(-pow(abs(uv.x-bow_x)*9.,2.));
			float crest=.832+swell(uv.x,t)*1.65-.034*near_bow*(.83+.35*sin(t*4.));
			float depth=uv.y-crest;
			if(depth<=-.0015) discard;
			coverage=smoothstep(-.0015,.0015,depth);
			foam=(1.-smoothstep(.0,.022,depth))*(.42+.22*sin(173.*uv.x+t*7.)+.17*sin(425.*uv.x-t*9.));
			uv.y=.739+depth*1.25;
			sea=1.;
		} else {
			sea=smoothstep(edge,edge+.032,uv.y);
			if(layer==6){
				// The beach is flipped by Sprite2D. Work in the original UVs.
				float shore=.582+.212*uv.x;
				sea*=smoothstep(.267,.35,uv.x)*(1.-smoothstep(shore-.045,shore,uv.y))
					*(1.-smoothstep(.633,.695,uv.x));
			}
		}
		if(sea>.0){
			float x=uv.x*64.;
			float z=(uv.y-edge)*80.;
			float cycle=sin(z-2.8*t+1.1*sin(x*.31+t*.63)+.34*sin(x*.73-.7*t));
			float chop=sin(2.36*z-4.59*t+1.4*sin(.64*x-t*1.12)+.49*sin(1.73*x+t));
			float ripple=sin(z*5.-t*6.+sin(x*1.57+t*2.4)*2.);
			float push=layer==3?1.4:(layer==6?.24:.77);
			uv+=vec2(.0032*chop+.005*cycle,.0052*cycle+.0015*chop+.0008*ripple)*sea*push;
			light+=(.12*peak(.62*chop+.38*ripple)+.19*peak(.74*cycle+.26*chop))*sea;
			foam+=.5*peak(.43*cycle+.43*chop+.14*ripple)*sea;
		}
	} else if(layer==4){
		// Isolated prow. Stretch is confined to canvas, loose cloth and hair.
		float s=UV.x;
		float cloth=(1.-smoothstep(.0,.21,abs(s-.23)))*(1.-smoothstep(.08,.28,UV.y));
		float ribbon=(1.-smoothstep(.0,.099,abs(s-.557)))*(1.-smoothstep(.012,.094,abs(uv.y-.19)));
		float mane=(1.-smoothstep(.0,.069,abs(s-.38)))*(1.-smoothstep(.0,.11,abs(uv.y-.42)));
		uv.y+=.003*cloth*sin(t*2.7+s*20.);
		uv+=vec2(-1.,1.78)*bend((.614-s)/.10,mix(silk_a,silk_b,smoothstep(.155,.19,uv.y)),.10,.145)*ribbon;
		uv+=vec2(-1.,1.78)*bend((.439-s)/.10,wind_hair,.10,.127)*mane;
		uv.x+=.003*cloth*sin(uv.y*19.-t*2.7);
		light=.07*peak(cos(uv.x*12.+uv.y*6.-t*1.65));
	} else if(layer==5){
		// Reflected caustics move beneath the three cast shadows. Rail stays rigid.
		float d=uv.x*18.+uv.y*16.-t*2.;
		light=.10*peak(sin(d+.6*sin(uv.x*45.+t*1.45)))+.046*sin(uv.y*29.+uv.x*10.+2.7*t);
		if(uv.y<.14) uv.x+=.002*sin(uv.y*62.+t*3.)*(1.-smoothstep(.02,.105,uv.y));
	}
	vec2 texel=TEXTURE_PIXEL_SIZE;
	uv=clamp(uv,texel*.5,1.-texel*.5);
	vec4 c=texture(TEXTURE,uv);
	if(layer==4 && c.a<=0.) discard;
	vec3 avg=(texture(TEXTURE,uv+vec2(texel.x,0)).rgb+texture(TEXTURE,uv-vec2(texel.x,0)).rgb+
			texture(TEXTURE,uv+vec2(0,texel.y)).rgb+texture(TEXTURE,uv-vec2(0,texel.y)).rgb)*.25;
	c.rgb+=clamp(.46*(c.rgb-avg),vec3(-.04),vec3(.04));
	c.rgb=mix(c.rgb,vec3(.93,1.,1.),clamp(foam,0.,1.));
	c.rgb+=vec3(1.,.88,.61)*light*(.29+.78*c.r);
	c.rgb+=vec3(1.,.77,.43)*sun;
	COLOR=c*tint*vec4(1.,1.,1.,coverage);
}
