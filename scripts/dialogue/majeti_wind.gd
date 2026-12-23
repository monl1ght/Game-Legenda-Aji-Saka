extends RefCounted
## Four angular joints per lock. Solve once on a fixed clock so the same frame
## is reproducible in the player, on a seek and in the offline renderer.
const RATE := 120
const DT := 1.0/RATE
var cloth:=PackedVector4Array()
var lining:=PackedVector4Array()
var locks:=PackedVector4Array()

func _init() -> void:
	var n:=108*RATE+2
	cloth.resize(n)
	lining.resize(n)
	locks.resize(n)
	var a:=Vector4.ZERO
	var b:=Vector4.ZERO
	var c:=Vector4.ZERO
	var va:=Vector4.ZERO
	var vb:=Vector4.ZERO
	var vc:=Vector4.ZERO
	# The two lengths share their root. The longer one carries more inertia.
	for i in range(-RATE*2,n):
		var sec:=i*DT
		var gust:=.55*sin(3.23*sec+.84*sin(1.91*sec))+.35*sin(5.28*sec+.55*sin(2.1*sec))+.21*cos(8.05*sec)
		var lift:=.74*sin(2.12*sec)+.26*cos(3.69*sec)
		var drive:=Vector4(gust,a.x,a.y,a.z)
		va+=((drive-a)*318.-va*22.)*DT
		vb+=((Vector4(.79*gust+.27*lift,b.x,b.y,b.z)-b)*207.-vb*17.)*DT
		vc+=((Vector4(.66*gust+.34*lift,c.x,c.y,c.z)-c)*423.-vc*30.)*DT
		a+=va*DT
		b+=vb*DT
		c+=vc*DT
		if i>=0:
			cloth[i]=a
			lining[i]=b
			locks[i]=c

func apply(mat: ShaderMaterial, time: float) -> void:
	var at:=clampf(time*RATE,0.,cloth.size()-1.01)
	var i:=int(at)
	var u:=at-i
	mat.set_shader_parameter("silk_a",cloth[i].lerp(cloth[i+1],u))
	mat.set_shader_parameter("silk_b",lining[i].lerp(lining[i+1],u))
	mat.set_shader_parameter("wind_hair",locks[i].lerp(locks[i+1],u))
