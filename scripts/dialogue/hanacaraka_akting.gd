extends RefCounted
## Staging in original 1672×941 cel coordinates. Origin at the ear, angles
## in radians. No accumulated time, so replays, frame stepping and seeks agree.
const ROOT := "res://assets/cinematics/hanacaraka_senja/"
const MATTES := {
	"call":ROOT+"batas_call.svg", "shock":ROOT+"batas_shock.svg",
	"turn":ROOT+"batas_turn.svg", "jeda":ROOT+"batas_jeda.svg",
	"oath":ROOT+"batas_oath.svg", "palace":ROOT+"batas_palace.svg",
	"wet":ROOT+"batas_wet.svg", "cry":ROOT+"batas_cry.svg",
	"seat":ROOT+"batas_seat.svg"
}
const SHOUT := ROOT+"batas_seru.svg"
const BACK := {
	"call":"pantai_sunyi", "shock":"teluk_barat", "turn":"pelataran", "jeda":"pelataran",
	"oath":"rimbun","palace":"pendapa","wet":"ombak_senja","cry":"karang","seat":"rumput"
}
const EYES := {"seat":"teduh","wet":"terpejam","palace":"takzim","grief":"speak","call":"seru","oath":"janji_tutup"}
const ORIGIN := {
	"call":Vector2(579,350), "shock":Vector2(1369,310), "turn":Vector2(1155,220),
	"jeda":Vector2(1138,255), "oath":Vector2(1331,365), "palace":Vector2(1198,299),
	"wet":Vector2(455,270), "cry":Vector2(597,342), "seat":Vector2(408,295)
}

static func pulse(t:float, at:float, w:float) -> float:
	return exp(-pow((t-at)/w,2.))

static func hold(t:float, start:float, close:float, release:float, end:float) -> float:
	return smoothstep(start,close,t)*(1.-smoothstep(release,end,t))

static func eyelid(id:String,t:float) -> float:
	match id:
		"call":return hold(t,5.697,5.795,6.53,6.715)
		"grief":return hold(t,36.90,37.05,37.21,37.39)+hold(t,46.25,46.42,46.81,47.12)+smoothstep(47.98,48.29,t)
		"wet":return hold(t,105.16,105.35,105.49,105.83)+hold(t,108.06,108.35,108.72,109.06)+smoothstep(110.05,110.54,t)
		"oath":return hold(t,76.99,77.115,77.45,77.74)+hold(t,79.51,79.59,79.605,79.765)
		"palace":return hold(t,84.67,84.76,84.83,84.99)+smoothstep(86.68,86.93,t)
		"seat":return hold(t,295.71,295.84,296.17,296.4)+hold(t,300.18,300.28,300.35,300.5)+hold(t,303.32,303.54,303.81,304.09)
		"look":return hold(t,295.03,295.13,295.18,295.34)+hold(t,296.50,296.62,296.77,297.04)+hold(t,301.76,301.92,302.22,302.43)
		"vow":return 1.-smoothstep(273.71,273.98,t)+hold(t,275.90,276.03,276.12,276.36)
	return 0.

