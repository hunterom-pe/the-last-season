extends Node3D

const Geometry = preload("res://scripts/geometry.gd")
const DECK := 4.56
const DECK_FRONT := 3.8
const STAIR_COUNT := 24
const TREAD := 0.37
const STAIR_WIDTH := 1.64

var extra_mug: Node3D
var desk_top: MeshInstance3D
var log_title: Label3D
var map_frame: MeshInstance3D
var map_surface := Geometry.material(Color.WHITE)
const RIDGE_CHART := preload("res://art/maps/south_ridge.png")
const BASIN_CHART := preload("res://art/maps/salitral_basin.png")

var timber := Geometry.material(Color("#5c4432"))
var boards := Geometry.material(Color("#a47b52"))
var trim := Geometry.material(Color("#ded0ab"))
var siding := Geometry.material(Color("#e2bf88"))
var metal := Geometry.material(Color("#4e5349"))
var paper := Geometry.material(Color("#e4cf9c"))


func _ready() -> void:
	_build_frame()
	_build_stairs()
	_build_cab()
	_furnish()
	_build_survey_station()


func _build_frame() -> void:
	for x in [-2.32, 2.32]:
		for z in [-2.18, 2.18]:
			var foot := Vector3(x * 1.22, -0.16, z * 1.22)
			var top := Vector3(x, DECK - 0.17, z)
			_box(Vector3(0.75, 0.33, 0.75), foot + Vector3.UP * 0.21, metal, true)
			_beam(foot + Vector3.UP * 0.13, top, 0.25, timber, true)
	for side in [-1.0, 1.0]:
		_beam(Vector3(-2.72, 0.3, 2.62 * side), Vector3(2.34, 4.31, 2.29 * side), 0.14, timber, true)
		_beam(Vector3(2.72, 0.3, 2.62 * side), Vector3(-2.34, 4.31, 2.29 * side), 0.14, timber, true)
		_beam(Vector3(2.62 * side, 0.3, -2.67), Vector3(2.3 * side, 4.31, 2.28), 0.14, timber, true)
		_beam(Vector3(2.62 * side, 0.3, 2.67), Vector3(2.3 * side, 4.31, -2.28), 0.14, timber, true)

	# A continuous collider prevents seams between the deck boards.
	var floor := BoxShape3D.new()
	floor.size = Vector3(7.0, 0.20, 7.3)
	var deck_body := Geometry.body(self, floor)
	deck_body.add_to_group("wooden_floor")
	deck_body.position = Vector3(0.0, DECK - 0.10, 0.15)
	var alternate := Geometry.material(Color("#93704f"))
	for index in 24:
		var x := -3.5 + (index + 0.5) * 7.0 / 24.0
		_box(Vector3(7.0 / 24.0 - 0.013, 0.17, 7.3), Vector3(x, DECK - 0.085, 0.15), boards if index % 3 else alternate)

	for x in [-3.45, 3.45]:
		_railing(Vector3(x, DECK, -3.48), Vector3(x, DECK, DECK_FRONT), 5)
	_railing(Vector3(-3.45, DECK, -3.48), Vector3(3.45, DECK, -3.48), 5)
	_railing(Vector3(-3.45, DECK, DECK_FRONT), Vector3(-0.90, DECK, DECK_FRONT), 2)
	_railing(Vector3(0.90, DECK, DECK_FRONT), Vector3(3.45, DECK, DECK_FRONT), 2)


func _build_stairs() -> void:
	var run := STAIR_COUNT * TREAD
	for index in STAIR_COUNT:
		var distance := (index + 0.5) * TREAD
		var y := DECK * (1.0 - distance / run)
		_box(Vector3(STAIR_WIDTH, 0.10, TREAD - 0.018), Vector3(0, y - 0.05, DECK_FRONT + distance), boards)
		_box(Vector3(STAIR_WIDTH - 0.08, 0.09, 0.055), Vector3(0, y - 0.10, DECK_FRONT + distance + TREAD * 0.45), timber)

	var ramp := BoxShape3D.new()
	var angle := atan2(DECK, run)
	ramp.size = Vector3(STAIR_WIDTH, 0.15, Vector2(run, DECK).length())
	var solid := Geometry.body(self, ramp)
	solid.add_to_group("wooden_floor")
	solid.rotation.x = angle
	solid.position = Vector3(0, DECK * 0.5, DECK_FRONT + run * 0.5) - solid.basis.y * 0.075
	for x in [-0.88, 0.88]:
		var upper := Vector3(x, DECK, DECK_FRONT)
		var lower := Vector3(x, 0.0, DECK_FRONT + run)
		_beam(upper - Vector3.UP * 0.20, lower - Vector3.UP * 0.20, 0.16, timber)
		_railing(upper, lower, 8)


