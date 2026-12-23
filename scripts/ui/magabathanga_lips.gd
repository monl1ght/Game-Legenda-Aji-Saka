extends RefCounted
## Six painted mouth shapes for each portrait, registered in the coordinates
## of the original art. The speech timeline is relative to the trimmed VO.

const SHADER = preload("res://assets/ui/battle/magabathanga/bibir.gdshader")
const ATLASES = [
	preload("res://assets/ui/battle/magabathanga/bibir_sembada.png"),
	preload("res://assets/ui/battle/magabathanga/bibir_dora.png"),
]
const ORIGINS := [Vector2(1008,395), Vector2(618,208)]
const CENTERS := [Vector2(183,137), Vector2(93,123)]
const RADII := [Vector2(77,61), Vector2(65,50)]
# From registration against the original nose, cheek and chin.
const MAPS := [
	[Vector4(1.638, 1.667, 5.460, -3.862), Vector4(1.670, 1.645, -3.620, -0.431), Vector4(1.668, 1.647, -2.868, -0.653), Vector4(1.640, 1.667, 5.418, -3.413), Vector4(1.634, 1.674, 6.302, -5.265), Vector4(1.673, 1.675, -3.186, -4.461)],
	[Vector4(1.988, 2.008, -0.276, -1.674), Vector4(1.990, 2.001, -1.050, -1.245), Vector4(1.987, 2.002, -1.162, -1.509), Vector4(1.986, 1.998, -0.059, -1.264), Vector4(1.988, 1.999, -0.451, -1.194), Vector4(1.987, 1.996, 0.193, -1.158)]
]
const COLORS := [
	[Vector3(-0.002, -0.007, -0.011), Vector3(-0.001, -0.003, -0.008), Vector3(0.001, -0.006, -0.011), Vector3(-0.001, -0.007, -0.010), Vector3(-0.003, -0.004, -0.006), Vector3(-0.002, -0.007, -0.010)],
	[Vector3(-0.011, 0.021, 0.018), Vector3(-0.009, 0.023, 0.023), Vector3(-0.004, 0.024, 0.024), Vector3(-0.008, 0.019, 0.013), Vector3(-0.004, 0.022, 0.019), Vector3(-0.009, 0.018, 0.013)]
]
# Upper and lower lip extents in local crop pixels. Interpolation remaps
# the painted lip boundaries before blending, so teeth stay inside.
const BOUNDS := [
	[Vector4(130.335, 111.482, 228.601, 133.075), Vector4(138.711, 110.326, 226.147, 135.866), Vector4(131.192, 101.180, 230.695, 149.143), Vector4(130.217, 111.192, 227.766, 135.780), Vector4(154.650, 108.867, 217.685, 133.954), Vector4(155.492, 105.325, 223.024, 142.928)],
	[Vector4(57.489, 100.455, 129.930, 125.859), Vector4(61.332, 100.577, 122.136, 127.065), Vector4(58.967, 95.659, 129.429, 135.619), Vector4(57.432, 100.207, 129.436, 126.226), Vector4(65.116, 100.152, 104.854, 124.165), Vector4(58.792, 97.760, 116.674, 130.821)]
]
# Mouth cels: 0 closed, 1 relaxed, 2 A, 3 I/E, 4 U, 5 O.
# The markers follow the consonants, vowels and rests in the delivered VO.
const CUES := [
	[Vector2(0.000, 0), Vector2(0.065, 1), Vector2(0.110, 2), Vector2(0.210, 1), Vector2(0.260, 0), Vector2(0.320, 2), Vector2(0.470, 3), Vector2(0.530, 0), Vector2(0.630, 2), Vector2(0.730, 1), Vector2(0.790, 2), Vector2(0.910, 0), Vector2(1.020, 1), Vector2(1.080, 4), Vector2(1.180, 0), Vector2(1.230, 5), Vector2(1.370, 1), Vector2(1.480, 2), Vector2(1.610, 1), Vector2(1.680, 0)],
	[Vector2(0.000, 0), Vector2(0.055, 1), Vector2(0.130, 2), Vector2(0.230, 1), Vector2(0.280, 2), Vector2(0.400, 3), Vector2(0.510, 1), Vector2(0.580, 2), Vector2(0.700, 1), Vector2(0.760, 3), Vector2(0.850, 2), Vector2(0.980, 1), Vector2(1.080, 0), Vector2(1.300, 3), Vector2(1.420, 2), Vector2(1.500, 0), Vector2(1.550, 2), Vector2(1.640, 0), Vector2(1.690, 2), Vector2(1.830, 4), Vector2(1.920, 3), Vector2(1.970, 0), Vector2(2.020, 1), Vector2(2.120, 0), Vector2(2.200, 1), Vector2(2.260, 2), Vector2(2.400, 1), Vector2(2.490, 4), Vector2(2.630, 1), Vector2(2.690, 0)]
]
# Measured RMS envelope at 60 samples/s from sembada.ogg and dora.ogg.
const ENERGY := [
	[
		0.00, 0.00, 0.09, 0.18, 0.25, 0.32, 0.36, 0.34, 0.32, 0.31, 0.30, 0.26, 0.20, 0.15, 0.03, 0.00, 0.00, 0.00, 0.31, 0.73, 0.91, 0.99, 1.00, 1.00,
		1.00, 0.99, 0.98, 1.00, 1.00, 1.00, 0.88, 0.70, 0.47, 0.30, 0.29, 0.22, 0.01, 0.00, 0.59, 0.98, 1.00, 1.00, 0.96, 0.87, 0.83, 0.83, 0.87, 0.95,
		1.00, 1.00, 1.00, 1.00, 1.00, 0.99, 0.95, 0.86, 0.64, 0.21, 0.00, 0.00, 0.00, 0.00, 0.31, 0.55, 0.59, 0.81, 1.00, 1.00, 1.00, 1.00, 1.00, 0.91,
		0.90, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 0.96, 0.89, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 0.99, 0.95, 0.90, 0.86,
		0.80, 0.70, 0.55, 0.34, 0.17, 0.07, 0.00, 0.00, 0.00, 0.00, 0.00
	],
	[
		0.00, 0.00, 0.22, 0.41, 0.55, 0.65, 0.76, 0.85, 0.91, 0.93, 0.87, 0.89, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00,
		1.00, 1.00, 1.00, 1.00, 1.00, 0.95, 0.90, 0.86, 0.87, 0.85, 0.76, 0.78, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00,
		0.90, 0.91, 0.98, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 0.91, 0.68, 0.54, 0.48, 0.42, 0.33, 0.22, 0.11, 0.05, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00,
		0.00, 0.00, 0.00, 0.00, 0.12, 0.53, 0.64, 1.00, 1.00, 0.93, 0.56, 0.68, 0.98, 1.00, 1.00, 1.00, 0.84, 0.24, 0.01, 0.33, 0.88, 1.00, 1.00, 1.00,
		1.00, 1.00, 1.00, 1.00, 0.82, 0.77, 0.78, 0.78, 0.94, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 0.93, 0.83, 0.72, 0.72, 0.98, 1.00,
		1.00, 1.00, 1.00, 1.00, 1.00, 0.95, 0.64, 0.18, 0.00, 0.00, 0.00, 0.35, 0.76, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00,
		1.00, 0.92, 0.79, 0.68, 0.72, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 0.98, 0.83, 0.57, 0.13, 0.00, 0.00, 0.00
	]
]

