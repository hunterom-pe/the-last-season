extends SceneTree

const Trail = preload("res://scripts/trail_layout.gd")
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	change_scene_to_file("res://scenes/trail_round.tscn")
	await scene_changed
	var world = current_scene
	var fork = world.get_node("TrailFork")
	var ridge = world.get_node("Ridge")
	var player = world.player
	var x := Trail.cut_center(0.0) + 0.61
	var entry := Vector3(x, ridge.ground_height(x, Trail.LOWER_CUT), Trail.LOWER_CUT)
	var previous := entry - Vector3(0.012, 0.0, 0.055)
	var current := entry + Vector3(0.006, 0.0, 0.029)
	player.position = current
	player.walked.emit(previous, current)
	_check(player.position.is_equal_approx(current), "Reading the district plate is required")
	player.interacted.emit(&"district_sign")
	player.interacted.emit(&"log")
	_check(world.shift.matches(&"walk_draw"), "Log cannot finish an unwalked route")
	var speed := Vector3(0.61, -0.04, 5.7)
	player.velocity = speed
	player.rotation.y = -2.94
	player.camera.rotation.x = -0.12
	var look: Basis = player.camera.global_basis
	var destination := current + Vector3(0, Trail.DROP, Trail.UPPER_CUT - Trail.LOWER_CUT)
	for lap in 3:
		player.position = current
		player.walked.emit(previous, current)
		_check(player.position.is_equal_approx(destination), "Lap %d keeps lateral offset and overshoot" % (lap + 1))
		_check(player.velocity.is_equal_approx(speed) and player.camera.global_basis.is_equal_approx(look), "Speed and view survive crossing")
	_check(is_equal_approx(ridge.ground_height(x, Trail.LOWER_CUT) + Trail.DROP, ridge.ground_height(x, Trail.UPPER_CUT)), "The cuts match ground elevation after translation")
	for offset in [Vector3(4, 0, 0), Vector3(0, 2, 0)]:
		player.position = current + offset
		player.walked.emit(previous + offset, current + offset)
		_check(player.position.is_equal_approx(current + offset), "Adjacent ground and elevated positions do not wrap")
	player.position = previous
	player.walked.emit(current, previous)
	_check(player.position.is_equal_approx(previous), "Uphill traversal stays on the return path")
	player.interacted.emit(&"log")
	_check(world.shift.is_complete() and not fork.active, "Logging the outing releases the crossing")
	player.restart_requested.emit()
	_check(world.shift.matches(&"district_sign") and not fork.active, "Restart restores the sign errand")
	quit(failures)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS ", label)
	else:
		push_error(label)
		failures += 1