func _build_cab() -> void:
	var bottom := DECK + 0.46
	var sill := DECK + 0.95
	var ceiling := DECK + 2.8
	for x in [-2.48, 2.48]:
		_box(Vector3(0.15, 0.92, 4.96), Vector3(x, bottom, 0), siding, true)
		_box(Vector3(0.16, 0.57, 4.96), Vector3(x, ceiling - 0.285, 0), siding, true)
		_box(Vector3(0.23, 0.10, 5.04), Vector3(x, sill, 0), trim)
		for z in [-2.42, -0.83, 0.83, 2.42]:
			_box(Vector3(0.15, 1.39, 0.106), Vector3(x, DECK + 1.59, z), trim)
		_window(Vector3(x, DECK + 1.59, 0), Vector3(0.06, 1.37, 4.9))

	_box(Vector3(4.96, 0.92, 0.15), Vector3(0, bottom, -2.48), siding, true)
	_box(Vector3(4.96, 0.57, 0.16), Vector3(0, ceiling - 0.285, -2.48), siding, true)
	_box(Vector3(4.96, 0.10, 0.23), Vector3(0, sill, -2.48), trim)
	for x in [-1.52, 0.0, 1.52]:
		_box(Vector3(0.11, 1.39, 0.16), Vector3(x, DECK + 1.59, -2.48), trim)
	_window(Vector3(0, DECK + 1.59, -2.48), Vector3(4.9, 1.37, 0.06))

	for x in [-1.59, 1.59]:
		_box(Vector3(1.83, 0.92, 0.15), Vector3(x, bottom, 2.48), siding, true)
		_box(Vector3(1.83, 0.10, 0.23), Vector3(x, sill, 2.48), trim)
		_box(Vector3(0.11, 1.39, 0.16), Vector3(x, DECK + 1.59, 2.48), trim)
		_window(Vector3(x, DECK + 1.59, 2.48), Vector3(1.84, 1.37, 0.06))
	_box(Vector3(4.96, 0.57, 0.17), Vector3(0, ceiling - 0.285, 2.48), siding, true)
	for x in [-0.67, 0.67]:
		_box(Vector3(0.12, 2.28, 0.21), Vector3(x, DECK + 1.14, 2.48), trim, true)

	_box(Vector3(5.2, 0.12, 5.2), Vector3(0, ceiling, 0), trim, true)
	for side in [-1.0, 1.0]:
		var roof := _box(Vector3(3.03, 0.13, 5.8), Vector3(1.43 * side, ceiling + 0.46, 0), metal)
		roof.rotation.z = -0.25 * side
		for row in 7:
			Geometry.box(roof, Vector3(3.03, 0.031, 0.042), Vector3(0, 0.074, -2.7 + row * 0.90), metal)
	_box(Vector3(0.15, 0.11, 5.87), Vector3(0, ceiling + 0.86, 0), metal)
	_text("RIDGE LOOKOUT", Vector3(0, DECK + 2.49, 2.58), 49, 0.0034, Color("#433829"))


