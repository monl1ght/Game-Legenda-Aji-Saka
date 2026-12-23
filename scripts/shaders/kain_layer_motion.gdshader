shader_type canvas_item;
render_mode unshaded;

uniform int motion = 0;
uniform vec2 lips = vec2(0.75, 0.26);
uniform vec2 mouth_size = vec2(0.035, 0.025);
uniform float time_in_shot = 0.0;
uniform float travel = 0.0;
uniform float voice = 0.0;
uniform float width_cue = 0.0;
uniform vec3 acting=vec3(0.); // neck rotation, weight transfer, eyelid closure
uniform float surf = 0.0;
uniform vec2 steps = vec2(0.0);
uniform sampler2D closed_mouth : source_color, filter_linear, repeat_disable;
uniform sampler2D laugh_pose : source_color, filter_linear, repeat_disable;

varying vec4 tint;
varying vec4 v_vals;

void vertex() {
	tint = COLOR;
	v_vals = vec4(0.0);
	if (motion == 1) {
		v_vals = vec4(sin(time_in_shot * 2.0) * 0.003, sin(time_in_shot * 2.5) * 0.005, 0.0, 0.0);
	} else if (motion == 11) {
		v_vals = vec4(sin(steps.x * 3.14159265), abs(sin(steps.y * 3.14159265)), 0.0, 0.0);
	} else if (motion == 2 || motion == 8 || motion == 13) {
		float closure = 1.0 - smoothstep(0.13, 0.30, voice);
		float laugh_t = (motion == 13 && time_in_shot < 2.68)
			? (smoothstep(0.10, 0.27, voice) * (1.0 - smoothstep(2.13, 2.68, time_in_shot)))
			: 0.0;
		v_vals = vec4(sin(time_in_shot * 1.9) * 0.0028, closure, laugh_t, 0.0);
	}
}

