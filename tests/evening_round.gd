extends SceneTree

# Run with Godot --headless --path . --script res://tests/evening_round.gd
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	change_scene_to_file("res://scenes/day_zero.tscn")
	await scene_changed
	var world = current_scene
	world.player.interacted.emit(&"log")
	await _visit_deck(world, false)
	_check(not world.lookout.extra_mug.visible, "Day Zero closes with one mug")

	change_scene_to_file("res://scenes/day_one.tscn")
	await scene_changed
	world = current_scene
	await _visit_deck(world, false)
	_check(not world.lookout.extra_mug.visible, "Daytime deck visits keep one mug")
	world.player.reset_at(Vector3(0, 8.2, -10), PI)
	_close_shift(world)
	await _frames()
	_check(not world.lookout.extra_mug.visible, "Turning away inside the cab keeps one mug")
	await _visit_deck(world, true)
	_check(not world.lookout.extra_mug.visible, "Watching the desk from the deck delays the change")

	# Find a real grazing view where the far edge of the table is visible but
	# the new mug's anchor is past the edge of the screen.
	var camera: Camera3D = world.player.camera
	var desk: MeshInstance3D = world.lookout.desk_top
	var desk_corner := desk.to_global(desk.get_aabb().get_endpoint(7))
	var found_edge := false
	for angle in 200:
		camera.rotate_y(deg_to_rad(-0.5))
		if camera.is_position_in_frustum(desk_corner) and not camera.is_position_in_frustum(world.lookout.extra_mug.global_position):
			found_edge = true
			break
	_check(found_edge, "Located a partial view of the desk")
	await _frames()
	_check(not world.lookout.extra_mug.visible, "Partial desk visibility delays the change")
	world.player.restart_requested.emit()
	await _visit_deck(world, false)
	_check(not world.lookout.extra_mug.visible, "Restart cancels a pending appearance")

	world.player.reset_at(Vector3(0, 8.2, -10), PI)
	_close_shift(world)
	await _visit_deck(world, false)
	_check(world.lookout.extra_mug.is_visible_in_tree(), "A later deck round reveals the second mug")
	var mug = world.lookout.extra_mug
	await _visit_deck(world, true)
	await _visit_deck(world, false)
	_check(world.lookout.extra_mug == mug and mug.visible, "Repeat visits preserve the same mug")
	world.player.restart_requested.emit()
	await _frames()
	_check(not mug.visible and world.lookout.get_node("CoffeeMug").visible, "Restart restores Norman's original mug")
	quit(failures)


func _close_shift(world: Node3D) -> void:
	for target in [&"survey", &"map", &"log", &"radio", &"radio", &"log"]:
		world.player.interacted.emit(target)


func _visit_deck(world: Node3D, watch_desk: bool) -> void:
	world.player.reset_at(Vector3(0, 8.18, -7.85), PI)
	if watch_desk:
		world.player.camera.look_at(world.lookout.desk_top.global_position, Vector3.UP)
	await _frames()


func _frames() -> void:
	for i in 4:
		await process_frame


func _check(ok: bool, description: String) -> void:
	if ok:
		print("PASS ", description)
	else:
		push_error(description)
		failures += 1
