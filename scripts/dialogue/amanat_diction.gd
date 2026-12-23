extends RefCounted
## Lip exposure sheet. Each key is the local onset or apex in the unretimed VO.
## A/E/I/O/U are vowel shapes. X closes the lips, S exposes the incisors,
## N is a relaxed join before the next vowel. Interpolate the drawing, never the audio.
# height, width, incisor exposure, rounding
const POSE := {
	"X":Vector4(0,1,0,0), "N":Vector4(.14,.93,.06,.03),
	"A":Vector4(1.0,.83,.22,.08), "a":Vector4(.69,.82,.18,.08),
	"E":Vector4(.49,.92,.33,.02), "I":Vector4(.24,.98,.52,.0),
	"O":Vector4(.76,.50,.02,.87), "U":Vector4(.36,.45,.0,1.),
	"S":Vector4(.17,.94,.91,.0),
}
const KEYS := {
	# Dora ... Jagalah keris ini. Jangan serahkan kepada siapa pun ...
	2: [
		[.11,"X"],[.16,"N"],[.25,"O"],[.31,"O"],[.36,"N"],[.43,"a"],[.53,"a"],[.67,"X"],
		[1.41,"X"],[1.46,"S"],[1.55,"A"],[1.67,"N"],[1.76,"a"],[1.85,"E"],[1.95,"a"],
		[2.02,"N"],[2.09,"E"],[2.17,"I"],[2.25,"S"],[2.35,"I"],[2.47,"N"],[2.54,"X"],
		[3.02,"X"],[3.07,"S"],[3.13,"A"],[3.21,"N"],[3.29,"a"],[3.37,"S"],[3.43,"E"],
		[3.51,"a"],[3.63,"N"],[3.72,"a"],[3.81,"N"],[3.86,"E"],[3.92,"X"],[3.99,"a"],
		[4.04,"N"],[4.1,"a"],[4.16,"S"],[4.23,"I"],[4.3,"a"],[4.37,"X"],[4.44,"a"],
		[4.54,"X"],[4.62,"U"],[4.71,"N"],[4.77,"X"],
		# sampai aku sendiri yang mengambilnya
		[5.06,"X"],[5.11,"S"],[5.2,"a"],[5.28,"X"],[5.31,"X"],[5.36,"A"],[5.43,"I"],
		[5.51,"a"],[5.57,"N"],[5.65,"U"],[5.72,"S"],[5.81,"E"],[5.9,"N"],[5.98,"I"],
		[6.05,"N"],[6.14,"I"],[6.21,"N"],[6.29,"a"],[6.42,"X"],[6.49,"E"],[6.57,"a"],
		[6.65,"X"],[6.73,"I"],[6.81,"N"],[6.9,"a"],[7.05,"X"]
	],
	# Baik, Tuanku. Akan kujaga dengan nyawaku.
	8: [
		[.24,"X"],[.35,"A"],[.45,"I"],[.59,"N"],[.7,"X"],[.77,"N"],[.83,"U"],[.91,"a"],
		[1.02,"N"],[1.12,"U"],[1.22,"U"],[1.34,"X"],
		[1.96,"X"],[2.04,"a"],[2.11,"N"],[2.18,"a"],[2.28,"N"],[2.37,"U"],[2.49,"S"],
		[2.58,"A"],[2.69,"N"],[2.78,"a"],[2.89,"E"],[2.97,"N"],[3.04,"a"],[3.15,"N"],
		[3.25,"a"],[3.32,"U"],[3.4,"A"],[3.54,"N"],[3.64,"U"],[3.77,"X"]
	],
	# Jaga dirimu, Dora.
	3: [
		[.01,"X"],[.08,"S"],[.17,"A"],[.27,"N"],[.35,"a"],[.43,"N"],[.5,"I"],
		[.59,"N"],[.69,"I"],[.77,"X"],[.88,"U"],[1.02,"N"],[1.1,"O"],[1.17,"N"],
		[1.27,"a"],[1.45,"X"]
	],
	# Kau juga, Sembada.
	4: [
		[.45,"X"],[.54,"a"],[.63,"U"],[.74,"S"],[.82,"U"],[.93,"N"],[1.04,"a"],[1.13,"S"],
		[1.2,"E"],[1.26,"X"],[1.31,"X"],[1.38,"a"],[1.49,"N"],[1.57,"A"],[1.75,"X"]
	],
	# Ada yang tidak beres dengan negeri ini.
	7: [
		[-.055,"X"],[.045,"a"],[.12,"N"],[.185,"a"],[.24,"I"],[.31,"a"],[.41,"N"],
		[.47,"I"],[.53,"N"],[.61,"a"],[.69,"X"],[.75,"E"],[.82,"N"],[.91,"E"],[1.01,"S"],
		[1.09,"E"],[1.17,"N"],[1.24,"a"],[1.33,"N"],[1.4,"E"],[1.48,"N"],[1.55,"E"],
		[1.64,"I"],[1.73,"N"],[1.8,"I"],[1.87,"N"],[1.96,"I"],[2.12,"X"]
	],
}
static func sample(face: int, seconds: float) -> Vector4:
	return interpolate_keys(KEYS[face],seconds)

static func interpolate_keys(keys: Array, seconds: float) -> Vector4:
	if seconds < keys[0][0] or seconds >= keys[-1][0]:
		return POSE.X
	for i in range(1,keys.size()):
		if seconds <= keys[i][0]:
			var start: Array = keys[i-1]
			var stop: Array = keys[i]
			var origin: Vector4 = POSE[start[1]]
			return origin.lerp(POSE[stop[1]],smoothstep(start[0],stop[0],seconds))
	return POSE.X