// Work in portrait space. The neck is the parent of both eyes and of all mouth states.
vec2 lean(vec2 p,vec2 pivot,float angle){
	vec2 q=(p-pivot)*vec2(1.77778,1.);
	return pivot+(mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*q)/vec2(1.77778,1.);
}
vec2 lids(vec2 p,vec2 center,float slope,float height,float width){
	vec2 d=p-center;
	float y=d.y-slope*d.x;
	float w=1.-smoothstep(.71,1.,abs(d.x)/width);
	float reach=1.-smoothstep(.38,1.,abs(y)/height);
	p.y+=y*min(2.65,acting.z*2.65)*reach*w;
	return p;
}
void fragment() {
	vec2 p = UV;
	float face_mask = 0.0;
	if (motion == 1) {
		// Torches and silhouettes stay on separate layers. Feet keep their base at rest.
		float aji = 1.0 - smoothstep(0.34, 0.48, p.x);
		float prabu = smoothstep(0.48, 0.64, p.x);
		float upper = 1.0 - smoothstep(0.43, 0.81, p.y);
		float hand = 1.0 - smoothstep(0.015, 0.073, length((p - vec2(0.534, 0.340)) * vec2(1.0, 0.66)));
		float offered = 1.0 - smoothstep(0.035, 0.078, abs(p.x - 0.46));
		float folds = offered * smoothstep(0.25, 0.44, p.y);
		p -= vec2(-travel * hand + folds * 0.006 * sin(time_in_shot * 4.3 - p.y * 10.0),
			upper * (aji * v_vals.x + prabu * v_vals.y));
	} else if (motion == 9 || motion == 10) {
		// Move the painted grip with its sleeve. Let the free cloth trail behind the hand.
		bool lifting = motion == 9;
		float arm = smoothstep(0.41, 0.62, p.x);
		float loose = smoothstep(0.50, 0.66, p.y) * (lifting ? (1.0 - smoothstep(0.66, 0.75, p.x)) : smoothstep(0.69, 0.82, p.x));
		vec2 gesture = lifting ? vec2(0.064, -0.041) : vec2(0.024, 0.084);
		p -= travel * arm * gesture;
		p.x -= loose * arm * sin(time_in_shot * 6.2 - p.y * 8.0) * 0.016;
		if (lifting) {
			vec2 closed_lips = (p - vec2(0.376, 0.555)) / vec2(0.035, 0.045);
			face_mask = 1.0 - smoothstep(0.81, 1.15, length(closed_lips));
		}
	} else if (motion == 11) {
		// The space between the boots lets each planted leg hold while the other steps back.
		float split = mix(0.59 + steps.x * 0.045, 0.51, smoothstep(0.03, 0.40, p.y));
		float back_leg = smoothstep(split - 0.022, split + 0.022, p.x);
		float lift = max(0.,mix(v_vals.x, v_vals.y, back_leg));
		p -= vec2(mix(steps.x * 0.073, steps.y * 0.095, back_leg), -lift * 0.082);
	} else if (motion == 2 || motion == 8 || motion == 13) {
		// Blend drawn lip shapes while leaving the jaw, nose and outline in place.
		float breath = v_vals.x;
		float now=time_in_shot;
		bool aji=motion==2;
		bool cliff=motion==8;
		vec2 neck=aji?vec2(.361,.479):(cliff?vec2(.728,.431):vec2(.772,.373));
		float upper=1.-smoothstep(neck.y-.055,neck.y+.31,p.y);
		float head=1.-smoothstep(neck.y-.087,neck.y+.057,p.y);
		head*=1.-smoothstep(.126,.25,abs(p.x-neck.x));
		p.x-=acting.y*upper;
		p.y-=(.0036*sin(now*2.65)+.003*voice)*upper;
		p=lean(p,neck,head*(acting.x+.007*voice));
		// Loose hair lags behind the crown and the shoulder. The anchored roots never flutter.
		float wind=sin(now*2.38)+.32*sin(now*4.43+.7);
		if(aji){
			float tips=(1.-smoothstep(.25,.335,p.x))*(1.-smoothstep(.39,.46,p.y));
			p.y+=.008*tips*(sin(now*3.7+16.*p.x)+.36*wind);
			float folds=smoothstep(.63,.97,p.x)*smoothstep(.56,.74,p.y);
			p.y+=folds*(.022*sin(now*4.-p.x*12.)+.012*wind);
			p=lids(p,vec2(.373,.251),.20,.022,.024);
			p=lids(p,vec2(.429,.275),.22,.017,.013);
		}else{
			float lock=(1.-smoothstep(.48,.69,p.x))*smoothstep(.23,.35,p.y)*(1.-smoothstep(.42,.57,p.y));
			float tips=smoothstep(.831,.971,p.x)*(1.-smoothstep(.44,.65,p.y));
			p.y+=lock*(.016*sin(now*3.18+13.*p.x)+.009*wind)+tips*.012*sin(now*3.42-p.x*14.);
			if(cliff){
				p=lids(p,vec2(.688,.251),.36,.017,.019);
				p=lids(p,vec2(.742,.264),.08,.020,.026);
			}else{
				p=lids(p,vec2(.717,.190),-.20,.019,.023);
				p=lids(p,vec2(.772,.181),.09,.018,.019);
			}
		}
		if (motion == 13) {
			float cloth = smoothstep(0.41,0.65,p.y)*(1.0-smoothstep(0.43,0.71,p.x));
			p.x -= travel*cloth;
			p.y += cloth * (0.006*sin(time_in_shot*5.4 - p.x*10.0) + travel*0.31);
			p.y += 0.012*v_vals.z*(1.0-smoothstep(0.27,0.55,p.y));
		}
		p.y -= (voice * 0.002 - breath) * smoothstep(max(0.44, lips.y + 0.10), 0.77, p.y);
		vec2 q = (p - lips) / mouth_size;
		// Register the drawn mouth at the upper lip. The lower lip follows each syllable.
		float jaw = (1.0 - smoothstep(0.55, 1.65, length(q))) * smoothstep(-0.5, 0.68, q.y);
		p.y += jaw * mouth_size.y * 0.63 * (1.0 - voice) * smoothstep(0.05, 0.27, voice);
		float vowel = width_cue * smoothstep(0.02,0.48,voice) * (1.0 - smoothstep(0.62,1.48,length(q)));
		p.x += q.x * mouth_size.x * (0.08 * jaw * sin(voice * 3.14159) - 0.158*vowel);
		p.y += q.y * mouth_size.y * 0.23*vowel;
		face_mask = 1.0 - smoothstep(0.82, 1.42, length(q));
		if (motion == 8) {
			float loose_cloth = (1.0 - smoothstep(0.23, 0.33, p.x)) * smoothstep(0.38, 0.57, p.y);
			p.y -= loose_cloth * sin(time_in_shot * 3.4 - p.x * 14.0) * 0.006;
		}
	} else if (motion == 3) {
		// Shift the shoulder and fabric while holding a braced stance with locked feet.
		float upper_body = (1.0 - smoothstep(0.49, 0.85, p.y)) * smoothstep(0.17, 0.63, p.x);
		float cloth = (1.0 - smoothstep(0.29, 0.43, p.x))
			* (1.0 - smoothstep(0.17, 0.23, abs(p.y - 0.34)));
		float tail = smoothstep(0.70, 0.95, p.x) * (1.0 - smoothstep(0.67, 0.86, p.y));
		p -= vec2(upper_body * travel, tail * sin(time_in_shot * 3.1 - p.x * 8.0) * 0.009
			+ cloth * sin(time_in_shot * 4.7 - p.x * 15.0) * 0.010);
	} else if (motion == 6) {
		float flutter = sin(p.x * 24.0 - time_in_shot * 7.7) * 0.013;
		float tuck = sin(p.x * 15.0 - time_in_shot * 4.9) * 0.007;
		p.y += flutter + tuck;
		p.x -= travel * sin(UV.x * 3.14159265);
	} else if (motion == 7) {
		float cloth = smoothstep(0.43, 0.59, p.x) * (1.0 - smoothstep(0.66, 0.74, p.x));
		float wind = sin(p.x * 18.0 - time_in_shot * 3.4);
		float tail = smoothstep(0.72, 0.83, p.x) * (1.0 - smoothstep(0.82, 0.89, p.y));
		float pull = cloth * (1.0 - smoothstep(0.66, 0.92, p.y));
		p.x -= travel * 0.63 * pull;
		p.y -= (0.005 + travel * 0.19) * cloth * wind + tail * 0.008 * wind;
	} else if (motion == 4) {
		float tail = 1.-smoothstep(.02,.69,p.x);
		p.y+=.031*tail*sin(p.x*10.+time_in_shot*5.);
		p.x+=.009*tail*cos(p.x*10.+time_in_shot*5.);
	} else if (motion == 5) {
		float flame = max(1.0 - smoothstep(0.025, 0.055, length((p - vec2(0.327, 0.55)) * vec2(1.0, 0.57))),
			1.0 - smoothstep(0.025, 0.055, length((p - vec2(0.943, 0.55)) * vec2(1.0, 0.57))));
		p.x += flame * sin(p.y * 68.0 - time_in_shot * 10.4) * 0.0061;
		p.y += flame * sin(p.x * 109.0 + time_in_shot * 8.8) * 0.005;
	}
	float bounds = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	vec4 c = texture(TEXTURE, clamp(p, vec2(0.0), vec2(1.0)));
	c.a *= bounds;
	if (c.a <= 0.002) {
		discard;
	}
	if (motion == 1 || motion == 9 || motion == 10 || motion == 11) {
		// Suppress the faint matte outside the ink while retaining an antialiased contour.
		float alpha = c.a;
		if (motion == 1 && p.x > 0.504 && p.x < 0.584 && p.y > 0.291 && p.y < 0.385 && alpha > 0.12 && alpha < 0.97) {
			vec2 offset = TEXTURE_PIXEL_SIZE * 0.60;
			float horizontal = min(texture(TEXTURE, p - vec2(offset.x, 0.0)).a, texture(TEXTURE, p + vec2(offset.x, 0.0)).a);
			float vertical = min(texture(TEXTURE, p - vec2(0.0, offset.y)).a, texture(TEXTURE, p + vec2(0.0, offset.y)).a);
			alpha = min(alpha, mix(min(horizontal, vertical), alpha, 0.36));
		}
		c.a = alpha * smoothstep(0.12, 0.76, alpha);
	}
	if (motion == 7) {
		float sunlight = 1.0 - smoothstep(0.51, 0.91, p.x + p.y * 0.12);
		c.rgb *= mix(vec3(0.82, 0.79, 0.81), vec3(1.01, 0.97, 0.94), sunlight);
		c.a = smoothstep(0.045, 0.98, c.a);
	}
	if (face_mask > 0.0) {
		vec4 rest = texture(closed_mouth, p);
		c.rgb = mix(c.rgb, rest.rgb, face_mask * (motion == 9 ? 1.0 : v_vals.y) * rest.a);
	}
	if (v_vals.z > 0.0) {
		vec2 cheeks = (p - vec2(0.751, 0.225)) / vec2(0.073, 0.095);
		float performance = (1.0 - smoothstep(0.73, 1.0, length(cheeks))) * v_vals.z;
		if (performance > 0.0) {
			c.rgb = mix(c.rgb, texture(laugh_pose, p).rgb, performance);
		}
	}
	if (surf > 0.0) {
		// A moving, irregular waterline obscures the lower part of the silhouette.
		float line = surf + sin(p.x * 26.0 - time_in_shot * 4.4) * 0.010;
		float foam = (1.0 - smoothstep(0.0, 0.015, abs(p.y - line + 0.007)))
			* smoothstep(0.52, 0.97, sin(p.x * 170.0 + time_in_shot * 3.2));
		c.rgb = mix(c.rgb, vec3(0.62, 0.77, 0.81), foam * 0.22);
		c.a *= 1.0 - smoothstep(line - 0.018, line + 0.018, p.y);
	}
	COLOR = c * tint;
}
