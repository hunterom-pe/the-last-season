extends Node3D

signal loop_crossed

const Trail = preload("res://scripts/trail_layout.gd")
const Geometry = preload("res://scripts/geometry.gd")

@onready var ridge = $"../Ridge"
@onready var player: CharacterBody3D = $"../Player"
var active := false


func _ready() -> void:
	_build_cut(Trail.UPPER_CUT)
	_build_cut(Trail.LOWER_CUT)
	_build_junction()
	player.walked.connect(_cross_lower_cut)


func _cross_lower_cut(previous: Vector3, current: Vector3) -> void:
	if not active or previous.z >= Trail.LOWER_CUT or current.z < Trail.LOWER_CUT:
		return
	var fraction := (Trail.LOWER_CUT - previous.z) / (current.z - previous.z)
	var crossing := previous.lerp(current, fraction)
	if absf(crossing.x - Trail.cut_center(0.0)) > Trail.HALF_WIDTH:
		return
	if absf(crossing.y - ridge.ground_height(crossing.x, crossing.z)) > 0.45:
		return
	# Matching terrain and rock geometry share axes. Translate the entire step,
	# retaining its overshoot, velocity, lateral offset and camera orientation.
	player.global_position = current + Vector3(0.0, Trail.DROP, Trail.UPPER_CUT - Trail.LOWER_CUT)
	player.reset_physics_interpolation()
	loop_crossed.emit()


func _build_cut(z_center: float) -> void:
	var stone := Geometry.material(Color("#8c7460"))
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	stone.vertex_color_use_as_albedo = true
	for side: int in [-1, 1]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
		var previous := PackedVector3Array()
		for i in 23:
			var dz := float(i - 11)
			var z := z_center + dz
			var taper := 1.0 - smoothstep(7.0, 11.5, absf(dz))
			var x := Trail.cut_center(dz) + side * (Trail.HALF_WIDTH + 0.18 * cos(dz * 1.2 + side))
			var base := Vector3(x, ridge.ground_height(x, z), z)
			var high := taper * (4.5 + 0.46 * cos(dz * 0.7 + side)) + 0.18
			var section := PackedVector3Array([
				base - Vector3.UP * 0.7,
				base + Vector3(side * 0.15, high * 0.46, 0),
				base + Vector3(side * 0.67, high, 0),
				base + Vector3(side * 2.4, high * 0.91, 0),
				base + Vector3(side * 4.0, -0.9, 0),
			])
			if not previous.is_empty():
				for band in 4:
					var shade := 0.73 + 0.065 * band + 0.055 * sin(i * 0.55)
					surface.set_color(Color(shade, shade, shade))
					for vertex in [previous[band], section[band], section[band+1], previous[band], section[band+1], previous[band+1]]:
						surface.add_vertex(vertex)
			previous = section
		surface.generate_normals()
		var mesh := surface.commit()
		Geometry.mesh(self, mesh, Vector3.ZERO, stone)
		var shape := mesh.create_trimesh_shape()
		shape.backface_collision = true
		Geometry.body(self, shape)


func _build_junction() -> void:
	var bark := Geometry.material(Color("#684333"))
	var scar := Geometry.material(Color("#bc8757"))
	var needles := Geometry.material(Color("#45583b"))
	var foot := Vector3(6.6, ridge.ground_height(6.6, Trail.FORK_Z), Trail.FORK_Z)
	_branch(foot, foot + Vector3(0.05, 3.3, 0), 0.47, 0.35, bark)
	var fork := foot + Vector3(0.05, 3.1, 0)
	var live_tip := foot + Vector3(1.3, 7.6, 0.6)
	var snag := foot + Vector3(-2.0, 6.3, -0.48)
	_branch(fork, live_tip, 0.32, 0.06, bark)
	_branch(fork, snag, 0.31, 0.21, bark)
	_branch(snag, snag + Vector3(-0.58, 1.12, 0), 0.21, 0.025, scar)
	_branch(snag + Vector3(0.09, -0.15, 0), snag + Vector3(0.04, 0.50, 0.04), 0.13, 0.012, scar)
	_branch(foot + Vector3(-0.02, 0.6, -0.42), fork + Vector3(-0.13, 0.12, -0.3), 0.033, 0.067, scar)
	for i in 3:
		var at := live_tip + Vector3(0.20 * i - 0.4, -1.3 + i * 0.82, 0)
		Geometry.cylinder(self, 1.65 - i * 0.46, 0.05, 2.25, at, needles)
	# Exposed heartwood and dead limbs distinguish the struck half at trail distance.
	_branch(fork + Vector3(-0.34, 0.62, 0), foot + Vector3(-1.45, 4.08, 0.18), 0.13, 0.035, bark)
	_branch(fork + Vector3(-0.85, 1.71, -0.18), foot + Vector3(-1.51, 5.27, -0.93), 0.12, 0.035, bark)
	var limb := foot + Vector3(0.50, 4.52, 0.18)
	var elbow := limb + Vector3(1.14, -0.22, 0.08)
	_branch(limb, elbow, 0.15, 0.092, bark)
	_branch(elbow, elbow + Vector3(0.68, 0.65, 0.12), 0.092, 0.036, bark)
	Geometry.cylinder(self, 0.83, 0.06, 1.14, elbow + Vector3(0.58, 0.89, 0.10), needles)
	var trunk := CylinderShape3D.new()
	trunk.radius = 0.45
	trunk.height = 3.25
	Geometry.body(self, trunk).position = foot + Vector3.UP * 1.6

	var post := Vector3(5.62, ridge.ground_height(5.62, 32.9), 32.9)
	var wood := Geometry.material(Color("#624833"))
	Geometry.box(self, Vector3(0.14, 1.6, 0.14), post + Vector3.UP * 0.8, wood, true)
	var board := Geometry.box(self, Vector3(1.22, 0.47, 0.10), post + Vector3(0, 1.33, -0.12), wood, true)
	board.rotation.y = PI
	_sign_text(board, "RIDGE DISTRICT  04", Vector3(0, 0.085, 0.056), 0.0018)
	_sign_text(board, "←  LOWER DRAW", Vector3(0, -0.10, 0.056), 0.0016)
	# Uphill walkers see the lookout direction on the reverse of the district plate.
	var reverse := Node3D.new()
	board.add_child(reverse)
	reverse.rotation.y = PI
	_sign_text(reverse, "↑  RIDGE LOOKOUT", Vector3(0, 0.0, 0.056), 0.0019)
	var target := Area3D.new()
	target.name = "DistrictSign"
	target.collision_layer = 4
	target.collision_mask = 0
	target.set_meta(&"lookout_target", &"district_sign")
	target.position = board.position
	var hitbox := BoxShape3D.new()
	hitbox.size = Vector3(1.27, 0.53, 0.20)
	var collider := CollisionShape3D.new()
	collider.shape = hitbox
	target.add_child(collider)
	add_child(target)


func _branch(start: Vector3, end: Vector3, bottom: float, top: float, material: Material) -> void:
	var branch := Geometry.cylinder(self, bottom, top, start.distance_to(end), (start + end) * 0.5, material)
	branch.quaternion = Quaternion(Vector3.UP, (end - start).normalized())


func _sign_text(board: Node3D, value: String, at: Vector3, scale_per_pixel: float) -> void:
	var label := Label3D.new()
	label.text = value
	label.font_size = 50
	label.pixel_size = scale_per_pixel
	label.modulate = Color("#f3e1af")
	label.outline_size = 0
	label.position = at
	board.add_child(label)
