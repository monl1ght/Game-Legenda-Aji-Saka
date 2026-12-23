extends RefCounted
## Timed, reversible acting for the silent shots. Coordinates in source pixels.
## XY is travel, Z rotation about the local joint, W shoulder or downforce.
const ROOT := "res://assets/cinematics/hanacaraka_senja/"
const BACK := {
	"alone":"lapang","lift":"awan_merah","kneel":"pesisir_malam","moon":"dua_makam",
	"carve":"batu_sunyi","vow":"teluk_senja","swear":"sawah","dawn":"padang_fajar","trio":"padang_fajar"
}
const MATTE := {
	"alone":ROOT+"rig_alone.svg","lift":ROOT+"rig_lift.svg",
	"kneel":ROOT+"rig_kneel.svg","moon":ROOT+"rig_moon.svg",
	"carve":ROOT+"rig_carve.svg","vow":ROOT+"rig_vow.svg",
	"swear":ROOT+"rig_swear.svg","dawn":ROOT+"rig_dawn.svg",
	"trio":ROOT+"rig_dawn.svg"
}
const FRIENDS := ROOT+"rig_trio.svg"
const ORIGIN := {
	"alone":Vector2(845,413),"lift":Vector2(537,311),"kneel":Vector2(1184,369),
	"moon":Vector2(839,404),"carve":Vector2(1224,262),"vow":Vector2(1225,309),
	"swear":Vector2(435,333),"dawn":Vector2(831,451),"trio":Vector2(831,451)
}
const TOOL := {"lift":Vector2(958,771),"carve":Vector2(661,825),"kneel":Vector2(1040,643)}
const EYES := {"lift":"pejam_pusaka","carve":"pejam_ukir"}
const A = preload("res://scripts/dialogue/hanacaraka_akting.gd")

static func lids(id:String,t:float) -> float:
	if id=="lift":
		return A.hold(t,123.02,123.15,123.41,123.64)
	if id=="carve":
		return A.hold(t,156.51,156.68,156.97,157.29)+A.hold(t,167.21,167.33,167.46,167.63)+A.hold(t,242.61,242.82,243.58,243.91)
	return A.eyelid(id,t)

static func release_time(id:String,t:float) -> float:
	if id=="kneel":
		return 138.74
	return 157.35 if t<162. else (167.75 if t<185. else 243.79)

static func hand(id:String,t:float) -> Vector4:
	match id:
		"lift":
			var raise := 1.-smoothstep(121.23,122.63,t)
			var steady := A.pulse(t,122.67,.26)
			var lower := smoothstep(123.29,125.49,t)
			return Vector4(5.*raise+7.*lower,52.*raise-7.*steady+23.*lower,.066*raise-.018*steady-.058*lower,0.)
		"kneel":
			var place := 1.-smoothstep(135.03,136.61,t)
			var align := A.hold(t,136.36,137.09,137.29,138.27)
			var press := smoothstep(137.93,139.4,t)
			return Vector4(5.*place, -45.*place+7.*press,.069*place-.022*align,press)
		"carve":
			if t<162.:
				var hold_back := A.pulse(t,156.68,.37)
				var hover := 1.-smoothstep(155.27,158.2,t)
				return Vector4(14.*hover,-32.*hover-8.*hold_back,-.046*hover-.036*hold_back+.016*A.pulse(t,158.34,.19),smoothstep(158.17,158.23,t))
			if t<185.:
				var push := smoothstep(165.02,166.61,t)
				var pull := smoothstep(166.58,168.66,t)
				return Vector4(14.-34.*pull,-9.*(1.-push)-2.7*pull,.067-.097*push+.023*pull,push)
			var quiver := sin(26.7*t)*A.pulse(t,242.63,.63)
			var release := A.hold(t,241.44,242.71,243.39,245.24)
			return Vector4(-7.*release,-15.*release+1.6*quiver,-.039*release+.006*quiver,1.-smoothstep(.0,.13,release))
	return Vector4.ZERO