func material_for(side: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("lip_atlas", ATLASES[side])
	mat.set_shader_parameter("crop_origin", ORIGINS[side])
	mat.set_shader_parameter("mouth_center", CENTERS[side])
	mat.set_shader_parameter("mouth_radius", RADII[side])
	mat.set_shader_parameter("wind_strength", 1.0 if side == 0 else 0.0)
	apply_pose(mat, side, -1.0, 0.0)
	return mat

func _state(side: int, time: float) -> Vector3:
	var previous := 0
	for marker in CUES[side]:
		var next := int(marker.y)
		if time < marker.x - 0.030:
			break
		if time <= marker.x + 0.021:
			return Vector3(previous, next, smoothstep(marker.x-0.030, marker.x+0.021, time))
		previous = next
	return Vector3(previous, previous, 0.0)

func apply_pose(mat: ShaderMaterial, side: int, time: float, motion_time: float) -> void:
	var state := _state(side, time)
	var a := int(state.x)
	var b := int(state.y)
	var envelope: Array = ENERGY[side]
	var frame := clampf(time*60.0, 0.0, float(envelope.size()-1))
	var strength := lerpf(float(envelope[floori(frame)]), float(envelope[ceili(frame)]), fposmod(frame,1.0))
	mat.set_shader_parameter("seconds", motion_time)
	mat.set_shader_parameter("tile_a", Vector2(a%3, floori(a/3.0)))
	mat.set_shader_parameter("tile_b", Vector2(b%3, floori(b/3.0)))
	mat.set_shader_parameter("map_a", MAPS[side][a])
	mat.set_shader_parameter("map_b", MAPS[side][b])
	mat.set_shader_parameter("skin_a", COLORS[side][a])
	mat.set_shader_parameter("skin_b", COLORS[side][b])
	mat.set_shader_parameter("bounds_a", BOUNDS[side][a])
	mat.set_shader_parameter("bounds_b", BOUNDS[side][b])
	mat.set_shader_parameter("transition", state.z)
	mat.set_shader_parameter("jaw_strength", 1.0 if a==0 and b==0 else strength)