func _window(at: Vector3, size: Vector3) -> void:
	var glass := Geometry.material(Color(0.72, 0.86, 0.87, 0.10))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var pane := _box(size, at, glass, true)
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _furnish() -> void:
	var desk := Vector3(-1.1, DECK + 0.94, -1.84)
	desk_top = _box(Vector3(2.1, 0.11, 0.83), desk, boards, true)
	for x in [-0.91, 0.91]:
		for z in [-0.32, 0.32]:
			_box(Vector3(0.10, 0.88, 0.10), desk + Vector3(x, -0.48, z), timber, true)

	var log_at := desk + Vector3(0.18, 0.073, 0.12)
	_box(Vector3(0.47, 0.030, 0.32), log_at, paper)
	_add_target(&"log", log_at + Vector3.UP * 0.065, Vector3(0.54, 0.15, 0.38))
	log_title = _text("ARRIVAL LOG", log_at + Vector3(0, 0.017, -0.053), 35, 0.0011, Color("#534639"))
	log_title.rotation.x = -PI / 2.0
	for i in 5:
		_box(Vector3(0.35, 0.001, 0.006), log_at + Vector3(0, 0.016, -0.015 + i * 0.024), trim)

	var radio := desk + Vector3(-0.69, 0.18, -0.09)
	_box(Vector3(0.48, 0.25, 0.29), radio, metal)
	_box(Vector3(0.17, 0.041, 0.012), radio + Vector3(-0.105, 0.055, 0.151), trim)
	for i in 5:
		_box(Vector3(0.13, 0.008, 0.018), radio + Vector3(0.13, -0.064 + i * 0.03, 0.148), timber)
	_box(Vector3(0.015, 0.57, 0.015), radio + Vector3(-0.18, 0.38, -0.1), metal)

	_add_target(&"radio", radio, Vector3(0.59, 0.31, 0.40))

	var original := _build_mug(desk + Vector3(0.79, 0.11, 0.07))
	original.name = "CoffeeMug"
	extra_mug = original.duplicate() as Node3D
	extra_mug.name = "SecondCoffeeMug"
	extra_mug.position += Vector3(-0.21, 0, -0.14)
	extra_mug.rotation.y = -0.8
	extra_mug.hide()
	add_child(extra_mug)

	var map_at := Vector3(1.43, DECK + 1.66, -2.31)
	map_frame = _box(Vector3(1.06, 0.71, 0.02), map_at, timber)
	_add_target(&"map", map_at, Vector3(1.06, 0.71, 0.11))
	var sheet := QuadMesh.new()
	sheet.size = Vector2(1.0, 0.635)
	map_surface.albedo_texture = RIDGE_CHART
	Geometry.mesh(self, sheet, map_at + Vector3.BACK * 0.013, map_surface)

	_box(Vector3(0.48, 0.095, 0.43), Vector3(-1.68, DECK + 0.48, -0.92), boards, true)
	_box(Vector3(0.44, 0.49, 0.06), Vector3(-1.68, DECK + 0.76, -0.73), boards, true)
	for x in [-1.86, -1.50]:
		for z in [-1.08, -0.77]:
			_box(Vector3(0.06, 0.46, 0.06), Vector3(x, DECK + 0.23, z), timber, true)


func _build_mug(at: Vector3) -> Node3D:
	var mug := Node3D.new()
	mug.position = at
	add_child(mug)
	var enamel := Geometry.material(Color("#e0d9bd"))
	Geometry.cylinder(mug, 0.066, 0.072, 0.11, Vector3.ZERO, enamel)
	var coffee := Geometry.cylinder(mug, 0.058, 0.058, 0.004, Vector3.UP * 0.055, timber)
	coffee.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var handle := TorusMesh.new()
	handle.inner_radius = 0.025
	handle.outer_radius = 0.039
	Geometry.mesh(mug, handle, Vector3(0.073, 0, 0), enamel).rotation.x = PI / 2.0
	return mug


func on_front_deck(feet: Vector3) -> bool:
	var local := to_local(feet)
	return (absf(local.y - DECK) < 0.22 and absf(local.x) < 3.5
		and local.z >= 2.85 and local.z <= DECK_FRONT)


func set_basin_chart(active: bool) -> void:
	map_surface.albedo_texture = BASIN_CHART if active else RIDGE_CHART


func out_of_view(camera: Camera3D, prop: MeshInstance3D, padding: float) -> bool:
	var bounds := prop.get_aabb().grow(padding)
	var corners := PackedVector3Array()
	for index in 8:
		corners.append(prop.to_global(bounds.get_endpoint(index)))
	for plane in camera.get_frustum():
		var entirely_outside := true
		for corner in corners:
			if plane.distance_to(corner) <= 0:
				entirely_outside = false
				break
		if entirely_outside:
			return true
	return false


func _build_survey_station() -> void:
	var top := Vector3(-1.86, DECK + 1.12, DECK_FRONT - 0.16)
	_box(Vector3(0.10, 1.10, 0.12), top - Vector3.UP * 0.56, timber, true)
	var card := _box(Vector3(0.56, 0.042, 0.25), top, metal, true)
	card.rotation.x = -0.19
	var label := _text("SOUTH RIDGE", top + Vector3.UP * 0.026, 45, 0.00145, Color("#f0dbb5"))
	label.rotation = Vector3(-PI / 2.0 - 0.19, 0, 0)
	label.rotate_object_local(Vector3.BACK, PI)
	_add_target(&"survey", top + Vector3.UP * 0.035, Vector3(0.65, 0.16, 0.34))