static func point(id:String,t:float,p:Vector2,tool:=false) -> Vector2:
	var b := hand(id,t) if tool else pose(id,t)
	var center:Vector2 = TOOL[id] if tool else ORIGIN[id]
	return center+Vector2(b.x,b.y)+(p-center).rotated(b.z)

static func pose(id:String,t:float) -> Vector4:
	match id:
		"alone":
			var sob := A.pulse(t,116.87,.18)+.68*A.pulse(t,117.32,.15)+.47*A.pulse(t,118.72,.24)
			var fall := smoothstep(116.03,118.37,t)
			return Vector4(-4.+6.*fall,-12.+22.*fall-6.*sob,.078-.112*fall+.031*sob,-5.+12.*fall-11.*sob)
		"lift":
			var see := smoothstep(121.48,122.8,t)
			var breathe := A.pulse(t,123.27,.39)
			var give := smoothstep(123.43,125.59,t)
			return Vector4(-5.+14.*see+6.*give,13.-20.*see+22.*give-7.*breathe,.06-.082*see+.062*give,7.-11.*see-12.*breathe+16.*give)
		"kneel":
			var settle := smoothstep(135.03,136.72,t)
			var push := A.hold(t,137.37,138.68,139.27,140.96)
			var breathe := A.pulse(t,137.11,.32)+A.pulse(t,140.12,.53)
			return Vector4(14.-19.*settle-11.*push,-27.+28.*settle+15.*push-5.*breathe,.095-.102*settle-.071*push,-17.+16.*settle+13.*push-6.*breathe)
		"moon":
			var left := A.hold(t,140.79,142.01,142.64,143.96)
			var right := A.hold(t,142.91,144.45,145.06,146.86)
			var breath := A.pulse(t,142.94,.65)+1.25*A.pulse(t,146.26,.85)
			return Vector4(11.*(right-left),6.*left+5.*right-6.*breath,.078*(right-left),3.-9.*breath)
		"carve":
			var dip := smoothstep(155.7,158.51,t)-.48*smoothstep(159.03,160.29,t)
			var breath := A.pulse(t,156.56,.45)
			if t>=162.:
				dip = .25+.78*smoothstep(165.41,167.08,t)-.28*smoothstep(167.46,169.4,t)
				breath = A.pulse(t,165.43,.55)
			if t>=230.:
				dip = .51+.74*A.hold(t,241.72,243.35,243.58,245.36)
				breath = A.pulse(t,242.41,.21)+.66*A.pulse(t,242.83,.19)+1.19*A.pulse(t,244.46,.44)
			return Vector4(7.-15.*dip,-14.+28.*dip-6.*breath,.046-.083*dip,-6.+14.*dip-10.*breath)
		"vow":
			# The shoulders take the breath first. The ear follows an arc.
			var inhale := A.pulse(t,272.65,.41)
			var rise := smoothstep(272.47,274.03,t)
			var arc := sin(PI*rise)
			var nod := A.pulse(t,275.91,.39)
			var settle := smoothstep(274.45,277.31,t)
			return Vector4(-91.*(1.-rise)-13.*arc+4.*settle,82.*(1.-rise)-8.*arc-4.*inhale+6.*nod+6.*settle,
				-.556*(1.-smoothstep(272.69,273.86,t))-.039*nod+.017*A.pulse(t,274.06,.31),54.*(1.-smoothstep(272.2,273.94,t))-8.*inhale+4.*settle)
		"swear":
			var laugh := A.pulse(t,201.26,.33)+.57*A.pulse(t,201.88,.29)
			var smile := smoothstep(202.04,204.44,t)
			return Vector4(9.*smile,-13.*laugh+9.*smile,-.035* laugh+.054*smile,-8.*laugh+3.*smile)
		"dawn","trio":
			var breath := A.pulse(t,278.16,.75)+A.pulse(t,281.81,.81)+A.pulse(t,307.3,.83)+A.pulse(t,311.97,.91)
			var tilt := A.hold(t,305.84,306.88,307.46,309.91)
			return Vector4(-5.*tilt,3.-7.*breath+4.*tilt,-.055*tilt+.014*sin(1.41*t),3.-8.*breath)
	return Vector4.ZERO
