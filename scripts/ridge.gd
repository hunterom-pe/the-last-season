extends Node3D

const Geometry = preload("res://scripts/geometry.gd")
const Trail = preload("res://scripts/trail_layout.gd")

@export var has_trail_fork := false

const TERRAIN_RADIUS := 92
const STEP := 1.0
const SEED := 1989
const NEEDLES := [Color("#435339"), Color("#586447")]
const SOIL := Color("#82705b")
const PATH := Color("#af8e67")


static func path_center(z: float) -> float:
	return smoothstep(2.0, 16.0, z) * (-2.0 + 2.8 * sin((z - 4.0) * 0.18))


static func height_at(x: float, z: float) -> float:
	var terrain := (
		3.5 - 0.072 * maxf(z, 0.0)
		+ 0.85 * sin(x * 0.092 + z * 0.041)
		+ 0.69 * sin(z * 0.132 - x * 0.022)
		+ 0.25 * cos(x * 0.32 + z * 0.23)
		- 0.045 * maxf(absf(x) - 24.0, 0.0)
	)
	var clearing := smoothstep(8.0, 19.0, Vector2(x, (z + 7.0) * 0.65).length())
	return lerpf(3.6, terrain, clearing)


func ground_height(x: float, z: float) -> float:
	var natural := height_at(x, z)
	if not has_trail_fork:
		return natural
	var dz := z - Trail.LOWER_CUT
	var region := (1.0 - smoothstep(11.0, 15.0, absf(dz))) * (1.0 - smoothstep(9.0, 15.0, absf(x - Trail.cut_center(dz))))
	return lerpf(natural, height_at(x, Trail.UPPER_CUT + dz) - Trail.DROP, region)


func _ready() -> void:
	_build_ground()
	_build_vegetation()
	_build_distance()


func _build_ground() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := TERRAIN_RADIUS * 2 + 1
	for row in side:
		for column in side:
			var x := (column - TERRAIN_RADIUS) * STEP
			var z := (row - TERRAIN_RADIUS) * STEP
			var normal := Vector3(
				ground_height(x - 0.25, z) - ground_height(x + 0.25, z),
				0.5,
				ground_height(x, z - 0.25) - ground_height(x, z + 0.25)
			).normalized()
			var distance := absf(x - path_center(z))
			if has_trail_fork and z >= 26.0:
				var old_track := lerpf(4.0, path_center(z), smoothstep(Trail.FORK_Z, 43.0, z))
				distance = absf(x - old_track)
			var edge := 1.8 + sin(z * 0.58) * 0.22
			var path_weight := (1.0 - smoothstep(edge - 0.6, edge + 0.7, distance))
			path_weight *= smoothstep(-13.0, 0.0, z) * (1.0 - smoothstep(46.0, 58.0, z))
			if has_trail_fork:
				var fork := 1.0 - smoothstep(1.1, 2.55, absf(x - Trail.center(z)))
				fork *= smoothstep(0.0, 3.0, z) * (1.0 - smoothstep(70.0, 75.0, z))
				# Blend the approach into the upper cut. The old track branches off at the pine.
				path_weight *= 1.0 - smoothstep(3.0, 6.0, z) * (1.0 - smoothstep(26.0, Trail.FORK_Z, z))
				path_weight = maxf(path_weight, fork)
			var moss := 0.5 + 0.5 * sin(x * 0.18) * cos(z * 0.22)
			var ground := SOIL.lerp(Color("#66654c"), moss * 0.54)
			var tint := ground.lerp(PATH, path_weight)
			tint = tint.lerp(Color("#493f34"), 0.15 * absf(sin(x * 4.1 + z * 2.8)))
			surface.set_color(tint)
			surface.set_normal(normal)
			surface.add_vertex(Vector3(x, ground_height(x, z), z))
	_index_grid(surface, side, side)
	var ground_mesh := surface.commit()
	var soil := ShaderMaterial.new()
	soil.shader = preload("res://shaders/forest_floor.gdshader")
	Geometry.mesh(self, ground_mesh, Vector3.ZERO, soil)
	Geometry.body(self, ground_mesh.create_trimesh_shape())


