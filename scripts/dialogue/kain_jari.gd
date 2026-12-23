extends Node2D
## Contact drawing, 1600 x 900. Ink changes once per joint pose, without dissolving
## the fingers. The same control points constrain the sleeve, thumbnail and batik.
const KEYS := [
	[211,157,213,168,214,167], [222,213,214,244,221,211], [256,265,262,302,271,251],
	[309,316,314,334,328,281], [365,332,361,341,377,286], [420,309,417,304,444,272],
	[482,350,478,381,541,324],
	# Finger joints from knuckle to pad, followed by wrist and cuff.
	[469,98,505,101,555,88], [434,117,466,133,528,115], [405,149,445,189,505,158],
	[398,199,420,218,502,194], [418,228,440,248,497,231], 
	[480,197,482,179,550,183], [509,279,493,245,578,207], [545,250,533,219,616,177],
	[552,224,545,192,609,148], [570,134,570,133,593,104],
	[606,139,606,139,631,125], [607,244,607,234,651,255], [650,219,650,219,678,234],
	[662,127,662,127,682,117], [697,264,697,264,690,264]]
var poses := [PackedVector2Array(),PackedVector2Array(),PackedVector2Array()]
var cells := PackedInt32Array()
var ink: Texture2D
var drawing := 0
var progress := 0.

func _ready() -> void:
	hide()
	for i in 3:
		var pins := PackedVector2Array([Vector2.ZERO,Vector2(1600,0),Vector2(1600,900),Vector2(0,900)])
		for x in [50,170,322,465,608,769]:
			for y in [46,426]:
				pins.append(Vector2(x+380,y+400))
		for p in [Vector2(140,168),Vector2(158,280),Vector2(758,225),Vector2(758,342)]:
			pins.append(p+Vector2(380,400))
		for a in KEYS:
			pins.append(Vector2(380+a[i*2],400+a[i*2+1]))
		poses[i]=pins
	var basis := PackedVector2Array()
	for j in poses[0].size():
		basis.append((poses[0][j]+poses[1][j]+poses[2][j])/3.)
	cells=Geometry2D.triangulate_delaunay(basis)

func pose(sprite: Sprite2D, weight: float, cel: Texture2D) -> void:
	position=sprite.position
	scale=sprite.texture.get_size()*sprite.scale/Vector2(1600,900)
	ink=cel
	progress=weight
	drawing=roundi(weight)
	show()
	queue_redraw()

func _draw() -> void:
	if not ink or not visible: return
	var a := floori(progress)
	var b := mini(2,a+1)
	var f := progress-a
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in poses[0].size():
		vertices.append(poses[a][i].lerp(poses[b][i],f))
		uvs.append(poses[drawing][i]/Vector2(1600,900))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),cells,vertices,PackedColorArray([Color.WHITE]),uvs,PackedInt32Array(),PackedFloat32Array(),ink.get_rid())
