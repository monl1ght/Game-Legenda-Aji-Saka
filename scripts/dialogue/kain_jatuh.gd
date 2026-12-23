extends MeshInstance2D
## One articulated silhouette from the last foothold to the overhead camera cut.
## Local coordinates in the upper-right 627 px drawing, with the toe as support.
const EDGE := Vector2(311,601)
const HIP := Vector2(327,297)
const GRID := 36
const SCALE := .575
const RELEASE := .48

func _ready() -> void:
	var verts := PackedVector2Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	for j in GRID+1:
		for i in GRID+1:
			var p := Vector2(i,j)/float(GRID)
			verts.append(p*627.)
			uv.append(Vector2(.5,0)+p*.5)
			if j<GRID and i<GRID:
				var k := j*(GRID+1)+i
				indices.append_array(PackedInt32Array([k,k+1,k+GRID+1,k+1,k+GRID+2,k+GRID+1]))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_INDEX]=indices
	data[Mesh.ARRAY_TEX_UV]=uv
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	material=ShaderMaterial.new()
	material.shader=preload("res://scripts/shaders/kain_jatuh.gdshader")
	modulate=Color(.94,.94,1.)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	scale=Vector2.ONE*SCALE
	hide()

func pose(at: float, toe: Vector2, atlas: Texture2D) -> void:
	show()
	texture=atlas
	var air := maxf(at-RELEASE,0.)
	# Angular velocity of the rolling support at separation sets the horizontal speed.
	var tilt := -.16+1.57*minf(at,RELEASE)**2
	var spin := 3.14*RELEASE
	var arm := (HIP-EDGE).rotated(tilt)*SCALE
	var velocity := Vector2(-arm.y,arm.x)*spin+Vector2(78,0)
	var hip_world := toe+arm+velocity*air+Vector2(0,496*air*air)
	rotation=tilt+spin*air-.23*air*air
	position=hip_world-(HIP*SCALE).rotated(rotation)
	material.set_shader_parameter("age",at)