# X/Y and rotation describe the head. W moves the collar and supporting
# shoulder. Each breath has an attack, suspension and release independent of VO.
static func pose(id:String,t:float) -> Vector4:
	match id:
		"call":
			var inhale:=pulse(t,5.21,.28)
			var call:=hold(t,5.39,5.98,6.26,6.94)
			var out:=smoothstep(6.24,7.07,t)
			return Vector4(-13.*inhale+22.*call+5.*out,-9.*inhale-11.*call+11.*out,-.024*inhale-.054*call+.019*out,-16.*inhale+9.*out-4.*call)
		"shock":
			var gasp:=pulse(t,20.76,.245)+.94*pulse(t,26.81,.215)
			var down:=smoothstep(20.80,22.12,t)+.64*smoothstep(22.33,23.83,t)
			var search:=pulse(t,22.42,.29)
			return Vector4(17.*gasp-7.*down-7.*search,-16.*gasp+9.*down-5.*search,.029*gasp-.026*down-.008*search,-9.*gasp+6.*down)
		"turn":
			var see:=smoothstep(55.54,56.51,t)
			var breath:=pulse(t,56.77,.24)+.46*pulse(t,58.39,.22)
			var buckle:=smoothstep(57.63,58.89,t)
			return Vector4(33.-37.*see-27.*buckle,16.-20.*see-5.*breath+33.*buckle,.062-.068*see-.091*buckle,8.-7.*see-9.*breath+16.*buckle)
		"jeda":
			var reach:=1.-smoothstep(65.86,66.89,t)
			var catch:=pulse(t,67.34,.19)+.65*pulse(t,67.64,.13)
			var fall:=smoothstep(68.01,69.46,t)
			return Vector4(22.*reach-8.*fall,-32.*reach-5.*catch+20.*fall,.079*reach+.014*catch-.056*fall,-10.*reach-9.*catch+13.*fall)
		"oath":
			var nod:=hold(t,76.66,77.32,77.44,78.22)
			var answer:=smoothstep(77.83,79.44,t)
			var chin:=pulse(t,76.16,.24)+pulse(t,78.44,.17)
			return Vector4(-17.*nod+8.*answer,27.*nod-8.*answer-4.*chin,-.102*nod+.036*answer+.012*chin,9.*nod-8.*pulse(t,77.80,.32)+5.*answer)
		"palace":
			var salute:=hold(t,84.36,84.83,84.85,85.4)
			var bow:=smoothstep(86.47,87.68,t)
			var settle:=smoothstep(87.68,88.53,t)
			var inhale:=pulse(t,85.17,.29)+.67*pulse(t,89.56,.59)
			return Vector4(-9.*salute-58.*bow+5.*settle,13.*salute+74.*bow-9.*settle-5.*inhale,-.044*salute-.235*bow+.024*settle,6.*salute+22.*bow-5.*settle-8.*inhale)
		"wet":
			var loss:=smoothstep(104.78,106.48,t)
			var break_down:=smoothstep(107.31,108.43,t)
			var inhale:=pulse(t,105.54,.27)+.7*pulse(t,107.01,.17)+pulse(t,108.68,.26)
			var give:=smoothstep(109.66,110.95,t)
			return Vector4(11.-9.*loss+7.*break_down+17.*give,-13.+13.*loss+10.*break_down-6.*inhale+25.*give,-.032+.034*loss+.019*break_down-.012*inhale+.053*give,-12.*inhale+6.*break_down+10.*give)
		"cry":
			var sob:=pulse(t,111.36,.20)+.64*pulse(t,111.84,.20)+.72*pulse(t,112.95,.21)+.88*pulse(t,113.45,.18)+.48*pulse(t,114.64,.18)
			var release:=smoothstep(110.94,112.39,t)+.73*smoothstep(113.54,115.79,t)
			return Vector4(-10.+10.*release-4.*sob,-17.+20.*release-8.*sob,-.036+.04*release-.009*sob,11.*release-19.*sob)
		"seat":
			var respond:=hold(t,295.04,295.99,296.15,297.12)
			var beckon:=hold(t,301.37,302.08,302.21,303.17)
			var sun:=smoothstep(302.98,304.35,t)
			return Vector4(9.*respond+11.*beckon-6.*sun,8.*respond+10.*beckon-9.*sun,.054*respond+.064*beckon-.066*sun,3.*sin(t*2.6)+5.*respond+5.*beckon)
		"look":
			var turn:=1.-smoothstep(294.39,295.48,t)
			var invite:=hold(t,295.85,296.58,296.64,297.43)
			var smile:=hold(t,300.77,301.95,302.10,303.39)
			return Vector4(-13.*turn-13.*invite-6.*smile,14.*turn+15.*invite+11.*smile,-.088*turn-.087*invite-.046*smile,-4.*sin(t*2.21)+6.*invite+4.*smile)
	return Vector4.ZERO