func _build_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var tips: Array[Transform3D] = []
	var stones: Array[Transform3D] = []
	var grass: Array[Transform3D] = []
	for i in 430:
		var x := rng.randf_range(-83.0, 83.0)
		var z := rng.randf_range(-76.0, 73.0)
		if not _clear_of_route(x, z, 3.3):
			continue
		var p := Vector3(x, ground_height(x, z), z)
		var height := rng.randf_range(5.7, 13.4)
		var width := height * rng.randf_range(0.16, 0.24)
		var twist := rng.randf_range(0.0, TAU)
		if has_trail_fork and Trail.clearance(x, z) < width + 2.0:
			continue
		# Keep the western skyline visible from the compass in every shift.
		if x < -3.5 and x > -30.0 and absf(z + 7.7) < width + 0.8:
			var limit := 7.0 + 0.16 * (-x - 3.5)
			width *= minf(1.0, limit / height)
			height = minf(height, limit)
		# Open the last uphill view from the rock cut to the lookout roof.
		if z > -5.0 and z < 13.0:
			var sight_x := lerpf(0.0, -5.0, clampf((z + 8.0) / 20.0, 0.0, 1.0))
			if absf(x - sight_x) < width + 1.4:
				continue
		trunks.append(_scaled(p + Vector3.UP * height * 0.45, Vector3(height * 0.028, height * 0.91, height * 0.028), twist))
		for layer in 3:
			var fraction := 0.52 + layer * 0.135
			var radius := width * (1.0 - layer * 0.23) * (0.98 + 0.15 * sin(i * 2.4 + layer))
			var offset := Vector3(cos(twist + layer), 0, sin(twist + layer)) * radius * 0.14
			var crown := _scaled(p + Vector3.UP * height * fraction + offset, Vector3(radius, height * 0.35, radius), twist + layer)
			if layer == 2:
				tips.append(crown)
			else:
				crowns.append(crown)
		var trunk := CylinderShape3D.new()
		trunk.height = height
		trunk.radius = height * 0.028
		Geometry.body(self, trunk).position = p + Vector3.UP * height * 0.48

	for i in 1700:
		var x := rng.randf_range(-58.0, 58.0)
		var z := rng.randf_range(-60.0, 65.0)
		if not _clear_of_route(x, z, 1.95):
			continue
		var size := rng.randf_range(0.16, 0.55)
		var twist := rng.randf() * TAU
		if has_trail_fork and Trail.clearance(x, z) < 2.0:
			continue
		var p := Vector3(x, ground_height(x, z), z)
		if i % 7 == 0:
			stones.append(_scaled(p + Vector3.UP * size * 0.16, Vector3(size * 1.7, size, size), twist))
		else:
			grass.append(_scaled(p, Vector3(size, size, size), twist))

	_batch(_taper(1.0, 0.52, 7), Geometry.material(Color("#654834")), trunks)
	_batch(_pine_boughs(), Geometry.material(NEEDLES[0]), crowns)
	_batch(_pine_boughs(), Geometry.material(NEEDLES[1]), tips)
	var rock := SphereMesh.new()
	rock.radial_segments = 7
	rock.rings = 3
	_batch(rock, Geometry.material(Color("#776d60")), stones)
	_batch(_grass_mesh(), Geometry.material(Color("#9d8958")), grass)


func _clear_of_route(x: float, z: float, clearance: float) -> bool:
	var tower_clear := Vector2(x, z + 10.0).length() > 7.0
	var path_clear := z < 0.0 or absf(x - path_center(z)) > clearance
	return tower_clear and path_clear


func _build_distance() -> void:
	for band in 4:
		var distance := 97.0 + band * 44.0
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 17:
			for column in 97:
				var angle := float(column) / 96.0 * TAU
				var depth := float(row) / 16.0
				var radius := distance + depth * 62.0
				var profile := pow(sin(depth * PI), 1.3)
				var ridge := 28.0 + 11.0 * sin(angle * 5.0 + band * 1.7)
				ridge += 8.2 * sin(angle * 9.0 + band * 2.4) + 4.7 * cos(angle * 17.0 + band)
				# Give the sighted saddle a distinct notch from the tower's south rail.
				var sight := Vector2(sin(angle) * radius + 1.24, -cos(angle) * radius + 7.7)
				var bearing := atan2(-sight.x, sight.y)
				var from_saddle := absf(bearing - deg_to_rad(4.0))
				ridge *= lerpf(0.52, 1.0, smoothstep(0.0, 0.13, from_saddle))
				var y := -11.0 + profile * ridge * (1.0 + 0.28 * band)
				surface.add_vertex(Vector3(sin(angle) * radius, y, -cos(angle) * radius))
		_index_grid(surface, 97, 17)
		surface.generate_normals()
		var color := Color("#535d59").lerp(Color("#8f7480"), band * 0.23)
		var material := Geometry.material(color)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		Geometry.mesh(self, surface.commit(), Vector3.ZERO, material)


func _pine_boughs() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var outline := PackedVector3Array()
	for side in 14:
		var angle := side * TAU / 14.0
		var radius := 1.0 if side % 2 == 0 else 0.72
		var skirt := -0.44 + 0.15 * sin(side * 2.7)
		outline.append(Vector3(cos(angle) * radius, skirt, sin(angle) * radius))
	for side in outline.size():
		var next := (side + 1) % outline.size()
		var a := outline[side]
		var b := outline[next]
		var middle_a := Vector3(a.x * 0.58 - 0.06, -0.02 + 0.04 * sin(side), a.z * 0.58)
		var middle_b := Vector3(b.x * 0.58 - 0.06, -0.02 + 0.04 * sin(next), b.z * 0.58)
		var top := Vector3(-0.10, 0.50, 0.08)
		var underside := Vector3(0, -0.35, 0)
		for vertex in [a, b, middle_a, b, middle_b, middle_a, middle_a, middle_b, top, b, a, underside]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()


func _grass_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 8:
		var angle := index * TAU / 8.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-direction.z, 0.0, direction.x) * 0.07
		var base := direction * 0.1
		var tip := direction * (0.22 + 0.05 * (index % 4)) + Vector3.UP * (0.5 + 0.14 * (index % 3))
		for vertex in [base - side, tip, base + side, base + side, tip, base - side]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()


func _taper(bottom: float, top: float, sides: int) -> CylinderMesh:
	var shape := CylinderMesh.new()
	shape.height = 1.0
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.radial_segments = sides
	shape.rings = 0
	return shape


func _scaled(at: Vector3, size: Vector3, twist: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, twist).scaled_local(size), at)


func _batch(shape: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = shape
	batch.instance_count = transforms.size()
	for i in transforms.size():
		batch.set_instance_transform(i, transforms[i])
	var instances := MultiMeshInstance3D.new()
	instances.multimesh = batch
	instances.material_override = material
	add_child(instances)


func _index_grid(surface: SurfaceTool, width: int, rows: int) -> void:
	for row in rows - 1:
		for column in width - 1:
			var a := row * width + column
			for vertex in [a, a + 1, a + width, a + 1, a + width + 1, a + width]:
				surface.add_index(vertex)