func prepare_morning_log() -> Node3D:
	log_title.text = "MORNING LOG"
	var entry := Node3D.new()
	log_title.add_child(entry)
	entry.position = Vector3(0, -0.092, 0.002)
	var pencil := Geometry.material(Color("#423a33"))
	for side in [-1, 1]:
		var number := Label3D.new()
		number.text = "184°" if side == -1 else "270°"
		number.position.x = side * 0.085
		number.pixel_size = 0.0012
		number.font_size = 38
		number.modulate = pencil.albedo_color
		number.outline_size = 0
		entry.add_child(number)
		Geometry.box(entry, Vector3(0.15, 0.005, 0.001), Vector3(0.085, side * 0.037, 0), pencil)
		Geometry.box(entry, Vector3(0.005, 0.079, 0.001), Vector3(0.085 + side * 0.075, 0, 0), pencil)
	return entry


func build_compass() -> void:
	var center := Vector3(-1.24, DECK + 1.12, DECK_FRONT - 0.15)
	var brass := Geometry.material(Color("#c69b54"))
	var red := Geometry.material(Color("#bd3529"))
	_box(Vector3(0.40, 0.065, 0.42), center - Vector3.UP * 0.04, timber)
	var rim := CylinderMesh.new()
	rim.top_radius = 0.186
	rim.bottom_radius = 0.19
	rim.height = 0.045
	Geometry.mesh(self, rim, center, brass)
	var face := CylinderMesh.new()
	face.top_radius = 0.166
	face.bottom_radius = 0.166
	face.height = 0.007
	Geometry.mesh(self, face, center + Vector3.UP * 0.025, paper)
	for i in 32:
		var direction := Vector3.FORWARD.rotated(Vector3.UP, -i * TAU / 32.0)
		var tick := _box(Vector3(0.004, 0.002, 0.012), center + direction * 0.151 + Vector3.UP * 0.03, metal)
		tick.rotation.y = -i * TAU / 32.0
		if i % 8 == 0:
			var letter := _text("NESW"[i / 8], center + direction * 0.113 + Vector3.UP * 0.032, 48, 0.001, Color("#392e22"))
			letter.rotation.x = -PI / 2.0
			letter.rotate_object_local(Vector3.BACK, PI)
	_box(Vector3(0.018, 0.007, 0.085), center + Vector3(0, 0.036, -0.042), red)
	_box(Vector3(0.018, 0.007, 0.085), center + Vector3(0, 0.036, 0.042), metal)
	Geometry.cylinder(self, 0.018, 0.018, 0.014, center + Vector3.UP * 0.04, brass)
	_add_target(&"compass", center + Vector3.UP * 0.04, Vector3(0.46, 0.13, 0.44))


func _add_target(id: StringName, at: Vector3, size: Vector3) -> void:
	var target := Area3D.new()
	target.name = String(id).capitalize() + "Target"
	target.position = at
	target.collision_layer = 4
	target.collision_mask = 0
	target.set_meta(&"lookout_target", id)
	var hitbox := BoxShape3D.new()
	hitbox.size = size
	var collider := CollisionShape3D.new()
	collider.shape = hitbox
	target.add_child(collider)
	add_child(target)


func _railing(start: Vector3, finish: Vector3, spans: int) -> void:
	for index in spans + 1:
		var at := start.lerp(finish, float(index) / spans)
		_box(Vector3(0.10, 1.10, 0.10), at + Vector3.UP * 0.55, timber, true)
	for height in [0.50, 1.02]:
		_beam(start + Vector3.UP * height, finish + Vector3.UP * height, 0.095, timber, true)


func _beam(from: Vector3, to: Vector3, width: float, surface: Material, solid := false) -> void:
	var beam := _box(Vector3(width, from.distance_to(to), width), (from + to) * 0.5, surface, solid)
	beam.quaternion = Quaternion(Vector3.UP, (to - from).normalized())


func _box(size: Vector3, at: Vector3, surface: Material, solid := false) -> MeshInstance3D:
	return Geometry.box(self, size, at, surface, solid)


func _text(value: String, at: Vector3, font_size: int, pixel: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = value
	label.font_size = font_size
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 0
	label.position = at
	add_child(label)
	return label
